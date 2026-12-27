// Çizim listesini burada ham RGB kareye basar; arac/kare.sh PNG/GIF yapar.
import Foundation
struct Atlas { var g = 0, h = 0, p: [UInt8] = [] }
final class Ressam {
    struct Yer { var a: Int, x: Int, y: Int, g: Int, h: Int, px: Int, py: Int }
    var yer: [String: Yer] = [:], atlas: [Atlas] = [], eksik = Set<String>()
    init(_ kok: String) {      // <kok>/gorsel.txt + ham atlaslar (arac/kare.sh üretir)
        let e = ProcessInfo.processInfo.environment; EKRAN_G = e["GENIS"].flatMap(Int.init) ?? EKRAN_G; KENAR = e["KENAR"].flatMap(Int.init) ?? KENAR; TABLET = e["TABLET"] != nil      // GENIS=542 KENAR=32: çentikli uzun telefon · TABLET=1: tablet düğmeleri
        var no: [String: Int] = [:]
        for s in try! String(contentsOfFile: kok + "/gorsel.txt", encoding: .utf8).split(separator: "\n") {
            let q = s.split(separator: " ").map(String.init), a = q[1]
            if no[a] == nil {
                no[a] = atlas.count; let d = [UInt8](try! Data(contentsOf: URL(fileURLWithPath: kok + "/" + a + ".ham")))
                atlas.append(Atlas(g: Int(d[0]) | Int(d[1]) << 8, h: Int(d[2]) | Int(d[3]) << 8, p: Array(d[4...])))
            }
            yer[q[0]] = Yer(a: no[a]!, x: Int(q[2])!, y: Int(q[3])!, g: Int(q[4])!, h: Int(q[5])!, px: Int(q[6])!, py: Int(q[7])!)
            if q[0].hasPrefix("ha_"), let u = UInt32(q[0].dropFirst(3)) { Yazi.genislik[u] = Int(q[4])! }
        }
    }
    func bas(_ l: [Cizim]) -> [UInt8] {
        var b = [UInt8](repeating: 0, count: EKRAN_G * EKRAN_Y * 3)
        func nokta(_ x: Int, _ y: Int, _ r: Int, _ g: Int, _ m: Int, _ s: Int) { guard x >= 0, y >= 0, x < EKRAN_G, y < EKRAN_Y else { return }; let i = (y * EKRAN_G + x) * 3; b[i] = UInt8((Int(b[i]) * (100 - s) + r * s) / 100); b[i + 1] = UInt8((Int(b[i + 1]) * (100 - s) + g * s) / 100); b[i + 2] = UInt8((Int(b[i + 2]) * (100 - s) + m * s) / 100) }
        for c in l {
            if c.tur == .kutu { guard c.g > 0, c.h > 0 else { continue }; for y in stride(from: max(0, c.y), to: min(EKRAN_Y, c.y + c.h), by: 1) { for x in stride(from: max(0, c.x), to: min(EKRAN_G, c.x + c.g), by: 1) { nokta(x, y, Int(c.renk >> 16) & 255, Int(c.renk >> 8) & 255, Int(c.renk) & 255, c.saydam) } }; continue }
            guard let q = yer[c.ad] else { eksik.insert(c.ad); continue }
            let a = atlas[q.a], sol = c.ters ? c.x + q.px - q.g : c.x - q.px, ust = c.y - q.py
            let tr = Int(c.ton >> 16 & 255), tg = Int(c.ton >> 8 & 255), tb = Int(c.ton & 255), tk = c.tonGuc
            for y in max(0, -ust)..<max(max(0, -ust), min(q.h, EKRAN_Y - ust)) { for X in max(0, sol)..<max(max(0, sol), min(EKRAN_G, sol + q.g)) {
                let x = c.ters ? c.x + q.px - 1 - X : X - sol, i = ((q.y + y) * a.g + q.x + x) * 4, al = Int(a.p[i + 3]); if al == 0 { continue }
                var r = Int(a.p[i]), g = Int(a.p[i + 1]), m = Int(a.p[i + 2]); if c.parla { r = r * 45 / 100 + 137; g = g * 45 / 100 + 137; m = m * 45 / 100 + 132 }; if c.siluet { r = tr; g = tg; m = tb }
                if tk > 0 { r = r * (255 * (100 - tk) + tr * tk) / 25500; g = g * (255 * (100 - tk) + tg * tk) / 25500; m = m * (255 * (100 - tk) + tb * tk) / 25500 }
                if c.ekle { let j = ((ust + y) * EKRAN_G + X) * 3, s = c.saydam * al / 255; b[j] = UInt8(min(255, Int(b[j]) + r * s / 100)); b[j + 1] = UInt8(min(255, Int(b[j + 1]) + g * s / 100)); b[j + 2] = UInt8(min(255, Int(b[j + 2]) + m * s / 100)) }
                else { nokta(X, ust + y, r, g, m, al == 255 ? c.saydam : c.saydam * al / 255) } } }
        }
        return b
    }
}
