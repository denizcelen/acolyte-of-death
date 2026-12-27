// Kayıt dosyası. iPhone ve Android aynı kodu derler (Android/Sources/Acolyte/Depo.swift buraya bağlıdır).
#if os(Android)
import Dispatch
import FoundationEssentials
#else
import Foundation
#endif

/// Önce yeni dosyaya yazar, sonra yer değiştirir; son iki sağlam kopya durur.
enum Depo {
    static let sira = DispatchQueue(label: "kayit", qos: .utility)      // diske yazmak kareyi bekletmez
    #if os(Android)
    nonisolated(unsafe) static var kok = URL(filePath: "/")             // uygulamanın kendi klasörü: ac_baslat verir
    #else
    static var kok: URL { let k = URL.applicationSupportDirectory; try? FileManager.default.createDirectory(at: k, withIntermediateDirectories: true); return k }
    #endif
    static func dosya(_ i: Int) -> URL { kok.appending(path: i == 0 ? "kayit.json" : "kayit.\(i).json") }
    static func bayt(_ a: Ayarlar) -> Data? { try? JSONEncoder().encode(a) }
    static func coz(_ d: Data) -> Ayarlar? { try? JSONDecoder().decode(Ayarlar.self, from: d) }
    static func oku() -> Ayarlar {
        for i in 0...2 { if let d = try? Data(contentsOf: dosya(i)), let a = coz(d) { return a } }
        return Ayarlar()
    }
    static func yaz(_ a: Ayarlar) {
        guard let d = bayt(a) else { return }
        let f = FileManager.default
        if let eski = try? Data(contentsOf: dosya(0)) {
            if eski == d { return }
            if coz(eski) != nil { try? f.removeItem(at: dosya(2)); try? f.moveItem(at: dosya(1), to: dosya(2)); try? f.copyItem(at: dosya(0), to: dosya(1)) }
        }
        try? d.write(to: dosya(0), options: .atomic)
    }
}
