// Yolculuk botunun oynadığı oyundan kareler (arac/film.sh): bölümlere oynanış içinde bakmak için
import Foundation
func yuzde(_ a: Int, _ b: Int) -> Int { b == 0 ? 0 : a * 100 / b }
func ol(_ v: Bool, _ s: String) { if !v { print("✗", s) } }
@main struct Film {
    static func main() {
        // film <görsel kökü> <çıktı.raw> <repo kökü> <tohum> <doğru %> <bölüm> <adım> [yalnız: boss|arena|gez]   ·   bölüm yerine kuyuN: Dipsiz Kuyu'ya N. derinlikten iner, son seçenek gelişim (0,1,2)
        let a = CommandLine.arguments, R = Ressam(a[1]), adim = Int(a[7])!, sec = a.count > 8 ? a[8] : ""
        if a[6].hasPrefix("kuyu") {
            let O = Oyun(); O.yigin = [.oyun]; var c = Data(), n = 0, yaz: [String] = [], sayac = 0
            let r = kuyuIn([Kahraman(), beklenen(5, 1), beklenen(11, 2)][Int(sec) ?? 1], ilk: Int(a[6].dropFirst(4)) ?? 1, tohum: Int(a[4])!, dogru: Int(a[5])!, enCok: adim * 400) { w in
                sayac += 1; guard sayac % adim == 0 else { return }; O.w = w; let l = O.ciz(); c.append(contentsOf: R.bas(l))
                yaz.append("\(n) d\(w.kuyu!.derinlik) \(w.kuyu!.faz) \(w.o.hal) can \(w.o.can) çizim \(l.count)"); n += 1
            }
            try! c.write(to: URL(fileURLWithPath: a[2])); try! yaz.joined(separator: "\n").write(toFile: a[2] + ".txt", atomically: true, encoding: .utf8)
            print("derinlik \(r.derinlik), kül \(r.kul), öldüren \(r.olduren)"); if !R.eksik.isEmpty { print("EKSİK GÖRSEL:", R.eksik.sorted()) }; return
        }
        let bolum = Int(a[6])!, S = Seferci(AgDepo.hepsi(a[3]), tohum: Int(a[4])!, dogru: Int(a[5])!)
        var c = Data(), n = 0, yaz: [String] = [], sayac = 0
        while !S.bitti, S.takildi.isEmpty, S.toplam < 60 * 60 * 120, n < 400 {
            S.kare(); let w = S.O.w
            guard S.no == bolum else { if n > 0 && bolum != 0 { break }; continue }
            let boss = w.bossta, arena = w.arena != nil
            if sec == "boss" && !boss || sec == "arena" && (!arena || boss) || sec == "gez" && arena { continue }
            sayac += 1; if sayac % adim != 0 { continue }
            c.append(contentsOf: R.bas(S.O.ciz())); yaz.append("\(n) kare \(S.toplam) karo \(piksel(w.o.x) / 16),\(piksel(w.o.y) / 16) \(w.o.hal) can \(w.o.can) \(S.O.ekran) \(S.O.ipucu.map { "ipucu " + $0.satir.kod } ?? "") çizim \(S.O.ciz().count)"); n += 1
        }
        try! c.write(to: URL(fileURLWithPath: a[2])); try! yaz.joined(separator: "\n").write(toFile: a[2] + ".txt", atomically: true, encoding: .utf8)
        if !R.eksik.isEmpty { print("EKSİK GÖRSEL:", R.eksik.sorted()) }; if !S.takildi.isEmpty { print(S.takildi) }
    }
}
