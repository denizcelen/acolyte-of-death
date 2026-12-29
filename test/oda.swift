// Test odası ve kuyu kaydı: listeler veriden türer, kurallar tutar, yolculuğa hiçbir şey yazılmaz; yarım kalan iniş aynen sürer.
import Foundation
func odaDenetle() {
    print("TEST ODASI")
    // yeni gelen kendiliğinden düşer
    let g = TestVeri.gruplar.flatMap(\.turler), b = TestVeri.bosslar.flatMap(\.turler), eksik = DusmanTur.allCases.filter { DusmanVeri.dizi[$0.rawValue].boss ? !b.contains($0) : !g.contains($0) }
    ol(eksik.isEmpty && Set(TestVeri.bosslar.map(\.kod)).count == TestVeri.bosslar.count, "her düşman ve boss listede: \(Set(g).count) tür, \(TestVeri.bosslar.count) boss dövüşü \(eksik)"); ol(TestVeri.gruplar.allSatisfy { $0.turler.count <= 14 }, "gruplar panele sığar")
    do { let O = Oyun(tohum: 2); O.ayar.test.sekme = 2; O.testBasla(); O.ac(.test); let n = O.bolgeler().filter { $0.k.x1 - $0.k.x0 == 30 && $0.k.y1 - $0.k.y0 == 30 && $0.acik }.count; ol(n == SilahAd.allCases.count, "her silah seçilebilir: \(n)") }
    // yolculuk aynı kalır: her kipte oynanır, düşülür, dinlenilir
    func kur(_ f: (inout TestKurulum) -> Void) -> Oyun { var a = Ayarlar(); a.kah = .beklenen(5, 1); a.kah.bolum = 5; a.kah.sunak = 0; a.kah.kul = 321; a.kah.dusenBolum = 3; a.kah.dusenKul = 40; a.enIyiTur = 3; f(&a.test); let O = Oyun(ayar: a, tohum: 9); O.testBasla(); return O }
    var bozulan: [String] = [], n = 0
    for z in 0..<18 {
        let O = kur { $0.kip = [.dusman, .boss, .bolum][z % 3]; $0.turler = ["ayaklanan", "okcu"]; $0.sayi = 3; $0.boss = TestVeri.bosslar[z % TestVeri.bosslar.count].kod; $0.evre = z % 2 + 1; $0.bolum = 1 + z % 11; $0.yer = z / 3 % 3; $0.kural.olmez = z % 4 == 0; $0.kural.hiz = z % 5 == 0 ? 1 : 0 }
        O.ayar.kuyu = KuyuKayit(O.w, Kuyu(ilk: 5, rekor: 9), tohum: 4); let once = O.ayar; var r = Rastgele(UInt64(z + 70)), s = Savasci(dogru: 40, tohum: UInt64(z + 1))
        for k in 0..<3600 { var g = Girdi(); if O.ekran == .oyun { let w = O.w; if let q = s.savun(w) { g = q } else if let i = w.d.indices.filter({ w.d[$0].canli && !w.d[$0].gorunmez }).min(by: { abs(w.d[$0].x - w.o.x) < abs(w.d[$1].x - w.o.x) }) { g = s.saldir(w, i) }; s.son = g.basili } else if k % 40 == 0 { let l = O.bolgeler().filter(\.acik); if !l.isEmpty { O.geri(); if O.ekran == .sunak { O.kalk() } } }; if k % 900 == 899 { O.testBasla() }; if r.yuzde(1) { g.basili |= Girdi.kullan }; _ = O.adim(g); if O.w.test == nil { bozulan.append("\(z): test kuralı düştü"); break } }
        O.arkaPlan(); n += 1; let a = O.ayar; if a.kah != once.kah || a.kuyu != once.kuyu || a.ipucu != once.ipucu || a.enIyiTur != once.enIyiTur { bozulan.append("\(z)") }
    }
    ol(bozulan.isEmpty, "\(n) kurulumda birer dakika: yolculuk, kuyu kaydı, ipuçları ve tur rekoru değişmedi \(bozulan)")
    // boss: arenada, istenen evrede, bir saniyede karşında
    var kotu: [String] = []
    for q in TestVeri.bosslar { for e in 1...q.evreler {
        let O = kur { $0.kip = .boss; $0.boss = q.kod; $0.evre = e; $0.kural.olmez = true }; for _ in 0..<60 { _ = O.adim() }; let l = O.w.d.filter { $0.v.boss && !$0.uyku }
        let tek = q.turler.count > 1 && e == 3      // ikizlerin üçüncü evresi: kalan kardeş, ötekinin silahıyla
        if l.count != (tek ? 1 : q.turler.count) || tek && !l[0].bh.miras || q.kod == "ayna" && O.w.bs?.anilar.count != [7, 5, 2][e - 1] || q.bolum != nil && O.w.arena == nil || l.contains(where: { !tek && $0.evre != min(e, $0.v.evreler.count + 1) }) || O.w.o.kilit > 0 { kotu.append("\(q.kod) \(e)") }
    } }
    ol(kotu.isEmpty, "her boss her evresinden, kendi arenasında başlar \(kotu)")
    // bölüme git: her yer sağlam zemin; boss kapısından yürüyünce dövüş başlar
    kotu = []
    for v in BolumVeri.yolculuk { for y in 0..<3 where y < 2 || v.arenalar.contains(where: \.boss) {
        let O = kur { $0.kip = .bolum; $0.bolum = v.no; $0.yer = y; $0.kural.olmez = true; $0.kural.saldirmaz = true }, w = O.w; if w.harita!.carpar(w.o.x, w.o.y + px(1), px(6), px(36)) || w.bolum!.v.no != v.no { kotu.append("\(v.no).\(y) yer") }
        if y == 2 { let yon = w.o.yon; for k in 0..<360 where w.arena == nil { var g = Girdi(); g.x = yon; if k % 40 == 20 { g.basili = Girdi.zipla }; _ = O.adim(g) }; if !w.bossta { kotu.append("\(v.no) kapıdan girilmedi") } }
    } }
    ol(kotu.isEmpty, "her bölümün girişinden, sunağından ve boss kapısından başlanır \(kotu)")
    // kurallar
    func oyna(_ O: Oyun, _ m: Int, _ f: (Dunya) -> Girdi = { _ in Girdi() }) { for _ in 0..<m { _ = O.adim(f(O.w)) } }
    var O = kur { $0.turler = ["ayaklanan"]; $0.sayi = 5; $0.kural.olmez = true; $0.kural.ruh = true; $0.kural.iksir = true }; oyna(O, 3000); ol(O.w.o.hal != .olu && O.w.o.can > 0 && O.w.olcum.alinanVurus > 3 && O.w.o.ruh == OyuncuVeri.ruhEnCok && O.w.o.iksir >= 3, "ölmezlik, bitmeyen Ruh ve iksir: \(O.w.olcum.alinanVurus) vuruş yedi, ayakta")
    O = kur { $0.turler = ["ayaklanan", "okcu", "kalkanli"]; $0.sayi = 3; $0.kural.saldirmaz = true }; oyna(O, 1800); ol(O.w.olcum.saldiri == 0, "saldırmasınlar: \(O.w.olcum.saldiri) saldırı")
    // tavandan inenler kendi kuralıyla iner; Kardeş'in mirası ancak abisi ölünce, Kral'ın taç vuruşu canı eşiğe inince gelir
    kotu = []; for t in DusmanTur.allCases where ![.kukla, .madenci, .ipteki].contains(t) { let v = DusmanVeri.dizi[t.rawValue]; for i in v.saldirilar.indices where (t != .orsKardes || v.saldirilar[i].kosul != .miras) && ![.tac1, .tac2].contains(v.saldirilar[i].kosul) {
        let b = v.boss ? TestVeri.bosslar.first { $0.turler.contains(t) } : nil, e = v.saldirilar[i].kosul == .miras ? 3 : sinirla(v.saldirilar[i].kosul == .tac2 ? 2 : v.saldirilar[i].evre.lowerBound, 1, b?.evreler ?? 1)
        let O = kur { $0.turler = ["\(t)"]; if let b { $0.kip = .boss; $0.boss = b.kod; $0.evre = e }; $0.kural.olmez = true; $0.kural.saldiriTur = "\(t)"; $0.kural.saldiri = i }; var baska = 0, yapti = 0; for _ in 0..<900 { if t == .nobetci, let q = O.w.d.first { O.w.o.yon = q.x > O.w.o.x ? -1 : 1 }; _ = O.adim(); for q in O.w.d where q.tur == t && q.hal == .saldiri && q.kare == 1 { if q.sIdx == i { yapti += 1 } else if v.saldirilar[i].ardil != v.saldirilar[q.sIdx].gorsel { baska += 1 } } }; if baska > 0 || yapti == 0 { kotu.append("\(t).\(v.saldirilar[i].gorsel) \(yapti)/\(baska)") }
    } }
    ol(kotu.isEmpty, "yalnız seçilen saldırı tekrarlanır \(kotu.prefix(24))")
    let hiz = (0..<3).map { h -> Int in let O = kur { $0.kural.hiz = h }; let k = O.w.kare; oyna(O, 400); return O.w.kare - k }; ol(hiz == [400, 200, 100], "tam, yarım, çeyrek hız: \(hiz)")
    O = kur { $0.kural.hiz = 2 }; oyna(O, 4 - O.testSay % 4); _ = O.adim(Girdi(Girdi.saldir)); oyna(O, 7); ol(O.w.o.hal == .hareket, "ağır çekimde tek karelik basış kaybolmaz")
    O = kur { $0.turler = ["ayaklanan"]; $0.sayi = 2 }; for i in O.w.d.indices { O.w.oldur(i, 1, .hafif, firlat: 0) }; oyna(O, 240); ol(O.w.d.filter(\.canli).count == 2, "ölenlerin yerine yenileri gelir")
    // ölçüm: karşılamanın kaç kare erken ve geç olduğu
    func vur(_ bas: Int) -> String { let O = kur { $0.turler = ["ayaklanan"]; $0.kural.saldiriTur = "ayaklanan"; $0.kural.saldiri = 0; $0.kural.olmez = true }; var i = 0; for _ in 0..<900 { let w = O.w; var g = Girdi(); if let q = w.d.first, q.hal == .saldiri { if q.temasaKalan == bas { g.basili = Girdi.karsila } } else if i > 0 { break }; _ = O.adim(g); if O.w.olcer.yaziKare == 0 { i += 1; if i == 1 { return O.w.olcer.yazi } } }; return O.w.olcer.yazi }
    let tam = vur(6), erken = vur(26); ol(tam.hasPrefix("KARŞILADIN") && erken.contains("ERKEN"), "zamanlama yazısı: \(tam) · \(erken)")
    // hazır ayarlar ve "yalnız karşılaştıkların"
    ol((1..<KuyuVeri.ilkBolum).allSatisfy { let a = Kahraman.testHazir(2, bolum: $0, takili: [0, 1]), b = Kahraman.beklenen($0, 0, $0); return a.nitelik == b.nitelik && a.agac == b.agac && a.silahSeviye == b.silahSeviye && a.takiliTilsim == b.takiliTilsim && a.seviye == b.seviye }, "\"bölüm N'e gelen\" ayarı bottaki beklenen gelişimle aynı")
    let u = Kahraman.testHazir(1, bolum: 1, takili: [0, 1]); ol(u.agac.count == 30 && u.silahlar.count == SilahAd.allCases.count && u.tilsimlar.count == TilsimAd.allCases.count, "her şey açık: \(u.agac.count) düğüm")
    do { var a = Ayarlar(); a.test.yalniz = true; a.kah.gezilen = ["0": [1], "1": [1]]; a.kah.bossOlum[1] = 1; let O = Oyun(ayar: a, tohum: 3); O.testBasla(); ol(O.testGruplar.map(\.ad) == ["ANTRENMAN", "SIĞINAK", "AÇIK MEZARLIK"] && O.testBosslar.map(\.bolum) == [1] && O.testSilah(0) && !O.testSilah(1), "yalnız karşılaştıkların: \(O.testGruplar.map(\.ad)) \(O.testBosslar.map(\.ad))") }
}
/// Yarım kalan iniş: dalga başında ve güç seçince yazılır, aynen sürer; düşünce silinir, kapatıp açmak canı geri vermez
func kuyuKayitDenetle() {
    print("KUYU KAYDI")
    let hepsi = DavranisEtki.allCases.map(Lutuf.yol) + TilsimAd.allCases.map(Lutuf.tilsim) + Oz.allCases.map(Lutuf.oz) + SilahAd.allCases.map(Lutuf.silah) + Lutuf.Guc.allCases.map(Lutuf.sayi), yok = hepsi.filter { Lutuf(kod: $0.kod) != $0 }
    ol(yok.isEmpty && Set(hepsi.map(\.kod)).count == hepsi.count && Lutuf(kod: "yol:yok") == nil && Lutuf(kod: "") == nil, "\(hepsi.count) gücün kodu geri okunur \(yok.map(\.ad))")
    func yenidenAc(_ O: Oyun, _ t: UInt64) -> Oyun { O.arkaPlan(); let a = try! JSONDecoder().decode(Ayarlar.self, from: JSONEncoder().encode(O.ayar)); return Oyun(ayar: a, tohum: t) }
    var a = Ayarlar(); a.kah = .beklenen(8, 1); var sorun: [String] = []
    for z in 0..<6 {
        var O = Oyun(ayar: a, tohum: UInt64(z + 5)); O.kuyuyaGir(1); var s = Savasci(dogru: 85, tohum: UInt64(z + 3)), kapat = 0, r = Rastgele(UInt64(z + 11)), k = 0
        while k < 60 * 60 * 6 {
            k += 1; var g = Girdi(); if O.ekran == .oyun { if O.w.o.hal == .olu { break }; g = kuyuGirdi(O.w, &s) } else if O.ekran == .lutuf { if O.ekranKare == Oyun.lutufKilit + 6 { O.lutufSec(r.arasi(0, 2)) } } else if O.ekran == .duraklat { O.kapatMenu() } else { break }
            _ = O.adim(g); s.son = g.basili
            if r.arasi(0, 1500) == 0, O.gecis == nil, O.w.o.hal != .olu, let e = O.w.kuyu {      // uygulama kapandı, yeniden açıldı
                let can = O.w.o.can, dovus = e.faz == .dovus; let Y = yenidenAc(O, UInt64(k)); kapat += 1; guard let q = Y.ayar.kuyu else { sorun.append("\(z)@\(k): kayıt yok"); break }
                if dovus, q.can > can { sorun.append("\(z)@\(k): can geri geldi \(can)→\(q.can)") }; Y.kuyuSurdur(); for _ in 0..<20 { _ = Y.adim() }
                guard let y = Y.w.kuyu else { sorun.append("\(z)@\(k): sürmedi"); break }; if y.derinlik < e.derinlik || y.derinlik > e.derinlik + 1 || y.lutuflar != e.lutuflar || y.ilk != e.ilk { sorun.append("\(z)@\(k): \(e.derinlik)/\(e.lutuflar.count) → \(y.derinlik)/\(y.lutuflar.count)") }; O = Y
            }
        }
        if O.w.o.hal == .olu { _ = O.adim(); if O.ayar.kuyu != nil { sorun.append("\(z): düşünce kayıt kaldı") }; let Y = yenidenAc(O, 9); if Y.ayar.kuyu != nil { sorun.append("\(z): ölüm geri alındı") } }; print("   \(z): derinlik \(O.w.kuyu?.derinlik ?? 0), \(kapat) kez kapatılıp açıldı, \(O.w.o.hal == .olu ? "düştü" : "süre doldu")")
    }
    ol(sorun.isEmpty, "kapatıp açınca iniş aynı yerden sürer, düşünce silinir \(sorun.prefix(8))")
    let B = Oyun(ayar: a, tohum: 4); B.kuyuyaGir(1); for _ in 0..<200 { _ = B.adim() }; let Y = yenidenAc(B, 6); Y.baslikKur(); ol(Y.ayar.kuyu != nil, "açılışta İNİŞE DEVAM ET için kayıt duruyor"); Y.kuyuyaGir(1); ol(Y.ayar.kuyu == nil || Y.ayar.kuyu!.derinlik == 1, "yeni iniş eskisinin yerine geçer")
}
