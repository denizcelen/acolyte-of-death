// Çizim listesini burada ham RGB kareye basar; arac/kare.sh PNG/GIF yapar.
import Foundation
struct Atlas { var g = 0, h = 0, p: [UInt8] = [] }
final class Ressam {
    struct Yer { var a: Int, x: Int, y: Int, g: Int, h: Int, px: Int, py: Int }
    var yer: [String: Yer] = [:], atlas: [Atlas] = [], eksik = Set<String>()
    init(_ kok: String) {      // <kok>/gorsel.txt + ham atlaslar (arac/kare.sh üretir)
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
            if c.tur == .kutu { guard c.g > 0, c.h > 0 else { continue }; for y in max(0, c.y)..<max(0, min(EKRAN_Y, c.y + c.h)) { for x in max(0, c.x)..<max(0, min(EKRAN_G, c.x + c.g)) { nokta(x, y, Int(c.renk >> 16) & 255, Int(c.renk >> 8) & 255, Int(c.renk) & 255, c.saydam) } }; continue }
            guard let q = yer[c.ad] else { eksik.insert(c.ad); continue }
            let a = atlas[q.a]
            for y in 0..<q.h { for x in 0..<q.g { let i = ((q.y + y) * a.g + q.x + x) * 4; if a.p[i + 3] == 0 { continue }
                var r = Int(a.p[i]), g = Int(a.p[i + 1]), m = Int(a.p[i + 2]); if c.parla { r = r * 45 / 100 + 137; g = g * 45 / 100 + 137; m = m * 45 / 100 + 132 }
                nokta(c.ters ? c.x + q.px - 1 - x : c.x - q.px + x, c.y - q.py + y, r, g, m, c.saydam) } }
        }
        return b
    }
}
/// Senaryo dili: "20 S:1 30 r:12" → 20 kare boş, Saldır 1 kare, 30 boş, sağa 12 kare. Harfler: S saldır K kaçın C karşıla Z zıpla R ruh X iksir ^ kaldır v çak; r l u d yön. Birlikte: rS:3
func senaryo(_ s: String) -> [Girdi] {
    var r: [Girdi] = []
    for p in s.split(separator: " ") {
        let q = p.split(separator: ":"); if q.count == 1, let n = Int(q[0]) { r += Array(repeating: Girdi(), count: n); continue }
        var g = Girdi(); for c in q[0] { switch c { case "S": g.basili |= Girdi.saldir; case "K": g.basili |= Girdi.kacin; case "C": g.basili |= Girdi.karsila; case "Z": g.basili |= Girdi.zipla; case "R": g.basili |= Girdi.ruh; case "X": g.basili |= Girdi.iksir; case "^": g.basili |= Girdi.kaldir; case "v": g.basili |= Girdi.cak; case "r": g.x = 1; case "l": g.x = -1; case "u": g.y = 1; case "d": g.y = -1; default: break } }
        r += Array(repeating: g, count: Int(q[1]) ?? 1)
    }
    return r
}
@main struct Kare {
    static func main() {
        // kare <görsel kökü> <çıktı.raw> <sahne> <bas> <son> <seçenekler> <senaryo>;  seçenek: kutu,ruh,menu,duzen,sakin, d=tür@x/tür@x
        let a = CommandLine.arguments, R = Ressam(a[1]), op = a[6].split(separator: ","), bas = Int(a[4])!, son = Int(a[5])!
        var ay = Ayarlar(); if op.contains("vahsi") { ay.oyun.his.hazir = .vahsi }; if op.contains("keskin") { ay.oyun.his.hazir = .keskin }
        let O = Oyun(ayar: ay, tohum: 7, sahne: Int(a[3])!)
        O.kutular = op.contains("kutu"); O.menu = op.contains("menu"); O.duzenle = op.contains("duzen"); if op.contains("duzen") { O.menu = true }
        for s in op where s.hasPrefix("d=") { O.w = Dunya(tohum: 7, sahne: Int(a[3])!, ayar: ay.oyun, bos: true); O.w.disaridan = !op.contains("sakin"); for q in s.dropFirst(2).split(separator: "/") { let z = q.split(separator: "@"); let t: DusmanTur = ["a": .ayaklanan, "k": .kalkanli, "o": .okcu, "m": .kukla][String(z[0])]!; let i = O.w.dusmanEkle(t, Int(z[1])!); O.w.d[i].bekleme = 12; if z.count > 2 { O.w.d[i].sIdx = Int(z[2])! } } }
        if op.contains("ruh") { O.w.o.ruh = 500 }
        var g = senaryo(a[7]); while g.count < son { g.append(Girdi()) }
        var c = Data(), ses: [String] = []
        for k in 0..<son { let e = O.adim(g[k]); if k >= bas { c.append(contentsOf: R.bas(O.ciz())); ses.append("\(k - bas) \(O.w.o.hal) \(O.w.o.hal == .hareket ? "\(O.w.o.ad)" : "") k\(O.w.o.kare) don\(O.w.o.donma) | " + O.w.d.map { "\($0.hal) k\($0.kare) c\($0.can) don\($0.donma)" }.joined(separator: ";") + " | " + e.map { $0.ses.isEmpty ? "~\($0.titresim)" : $0.ses }.joined(separator: " ")) } }
        try! c.write(to: URL(fileURLWithPath: a[2])); try! ses.joined(separator: "\n").write(toFile: a[2] + ".txt", atomically: true, encoding: .utf8)
        if !R.eksik.isEmpty { print("EKSİK GÖRSEL:", R.eksik.sorted()) }
    }
}
