// Adillik: her saldırıya, işaretinin söylediği karşılık (karşıla, kaçın, zıpla) kaç kare erken basılırsa boşa çıkar?
// Pencere en az 7 kare değilse saldırı haksızdır. Seri vuruşların her birine aynı payla karşılık verilir.
// Zaman, saldırganın kendi karesiyle ölçülür: vuruş duraksaması iki tarafı da durdurur. Yere iz bırakan saldırıda yürüyerek çıkmak da sayılır.
import Foundation
struct Temas { var mermi: Int, kare: Int, isaret: String, dogdu: Int }
struct Pencere { var tur: DusmanTur, ad: String, uzak: Int, say: Int, ilk: Int, son: Int, temas: [Temas] }
private func kur(_ t: DusmanTur, _ s: Int, _ u: Int) -> Dunya {
    var k = Kahraman(); k.beceri = ["duvar", "cift"]; let w = Dunya(tohum: 3, sahne: 1, bos: true, kah: k); w.disaridan = true; w.o.can = 90_000; w.o.x = px(320); w.o.yon = 1; w.o.hak = 2; w.hasarTut = true
    let i = w.dusmanEkle(t, 320 + u); w.d[i].hal = .dolan; w.d[i].yon = -1; w.d[i].can = 90_000; w.d[i].enCok = 90_000; w.d[i].evre = 3; for _ in 0..<3 { w.d[i].bekleme = 999; w.adim(Girdi()) }
    w.d[i].sIdx = s; w.saldiriBasla(i); return w
}
private func ilerle(_ w: Dunya, _ g: Girdi, _ sn: Int, _ say: inout Int, _ dogum: inout [Int: Int]) {
    w.adim(g)
    for i in w.d.indices where w.d[i].hal != .saldiri || w.d[i].sIdx != sn { w.d[i].bekleme = 999 }
    for m in w.mermiler.indices where !w.mermiler[m].bizim && w.mermiler[m].no == 0 { say += 1; w.mermiler[m].no = 1000 + say; dogum[1000 + say] = w.d.first?.kare ?? 0 }
}
/// Karşılıksız dururken hangi vuruş ne zaman değiyor
private func temasBul(_ t: DusmanTur, _ sn: Int, _ u: Int, _ sure: Int) -> [Temas] {
    let w = kur(t, sn, u); var l: [Temas] = [], say = 0, dogum: [Int: Int] = [:], son = -99
    for f in 0..<sure {
        let once = w.hasarKaydi.count, dk = w.d.first?.kare ?? 0; w.o.dokunulmaz = 0; w.o.donma = 0; w.o.vx = 0; w.o.x = px(320); w.o.y = 0; w.o.vy = 0; if w.o.hal != .yer { w.o.hal = .yer; w.o.kare = 0 }
        ilerle(w, Girdi(), sn, &say, &dogum)
        guard w.hasarKaydi.count > once, let p = w.hasarKaydi.last?.split(separator: " "), p.count > 1 else { continue }
        if f - son > 12 {
            let ad = String(p[0]); var c = Temas(mermi: 0, kare: dk, isaret: String(p[1]), dogdu: 0)
            if ad.hasPrefix("mermi."), let a = ad.firstIndex(of: "@"), let b = ad.firstIndex(of: "#") { c.mermi = Int(ad[ad.index(after: a)...]) ?? 0; c.kare = Int(ad[ad.index(after: b)..<a]) ?? 0; c.dogdu = dogum[c.mermi] ?? 0 } else if ad.hasPrefix("alan") { continue }
            l.append(c)
        }
        son = f
    }
    return l
}
private func dene(_ t: DusmanTur, _ sn: Int, _ u: Int, _ sure: Int, _ temas: [Temas], pay d: Int, yon: Int, yuru: Int = 0) -> Bool {
    let w = kur(t, sn, u); var zip = 0, say = 0, dogum: [Int: Int] = [:], oldu = Set<Int>(), adim = 0, son: UInt16 = 0
    for _ in 0..<sure {
        var g = Girdi(); let q = w.d.first
        if zip > 0 { zip -= 1; g.basili = Girdi.zipla }
        if yuru > 0 { if w.mermiler.contains(where: { !$0.bizim && $0.kare >= d }) || adim > 0 { adim += 1; if adim <= yuru { g.x = yon } } }
        for (n, c) in temas.enumerated() where !oldu.contains(n) && yuru == 0 {
            let hedef = c.kare - d
            let simdi = c.mermi == 0 || hedef < 1 ? (q?.hal == .saldiri && q!.kare >= (c.mermi == 0 ? hedef : c.dogdu + hedef)) : w.mermiler.contains { $0.no == c.mermi && $0.kare >= hedef }
            guard simdi, n == 0 || oldu.contains(n - 1) else { continue }
            oldu.insert(n)
            switch c.isaret {
            case "karsila": g.basili = Girdi.karsila; if c.mermi == 0, let q { let y = q.x >= w.o.x ? 1 : -1; if w.o.yon != y { w.o.yon = y } }
            case "kac": g.basili = Girdi.kacin; g.x = yon
            default: zip = 18; g.basili = Girdi.zipla }
            if g.basili == son && zip != 18 { g.basili = 0; oldu.remove(n) }
            break
        }
        // vuruşun ardından yayılan yer dalgası/çan halkası: görülünce üstünden atlanır
        if yuru == 0, zip == 0, oldu.count == temas.count, w.o.yerde, w.o.hal != .kacin, let m = w.mermiler.first(where: { !$0.bizim && $0.v.yerde && $0.vx != 0 && !temas.map(\.mermi).contains($0.no) }), (w.o.x - m.x) * m.vx > 0, abs(w.o.x - m.x) < px(34) { zip = 18; g.basili = Girdi.zipla }
        son = g.basili; w.o.hak = 2; ilerle(w, g, sn, &say, &dogum)
        if w.olcum.alinanVurus > 0 { return false }
    }
    return true
}
func adilDenetle(_ ayrinti: Bool = false) {
    print("ADİL: işarete uyunca vuruş boşa çıkar mı (pencere: kaç ayrı karede basmak kurtarır)")
    var l: [(DusmanTur, Int)] = []; for t in DusmanTur.allCases where t != .kukla { for s in DusmanVeri.dizi[t.rawValue].saldirilar.indices { l.append((t, s)) } }
    var r = [[Pencere]](repeating: [], count: l.count), bos = [Bool](repeating: false, count: l.count); let kilit = NSLock()
    DispatchQueue.concurrentPerform(iterations: l.count) { z in
        let (t, sn) = l[z], s = DusmanVeri.dizi[t.rawValue].saldirilar[sn]; if s.ozel == .cagir || s.ozel == .dirilt || s.ozel == .koru { return }; var c: [Pencere] = []
        let m = s.menzil, sure = s.boy + 150
        for u in Set([max(24, m.lowerBound + 8), max(30, (m.lowerBound + min(m.upperBound, 200)) / 2), min(m.upperBound - 6, 170)]).sorted() where u > 16 {
            let temas = temasBul(t, sn, u, sure); guard !temas.isEmpty else { continue }
            var iyi: [Int] = []; let iz = s.mermiler.contains { MermiSatir.dizi[$0.tur.rawValue].iz }, yonler = temas.contains { $0.isaret == "kac" } ? [1, -1] : [0]
            for d in 0...22 where yonler.contains(where: { dene(t, sn, u, sure, temas, pay: d, yon: $0) }) { iyi.append(d) }
            if iz && iyi.count < 7 { iyi = []; for d in stride(from: 12, through: 34, by: 2) where [1, -1].contains(where: { y in [10, 16, 22, 28, 34, 42].contains { dene(t, sn, u, sure, temas, pay: d, yon: y, yuru: $0) } }) { iyi.append(d) } }
            c.append(Pencere(tur: t, ad: s.gorsel, uzak: u, say: iyi.count, ilk: iyi.min() ?? -1, son: iyi.max() ?? -1, temas: temas))
        }
        kilit.lock(); r[z] = c; bos[z] = c.isEmpty; kilit.unlock()
    }
    let h = r.flatMap { $0 }, dar = h.filter { $0.say < 7 }
    func yaz(_ e: String, _ q: Pencere) { print("   \(e): \(q.tur).\(q.ad) uzaklık \(q.uzak) · pencere \(q.say) (\(q.ilk)…\(q.son)) · " + q.temas.map { ($0.mermi > 0 ? "mermi " : "") + "\($0.isaret)@\($0.kare)" }.joined(separator: ", ")) }
    if ayrinti { for q in h { yaz("·", q) } }
    for q in dar { yaz("dar", q) }
    print("   duran oyuncuya hiç değmeyen saldırılar: " + l.indices.filter { bos[$0] }.map { "\(l[$0].0).\(DusmanVeri.dizi[l[$0].0.rawValue].saldirilar[l[$0].1].gorsel)" }.joined(separator: " "))
    ol(dar.isEmpty, "\(h.count) saldırı ve uzaklık denendi, \(dar.count) tanesinde pencere 7 kareden dar; ortalama \(h.map(\.say).reduce(0, +) / max(1, h.count)) kare")
}
