// Boss ve silah dengesi: her boss, o bölüme gelindiğinde beklenen gelişimle ve her silahla dövüşülür.
import Foundation
/// Test odasının "bölüm N'e gelen" ayarıyla aynı hesap (Veri/TestVeri.swift)
func beklenen(_ no: Int, _ silah: Int, _ tohum: Int = 0) -> Kahraman { .beklenen(no, silah, tohum) }
struct BossSonuc { var kayit: [String] = [], kazandi = false, kare = 0, infaz = 0, alinan = 0, kalan = 0, iksir = 0, sersem = 0 }
func bossDovus(_ no: Int, silah: Int, tohum: Int, dogru: Int, degis: Bool = false, yetenek: Bool = true, bak: ((Dunya) -> Void)? = nil) -> BossSonuc {
    let w = Dunya(tohum: UInt64(tohum * 977 + silah), sahne: 100 + no, kah: beklenen(no, silah, tohum)), b = w.bolum!, n = b.arenalar.firstIndex { $0.boss }!, a = b.arenalar[n].k
    w.bolumKur(sunak: 1); w.o.kilit = 0; w.o.x = px(a.x0 + 34); w.o.y = px(b.v.nesneler.first { $0.tur == .sunak && $0.no == 1 }!.y); w.o.zem = w.zeminAl(w.o.x, w.o.y + px(4), px(7)); w.o.y = w.o.zem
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
func bossDenetle() {
    print("BOSS: beklenen gelişimle, 11 silah × 4 tohum; yetenekli ve yeteneksiz"); let nolar = [1, 2, 3, 4, 5, 6, 7, 8, 9, 11]; var sil = [[Int]](repeating: [], count: Kahraman.silahSayi); let kilit = NSLock(); var yetsiz = [Int](repeating: 0, count: nolar.count)
    var satir = [String](repeating: "", count: nolar.count), oran = [(Int, Int)](repeating: (0, 0), count: nolar.count)
    DispatchQueue.concurrentPerform(iterations: nolar.count) { z in
        let no = nolar[z]; var o: [BossSonuc] = [], u: [BossSonuc] = [], y: [BossSonuc] = []; var sure = [[Int]](repeating: [], count: Kahraman.silahSayi)
        for s in 0..<Kahraman.silahSayi { for t in 1...4 { let a = bossDovus(no, silah: s, tohum: t, dogru: 74); o.append(a); if a.kazandi { sure[s].append(a.kare) }; y.append(bossDovus(no, silah: s, tohum: t, dogru: 74, yetenek: false)); if t <= 2 { u.append(bossDovus(no, silah: s, tohum: t + 50, dogru: 100)) } } }
        func ort(_ l: [BossSonuc], _ f: (BossSonuc) -> Int) -> Double { l.isEmpty ? 0 : Double(l.map(f).reduce(0, +)) / Double(l.count) }
        let ok = o.filter(\.kazandi), uk = u.filter(\.kazandi)
        kilit.lock(); let hepsi = ok.map(\.kare).reduce(0, +) / max(1, ok.count); for s in 0..<Kahraman.silahSayi where !sure[s].isEmpty { sil[s].append(sure[s].reduce(0, +) / sure[s].count * 100 / max(1, hepsi)) }
        oran[z] = (yuzde(ok.count, o.count), yuzde(uk.count, u.count)); yetsiz[z] = yuzde(y.filter(\.kazandi).count, y.count)
        satir[z] = String(format: "   %2d %@: orta %%%d kazanır (yeteneksiz %%%d), %.0f sn, infaz %.1f, denge %.1f, yenen %.0f · usta %%%d, %.0f sn, yenen %.0f · silah sn %@", no, DusmanVeri.dizi[BolumVeri.hepsi[no].arenalar.first { $0.boss }!.dalgalar[0][0].0.rawValue].ad, oran[z].0, yetsiz[z], ort(ok) { $0.kare } / 60, ort(ok) { $0.infaz }, ort(ok) { $0.sersem }, ort(o) { $0.alinan }, oran[z].1, ort(uk) { $0.kare } / 60, ort(u) { $0.alinan }, sure.map { $0.isEmpty ? "-" : "\($0.reduce(0, +) / $0.count / 60)" }.joined(separator: " ")); kilit.unlock()
    }
    for s in satir { print(s) }
    print("   silahların süresi (ortalama 100): " + SilahAd.allCases.map { "\($0) \(sil[$0.rawValue].isEmpty ? 0 : sil[$0.rawValue].reduce(0, +) / sil[$0.rawValue].count)" }.joined(separator: " · "))
    // Aşama 2'nin ölçütleri: yetenek fark yaratır, hiçbir silah ötekilerden %20'den çok ayrılmaz
    let fark = zip(oran, yetsiz).map { $0.0 - $1 }.reduce(0, +) / nolar.count; ol(fark >= 15, "yetenekler kapanınca orta bot ortalama \(fark) puan kaybeder (en az 15)")
    let ort_ = SilahAd.allCases.map { sil[$0.rawValue].isEmpty ? 0 : sil[$0.rawValue].reduce(0, +) / sil[$0.rawValue].count }; ol(ort_.allSatisfy { $0 >= 80 && $0 <= 120 }, "silahların öldürme süresi birbirine yakın: \(ort_)")
    ol(oran.allSatisfy { $0.1 >= 85 }, "işarete doğru karşılık veren bot her boss'u yener"); ol(oran.allSatisfy { $0.0 >= 55 } && oran.dropFirst().contains { $0.0 < 90 }, "orta bot hiçbir boss'ta takılıp kalmaz; boss'ların bir bölümü onu yener de")
}
