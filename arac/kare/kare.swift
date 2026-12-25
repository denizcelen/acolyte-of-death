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
            if c.tur == .kutu { guard c.g > 0, c.h > 0 else { continue }; for y in stride(from: max(0, c.y), to: min(EKRAN_Y, c.y + c.h), by: 1) { for x in stride(from: max(0, c.x), to: min(EKRAN_G, c.x + c.g), by: 1) { nokta(x, y, Int(c.renk >> 16) & 255, Int(c.renk >> 8) & 255, Int(c.renk) & 255, c.saydam) } }; continue }
            guard let q = yer[c.ad] else { eksik.insert(c.ad); continue }
            let a = atlas[q.a], sol = c.ters ? c.x + q.px - q.g : c.x - q.px, ust = c.y - q.py
            let tr = Int(c.ton >> 16 & 255), tg = Int(c.ton >> 8 & 255), tb = Int(c.ton & 255), tk = c.tonGuc
            for y in max(0, -ust)..<max(max(0, -ust), min(q.h, EKRAN_Y - ust)) { for X in max(0, sol)..<max(max(0, sol), min(EKRAN_G, sol + q.g)) {
                let x = c.ters ? c.x + q.px - 1 - X : X - sol, i = ((q.y + y) * a.g + q.x + x) * 4, al = Int(a.p[i + 3]); if al == 0 { continue }
                var r = Int(a.p[i]), g = Int(a.p[i + 1]), m = Int(a.p[i + 2]); if c.parla { r = r * 45 / 100 + 137; g = g * 45 / 100 + 137; m = m * 45 / 100 + 132 }
                if tk > 0 { r = r * (255 * (100 - tk) + tr * tk) / 25500; g = g * (255 * (100 - tk) + tg * tk) / 25500; m = m * (255 * (100 - tk) + tb * tk) / 25500 }
                if c.ekle { let j = ((ust + y) * EKRAN_G + X) * 3, s = c.saydam * al / 255; b[j] = UInt8(min(255, Int(b[j]) + r * s / 100)); b[j + 1] = UInt8(min(255, Int(b[j + 1]) + g * s / 100)); b[j + 2] = UInt8(min(255, Int(b[j + 2]) + m * s / 100)) }
                else { nokta(X, ust + y, r, g, m, al == 255 ? c.saydam : c.saydam * al / 255) } } }
        }
        return b
    }
}
@main struct Kare {
    static func main() {
        // kare <görsel kökü> <çıktı.raw> <sahne> <bas> <son> <seçenekler> <senaryo>;  seçenek: kutu,ruh,sakin,baslik,ekran=duraklat/ayar,kol,zengin, d=tür@x/tür@x, s=silah/silah; bölümde (sahne 100+no) kapi=n, sunak=n, x=karo,y=karo, usta
        let a = CommandLine.arguments, R = Ressam(a[1]), op = a[6].split(separator: ","), bas = Int(a[4])!, son = Int(a[5])!
        var ay = Ayarlar(); if op.contains("vahsi") { ay.oyun.his.hazir = .vahsi }; if op.contains("keskin") { ay.oyun.his.hazir = .keskin }
        let O = Oyun(ayar: ay, tohum: 7, sahne: Int(a[3])!)
        // bölüm (sahne 100+no): kapi=n, sunak=n, x=karo,karo; usta: her şey elde
        if O.w.bolum != nil {
            let W = Dunya(tohum: 7, sahne: Int(a[3])!, ayar: ay.oyun, kah: op.contains("usta") ? .usta : nil); O.w = W
            func n(_ k: String) -> Int? { op.first { $0.hasPrefix(k + "=") }.flatMap { Int($0.dropFirst(k.count + 1)) } }
            W.bolumKur(kapi: n("kapi") ?? 1, sunak: n("sunak")); if let x = n("x") { W.o.x = px(x * KARO + 8); W.o.y = px((n("y") ?? 0) * KARO); W.o.kilit = 0; W.o.zem = W.zeminAl(W.o.x, W.o.y + px(4), px(7)); W.o.guvenX = W.o.x; W.o.guvenY = W.o.y; for _ in 0..<200 { W.kamAdim() } }
        }
        O.kutular = op.contains("kutu")
        for s in op where s.hasPrefix("d=") { O.w = Dunya(tohum: 7, sahne: Int(a[3])!, ayar: ay.oyun, bos: true); O.w.disaridan = !op.contains("sakin"); for q in s.dropFirst(2).split(separator: "/") { let z = q.split(separator: "@"); let t: DusmanTur = ["a": .ayaklanan, "k": .kalkanli, "o": .okcu, "m": .kukla][String(z[0])] ?? BolumVeri.turAd[String(z[0])]!; let i = O.w.dusmanEkle(t, Int(z[1])!); O.w.d[i].bekleme = 12; if z.count > 2 { _ = 0 } } }
        for s in op where s.hasPrefix("s=") { let l = s.dropFirst(2).split(separator: "/").compactMap { a in SilahAd.allCases.first { "\($0)" == a } }; if !l.isEmpty { O.w.o.silahlar = l; O.w.o.elde = 0 } }      // s=tokmak/yay
        if op.contains("ruh") { O.w.o.ruh = 500 }
        // ekran=duraklat/ayar: üst üste açılan menüler; kol: oyun kolu varmış gibi; zengin: gelişmiş yolculuk
        if op.contains("zengin") { var k = Kahraman.usta; k.basladi = true; k.kul = 4200; k.tas = 9; k.agacPuan = 3; k.sure = 7320; k.olum = 14; k.oldurme = 386; k.enIyiAhenk = 5; k.gezilen = Dictionary(uniqueKeysWithValues: (0..<9).map { ("\($0)", Array(repeating: UInt64.max, count: 20)) }); k.sunaklar = ["0.0", "1.0", "1.1", "2.0", "2.1", "3.0", "5.0"]; k.bayrak += ["1:boss1", "2:boss1"]; O.ayar.kah = k; O.w.donat(k) }
        if let e = op.first(where: { $0.hasPrefix("ekran=") }) { O.yigin = [.oyun] + e.dropFirst(6).split(separator: "/").compactMap { a in Ekran.allCases.first { "\($0)" == a } } }
        if op.contains("baslik") { O.baslikKur() }; if op.contains("kol") { O.kolda = true; O.kolu.once = KolDurum() }
        if let q = op.first(where: { $0.hasPrefix("odak=") }) { O.odak = Int(q.dropFirst(5)) }; if let q = op.first(where: { $0.hasPrefix("yol=") }) { O.secYol = Int(q.dropFirst(4)) ?? 0 }; if let q = op.first(where: { $0.hasPrefix("dugum=") }) { O.secDugum = String(q.dropFirst(6)) }; if let q = op.first(where: { $0.hasPrefix("tilsim=") }) { O.secTilsim = Int(q.dropFirst(7)) }; if let q = op.first(where: { $0.hasPrefix("silah=") }) { O.secSilah = Int(q.dropFirst(6)) ?? 0 }
        var g = senaryo(a[7]); while g.count < son { g.append(Girdi()) }
        var c = Data(), ses: [String] = []
        for k in 0..<son { let e = O.adim(g[k]); if k >= bas { c.append(contentsOf: R.bas(O.ciz())); ses.append("\(k - bas) \(O.w.o.hal) \(O.w.o.hal == .hareket ? "\(O.w.o.ad)" : "") k\(O.w.o.kare) don\(O.w.o.donma) | " + O.w.d.map { "\($0.hal) k\($0.kare) c\($0.can) don\($0.donma)" }.joined(separator: ";") + " | " + e.map { $0.ses.isEmpty ? "~\($0.titresim)" : $0.ses }.joined(separator: " ")) } }
        try! c.write(to: URL(fileURLWithPath: a[2])); try! ses.joined(separator: "\n").write(toFile: a[2] + ".txt", atomically: true, encoding: .utf8)
        if !R.eksik.isEmpty { print("EKSİK GÖRSEL:", R.eksik.sorted()) }
    }
}
