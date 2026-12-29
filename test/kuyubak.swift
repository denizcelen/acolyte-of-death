// Dipsiz Kuyu: botlar üç ayrı gelişimle iner; ne kadar derine indikleri, dalga süreleri ve kül ölçülür.
import Foundation
struct KuyuSonuc { var derinlik = 0, kare = 0, kul = 0, kusursuz = 0, lutuf = 0, dalgaSure: [Int] = [], olduren = "", takildi = false }
/// Kabuğun yaptığı işi (lütuf ekranı, kat geçişi) bot yapar
func kuyuIn(_ kah: Kahraman, ilk: Int = 1, tohum: Int, dogru: Int, enCok: Int = 60 * 60 * 30, hepKac: Bool = false, bak: ((Dunya) -> Void)? = nil) -> KuyuSonuc {
    var r = Rastgele(UInt64(tohum) &* 7919), s = Savasci(dogru: dogru, tohum: UInt64(tohum * 31 + 5)), son = KuyuSonuc(), sonGecis = 0; s.hepKac = hepKac
    func dunya(_ k: Kuyu, _ e: Dunya?) -> Dunya {
        let w = Dunya(tohum: UInt64(tohum * 977 + k.derinlik), sahne: 100 + KuyuVeri.bolum(k.derinlik), kah: e?.kah ?? kah); w.kuyu = k; w.nitKur(); w.o.can = w.nit.can; w.o.hak = w.nit.kacinHak
        if let e { w.o.can = max(1, min(e.o.can, w.nit.can)); w.o.ruh = e.o.ruh; w.o.iksir = e.o.iksir; w.o.silahlar = e.o.silahlar; w.o.elde = e.o.elde }
        w.o.gecikenCan = w.o.can; w.bolumKur(); w.hasarTut = true; return w
    }
    var w = dunya(Kuyu(ilk: ilk, rekor: 0), nil), yer = 0
    while son.kare < enCok, w.kuyu!.derinlik < 80 {
        son.kare += 1; yer = w.d.contains { $0.canli } ? yer + 1 : 0; if yer > 60 * 240 { son.takildi = true; son.olduren = "TAKILDI d\(w.kuyu!.derinlik) \(w.bolum!.v.no) oyuncu \(piksel(w.o.x)),\(piksel(w.o.y)) \(w.o.hal) \(w.o.silah): " + w.d.map { "\($0.tur) \($0.hal) \(piksel($0.x)),\(piksel($0.y)) zem \(piksel($0.zem)) can \($0.can * 100 / $0.enCok)% \($0.huy.map { "\($0)" } ?? "") bek \($0.bekleme)" }.joined(separator: " / "); break }
        if let i = w.istek {
            w.istek = nil
            if i == .lutuf { while w.kuyu!.faz == .sec { let l = w.kuyu!.secenek, c = l.firstIndex(of: .sayi(.nefes)) ?? r.arasi(0, l.count - 1); w.lutufAl(c); w.istek = nil; son.lutuf += 1 } }
            else if i == .kuyuKat { var k = w.kuyu!; k.derinlik += 1; k.gecildi = false; w = dunya(k, w) }
        }
        let onceki = w.kuyu!.faz
        let g = kuyuGirdi(w, &s)
        w.adim(g); s.son = g.basili; bak?(w)
        if w.kuyu!.faz == .dovus, onceki == .bekle { sonGecis = son.kare }; if w.kuyu!.faz == .temiz, onceki == .dovus { son.dalgaSure.append(son.kare - sonGecis) }
        if w.o.hal == .olu { son.olduren = w.hasarKaydi.last.map { String($0.split(separator: "#")[0]) } ?? "?"; break }
    }
    son.derinlik = w.kuyu!.gecilen; son.kul = w.kuyu!.kul; son.kusursuz = w.kuyu!.kusursuz; return son
}
/// Botun kuyudaki kararı: savun, platformdan in, en yakına saldır, sıkışınca iksir
func kuyuGirdi(_ w: Dunya, _ s: inout Savasci) -> Girdi {
    var g = Girdi()
    if let q = s.savun(w) { g = q }
    else if let q = w.d.first(where: { $0.canli }), !w.d.contains(where: { $0.canli && abs($0.y - w.o.y) < px(44) }), q.y < w.o.y - px(30), w.o.yerde, w.o.zem > px(w.arena!.y0 + 20) { g.y = -1; g.basili = w.kare % 12 < 3 ? Girdi.zipla : 0 }      // hedef altta: platformdan in
    else if w.kare % 1200 < 200, let q = w.d.filter(\.canli).min(by: { abs($0.x - w.o.x) < abs($1.x - w.o.x) }), q.y > w.o.y + px(40), q.zem > w.o.zem + px(40) { g.x = q.x > w.o.x ? -1 : 1 }      // hedef üst rafta: uzaklaş ki insin
    else if let i = w.d.indices.filter({ w.d[$0].canli && !w.d[$0].gorunmez }).min(by: { abs(w.d[$0].x - w.o.x) + abs(w.d[$0].y - w.o.y) * 2 < abs(w.d[$1].x - w.o.x) + abs(w.d[$1].y - w.o.y) * 2 }) { g = s.saldir(w, i) }
    if w.o.can * 100 < w.nit.can * 38, w.o.iksir > 0, w.o.hal == .yer, !w.d.contains(where: { $0.saldiriyor && abs($0.x - w.o.x) < px(90) }) { g.basili |= Girdi.iksir }
    return g
}
/// Kurallar: seçenekler, dalgalar, başlangıçlar
func kuyuKural() {
    print("KUYU: kurallar")
    var kotu: [String] = [], cesit = Set<Lutuf>(), dalga = Set<DusmanTur>(), seckin = 0
    for t in 1...60 {
        let w = Dunya(tohum: UInt64(t), sahne: 100 + KuyuVeri.ilkBolum, kah: t % 4 == 0 ? Kahraman() : beklenen(1 + t % 11, t % Kahraman.silahSayi)); w.kuyu = Kuyu(ilk: 1, rekor: 0); w.nitKur(); w.bolumKur()
        for d in 1...100 {
            if !KuyuVeri.bossMu(d) { let s = w.kuyuDalga(d, .suru), e = w.kuyuDalga(d, .duello); if s.flatMap({ $0 }).count != KuyuVeri.suruSayi(d) || s.contains(where: { $0.isEmpty || $0.count > KuyuVeri.suruParca }) { kotu.append("sürü \(d)") }; if e.count != 1 || e[0].count != 1 || e[0][0].huy == nil { kotu.append("düello \(d)") } }
            let l = w.kuyuDalga(d), n = l.map(\.count).max() ?? 0; if l.isEmpty || l.contains(where: \.isEmpty) { kotu.append("boş dalga \(d)") }; if n > max(2, KuyuVeri.ayniAnda(d)) { kotu.append("\(d): aynı anda \(n)") }
            for q in l.flatMap({ $0 }) { dalga.insert(q.tur); let v = DusmanVeri.dizi[q.tur.rawValue]; if q.huy != nil { seckin += 1; if v.sinif == .agir || v.boss || d < KuyuVeri.seckinIlk { kotu.append("seçkin \(q.tur) \(d)") } }; if v.boss != KuyuVeri.bossMu(d) { kotu.append("\(d): \(q.tur)") } }
            for p in l { if p.contains(where: { $0.huy == .koruyan }) && (p.count < 2 || p.filter { $0.huy == .koruyan }.count > 1) { kotu.append("koruyan yalnız") }; for q in p { if let h = q.huy, SeckinHuy.ilk[h.rawValue] > d { kotu.append("\(h) erken") } } }
            if l.flatMap({ $0 }).reduce(0, { $0 + max(1, DusmanVeri.dizi[$1.tur.rawValue].tehdit) }) > KuyuVeri.butce(d), !KuyuVeri.bossMu(d) { kotu.append("\(d): bütçe aşıldı") }
        }
        for k in 0..<90 {
            w.kuyu!.faz = .sec; w.kuyu!.buyuk = k % 5 == 4; w.kuyu!.secenek = w.lutufSecenek(buyuk: k % 5 == 4); let l = w.kuyu!.secenek
            if l.count != 3 || Set(l).count != 3 { kotu.append("\(k). seçim: \(l.map(\.ad))") }; cesit.formUnion(l)
            let once = w.nit, sil = w.o.silahlar, can = w.o.can, ik = w.o.iksir, sec = l[t % l.count]; w.o.can = max(1, w.o.can / 2); w.kuyu!.secim = 1; w.lutufAl(t % l.count); w.istek = nil; w.kuyu!.faz = .dovus
            if w.nit == once && w.o.silahlar == sil && w.o.iksir == ik && w.o.can == max(1, can / 2) { kotu.append("etkisiz: \(sec.ad)") }
            if w.o.can > w.nit.can { kotu.append("can taştı: \(sec.ad)") }
        }
        let n = w.nit; w.nitKur(); if n != w.nit { kotu.append("nitKur yinelenince değişti") }
    }
    ol(kotu.isEmpty, "60 inişte üç ayrı seçenek, hepsi işe yarar; dalgalar bütçe ve sayı sınırında \(Array(Set(kotu)).prefix(6))")
    let hepsi = DavranisEtki.allCases.map(Lutuf.yol) + TilsimAd.allCases.map(Lutuf.tilsim) + Oz.allCases.map(Lutuf.oz) + SilahAd.allCases.map(Lutuf.silah) + Lutuf.Guc.allCases.map(Lutuf.sayi); let yok = hepsi.filter { !cesit.contains($0) }
    ol(yok.isEmpty, "\(hepsi.count) lütfun hepsi çıkabiliyor \(yok.map(\.ad))"); ol(Set(KuyuVeri.havuz.flatMap { $0.map(\.0) } + KuyuVeri.boss.flatMap { $0 }.flatMap { $0 }).isSubset(of: dalga) && seckin > 500, "listedeki her düşman dalgalarda görülüyor: \(dalga.count) tür, \(seckin) seçkin")
    ol([0, 4, 5, 9, 10, 27].map { KuyuVeri.baslar($0).count } == [1, 1, 1, 1, 2, 5], "derinden başlama: \([0, 4, 5, 9, 10, 27].map { KuyuVeri.baslar($0) })")
}
/// Oyunun kendi ekranlarıyla uçtan uca: sığınaktaki kapı → giriş → lütuf → kat → ölüm → sonuç → bir daha → sığınak
func kuyuKabuk(_ kok: String) {
    print("KUYU: kabuğuyla uçtan uca")
    var y: [String: String] = [:]; for q in ((try? String(contentsOfFile: kok + "/Kaynak/gorsel.txt", encoding: .utf8)) ?? "").split(separator: "\n") { let p = q.split(separator: " "); if p.count > 1 { y[String(p[0])] = String(p[1]) } }
    let kilit = NSLock(), atlas = y; var eksik = Set<String>(), sorun: [String] = [], ozet: [String] = []
    DispatchQueue.concurrentPerform(iterations: 6) { z in
        var a = Ayarlar(), hata: [String] = [], yok = Set<String>(); a.kah = z % 2 == 0 ? beklenen(5, 1) : beklenen(11, 2); a.kah.kuyuRekor = [0, 12, 27][z / 2]; a.kah.basladi = true; let ilkKul = a.kah.kul
        let O = Oyun(ayar: a, tohum: UInt64(z * 17 + 3)); let baslik = z == 1; if baslik { O.baslikKur() } else { O.bolumeGir(0, kapi: 5, tasi: false) }; var s = Savasci(dogru: 80, tohum: UInt64(z + 9)), r = Rastgele(UInt64(z + 40)), inis = 0, derin: [Int] = [], yenileme = 0, son: UInt16 = 0, kare = 0
        func bas(_ i: Int) { let b = O.bolgeler(); if b.indices.contains(i), b[i].acik { b[i].eylem() } else { hata.append("\(O.ekran) düğme \(i)/\(b.count) basılamadı") } }
        func ilk() { bas(O.bolgeler().firstIndex { $0.ilk } ?? 0) }
        _ = son
        dis: while kare < 60 * 60 * 60 {
            kare += 1; var g = Girdi()
            switch O.ekran {
            case .oyun:
                if O.w.kuyu != nil { if O.w.o.hal != .olu { g = kuyuGirdi(O.w, &s) } else { g.basili = O.w.kare % 30 == 0 ? Girdi.saldir : 0 } }
                else if inis == 2 { break dis }
                else if let q = O.w.bolum!.nesneler.first(where: { $0.tur == .kapi && $0.hedef == KuyuVeri.ilkBolum }) { g = abs(piksel(O.w.o.x) - q.x) > 6 ? Girdi(x: piksel(O.w.o.x) < q.x ? 1 : -1) : Girdi(kare % 20 == 0 ? Girdi.kullan : 0) }
            case .kuyu: if O.ekranKare == 10 { if O.bolgeler().count != KuyuVeri.baslar(a.kah.kuyuRekor).suffix(5).count + 1 { hata.append("başlangıç düğmeleri \(O.bolgeler().count)") }; ilk() }
            case .lutuf:
                if O.ekranKare == 5, O.bolgeler().prefix(3).contains(where: \.acik) { hata.append("lütuf kilidi yok") }
                if O.ekranKare == Oyun.lutufKilit + 6 { if r.yuzde(15), O.bolgeler()[3].acik { let k = O.w.kah.kul; bas(3); yenileme += 1; if O.w.kah.kul >= k { hata.append("yenileme külü almadı") } } else { bas(r.arasi(0, 2)) } }
            case .kuyuSon: if O.ekranKare == 40 { derin.append(O.w.kuyu!.gecilen); inis += 1; if O.ayar.kah.kuyuRekor < derin.max()! { hata.append("rekor yazılmadı") }; if inis == 1 { ilk() } else { bas(1) } }
            case .baslik: if inis == 2 { break dis }; if O.ekranKare == 10 { bas(1) }
            default: hata.append("beklenmeyen ekran \(O.ekran)"); break dis
            }
            _ = O.adim(g); s.son = g.basili; son = UInt16(truncatingIfNeeded: g.basili)
            if kare % 7 == 0 || O.ekran == .lutuf && O.ekranKare < 3 { let l = O.atlaslar; for c in O.ciz() where c.tur == .gorsel { if let q = atlas[c.ad] { if !l.contains(q) { yok.insert("\(O.w.sahne):\(q)") } } else { yok.insert("görsel yok: \(c.ad)") } } }
        }
        if inis != 2 || O.w.sahne != 100 { hata.append("iniş \(inis), sahne \(O.w.sahne), ekran \(O.ekran), derinlik \(O.w.kuyu?.derinlik ?? 0)") }; if O.ayar.kah.kul + 1 < 0 || O.ayar.kah.dusenKul != a.kah.dusenKul { hata.append("kül kuyuda düştü") }
        kilit.lock(); eksik.formUnion(yok); sorun += hata.map { "\(z): " + $0 }; ozet.append("\(z): derinlik \(derin), kül \(ilkKul)→\(O.ayar.kah.kul), \(yenileme) yenileme, rekor \(a.kah.kuyuRekor)→\(O.ayar.kah.kuyuRekor)"); kilit.unlock()
    }
    for s in ozet.sorted() { print("  ", s) }
    ol(sorun.isEmpty, "kapıdan girilir, düşülür, bir daha inilir, sığınağa dönülür \(sorun.prefix(8))"); ol(eksik.isEmpty, "çizilen her görsel var ve atlası önceden yüklü \(eksik.sorted().prefix(10))")
}
func kuyuDenetle(_ kez: Int = 12) {
    print("KUYU: üç gelişim × iki bot × \(kez) iniş")
    let ad = ["yeni başlayan", "yolun ortası", "son bölüm"], kah = [Kahraman(), beklenen(5, 1), beklenen(11, 2)]; var ort = [[Int]](repeating: [0, 0], count: 3), takilan = 0, takilanlar: [String] = []; let kilit = NSLock(); var satir = [String](repeating: "", count: 6)
    DispatchQueue.concurrentPerform(iterations: 6) { z in
        let l = (1...kez).map { kuyuIn(kah[z / 2], tohum: $0 + z * 50, dogru: z % 2 == 0 ? 74 : 100) }, d = l.map(\.derinlik).sorted(), n = d.reduce(0, +)
        var ol_: [String: Int] = [:]; for q in l { ol_[q.olduren, default: 0] += 1 }
        let ds = l.flatMap(\.dalgaSure)
        kilit.lock(); ort[z / 2][z % 2] = n * 10 / l.count; takilan += l.filter(\.takildi).count; takilanlar += l.filter(\.takildi).map(\.olduren)
        satir[z] = "   \(ad[z / 2]), \(z % 2 == 0 ? "orta" : "usta"): derinlik ort \(Double(n * 10 / l.count) / 10), en az \(d[0]), ortanca \(d[d.count / 2]), en çok \(d.last!) · iniş \(l.map(\.kare).reduce(0, +) / l.count / 60) sn, dalga \(ds.reduce(0, +) / max(1, ds.count) / 60) sn · kül \(l.map(\.kul).reduce(0, +) / l.count) · kusursuz \(l.map(\.kusursuz).reduce(0, +) * 10 / l.count)/10 · öldüren " + ol_.sorted { $0.value > $1.value }.prefix(4).map { "\($0.key) \($0.value)" }.joined(separator: ", ")
        kilit.unlock()
    }
    for s in satir { print(s) }; for s in takilanlar.prefix(12) { print("   ", s) }
    ol(takilan == 0, "hiçbir iniş takılıp kalmaz: \(takilan)")
    ol(ort[0][0] >= 30 && ort[0][0] <= 90, "yeni başlayan orta bot ilk bir iki kata iner: \(Double(ort[0][0]) / 10)")
    ol(ort[1][0] > ort[0][0] && ort[2][0] > ort[1][0], "gelişen daha derine iner")
    ol(ort[0][1] > ort[0][0] && ort[2][1] > ort[2][0], "iyi oynayan daha derine iner")
    // karşılama kaçmaktan değerli mi: işarete bakmadan hep kaçan kusursuz bot, işareti okuyanın en çok %65'i kadar iner
    var der = [0, 0]; DispatchQueue.concurrentPerform(iterations: kez * 6) { z in let n = kuyuIn(beklenen(5, 1), tohum: z / 2 + 700, dogru: 100, hepKac: z % 2 == 1).derinlik; kilit.lock(); der[z % 2] += n; kilit.unlock() }
    ol(yuzde(der[1], der[0]) <= 65, "hep kaçan bot, işareti okuyanın %\(yuzde(der[1], der[0])) derinliğine iner (en çok %65)")
}
