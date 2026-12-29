// Oyun kolu ve kayıt denetimi. kol: her eylem iki düzende de tuşta mı, menülerde her düğmeye çubukla gidilir mi, tuş oyuna sızar mı.
// kayit: eski, eksik, yanlış türde ve bozuk kayıt oyunu düşürmeden açılır mı.
import Foundation
func kolDenetle() {
    print("KOL")
    func tuslar(_ t: KolTus...) -> KolDurum { var k = KolDurum(); k.tus = Set(t); return k }
    for d in 0..<KolVeri.duzen.count {
        var kl = Kol(), eksik: [String] = []
        for e in Eylem.allCases where e != .kullan {
            let b = KolVeri.bit[e]!, var_ = KolTus.allCases.contains { kl.girdi(tuslar($0), duzen: d, yonHareket: true).basili & b != 0 }; var y = KolDurum(); y.yy = 1; var z = KolDurum(); z.yx = 1
            if !var_ && kl.girdi(y, duzen: d, yonHareket: false).basili & b == 0 && kl.girdi(z, duzen: d, yonHareket: false).basili & b == 0 { eksik.append("\(e)") }
            if KolVeri.ikon(e, d).isEmpty { eksik.append("\(e) simgesi") }
        }
        ol(eksik.isEmpty, "düzen \(d): her eylemin tuşu var \(eksik)")
    }
    var kl = Kol(); func cubuk(_ x: Int, _ y: Int) -> (Int, Int) { var k = KolDurum(); k.x = x; k.y = y; let g = kl.girdi(k, duzen: 0, yonHareket: false); return (g.x, g.y) }
    ol(cubuk(30, 10) == (0, 0) && cubuk(40, 0) == (1, 0) && cubuk(-100, 20) == (-1, 0) && cubuk(0, -80) == (0, -1) && cubuk(70, 70) == (1, 1) && cubuk(100, 55) == (1, 0), "çubuk: ortası ölü, yürürken hafif eğim yukarı sayılmaz")
    // uçtan uca: tuş → dövüş
    func oyun(_ sahne: Int = 0) -> Oyun { let O = Oyun(tohum: 5, sahne: sahne); O.deneme = .usta; O.w = Dunya(tohum: 5, sahne: 1, bos: true); O.w.disaridan = true; O.w.donat(.usta); O.w.o.ruh = 500; _ = O.w.dusmanEkle(.kukla, 300); return O }
    func bas(_ O: Oyun, _ k: KolDurum, _ n: Int = 3) { for _ in 0..<n { _ = O.adim(kol: k) } }
    let bekle: [(String, KolDurum, (Dunya) -> Bool)] = [
        ("X hafif vurur", tuslar(.x), { $0.o.hal == .hareket && $0.o.ad == .hafif1 }), ("Y ağır vurur", tuslar(.y), { $0.o.hal == .hareket && $0.o.ad == .agir }), ("B kaçınır", tuslar(.b), { $0.o.hal == .kacin }),
        ("LB karşılar", tuslar(.lb), { $0.o.hal == .karsila }), ("A zıplar", tuslar(.a), { $0.o.hal == .hava }), ("RB yetenek", tuslar(.rb), { $0.o.hal == .hareket && $0.o.ad == .yet1 }), ("LT silah değiştirir", tuslar(.lt), { $0.o.elde == 1 || $0.o.ad == .gecis }),
        ("yukarı + RB ikinci yetenek", { var k = tuslar(.rb); k.y = 90; return k }(), { $0.o.hal == .hareket && $0.o.ad == .yet2 }), ("sağa yürür", { var k = KolDurum(); k.x = 90; return k }(), { $0.o.vx > 0 && $0.o.yon == 1 }), ("yön tuşu yukarı iksir", { var k = KolDurum(); k.yy = 1; return k }(), { $0.o.hal == .iksir }),
    ]
    for (ad, k, f) in bekle { let O = oyun(); if ad.contains("iksir") { O.w.o.can = 20 }; bas(O, KolDurum(), 6); bas(O, k, 5); ol(f(O.w), "\(ad): \(O.w.o.hal) \(O.w.o.ad)") }
    let O = oyun(); bas(O, KolDurum()); bas(O, tuslar(.menu), 2); ol(O.ekran == .duraklat, "menü tuşu duraklatır"); bas(O, KolDurum(), 2); bas(O, tuslar(.b), 4); ol(O.ekran == .oyun && O.w.o.hal != .kacin, "B menüyü kapatır, oyuna sızıp kaçındırmaz"); bas(O, KolDurum(), 2); bas(O, tuslar(.b), 3); ol(O.w.o.hal == .kacin, "bırakıp yeniden basınca kaçınır")
    O.kolBaglandi(false); ol(O.ekran == .duraklat && !O.kolda, "kol koparsa oyun durur, dokunma düğmeleri döner")
    // menülerde odak: her düğmeye çubukla gidilir
    var ulasilmaz: [String] = [], say = 0
    for e in Ekran.allCases where e != .oyun {
        for sec in ["", "yol=1", "yol=2", "silah=3"] + (e == .test ? (0..<TestVeri.sekmeler.count).map { "sekme=\($0)" } : []) {
            let O = Oyun.deneme(sahne: 100, ["zengin", "kol", "ekran=\(e)"] + (sec.isEmpty ? [] : [sec])); let b = O.bolgeler(); if b.isEmpty { continue }; say += 1
            let ilk = b.firstIndex { $0.ilk } ?? 0; var gor: Set<Int> = [ilk], sira = [ilk]
            while let i = sira.popLast() { for (x, y) in [(1, 0), (-1, 0), (0, 1), (0, -1)] { O.odak = i; O.odakTasi(x, y); if let j = O.odak, gor.insert(j).inserted { sira.append(j) } } }
            if gor.count < b.count { ulasilmaz.append("\(e) \(sec): \(b.indices.filter { !gor.contains($0) })/\(b.count)") }
        }
    }
    ol(ulasilmaz.isEmpty, "\(say) menü hâlinde her düğmeye çubukla gidiliyor \(ulasilmaz)")
}

func kayitDenetle() {
    print("KAYIT")
    func ac(_ d: Data) -> Ayarlar? { try? JSONDecoder().decode(Ayarlar.self, from: d) }
    var dolu = Oyun.deneme(sahne: 100, ["zengin"]).ayar; dolu.oyun.zorluk = Zorluk.allCases.last!; dolu.kolDuzen = 1; dolu.kah.dusenKul = 340; dolu.kah.dusenBolum = 3
    do { let O = Oyun(tohum: 8); O.kuyuyaGir(1); O.kuyuYaz(); dolu.kuyu = O.ayar.kuyu; dolu.kuyu!.lutuflar = ["tilsim:3", "sayi:1"]; dolu.kuyu!.kul = 44 }; dolu.test.kip = .boss; dolu.test.boss = "kont"; dolu.test.evre = 2; dolu.test.turler = ["tazi", "okcu"]; dolu.test.kural.olmez = true; dolu.test.kural.hiz = 2
    let veri = try! JSONEncoder().encode(dolu); ol(ac(veri) == dolu, "yazılan kayıt aynen geri okunur (\(veri.count) bayt)")
    let eski = "{\"surum\":1,\"enIyiTur\":4,\"oyun\":{\"zorluk\":1,\"his\":{\"hazir\":1,\"duraksama\":100}},\"duzen\":{}}"
    if let a = ac(Data(eski.utf8)) { ol(a.enIyiTur == 4 && a.kah == Kahraman() && a.surum == 2, "ilk sürümün kaydı açılır, tur bilgisi durur") } else { ol(false, "ilk sürümün kaydı açılmadı") }
    // her alan tek tek: yoksa ve yanlış türdeyse varsayılana düşer, ötekiler korunur
    var kok = try! JSONSerialization.jsonObject(with: veri) as! [String: Any], kotu: [String] = [], n = 0
    func dene(_ ad: String, _ o: [String: Any]) { n += 1; if ac(try! JSONSerialization.data(withJSONObject: o)) == nil { kotu.append(ad) } }
    for k in kok.keys { var o = kok; o[k] = nil; dene("\(k) yok", o); o[k] = "x"; dene("\(k) yazı", o); o[k] = [1]; dene("\(k) dizi", o); o[k] = -5; dene("\(k) sayı", o) }
    for u in ["kah", "oyun", "duzen", "kuyu", "test"] { let ic = kok[u] as! [String: Any]; for k in ic.keys { for v in [nil, "x", -5, [1], ["a": 1]] as [Any?] { var o = kok, i = ic; i[k] = v; o[u] = i; dene("\(u).\(k)", o) } } }
    kok["yarininAlani"] = 3; dene("bilinmeyen alan", kok); ol(kotu.isEmpty, "\(n) eksik ya da yanlış alanlı kaydın hepsi açılır \(kotu)")
    // bozuk sayılar: açılır, yolculuk başlar, menüler çizilir, oyun düşmez
    var r = Rastgele(77), oynanan = 0; let iz = ProcessInfo.processInfo.environment["IZ"] != nil
    func boz(_ v: Any, _ d: Int) -> Any {
        if var o = v as? [String: Any] { for k in o.keys.sorted() where r.yuzde(d < 1 ? 100 : 30) { o[k] = boz(o[k]!, d + 1) }; if r.yuzde(10) { o["\(r.arasi(-2, 99))"] = [1, 2] }; return o }
        if var a = v as? [Any] { if r.yuzde(25) { a = [] } else if r.yuzde(30) { a.append(a.first ?? 99) } else { a = a.map { r.yuzde(30) ? boz($0, d + 1) : $0 } }; return a }
        if v is String { return ["", "abc", "9:99", "99.99", "0.7", "1:boss9", "-1.-1", "*", "2:0"][r.arasi(0, 8)] }
        return [-1, 0, 1, 7, 12, 99, -999_999, 1 << 40, 65][r.arasi(0, 8)]
    }
    let temiz = try! JSONSerialization.jsonObject(with: veri)
    for t in 0..<300 {
        let o = boz(temiz, 0); if iz { print("  tohum \(t)"); fflush(stdout) }
        guard let a = ac(try! JSONSerialization.data(withJSONObject: o)) else { ol(false, "bozuk kayıt \(t) açılmadı"); continue }
        let O = Oyun(ayar: a, tohum: UInt64(t) + 1); for _ in 0..<4 { _ = O.adim(); _ = O.ciz() }
        O.sonSunaga(); for k in 0..<90 { var g = Girdi(); g.x = k % 40 < 20 ? 1 : -1; if k % 9 == 0 { g.basili = [Girdi.saldir, Girdi.agir, Girdi.kacin, Girdi.zipla, Girdi.yet1, Girdi.yet2, Girdi.degis, Girdi.iksir, Girdi.ruh][k / 9 % 9] }; _ = O.adim(g); if k % 15 == 0 { _ = O.ciz() } }
        for e in Ekran.allCases { O.yigin = [.oyun, e]; _ = O.bolgeler(); _ = O.ciz() }
        oynanan += 1
    }
    ol(oynanan == 300, "300 rastgele bozulmuş kayıtla oyun açılıp oynanır, bütün ekranlar çizilir")
    // aynı boss'ta 3. yenilgide ipucu, 5. yenilgide Sakin kip birer kez; ötekilerde susar
    var hatir: [Int] = []; var ay = Ayarlar(); ay.kah.basladi = true; ay.kah.bolum = 1; ay.kah.sunak = 1
    for i in 1...7 {
        let O = Oyun(ayar: ay, tohum: UInt64(i), sahne: 101), w = O.w, n = w.bolum!.arenalar.firstIndex { $0.boss }!, a = w.bolum!.arenalar[n].k
        w.o.x = px(a.x0 + 60); w.o.y = px(w.bolum!.arenalar[n].dalgalar[0][0].2); w.o.kilit = 0; w.o.can = 1
        for _ in 0..<2400 where O.duyuru == nil && !(O.w !== w && O.gecis == nil) { let b = w.d.first { $0.v.boss && !$0.uyku }; _ = O.adim(Girdi(x: b.map { abs($0.x - w.o.x) > px(40) ? ($0.x > w.o.x ? 1 : -1) : 0 } ?? 0)); if w.arena != nil { w.o.can = min(w.o.can, 1) } }      // üstüne yürür: Bekçi ışığın dışındakini görmez
        if O.duyuru != nil { hatir.append(i) }; ay = O.ayar
    }
    ol(hatir == [3, 5] && ay.kah.bossOlum[1] == 7, "aynı boss'ta 7 yenilgi sayıldı, ipucu 3., Sakin kip 5. yenilgide geldi \(hatir) \(ay.kah.bossOlum[1])")
}
/// Kayıt aktarma: metin mesajdan nasıl gelirse gelsin aynı kayıt çıkar ya da hiç çıkmaz; onaylanmadan bir şey değişmez.
func aktarDenetle() {
    print("KAYIT AKTARMA")
    var r = Rastgele(41), hata = 0
    do {      // büyük güncellemeden önceki kayıt: silah dizileri yedi uzunlukta, yeni alanlar yok, Zangoç yenilmiş
        var e = Kahraman(); e.silahlar = [0, 1, 2]; e.bayrak = ["5:boss1", "7:sandik1"]; e.kuyuEsik = 20; e.silahSeviye[1] = 4
        var j = try! JSONSerialization.jsonObject(with: JSONEncoder().encode(e)) as! [String: Any]; j["bicim"] = nil; j["gelisim"] = nil; j["silahSeviye"] = Array(e.silahSeviye.prefix(7)); j["oz"] = Array(e.oz.prefix(7))
        let y = try? JSONDecoder().decode(Kahraman.self, from: JSONSerialization.data(withJSONObject: j)); ol(y != nil && y!.silahSeviye.count == Kahraman.silahSayi && y!.silahSeviye[1] == 4 && y!.bicim == e.bicim && y!.silahlar == [0, 1, 2, 7, 8, 10], "eski kayıt açılır, geçilen yerlerin yeni silahları gelir: \(y?.silahlar ?? [])")
    }
    for n in [1, 2, 3, 4, 5, 61, 62, 63, 5000] { let b = (0..<n).map { _ in UInt8(r.arasi(0, 255)) }; if KayitMetni.oku(KayitMetni.yaz(b)) != b { hata += 1 } }; ol(hata == 0, "her boyda bayt aynen döner")
    func ac(_ b: [UInt8]) -> Ayarlar? { try? JSONDecoder().decode(Ayarlar.self, from: Data(b)) }; func bayt(_ a: Ayarlar) -> [UInt8] { [UInt8](try! JSONEncoder().encode(a)) }
    let E = Oyun.deneme(sahne: 100, ["zengin"]); E.ayar.oyun.zorluk = .usta; E.ayar.enIyiTur = 5; E.ayar.ipucu = ["yuru": IpucuVeri.bitti]; E.ayar.duzen.saydamlik = 88; E.ayar.oyun.his.muzik = 25
    E.w.kah.kul = 777; E.yigin = [.oyun, .duraklat, .ayar, .kayit]; E.kayitGonder(); ol(E.kabukIstek == .kayitPaylas && E.ayar.kah.kul == 777, "gönderilen kayıt o anki hâl")
    let m = E.paylasMetni(bayt(E.ayar)); ol(m.utf8.count < 12_000 && !m.contains("*") && !m.contains("_") && !m.contains("~"), "mesaj \(m.utf8.count) bayt, biçimlendirme işareti yok")
    let i = m.firstIndex(of: "[")!, govde = String(m[i...]); var satirli = ""; for (n, h) in m.enumerated() { satirli.append(h); if n % 61 == 60 { satirli += "\r\n" } }
    for (ad, s) in [("aynen", m), ("yalnız kod", govde), ("satırlara bölünmüş", satirli), ("alıntı içinde", "> 26.12 21:04 Deniz: " + m + "\n\niPhone'umdan gönderildi"), ("iki kez yapıştırılmış", m + m), ("önce yarım, sonra bütün", String(m.prefix(900)) + m)] { ol(KayitMetni.oku(s).flatMap(ac) == E.ayar, ad) }
    var bozuk = 0; let u = Array(m.utf8), bas = u.firstIndex(of: 91)! + 6
    for _ in 0..<400 { var k = u; let j = r.arasi(bas, k.count - 2); switch r.arasi(0, 2) { case 0: k[j] = k[j] == 65 ? 66 : 65; case 1: k.remove(at: j); default: k.removeSubrange(j...) }; if let b = KayitMetni.oku(String(decoding: k, as: UTF8.self)), b != bayt(E.ayar), ac(b) != E.ayar { bozuk += 1 } }
    ol(bozuk == 0, "400 bozuk mesajın hiçbiri yanlış kayıt vermedi"); ol(KayitMetni.oku("") == nil && KayitMetni.oku("[AOD1") == nil && KayitMetni.oku("[AOD1]") == nil && KayitMetni.oku("[AOD1 şğ 00000000]") == nil && KayitMetni.oku(String(repeating: "[AOD1 ", count: 9000)) == nil, "başka yazı kayıt sayılmaz")
    // alan taraf: his odasında, bölümün ortasında, açılışta
    for (ad, sahne, op) in [("açılışta", 100, ["baslik"]), ("bölümde", 101, ["usta"]), ("his odasında", 0, [])] as [(String, Int, [String])] {
        let O = Oyun.deneme(sahne: sahne, op); O.ayar.kah.basladi = true; O.ayar.kah.seviye = 3; let once = O.ayar; func bas(_ n: Int) { for _ in 0..<n { _ = O.adim(); _ = O.ciz() } }; bas(20)
        O.kayitGeldi(nil, ac); ol(O.ekran == .kayit && !O.kayitNot.isEmpty && O.gelenKayit == nil, "\(ad): boş pano söylenir"); O.kayitGeldi("merhaba", ac); ol(!O.kayitNot.isEmpty && O.gelenKayit == nil, "\(ad): başka yazı söylenir")
        O.kayitGeldi(m, ac); bas(5); ol(O.gelenKayit == E.ayar && O.kayitNot.isEmpty && O.ayar.kah.seviye == once.kah.seviye, "\(ad): gelen kayıt onay bekler, bir şey değişmedi")
        O.kayitKullan(); bas(40); let a = O.ayar; ol(O.ekran == .baslik && a.kah == E.ayar.kah && a.oyun.zorluk == .usta && a.enIyiTur == 5 && a.ipucu == E.ayar.ipucu && a.duzen == once.duzen && a.oyun.his == once.oyun.his && O.ayarDegisti, "\(ad): yolculuk ve zorluk geldi, düğmeler ve ses bu cihazınki")
        O.sonSunaga(); bas(120); ol(O.w.bolum?.v.no == E.ayar.kah.bolum || E.ayar.kah.sunak < 0, "\(ad): DEVAM ET kaldığı yerden")
    }
    // telefonda oynanan bölümde yarım kalan iş: gönderip vazgeçince oyun sürer
    let D = Oyun.deneme(sahne: 101, ["usta"]); D.duraklat(); D.ac(.kayit); D.kayitGonder(); D.geri(); D.geri(); ol(D.ekran == .oyun, "gönderdikten sonra oyuna dönülür")
}
/// Ses dengesi: katmanlar, bölge geçişi, sessizlik, ortam döngüsü
func sesDenetle() {
    print("SES DENGESİ")
    var d = SesDengesi(); func git(_ n: Int, _ p: (String, String?), dovus: Bool = false, ortam: String? = "ortam_mezarlik", kisik: Bool = false) -> Int { var k = 0; for _ in 0..<n { _ = d.susAdim(); if d.kare(muzik: 100, etki: 100, parca: p, dovus: dovus, ortam: ortam, kisik: kisik) { k += 1 } }; return k }
    let ilk = git(300, ("mezarlik_sakin", "mezarlik_dovus")); ol(ilk == 1 && abs(d.muzik[0] - 0.5) < 0.01 && d.muzik[1] < 0.01 && d.ortamAd == "ortam_mezarlik" && abs(d.ortam - 0.55) < 0.01, "sakin katman ve ortam açılır")
    _ = git(60, ("mezarlik_sakin", "mezarlik_dovus"), dovus: true); ol(d.muzik[1] > 0.5, "dövüş katmanı bir saniyede açılır"); d.sustur(20); _ = git(10, ("mezarlik_sakin", "mezarlik_dovus"), dovus: true); ol(d.muzik[1] < 0.1, "son vuruşta susar")
    let g = git(600, ("ocak_sakin", "ocak_dovus"), ortam: "ortam_ocak"); ol(g == 1 && d.hiz == 1.0595 && d.ortamAd == "ortam_ocak" && abs(d.muzik[0] - 0.5) < 0.01, "bölge değişince perde ve ortam bir kez değişir"); _ = git(300, ("ocak_sakin", nil), kisik: true); ol(abs(d.muzik[0] - 0.2) < 0.01, "menüde kısılır")
}
/// Tablet düğmeleri: üst üste binmez, ekrandan taşmaz, başparmağın yetiştiği yayda kalır
func tabletDenetle() {
    print("TABLET DÜĞMELERİ")
    let g = EKRAN_G; TABLET = true; defer { TABLET = false; EKRAN_G = g }
    for en in [445, 500] { EKRAN_G = en; let z = Duzen(), l = DugmeAd.allCases.map { ($0, z.al($0)) }; var kotu: [String] = []
        for (i, a) in l.enumerated() { if a.1.x + a.1.r > en || a.1.y + a.1.r > EKRAN_Y || a.1.r < Duzen.enKucuk(a.0) { kotu.append("\(a.0)") }; for b in l[(i + 1)...] { let dx = a.1.x - b.1.x, dy = a.1.y - b.1.y, r = a.1.r + b.1.r + 3; if dx * dx + dy * dy < r * r { kotu.append("\(a.0)-\(b.0)") } }; if z.bul(a.1.x, a.1.y) != a.0 { kotu.append("\(a.0) bulunmadı") } }
        let uzak = l.filter { $0.1.y > 60 }.map { (en - $0.1.x) * (en - $0.1.x) + (EKRAN_Y - $0.1.y) * (EKRAN_Y - $0.1.y) }.max()!; ol(kotu.isEmpty && uzak < 130 * 130, "genişlik \(en): \(l.count) düğme, köşeye en uzağı \(Int(Double(uzak).squareRoot())) birim \(kotu)") }
    let j = try! JSONEncoder().encode(Ayarlar()); ol((try? JSONDecoder().decode(Ayarlar.self, from: j)) == Ayarlar(), "tablet düzeni kayıttan aynen döner")
    var D = Dokunma(); let z = Duzen(); D.basla(1, 60, 190, z); D.sur(1, 66, 190, z); ol(D.al().x == 1, "çubuk küçük harekette yürür"); let v = z.al(.saldir); D.basla(2, v.x, v.y, z); D.sur(2, v.x, v.y - 10, z); ol(D.al().basili & Girdi.kaldir != 0, "yukarı kaydırma kısa yolda anlaşılır")
}
/// İpuçları: gerektiğinde çıkar, yapılınca söner, yapılmazsa en çok iki kez gelir, kayıtta kalır.
func ipucuDenetle() {
    print("İPUCU")
    let O = Oyun(tohum: 3); O.yeniYolculuk(); func gec(_ n: Int, _ g: Girdi = Girdi()) { for _ in 0..<n { _ = O.adim(g) } }
    func kod() -> String { O.ipucu?.satir.kod ?? "-" }; func saga() -> Girdi { var g = Girdi(); g.x = 1; return g }; func tus(_ b: UInt16) -> Girdi { var g = Girdi(); g.basili = b; return g }
    var cikti: [String] = []; for _ in 0..<2400 { gec(1); if let i = O.ipucu, i.kare == 0 { cikti.append(i.satir.kod) } }
    ol(cikti == ["yuru", "yuru"], "duran oyuncuya yürüme ipucu en çok iki kez: \(cikti)")
    gec(60, saga()); ol(O.ayar.ipucu["yuru"] == IpucuVeri.bitti, "yürüyünce kapanır: \(O.ayar.ipucu)")
    // tabeladan uzakta, tek tek durumlar
    O.w.o.x = px(30 * KARO); O.w.o.y = px(20 * KARO); O.w.o.zem = O.w.o.y; O.w.d = []; gec(700)
    O.w.o.can = 20; gec(40); ol(kod() == "iksir", "can azalınca iksir: \(kod())"); gec(2, tus(Girdi.iksir)); gec(20); ol(O.ayar.ipucu["iksir"] == IpucuVeri.bitti && O.ipucu == nil, "içince söner")
    gec(IpucuVeri.ara + 60); O.ayar.kah.kul = 500; O.w.kah.kul = 500; gec(30); ol(kod() == "kul", "kül yetince sunak: \(kod())")
    let m = try! JSONEncoder().encode(O.ayar), y = try! JSONDecoder().decode(Ayarlar.self, from: m); ol(y.ipucu == O.ayar.ipucu && y.ipucu.count >= 3, "kayıtta kalır")
    for q in IpucuVeri.hepsi { let s = Yazi.sar(q.metin, 236, O.sozIkon); ol(s.count == 1, "\(q.kod) tek satır") }
}
