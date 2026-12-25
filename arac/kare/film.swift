// Yolculuk botunun oynadığı oyundan kareler (arac/film.sh): bölümlere oynanış içinde bakmak için
import Foundation
func ol(_ v: Bool, _ s: String) { if !v { print("✗", s) } }
@main struct Film {
    static func main() {
        // film <görsel kökü> <çıktı.raw> <repo kökü> <tohum> <doğru %> <bölüm> <adım> [yalnız: boss|arena|gez]
        let a = CommandLine.arguments, R = Ressam(a[1]), bolum = Int(a[6])!, adim = Int(a[7])!, sec = a.count > 8 ? a[8] : ""
        let S = Seferci(AgDepo.hepsi(a[3]), tohum: Int(a[4])!, dogru: Int(a[5])!)
        var c = Data(), n = 0, yaz: [String] = [], sayac = 0
        while !S.bitti, S.takildi.isEmpty, S.toplam < 60 * 60 * 120, n < 400 {
            S.kare(); let w = S.O.w
            guard S.no == bolum else { if n > 0 && bolum != 0 { break }; continue }
            let boss = w.bossta, arena = w.arena != nil
            if sec == "boss" && !boss || sec == "arena" && (!arena || boss) || sec == "gez" && arena { continue }
            sayac += 1; if sayac % adim != 0 { continue }
            c.append(contentsOf: R.bas(S.O.ciz())); yaz.append("\(n) kare \(S.toplam) karo \(piksel(w.o.x) / 16),\(piksel(w.o.y) / 16) \(w.o.hal) can \(w.o.can) \(S.O.ekran) çizim \(S.O.ciz().count)"); n += 1
        }
        try! c.write(to: URL(fileURLWithPath: a[2])); try! yaz.joined(separator: "\n").write(toFile: a[2] + ".txt", atomically: true, encoding: .utf8)
        if !R.eksik.isEmpty { print("EKSİK GÖRSEL:", R.eksik.sorted()) }; if !S.takildi.isEmpty { print(S.takildi) }
    }
}
