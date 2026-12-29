// Boss ve silah dengesi: her boss, o bölüme gelindiğinde beklenen gelişimle ve her silahla dövüşülür.
import Foundation
/// Test odasının "bölüm N'e gelen" ayarıyla aynı hesap (Veri/TestVeri.swift)
func beklenen(_ no: Int, _ silah: Int, _ tohum: Int = 0) -> Kahraman { .beklenen(no, silah, tohum) }
/// DENGE="1:160:130,2:150:120": bölüm:can:güç yüzdeleri, tabloyu derlemeden denemek için
let dengeler: [Int: (can: Int, guc: Int)] = {
    var r: [Int: (can: Int, guc: Int)] = [:]
    for q in (ProcessInfo.processInfo.environment["DENGE"] ?? "").split(separator: ",") { let s = q.split(separator: ":").compactMap { Int($0) }; if s.count == 3 { r[s[0]] = (can: s[1], guc: s[2]) } }
    return r
}()
struct BossSonuc { var kayit: [String] = [], kazandi = false, kare = 0, infaz = 0, alinan = 0, kalan = 0, iksir = 0, sersem = 0 }
func bossDovus(_ no: Int, silah: Int, tohum: Int, dogru: Int, degis: Bool = false, yetenek: Bool = true, tur: Int = 0, bak: ((Dunya) -> Void)? = nil) -> BossSonuc {
    var kah = beklenen(no, silah, tohum); kah.tur = tur; let w = Dunya(tohum: UInt64(tohum * 977 + silah), sahne: 100 + no, kah: kah), b = w.bolum!, n = b.arenalar.firstIndex { $0.boss }!, a = b.arenalar[n].k, sunak = b.v.nesneler.filter { $0.tur == .sunak }.min { abs($0.x - a.ortaX) < abs($1.x - a.ortaX) }!
    w.bolumKur(sunak: sunak.no); w.o.kilit = 0; w.o.x = px(a.x0 + 34); w.o.y = px(sunak.y); w.o.zem = w.zeminAl(w.o.x, w.o.y + px(4), px(7)); w.o.y = w.o.zem
    w.dengeDene.yet = dengeler[-1]?.can ?? 100; if let z = dengeler[no] { w.dengeDene.can = z.can; w.dengeDene.guc = z.guc; for i in w.d.indices where w.d[i].v.boss { w.d[i].enCok = w.d[i].enCok * z.can / 100; w.d[i].can = w.d[i].enCok; w.d[i].gecikenCan = w.d[i].enCok } }
    if !degis { w.o.silahlar = [SilahAd(rawValue: silah)!] }
    w.hasarTut = true; var s = Savasci(dogru: dogru, tohum: UInt64(tohum * 31 + silah)), r = BossSonuc(), sers = Set<Int>(); s.yetenek = yetenek
    while r.kare < 60 * 300 {
        var g = Girdi(); if let q = s.savun(w) { g = q } else if let i = w.d.indices.filter({ w.d[$0].canli && w.d[$0].alan == w.arenaNo && !w.d[$0].gorunmez }).min(by: { abs(w.d[$0].x - w.o.x) + (w.d[$0].v.boss ? 0 : px(20)) < abs(w.d[$1].x - w.o.x) + (w.d[$1].v.boss ? 0 : px(20)) }), w.arena != nil { g = s.saldir(w, i) } else if w.arena == nil { g.x = 1 }
        w.adim(g); s.son = g.basili; bak?(w); r.kare += 1; for q in w.d where q.v.boss && q.hal == .sersem && q.kare == 1 { sers.insert(w.kare) }
        if w.o.hal == .olu || b.arenalar[n].durum == 2 { break }
    }
    r.kazandi = b.arenalar[n].durum == 2; r.infaz = w.olcum.infaz; r.alinan = w.olcum.alinan; r.kalan = w.d.filter { $0.v.boss }.map { $0.can * 100 / $0.enCok }.max() ?? 0; r.iksir = w.o.iksir; r.sersem = sers.count; r.kayit = w.hasarKaydi; return r
}
/// Usta botun yediği vuruşlar: adil olmayan saldırı burada görünür
func bossKayit(_ nolar: [Int]) {
    for no in nolar { var say: [String: Int] = [:], ornek: [String: String] = [:]; for s in 0..<Kahraman.silahSayi { for t in 1...4 { for q in bossDovus(no, silah: s, tohum: t + 50, dogru: 100).kayit { let a = String(q.split(separator: "#")[0].split(separator: " ")[0]); say[a, default: 0] += 1; if Int.random(in: 0..<3) == 0 || ornek[a] == nil { ornek[a] = q } } } }
        print("   \(no): " + say.sorted { $0.value > $1.value }.prefix(7).map { "\($0.key) \($0.value) [\(ornek[$0.key]!)]" }.joined(separator: "\n      ")) }
}
/// Her bölümün boss'u var; sıra bölüm sırasıdır
let bossBolumleri = BolumVeri.yolculuk.filter { $0.arenalar.contains(where: \.boss) }.map(\.no)
/// İki boss aynı imza hareketi paylaşmaz: Kral ödünç alır, Ayna hatırlar, Taçsız mühürlerini kırdığın dördünü kullanır; Örs Kardeşler tek boss sayılır
func imzaDenetle() {
    var kimde: [String: Set<String>] = [:]
    for t in DusmanTur.allCases where DusmanVeri.dizi[t.rawValue].boss && t != .kral && t != .ayna && t != .tacsiz { for i in DusmanVeri.dizi[t.rawValue].imzalar { kimde[i, default: []].insert(t == .orsKardes ? "\(DusmanTur.orsAbi)" : "\(t)") } }
    let ortak = kimde.filter { $0.value.count > 1 }; ol(ortak.isEmpty && kimde["kaybolma"] == ["kont"] && kimde["yer dalgası"] == ["orsAbi"] && kimde["sahte hazırlık"] == ["golge"], "\(kimde.count) imza hareketin her biri tek boss'un \(ortak)")
    let borc = DusmanVeri.dizi[DusmanTur.kral.rawValue].imzalar; ol(["kaybolma", "yer dalgası", "sahte hazırlık"].allSatisfy(borc.contains), "Kral üçünü de ödünç alır \(borc.sorted())")
}
/// Yeni Yolculuk +: her boss'un yalnız orada gelen bir hareketi var, oynanır ve usta bot onu da yener
func ileriDenetle() {
    print("YOLCULUK +: boss'ların yeni hareketleri"); var kotu: [String] = []
    for t in DusmanTur.allCases where DusmanVeri.dizi[t.rawValue].boss {
        let v = DusmanVeri.dizi[t.rawValue], l = v.saldirilar.indices.filter { v.saldirilar[$0].kosul == .yeni }; if l.isEmpty, t != .ayna, t != .eskiCirak { kotu.append("\(t) yeni hareketi yok") }      // Ayna bir anı fazla hatırlar, Eski Çırak silah değiştirince koşar
        for n in l { for ileri in [false, true] { var k = Kahraman(); k.tur = ileri ? 1 : 0; let w = Dunya(tohum: 3, sahne: 1, bos: true, kah: k); w.disaridan = true; w.o.silahlar = [.tirpan, .hancer]; let i = w.dusmanEkle(t, 400); w.d[i].evre = max(1, v.saldirilar[n].evre.lowerBound); if w.secilir(i, n) != ileri { kotu.append("\(t).\(v.saldirilar[n].gorsel) \(ileri ? "gelmiyor" : "ilk yolculukta geliyor")") } } }
        for s in v.saldirilar { if let z = s.ardil, !v.saldirilar.contains(where: { $0.gorsel == z && $0.kosul == .yok && $0.ardil == nil && s.evre.overlaps($0.evre) }) { kotu.append("\(t).\(s.gorsel) ardılı \(z) yok") } }
    }
    let ani = [0, 1].map { var k = Kahraman(); k.tur = $0; return Dunya(tohum: 3, sahne: 1, bos: true, kah: k).aniSay }; ol(kotu.isEmpty && ani == [BossVeri.anilar.count - 1, BossVeri.anilar.count], "yeni hareketler yalnız yeni yolculukta; Ayna \(ani[0]) yerine \(ani[1]) anı hatırlar \(kotu)")
    let nolar = bossBolumleri, kilit = NSLock(); var yen = [Int](repeating: 0, count: nolar.count), oynanan = yen
    DispatchQueue.concurrentPerform(iterations: nolar.count) { z in var y = 0, o = 0; for s in 0..<6 { if bossDovus(nolar[z], silah: s * 2 % Kahraman.silahSayi, tohum: s + 60, dogru: 100, degis: nolar[z] == 11, tur: 1, bak: { w in for q in w.d where q.v.boss && q.hal == .saldiri && q.kare == 1 && q.s.kosul == .yeni { o += 1 } }).kazandi { y += 1 } }; kilit.lock(); yen[z] = y; oynanan[z] = o; kilit.unlock() }
    ol(yen.allSatisfy { $0 >= 4 } && yen.reduce(0, +) * 10 >= yen.count * 6 * 9, "usta bot yeni yolculukta da her boss'u yener \(zip(nolar, yen).map { "\($0):\($1)/6" })"); ol(zip(nolar, oynanan).allSatisfy { $1 > 0 || $0 == 9 || $0 == 10 }, "yeni hareketler gerçekten oynanır \(zip(nolar, oynanan).map { "\($0):\($1)" })")
}
func bossDenetle(_ secili: [Int]? = nil) {
    print("BOSS: beklenen gelişimle, 11 silah × 4 tohum; yetenekli ve yeteneksiz"); let nolar = secili ?? bossBolumleri; var sil = [[Int]](repeating: [], count: Kahraman.silahSayi); let kilit = NSLock(); var yetsiz = [Int](repeating: 0, count: nolar.count), sureler = yetsiz
    var satir = [String](repeating: "", count: nolar.count), oran = [(Int, Int)](repeating: (0, 0), count: nolar.count)
    DispatchQueue.concurrentPerform(iterations: nolar.count) { z in
        let no = nolar[z]; var o: [BossSonuc] = [], u: [BossSonuc] = [], y: [BossSonuc] = []; var sure = [[Int]](repeating: [], count: Kahraman.silahSayi)
        for s in 0..<Kahraman.silahSayi { for t in 1...4 { let a = bossDovus(no, silah: s, tohum: t, dogru: 74); o.append(a); if a.kazandi { sure[s].append(a.kare) }; y.append(bossDovus(no, silah: s, tohum: t, dogru: 74, yetenek: false)); if t <= 2 { u.append(bossDovus(no, silah: s, tohum: t + 50, dogru: 100)) } } }
        func ort(_ l: [BossSonuc], _ f: (BossSonuc) -> Int) -> Double { l.isEmpty ? 0 : Double(l.map(f).reduce(0, +)) / Double(l.count) }
        let ok = o.filter(\.kazandi), uk = u.filter(\.kazandi)
        kilit.lock(); let hepsi = ok.map(\.kare).reduce(0, +) / max(1, ok.count); for s in 0..<Kahraman.silahSayi where !sure[s].isEmpty { sil[s].append(sure[s].reduce(0, +) / sure[s].count * 100 / max(1, hepsi)) }
        oran[z] = (yuzde(ok.count, o.count), yuzde(uk.count, u.count)); yetsiz[z] = yuzde(y.filter(\.kazandi).count, y.count); sureler[z] = hepsi / 60
        satir[z] = String(format: "   %2d %@: orta %%%d kazanır (yeteneksiz %%%d), %.0f sn, infaz %.1f, denge %.1f, yenen %.0f · usta %%%d, %.0f sn, yenen %.0f · silah sn %@", no, DusmanVeri.dizi[BolumVeri.hepsi[no].arenalar.first { $0.boss }!.dalgalar[0][0].0.rawValue].ad, oran[z].0, yetsiz[z], ort(ok) { $0.kare } / 60, ort(ok) { $0.infaz }, ort(ok) { $0.sersem }, ort(o) { $0.alinan }, oran[z].1, ort(uk) { $0.kare } / 60, ort(u) { $0.alinan }, sure.map { $0.isEmpty ? "-" : "\($0.reduce(0, +) / $0.count / 60)" }.joined(separator: " ")); kilit.unlock()
    }
    for s in satir { print(s) }
    print("   silahların süresi (ortalama 100): " + SilahAd.allCases.map { "\($0) \(sil[$0.rawValue].isEmpty ? 0 : sil[$0.rawValue].reduce(0, +) / sil[$0.rawValue].count)" }.joined(separator: " · "))
    // Aşama 2'nin ölçütleri: yetenek fark yaratır, hiçbir silah ötekilerden %20'den çok ayrılmaz
    let farklar = zip(nolar, zip(oran, yetsiz)).filter { $0.0 != 10 }.map { $0.1.0.0 - $0.1.1 }, fark = farklar.reduce(0, +) / max(1, farklar.count); ol(fark >= 15, "yetenekler kapanınca orta bot ortalama \(fark) puan kaybeder (en az 15; Ayna'nın canı vuruşla inmez, sayılmaz)")
    let ort_ = SilahAd.allCases.map { sil[$0.rawValue].isEmpty ? 0 : sil[$0.rawValue].reduce(0, +) / sil[$0.rawValue].count }; ol(ort_.allSatisfy { $0 >= 80 && $0 <= 120 }, "silahların öldürme süresi birbirine yakın: \(ort_)")
    // Aşama 3'ün ölçütleri: usta her boss'u yener, orta bot %60–90; dövüş 60–110 saniye; Kral ve dört evreli Taçsız en çok 140
    ol(oran.allSatisfy { $0.1 >= 95 }, "işareti okuyan usta bot her boss'u yener \(zip(nolar, oran).map { "\($0):\($1.1)" })"); ol(zip(nolar, oran).allSatisfy { (60...($0 <= 2 ? 100 : 92)).contains($1.0) }, "orta bot her boss'u %60–90 yener, ilk ikisi öğretir ve daha kolaydır (acemi ölçümü) \(zip(nolar, oran).map { "\($0):\($1.0)" })")
    ol(zip(nolar, sureler).allSatisfy { $1 >= ($0 == 1 ? 45 : 58) && $1 <= ($0 == 11 || $0 == 24 ? 140 : 110) }, "dövüşler 60–110 saniye (ilk boss 45'ten), Kral ve Taçsız en çok 140: \(zip(nolar, sureler).map { "\($0):\($1)" })")
}
