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
        for sec in ["", "yol=1", "yol=2", "silah=3"] {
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
    let veri = try! JSONEncoder().encode(dolu); ol(ac(veri) == dolu, "yazılan kayıt aynen geri okunur (\(veri.count) bayt)")
    let eski = "{\"surum\":1,\"enIyiTur\":4,\"oyun\":{\"zorluk\":1,\"his\":{\"hazir\":1,\"duraksama\":100}},\"duzen\":{}}"
    if let a = ac(Data(eski.utf8)) { ol(a.enIyiTur == 4 && a.kah == Kahraman() && a.surum == 2, "ilk sürümün kaydı açılır, tur bilgisi durur") } else { ol(false, "ilk sürümün kaydı açılmadı") }
    // her alan tek tek: yoksa ve yanlış türdeyse varsayılana düşer, ötekiler korunur
    var kok = try! JSONSerialization.jsonObject(with: veri) as! [String: Any], kotu: [String] = [], n = 0
    func dene(_ ad: String, _ o: [String: Any]) { n += 1; if ac(try! JSONSerialization.data(withJSONObject: o)) == nil { kotu.append(ad) } }
    for k in kok.keys { var o = kok; o[k] = nil; dene("\(k) yok", o); o[k] = "x"; dene("\(k) yazı", o); o[k] = [1]; dene("\(k) dizi", o); o[k] = -5; dene("\(k) sayı", o) }
    for u in ["kah", "oyun", "duzen"] { let ic = kok[u] as! [String: Any]; for k in ic.keys { for v in [nil, "x", -5, [1], ["a": 1]] as [Any?] { var o = kok, i = ic; i[k] = v; o[u] = i; dene("\(u).\(k)", o) } } }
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
    // aynı boss'ta 5. yenilgi: Sakin kip bir kez hatırlatılır, öncesinde ve sonrasında susar
    var hatir: [Int] = []; var ay = Ayarlar(); ay.kah.basladi = true; ay.kah.bolum = 1; ay.kah.sunak = 1
    for i in 1...7 {
        let O = Oyun(ayar: ay, tohum: UInt64(i), sahne: 101), w = O.w, n = w.bolum!.arenalar.firstIndex { $0.boss }!, a = w.bolum!.arenalar[n].k
        w.o.x = px(a.x0 + 60); w.o.y = px(w.bolum!.arenalar[n].dalgalar[0][0].2); w.o.kilit = 0; w.o.can = 1
        for _ in 0..<2400 where O.duyuru == nil && !(O.w !== w && O.gecis == nil) { _ = O.adim(); if w.arena != nil { w.o.can = min(w.o.can, 1) } }
        if O.duyuru != nil { hatir.append(i) }; ay = O.ayar
    }
    ol(hatir == [5] && ay.kah.bossOlum[1] == 7, "aynı boss'ta 7 yenilgi sayıldı, Sakin kip yalnız 5. yenilgide hatırlatıldı \(hatir) \(ay.kah.bossOlum[1])")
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
