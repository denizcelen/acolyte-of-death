// Boss ve silah dengesi: her boss, o bölüme gelindiğinde beklenen gelişimle ve yedi silahın her biriyle dövüşülür.
import Foundation
/// Bölüme girerken beklenen kahraman (sefer botunun ortalaması)
func beklenen(_ no: Int, _ silah: Int, _ tohum: Int = 0) -> Kahraman {
    var k = Kahraman(); k.basladi = true; let sv = [0, 1, 4, 7, 10, 13, 15, 17, 19, 21, 24, 27][no], up = [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5][no]
    k.seviye = 1 + sv; for i in 0..<sv { k.nitelik[[0, 2, 0, 2, 1, 3][i % 6]] += 1 }; k.silahlar = Array(0..<7); k.takili = [silah, silah == 0 ? 1 : 0]; k.silahSeviye = [Int](repeating: up, count: 7); k.beceri = beceriler(no); k.iksir = 3 + (no > 3 ? 1 : 0) + (no > 6 ? 1 : 0) + (no > 9 ? 1 : 0)
    let z = Yol(rawValue: tohum % 3)!; var p = sv; while p > 0, let q = AgacVeri.agac[z]!.first(where: { AgacVeri.acilir(z, $0, Set(k.agac.map { String($0.dropFirst(2)) })) }) { k.agac.append("\(z.rawValue):\(q.kod)"); p -= 1 }
    k.tilsimlar = no > 1 ? [tohum % 18, (tohum * 5 + 3) % 18].filter { $0 != TilsimAd.olumYemini.rawValue } : []; k.takiliTilsim = Array(Set(k.tilsimlar)).sorted(); if no >= 4 { k.ozler = [tohum % 4]; k.oz = [Int](repeating: tohum % 4, count: 7) }
    return k
}
struct BossSonuc { var kayit: [String] = [], kazandi = false, kare = 0, infaz = 0, alinan = 0, kalan = 0, iksir = 0, sersem = 0 }
func bossDovus(_ no: Int, silah: Int, tohum: Int, dogru: Int, degis: Bool = false, bak: ((Dunya) -> Void)? = nil) -> BossSonuc {
    let w = Dunya(tohum: UInt64(tohum * 977 + silah), sahne: 100 + no, kah: beklenen(no, silah, tohum)), b = w.bolum!, n = b.arenalar.firstIndex { $0.boss }!, a = b.arenalar[n].k
    w.bolumKur(sunak: 1); w.o.kilit = 0; w.o.x = px(a.x0 + 34); w.o.y = px(b.v.nesneler.first { $0.tur == .sunak && $0.no == 1 }!.y); w.o.zem = w.zeminAl(w.o.x, w.o.y + px(4), px(7)); w.o.y = w.o.zem
    if !degis { w.o.silahlar = [SilahAd(rawValue: silah)!] }
    w.hasarTut = true; var s = Savasci(dogru: dogru, tohum: UInt64(tohum * 31 + silah)), r = BossSonuc(), sers = Set<Int>()
    while r.kare < 60 * 300 {
        var g = Girdi(); if let q = s.savun(w) { g = q } else if let i = w.d.indices.filter({ w.d[$0].canli && w.d[$0].alan == w.arenaNo && !w.d[$0].gorunmez }).min(by: { abs(w.d[$0].x - w.o.x) + (w.d[$0].v.boss ? 0 : px(20)) < abs(w.d[$1].x - w.o.x) + (w.d[$1].v.boss ? 0 : px(20)) }), w.arena != nil { g = s.saldir(w, i) } else if w.arena == nil { g.x = 1 }
        w.adim(g); s.son = g.basili; bak?(w); r.kare += 1; for q in w.d where q.v.boss && q.hal == .sersem && q.kare == 1 { sers.insert(w.kare) }
        if w.o.hal == .olu || b.arenalar[n].durum == 2 { break }
    }
    r.kazandi = b.arenalar[n].durum == 2; r.infaz = w.olcum.infaz; r.alinan = w.olcum.alinan; r.kalan = w.d.filter { $0.v.boss }.map { $0.can * 100 / $0.enCok }.max() ?? 0; r.iksir = w.o.iksir; r.sersem = sers.count; r.kayit = w.hasarKaydi; return r
}
/// Usta botun yediği vuruşlar: adil olmayan saldırı burada görünür
func bossKayit(_ nolar: [Int]) {
    for no in nolar { var say: [String: Int] = [:], ornek: [String: String] = [:]; for s in 0..<7 { for t in 1...4 { for q in bossDovus(no, silah: s, tohum: t + 50, dogru: 100).kayit { let a = String(q.split(separator: "#")[0].split(separator: " ")[0]); say[a, default: 0] += 1; if Int.random(in: 0..<3) == 0 || ornek[a] == nil { ornek[a] = q } } } }
        print("   \(no): " + say.sorted { $0.value > $1.value }.prefix(7).map { "\($0.key) \($0.value) [\(ornek[$0.key]!)]" }.joined(separator: "\n      ")) }
}
func bossDenetle() {
    print("BOSS: beklenen gelişimle, 7 silah × 6 tohum"); let nolar = [1, 2, 3, 4, 5, 6, 7, 8, 9, 11]; var sil = [[Int]](repeating: [], count: 7); let kilit = NSLock()
    var satir = [String](repeating: "", count: nolar.count), oran = [(Int, Int)](repeating: (0, 0), count: nolar.count)
    DispatchQueue.concurrentPerform(iterations: nolar.count) { z in
        let no = nolar[z]; var o: [BossSonuc] = [], u: [BossSonuc] = []; var sure = [[Int]](repeating: [], count: 7)
        for s in 0..<7 { for t in 1...6 { let a = bossDovus(no, silah: s, tohum: t, dogru: 74); o.append(a); if a.kazandi { sure[s].append(a.kare) }; if t <= 3 { u.append(bossDovus(no, silah: s, tohum: t + 50, dogru: 100)) } } }
        func ort(_ l: [BossSonuc], _ f: (BossSonuc) -> Int) -> Double { l.isEmpty ? 0 : Double(l.map(f).reduce(0, +)) / Double(l.count) }
        let ok = o.filter(\.kazandi), uk = u.filter(\.kazandi)
        kilit.lock(); let hepsi = ok.map(\.kare).reduce(0, +) / max(1, ok.count); for s in 0..<7 where !sure[s].isEmpty { sil[s].append(sure[s].reduce(0, +) / sure[s].count * 100 / max(1, hepsi)) }
        oran[z] = (yuzde(ok.count, o.count), yuzde(uk.count, u.count))
        satir[z] = String(format: "   %2d %@: orta %%%d kazanır, %.0f sn, infaz %.1f, denge %.1f, yenen %.0f · usta %%%d, %.0f sn, yenen %.0f · silah sn %@", no, DusmanVeri.dizi[BolumVeri.hepsi[no].arenalar.first { $0.boss }!.dalgalar[0][0].0.rawValue].ad, oran[z].0, ort(ok) { $0.kare } / 60, ort(ok) { $0.infaz }, ort(ok) { $0.sersem }, ort(o) { $0.alinan }, oran[z].1, ort(uk) { $0.kare } / 60, ort(u) { $0.alinan }, sure.map { $0.isEmpty ? "-" : "\($0.reduce(0, +) / $0.count / 60)" }.joined(separator: " ")); kilit.unlock()
    }
    for s in satir { print(s) }
    print("   silahların süresi (ortalama 100): " + SilahAd.allCases.map { "\($0) \(sil[$0.rawValue].isEmpty ? 0 : sil[$0.rawValue].reduce(0, +) / sil[$0.rawValue].count)" }.joined(separator: " · "))
    ol(oran.allSatisfy { $0.1 >= 85 }, "işarete doğru karşılık veren bot her boss'u yener"); ol(oran.allSatisfy { $0.0 >= 55 } && oran.dropFirst().contains { $0.0 < 90 }, "orta bot hiçbir boss'ta takılıp kalmaz; boss'ların bir bölümü onu yener de")
}
