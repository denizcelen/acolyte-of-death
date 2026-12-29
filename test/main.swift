// Dövüş denetimi: test/calistir.sh [tekrar|veri|harita|dovus|zorluk|iskence|hiz]. Ölçütler docs/DOVUS.md §9, docs/BOLUMLER.md "Zorluk".
import Foundation
var hata = 0
func ol(_ iyi: Bool, _ s: String) { print(iyi ? "  ✓" : "  ✗ BAŞARISIZ:", s); if !iyi { hata += 1 } }
let sec = CommandLine.arguments.count > 2 ? CommandLine.arguments[2] : "hepsi", kok = CommandLine.arguments[1]
if let e = Optional(ProcessInfo.processInfo.environment) { EKRAN_G = e["GENIS"].flatMap(Int.init) ?? EKRAN_G; KENAR = e["KENAR"].flatMap(Int.init) ?? KENAR }      // GENIS=542 KENAR=32: uzun ekranda dene
func isle(_ a: String) -> Bool { sec == "hepsi" || sec == a }
/// Bir dövüşü bitirene, ölene ya da süre dolana kadar oynatır.
func dovus(_ t: BotTur, _ tohum: UInt64, sahne: Int = 1, dusman: [(DusmanTur, Int)]? = nil, sure: Int = 60 * 90, zorluk: Zorluk = .cirak, bak: ((Dunya) -> Void)? = nil) -> (Dunya, Bot, Bool) {
    var a = OyunAyar(); a.zorluk = zorluk
    let w = Dunya(tohum: tohum, sahne: dusman == nil ? sahne : 1, ayar: a, bos: dusman != nil); w.disaridan = dusman != nil
    for (q, x) in dusman ?? [] { w.dusmanEkle(q, x) }
    var b = Bot(t, tohum)
    while w.kare < sure { w.adim(b.oyna(w)); bak?(w); if w.o.hal == .olu { return (w, b, false) }; if dusman != nil ? !w.d.contains(where: { $0.hal != .olu }) : w.turBitti > 0 { return (w, b, true) } }
    return (w, b, false)
}
func yuzde(_ a: Int, _ b: Int) -> Int { b == 0 ? 0 : a * 100 / b }

if sec == "gerekli" {      // çizim araçları için: istenen her görselin adı ve vuruş kutusu
    for s in SilahAd.allCases {
        for (a, n) in [("bekle", 6), ("kos", 8), ("zipla", 3), ("kon", 2), ("kacin", 4), ("karsila", 3), ("siper", 2), ("vuruldu", 2), ("sersem", 2), ("olum", 6), ("iksir", 2), ("duvar", 2), ("dinlen", 2)] { for i in 0..<n { print("\(s.on)_\(a)_\(i)") } }
        var g = Set<String>()
        for a in HareketAd.allCases {
            let h = SilahVeri.tablo[s.rawValue][a.rawValue]; guard g.insert(h.gorsel).inserted else { continue }
            let t = Dunya.sira(h.tut, h.hazirlik), tem = h.sira?[t] ?? t, var_ = h.kutu.x1 > h.kutu.x0, iz = "iz_" + (s == .tirpan ? "" : s.on + "_") + h.gorsel
            for i in Set(h.sira ?? Array(h.tut.indices)).union(h.dalis ? [2, 3] : []).sorted() { print("\(s.on)_\(h.gorsel)_\(i)" + (i == tem ? "  # TEMAS kutu \(h.kutu.x0),\(h.kutu.y0),\(h.kutu.x1),\(h.kutu.y1) \(h.yon) \(h.sinif) hasar \(h.hasar) sure \(h.hazirlik)+\(h.etkin)+\(h.toparlanma)" : "")) }
            if var_ { for i in 0..<(h.dalis ? 2 : 5) { print("\(iz)_\(i)") } }
        }
    }
    for t in DusmanTur.allCases where t != .kukla && t != .yansima {      // yansima oyuncunun kendi karelerini kullanır
        let v = DusmanVeri.dizi[t.rawValue]
        for (a, n) in [("bekle", 4), ("yuru", 6), ("vyukari", 1), ("vorta", 1), ("vasagi", 1), ("havada", 2), ("sersem", 2), ("yerde", 1), ("olum", 4), ("cokus", 4), ("acik", 2)] + (v.boss ? [("kukre", 3)] : []) { for i in 0..<n { print("\(v.gorsel)_\(a)_\(i)" + (i == 0 && a == "bekle" ? "  # gövde \(v.govde.x0),\(v.govde.y0),\(v.govde.x1),\(v.govde.y1) uçan \(v.ucan) \(v.sinif)" : "")) } }
        for s in v.saldirilar { for (i, ad) in s.kareler(v).enumerated() { print(ad + (i == 3 ? "  # TEMAS kutu \(s.kutu.x0),\(s.kutu.y0),\(s.kutu.x1),\(s.kutu.y1) \(s.isaret) ek \(s.ek) ilerle \(s.ilerle) \(s.sicra != nil ? "sıçrar " : "")\(s.isinla != nil ? "ışınlanır " : "")\(s.dalis != nil ? "dalar " : "")\(s.mermiler.isEmpty ? "" : "mermi \(s.mermiler[0].tur) y=\(s.mermiler[0].dy)")" : "")) } }
    }
    for v in MermiSatir.dizi { for i in 0..<v.kareSay { print("\(v.gorsel)_\(i)  # mermi kutu \(v.kutu.x0),\(v.kutu.y0),\(v.kutu.x1),\(v.kutu.y1)") } }
    exit(0)
}
if isle("veri") {
    print("VERİ")
    var gor: [String: (g: Int, h: Int, px: Int, py: Int)] = [:]
    for s in try! String(contentsOfFile: kok + "/Kaynak/gorsel.txt", encoding: .utf8).split(separator: "\n") { let q = s.split(separator: " ").map(String.init); gor[q[0]] = (Int(q[4])!, Int(q[5])!, Int(q[6])!, Int(q[7])!) }
    var yok = Set<String>()
    for s in SilahAd.allCases { for a in HareketAd.allCases {
        let h = SilahVeri.tablo[s.rawValue][a.rawValue], izAd = "iz_" + (s == .tirpan ? "" : s.on + "_") + (h.iz ?? h.gorsel)
        if h.tut.reduce(0, +) != h.boy { ol(false, "\(s) \(a): görsel süreleri \(h.tut.reduce(0, +)) ≠ boy \(h.boy)") }
        for i in h.sira ?? Array(h.tut.indices) where gor["\(s.on)_\(h.gorsel)_\(i)"] == nil { yok.insert("\(s.on)_\(h.gorsel)_\(i)") }
        if h.dalis || h.kutu.x1 <= h.kutu.x0 { continue }
        guard let z = gor[izAd + "_0"] else { yok.insert(izAd); continue }
        let iz = Kutu(-z.px, z.py - z.h, z.g - z.px, z.py), k = h.kutu
        let kes = max(0, min(iz.x1, k.x1) - max(iz.x0, k.x0)) * max(0, min(iz.y1, k.y1) - max(iz.y0, k.y0)), al = (k.x1 - k.x0) * (k.y1 - k.y0)
        if yuzde(kes, al) < 78 || abs(iz.x1 - k.x1) > 6 { ol(false, "\(s) \(a): vuruş kutusunun %\(yuzde(kes, al))'i izin içinde, uç farkı \(k.x1 - iz.x1) px") }
    } }
    for t in DusmanTur.allCases { let v = DusmanVeri.dizi[t.rawValue]; for s in v.saldirilar { let acik = s.boy - s.sonTemas - s.etkin; if s.tut.reduce(0, +) != s.boy || s.hazirlik < (s.agir ? 40 : 26) || acik < 26 || (s.sira?.count ?? s.tut.count) != s.tut.count { ol(false, "\(t) \(s.gorsel): süre \(s.tut.reduce(0, +))/\(s.boy), hazırlık \(s.hazirlik), açık \(acik)") }; for ad in s.kareler(v) where gor[ad] == nil && t != .yansima { yok.insert(ad) } } }
    ol(yok.isEmpty, "\(Kahraman.silahSayi) silah ve \(DusmanTur.allCases.count) düşman: süre, hazırlık, açık ve görseller tam; eksik \(yok.count) \(yok.sorted().prefix(12))")
    imzaDenetle()
    for b in BolumVeri.hepsi { ol(b.hatalar.isEmpty, "bölüm \(b.no) \(b.ad): harita okundu \(b.hatalar)") }
    // ödüller: her silah, tılsım, öz ve beceri bütün dünyada tam bir kez bulunur
    var odul: [String: Int] = [:]
    for b in BolumVeri.hepsi { for p in b.nesneler.filter({ $0.tur == .sandik }).flatMap({ $0.metin.split(separator: " ").map(String.init) }) + b.arenalar.flatMap(\.odul) { odul[p, default: 0] += 1 } }
    let tas = odul.filter { $0.key.hasPrefix("tas:") }.reduce(0) { $0 + Int($1.key.dropFirst(4))! * $1.value }, silahTas = (0..<Kahraman.enCokSilah).reduce(0) { $0 + Kahraman.dovBedeli($1).1 }; ol(tas >= 3 * silahTas, "tek yolculukta \(tas) dövme taşı: \(tas / silahTas) silah sonuna kadar gider")
    for (_, s) in KuyuVeri.esik { for p in s.split(separator: " ") where p.hasPrefix("silah:") { odul[String(p), default: 0] += 1 } }      // testere kuyunun ödülü
    ol(KuralVeri.hepsi.count == Kahraman.silahSayi && KuralVeri.hepsi.allSatisfy { $0.isler.count == 2 && $0.bicim.count == 2 && $0.gel.count == 2 }, "her silahın kuralı, iki işi, iki biçimi, iki geliştirmesi var")
    let tek = SilahAd.allCases.dropFirst().map { "silah:\($0)" } + TilsimAd.allCases.map { "tilsim:\($0)" } + Oz.allCases.map { "oz:\($0)" } + ["beceri:duvar", "beceri:cift"]
    let kotu = tek.filter { odul[$0] != 1 } + odul.keys.filter { a in ["silah:", "tilsim:", "oz:", "beceri:"].contains { a.hasPrefix($0) } && !tek.contains(a) }
    ol(kotu.isEmpty && odul["iksir"] == 3 && (odul["muhur:1"] ?? 0) >= 3, "ödüller: \(tek.count) tekil parçanın her biri dünyada bir kez \(kotu); iksir \(odul["iksir"] ?? 0), mühür \(odul["muhur:1"] ?? 0)")
    // yol ağaçları (docs/GELISIM.md)
    var kullanilan = Set<DavranisEtki>()
    for y in Yol.allCases {
        let g = AgacVeri.agac[y]!, kod = Set(g.map(\.kod)); var dav = 0, buyuk = 0, hata = g.count == 18 && kod.count == 18 ? 0 : 1
        for q in g {
            switch q.etki {
            case .sayi(_, let v): let ust = (q.sira + 1..<AgacVeri.siraSayisi).contains { r in g.contains { $0.sutun == q.sutun && $0.sira == r && { if case .sayi = $0.etki { return false }; return true }($0) } }; if v > AgacVeri.enCokSayi || !ust { hata += 1 }
            case .davranis(let e): dav += 1; if !kullanilan.insert(e).inserted { hata += 1 }
            case .buyuk(let e): dav += 1; buyuk += 1; if !kullanilan.insert(e).inserted { hata += 1 }
            }
        }
        var acik = Set<String>(); while let q = g.first(where: { AgacVeri.acilir(y, $0, acik) }) { acik.insert(q.kod) }
        ol(hata == 0 && dav >= 12 && buyuk == 3 && acik.count == 16, "\(Yol.adlar[y.rawValue]) ağacı: 18 düğüm, \(dav) davranış, \(buyuk) büyük; sırayla en çok \(acik.count) açılır")
    }
    ol(kullanilan.count == DavranisEtki.allCases.count, "her davranış tam bir düğümde: \(kullanilan.count)/\(DavranisEtki.allCases.count)")
    // düğmeler: nokta = birim × 1,5
    let z = Duzen(); for a in DugmeAd.allCases { for b in DugmeAd.allCases where a.rawValue < b.rawValue { let p = z.al(a), q = z.al(b), u = Double((p.x - q.x) * (p.x - q.x) + (p.y - q.y) * (p.y - q.y)).squareRoot() - Double(p.r + q.r); if u * 1.5 < 9.9 { ol(false, "düğme arası \(a)-\(b): \(u * 1.5) nokta") } } }
    ol(z.al(.saldir).r * 3 >= 72 && z.al(.kacin).r * 3 >= 58 && z.al(.karsila).r * 3 >= 58 && z.al(.zipla).r * 3 >= 58 && z.al(.ruh).r * 3 >= 48, "düğme boyları: saldır \(z.al(.saldir).r * 3), çevre \(z.al(.kacin).r * 3), üst \(z.al(.ruh).r * 3) nokta")
}
if isle("harita") { haritaDenetle() }
if isle("tekrar") {
    print("TEKRAR")
    var ayni = 0, metin = 0
    for t in 1...30 {
        let sahne = t % 7; let a = Oyun(tohum: UInt64(t), sahne: sahne); var b = Bot(t % 2 == 0 ? .deli : .usta, UInt64(t)), iz: [UInt64] = []
        let w = a.w; var k = Kayit(tohum: UInt64(t), sahne: sahne)
        for _ in 0..<3000 { let g = b.oyna(w); k.kareler.append(g); w.adim(g); iz.append(w.ozet) }
        let c = Kayit(metin: k.metin)!; if c.kareler == k.kareler { metin += 1 }
        let v = Dunya(tohum: c.tohum, sahne: c.sahne); var iyi = true; for (i, g) in c.kareler.enumerated() { v.adim(g); if v.ozet != iz[i] { iyi = false; print("   ilk ayrılma kare", i, "tohum", t); break } }; if iyi { ayni += 1 }
    }
    ol(ayni == 30 && metin == 30, "30 kayıt × 3000 kare: \(ayni) birebir aynı, \(metin) metinden geri okundu")
}
if isle("dovus") {
    print("DÖVÜŞ (§9)")
    // 1. girdi gecikmesi
    var gec = 0
    for d in [Girdi.saldir, Girdi.kacin, Girdi.karsila, Girdi.zipla] { let w = Dunya(tohum: 1, sahne: 0); for _ in 0..<20 { w.adim(Girdi()) }; w.adim(Girdi(d)); if ![.yer].contains(w.o.hal) { gec += 1 } }
    ol(gec == 4, "girdiden harekete ≤1 kare: \(gec)/4 düğme")
    var sak = 0; for on in 1...9 { let w = Dunya(tohum: 1, sahne: 0); w.o.x = px(Sahneler.kuklaX - 40); for _ in 0..<5 { w.adim(Girdi()) }; w.adim(Girdi(Girdi.saldir)); while w.o.kare < w.o.h.boy - on { w.adim(Girdi()) }; w.o.isabet = false; w.adim(Girdi(Girdi.saldir)); for _ in 0..<on { w.adim(Girdi()) }; if w.o.hal == .hareket && w.o.ad == .hafif2 { sak += 1 } }
    ol(sak == 9, "erken basma saklanır (1…9 kare önce): \(sak)/9")
    // 2-3. basan ve usta
    var sonuc: [BotTur: (hasar: Int, sure: Int, gecti: Int, bas: Int, tut: Int, gor: Int, eksik: Int, vur: Int)] = [:]
    for t in [BotTur.basan, .usta] {
        var q = (hasar: 0, sure: 0, gecti: 0, bas: 0, tut: 0, gor: 0, eksik: 0, vur: 0)
        for s in 1...6 { for n in 1...40 { let (w, b, g) = dovus(t, UInt64(n * 100 + s), sahne: s); q.hasar += w.olcum.alinan; q.sure += g ? w.kare : 0; q.gecti += g ? 1 : 0; q.bas += b.karsilaBasti; q.tut += w.olcum.karsilama; q.gor += w.olcum.gorulmeden; q.eksik += w.olcum.eksikVurus; q.vur += w.olcum.vurus } }
        sonuc[t] = q; print("   \(t.rawValue): 6 tur × 40 → geçilen \(q.gecti)/240, ortalama hasar \(q.hasar / 240), geçilenlerde süre \(q.sure / max(1, q.gecti) / 60) sn")
    }
    let b = sonuc[.basan]!, u = sonuc[.usta]!
    // süre: yürüme ve doğma sayılmaz; düşman 80 piksel içindeyken geçen kareler, aynı tohumla eşli
    var eb = 0, eu = 0, es = 0
    for k in [[(DusmanTur.ayaklanan, 420)], [(.kalkanli, 420)], [(.okcu, 460)], [(.kalkanli, 420), (.ayaklanan, 470)], [(.kalkanli, 420), (.kalkanli, 100)], [(.ayaklanan, 420), (.ayaklanan, 100)]] { for n in 1...60 {
        var tm = [0, 0], ok = true
        for (z, t) in [BotTur.basan, .usta].enumerated() { let (_, _, g) = dovus(t, UInt64(n), dusman: k) { w in if w.d.contains(where: { $0.canli && abs($0.x - w.o.x) < px(80) }) { tm[z] += 1 } }; ok = ok && g }
        if ok { eb += tm[0]; eu += tm[1]; es += 1 } } }
    ol(yuzde(u.tut, u.bas) >= 80, "usta karşılama isabeti %\(yuzde(u.tut, u.bas)) (≥80)")
    ol(yuzde(u.hasar, b.hasar) <= 25, "usta hasarı basanın %\(yuzde(u.hasar, b.hasar))'i (≤25)")
    ol(yuzde(eu, eb) <= 60, "usta süresi basanın %\(yuzde(eu, eb))'i, \(es) eşli dövüş (≤60)")
    ol(b.gor + u.gor == 0, "görülmeden gelen hasar: \(b.gor + u.gor)")
    ol(b.eksik + u.eksik == 0, "tepkisiz vuruş: \(b.eksik + u.eksik) / \(b.vur + u.vur)")
    // 4. sonsuz kombo
    var sonsuz = 0, enUzun = 0
    for n in 1...60 { var degdi = false, hava = 0, bas = false; let (_, _, g) = dovus(.sonsuz, UInt64(n), dusman: [(.ayaklanan, 330)], sure: 60 * 40) { w in if let q = w.d.first { if q.hal == .havada { bas = true; hava += 1 } else if bas && (q.hal == .yerde || q.hal == .dolan) { degdi = true }; enUzun = max(enUzun, q.havaVurus) } }; if g && !degdi { sonsuz += 1 } }
    ol(sonsuz == 0, "havada sonsuz kombo: 60 denemede \(sonsuz) kez yere değmeden öldü (en çok \(enUzun) hava vuruşu)")
    // 5. tek tek adil mi: usta her türü hasarsız yenebilir; basan vurulur
    for t in [DusmanTur.ayaklanan, .kalkanli, .okcu] {
        var temiz = 0, vurulan = 0, sure = 0; for n in 1...60 { let (w, _, g) = dovus(.usta, UInt64(n), dusman: [(t, 420)]); if g && w.olcum.alinanVurus == 0 { temiz += 1 }; sure += w.kare; let (v, _, _) = dovus(.basan, UInt64(n), dusman: [(t, 420)]); if v.olcum.alinanVurus > 0 { vurulan += 1 } }
        ol(temiz > 0 && vurulan >= 6, "\(t): usta 60'ta \(temiz) hasarsız (ort. \(sure / 60 / 60) sn), basan \(vurulan)/60 vurulur")
    }
}
if isle("zorluk") {
    print("ZORLUK (orta bot, Çırak): oyundaki gibi can ve iksir taşınarak 1→6, ölünce tur başı; 200 sefer")
    var den = [Int](repeating: 0, count: 7), ol_ = den, yenen = den, sure = den, enCok = 0
    for n in 1...200 {
        let y = Oyun(tohum: UInt64(n * 131), sahne: 1); var b = Bot(.orta, UInt64(n)), dn = 1, kare = 0
        while y.w.sahne <= 6 && kare < 60 * 600 {
            let s = y.w.sahne, w = y.w; _ = y.adim(w.o.hal == .olu ? (kare % 20 == 0 ? Girdi(Girdi.saldir) : Girdi()) : (w.turBitti > 0 ? Girdi() : b.oyna(w))); kare += 1
            if y.w !== w { den[s] += 1; yenen[s] += w.olcum.alinanVurus; sure[s] += w.kare; if w.o.hal == .olu { ol_[s] += 1; dn += 1 } else { enCok = max(enCok, dn); dn = 1 } }
        }
    }
    var once: Int? = nil
    for s in 1...6 { let y = yuzde(ol_[s], den[s]); ol(y <= 25 && (once == nil || y - once! <= 12) && (s < 4 || y >= 5), "tur \(s): ölme %\(y), tur başına \(Double(yenen[s] * 10 / den[s]) / 10) vuruş, \(sure[s] / den[s] / 60) sn"); once = y }
    ol(enCok <= 8, "aynı turda en çok \(enCok) deneme (≤8)")
    // üç kip sırasını korur: aynı tur, aynı bot, dolu can
    var kip: [Int] = []
    for z in Zorluk.allCases {
        var olen = 0
        for s in 4...6 { for n in 1...120 { let (w, _, _) = dovus(.orta, UInt64(n * 17 + s), sahne: s, zorluk: z); if w.o.hal == .olu { olen += 1 } } }
        kip.append(olen * 100 / 360)
    }
    ol(kip[0] < kip[1] && kip[1] < kip[2] && kip[2] <= 45, "tur 4–6 ölme: Sakin %\(kip[0]) < Çırak %\(kip[1]) < Usta %\(kip[2])")
}
if isle("iskence") {
    print("İŞKENCE (rastgele bütün düğmeler)")
    var bozuk = 0, enNode = 0, enParca = 0, olen = 0
    for t in 1...60 {
        let w = Dunya(tohum: UInt64(t), sahne: t % 7); var b = Bot(.deli, UInt64(t)); w.ayar.his.hazir = HisAyar.Hazir(rawValue: t % 3)!
        if t % 5 == 0 { for q in 0..<4 { w.dusmanEkle(.ayaklanan, 30 + q * 8) }; w.o.x = px(14) }     // köşede 4 düşman
        for _ in 0..<3600 { if w.kare % 700 == 0 { w.o.ruh = 500 }; w.adim(b.oyna(w)); var l: [Cizim] = []; w.ciz(&l); enNode = max(enNode, l.count); enParca = max(enParca, w.parcalar.count)
            let q = w.d.first(where: { $0.x < px(13) || $0.x > px(627) || $0.y < 0 }); if w.o.x < px(12) || w.o.x > px(628) || w.o.y < 0 || w.o.can < 0 || w.o.ruh < 0 || w.o.ruh > 500 || w.o.hak < 0 || w.o.hak > 2 || q != nil { bozuk += 1; if bozuk == 1 { print("   ilk: tohum", t, "kare", w.kare, "oyuncu", w.o.x, w.o.y, w.o.can, w.o.ruh, w.o.hak, "düşman", q.map { "\($0.tur) \($0.hal) \($0.x) \($0.y)" } ?? "-") } } }
        if w.o.hal == .olu { olen += 1 }
    }
    ol(bozuk == 0, "216.000 karede sınır dışı durum: \(bozuk) (ölen \(olen)/60)"); ol(enNode <= 460 && enParca <= 250, "en çok çizim \(enNode), parçacık \(enParca)")
    // dokunma: çoklu parmak, kayarak basma, kaybolan dokunuş
    var d = Dokunma(); let z = Duzen(); d.basla(1, z.al(.saldir).x, z.al(.saldir).y, z); d.bitir(1); ol(d.al().var_(Girdi.saldir) && !d.al().var_(Girdi.saldir), "iki kare arasında bas-bırak kaybolmaz")
    d.basla(2, z.al(.saldir).x, z.al(.saldir).y, z); _ = d.al(); d.sur(2, z.al(.saldir).x, z.al(.saldir).y - 18, z); ol(d.al().var_(Girdi.kaldir), "yukarı kaydırma = kaldırma"); d.bitir(2)
    d.basla(3, z.al(.kacin).x, z.al(.kacin).y, z); _ = d.al(); d.sur(3, z.al(.saldir).x, z.al(.saldir).y, z); ol(d.al().var_(Girdi.saldir), "parmak kalkmadan kaçından saldıra kayma")
    d.basla(4, 80, 200, z); d.sur(4, 110, 200, z); ol(d.al().x == 1, "yüzen çubuk + düğme birlikte")
    let j = try! JSONEncoder().encode(Ayarlar()); ol((try? JSONDecoder().decode(Ayarlar.self, from: j)) == Ayarlar(), "ayar kaydı geri açılır")
    let e = try? JSONDecoder().decode(Ayarlar.self, from: Data(#"{"surum":1,"oyun":{"his":{"hazir":2},"zorluk":9},"yeniAlan":[1]}"#.utf8)); ol(e?.oyun.his.hazir == .vahsi && e?.oyun.zorluk == .cirak && e?.duzen == Duzen(), "eksik ve bozuk alanlı eski kayıt açılır")
}
if isle("maymun") { maymunDenetle(kok, Int(ProcessInfo.processInfo.environment["KEZ"] ?? "") ?? 24) }
if isle("ekran") { ekranDenetle(kok) }
if isle("kol") { kolDenetle() }
if isle("kayit") { kayitDenetle(); ipucuDenetle(); aktarDenetle(); sesDenetle(); tabletDenetle() }
if isle("oda") { odaDenetle(); kuyuKayitDenetle() }
if isle("adil") { isaretDenetle(); adilDenetle(); tuzakDenetle() }
if sec == "tuzak" { tuzakDenetle(true) }
if isle("imza") { dusmanDenetle() }
if isle("boss") { bossDenetle() }
if isle("kuyu") { kuyuKural(); kuyuKabuk(kok); kuyuDenetle() }
if sec == "bosskayit" { bossKayit(CommandLine.arguments.count > 3 ? CommandLine.arguments[3].split(separator: ",").map { Int($0)! } : bossBolumleri) }
if sec == "seferbak" {      // takılan seferin son hâli: test/calistir.sh seferbak <tohum> <usta|orta> [dakika]
    let a = CommandLine.arguments, s = Seferci(AgDepo.hepsi(kok), tohum: Int(a[3])!, dogru: a[4] == "usta" ? 100 : 74); s.oyna(enCok: a.count > 5 ? Int(Double(a[5])! * 3600) : 60 * 60 * 120); let w = s.O.w
    print(s.takildi, "· amaç", s.amac, "· can", w.o.can, "/", w.nit.can, w.o.hal, "karo", piksel(w.o.x) / 16, piksel(w.o.y) / 16, "arena", w.arena.map { "\($0.x0 / 16)-\($0.x1 / 16) \($0.y0 / 16)-\($0.y1 / 16)" } ?? "yok")
    for q in w.d where !q.uyku || q.v.boss { print("  ", q.tur, q.hal, "kare", q.kare, "can", q.can, "/", q.enCok, "karo", piksel(q.x) / 16, piksel(q.y) / 16, "zem", piksel(q.zem) / 16, "görünmez", q.gorunmez) }
    for q in w.bolum!.nesneler where q.tur == .kirik && q.durum == 0 { print("   kırık", q.x, q.y, q.g, q.h, "deger", q.deger, "oyuncu", piksel(w.o.x), piksel(w.o.y), "yön", w.o.yon, w.o.ad) }
    if let g = s.G, let y = g.yakinDugum(piksel(w.o.x), piksel(w.o.y), 60) { let u = s.uzakliklar(w, y).0; print("   durak", y, "ulaşılan", u.filter { $0 < Int.max }.count, "/", u.count, "kenar", g.kenar[y].count); for (ad, d, _) in s.amaclar(w) { print("   ", ad, d.count, "durak, en yakın", d.map { u[$0] }.min().map { $0 == Int.max ? "yok" : "\($0)" } ?? "-") } }
}
if sec == "acemi" { acemiBak(kok, zorluk: CommandLine.arguments.count > 3 ? Zorluk(rawValue: Int(CommandLine.arguments[3]) ?? 1) ?? .cirak : .cirak) }
if sec == "sefer" || sec == "hepsi" {
    let a = CommandLine.arguments, usta = a.count > 3 && a[3] == "usta", n = a.count > 4 ? a[4].split(separator: ",").compactMap { Int($0) } : (a.count > 3 && !usta ? a[3].split(separator: ",").compactMap { Int($0) } : Array(1...8))
    print("SEFER: \(usta ? "usta" : "orta") bot yeni yolculuğu kabuğuyla baştan sona oynar"); let l = seferDenetle(kok, tohumlar: n, dogru: usta ? 100 : 74, ayrinti: true); ol(l.allSatisfy(\.bitti), "\(l.filter(\.bitti).count)/\(l.count) sefer son sahneye ulaştı")
    let e = l.reduce(into: Set<String>()) { $0.formUnion($1.atlasEksik) }; ol(e.isEmpty, "çizilen her görsel var ve atlası bölüm başında yüklenenler arasında \(e.sorted().prefix(12))")
}
if isle("hiz") {
    let w = Dunya(tohum: 3, sahne: 6); var b = Bot(.usta, 3); let t0 = DispatchTime.now().uptimeNanoseconds; var n = 0; for _ in 0..<20000 { w.adim(b.oyna(w)); var l: [Cizim] = []; w.ciz(&l); n += l.count }
    let ns = Int(DispatchTime.now().uptimeNanoseconds - t0) / 20000; ol(ns < 1_000_000, "benzetim + çizim listesi kare başına \(ns / 1000) µs (bu makinede), ort. \(n / 20000) çizim")
}
print(hata == 0 ? "SONUC: PASS" : "SONUC: FAIL (\(hata))"); exit(hata == 0 ? 0 : 1)
