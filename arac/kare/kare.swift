// Senaryo oynatıcı: verilen tuşları basar, kareleri döker (arac/kare.sh)
import Foundation
@main struct Kare {
    static func main() {
        // kare <görsel kökü> <çıktı.raw> <sahne> <bas> <son> <seçenekler> <senaryo>; seçenekler: Cekirdek/Arayuz/Deneme.swift
        let a = CommandLine.arguments, R = Ressam(a[1]), op = a[6].split(separator: ","), bas = Int(a[4])!, son = Int(a[5])!
        let O = Oyun.deneme(sahne: Int(a[3])!, op.map(String.init))
        var g = senaryo(a[7]); while g.count < son { g.append(Girdi()) }
        var c = Data(), ses: [String] = []
        for k in 0..<son { let e = O.adim(g[k]); if k >= bas { c.append(contentsOf: R.bas(O.ciz())); ses.append("\(k - bas) \(O.w.o.hal) \(O.w.o.hal == .hareket ? "\(O.w.o.ad)" : "") k\(O.w.o.kare) don\(O.w.o.donma) | " + O.w.d.map { "\($0.hal) k\($0.kare) c\($0.can) don\($0.donma)" }.joined(separator: ";") + " | " + e.map { $0.ses.isEmpty ? "~\($0.titresim)" : $0.ses }.joined(separator: " ")) } }
        try! c.write(to: URL(fileURLWithPath: a[2])); try! ses.joined(separator: "\n").write(toFile: a[2] + ".txt", atomically: true, encoding: .utf8)
        if !R.eksik.isEmpty { print("EKSİK GÖRSEL:", R.eksik.sorted()) }
    }
}
