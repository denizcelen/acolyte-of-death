import Foundation
import UIKit

/// Çekirdeği telefona bağlar: kayıt, ses, titreşim, evre geçişi, Mac çekimi için açılış seçenekleri.
final class Yonetici {
    let oyun: Oyun
    let ses = SesCalar()
    let titresim = Titrestirici()
    var etkin = true
    // Mac çekimi: -sahne N -senaryo "…" -dur K -menu -duzen -dusman a@320/k@400 -bot
    private var girdiler: [Girdi] = [], dur = Int.max
    private(set) var adimNo = 0
    let olc: Bool

    init() {
        let a = CommandLine.arguments
        func al(_ k: String) -> String? { a.firstIndex(of: k).flatMap { $0 + 1 < a.count ? a[$0 + 1] : nil } }
        let deneme = al("-sahne") != nil
        oyun = Oyun(ayar: deneme ? Ayarlar() : Depo.oku(), tohum: deneme ? 7 : UInt64(Date().timeIntervalSince1970), sahne: al("-sahne").flatMap(Int.init) ?? 0)
        olc = a.contains("-olc")
        if let s = al("-senaryo") { girdiler = senaryo(s) }
        if let d = al("-dur").flatMap(Int.init) { dur = d }
        if deneme { oyun.menu = a.contains("-menu") || a.contains("-duzen"); oyun.duzenle = a.contains("-duzen") }
        if let d = al("-dusman") {
            oyun.w = Dunya(tohum: 7, sahne: oyun.w.sahne, ayar: oyun.ayar.oyun, bos: true)
            for q in d.split(separator: "/") { let z = q.split(separator: "@"); if z.count == 2, let x = Int(z[1]), let t = ["a": DusmanTur.ayaklanan, "k": .kalkanli, "o": .okcu, "m": .kukla][String(z[0])] { let i = oyun.w.dusmanEkle(t, x); oyun.w.d[i].bekleme = 12 } }
        }
    }
    /// Bir benzetim adımı
    func adim() {
        guard etkin, adimNo < dur else { return }
        let e = oyun.adim(adimNo < girdiler.count ? girdiler[adimNo] : Girdi())
        adimNo += 1
        let h = oyun.ayar.oyun.his
        for o in e {
            if !o.ses.isEmpty { ses.cal(o, ana: h.ses) }
            if o.titresim != .yok { titresim.cal(o.titresim, yuzde: h.titresim) }
        }
        ses.kare(muzik: h.muzik, dovus: oyun.dovusSuruyor, kisik: oyun.menu)
        if oyun.ayarDegisti, !oyun.duzenle { oyun.ayarDegisti = false; Depo.yaz(oyun.ayar) }
    }
    func evreDegisti(_ a: Bool) {
        etkin = a
        if a { ses.baslat(); titresim.baslat() } else { oyun.arkaPlan(); Depo.yaz(oyun.ayar); ses.durdur() }
    }
}

/// Kayıt: önce yeni dosyaya yazar, sonra yer değiştirir; son iki sağlam kopya durur.
enum Depo {
    static var kok: URL { let k = URL.applicationSupportDirectory; try? FileManager.default.createDirectory(at: k, withIntermediateDirectories: true); return k }
    static func dosya(_ i: Int) -> URL { kok.appending(path: i == 0 ? "kayit.json" : "kayit.\(i).json") }
    static func oku() -> Ayarlar {
        for i in 0...2 { if let d = try? Data(contentsOf: dosya(i)), let a = try? JSONDecoder().decode(Ayarlar.self, from: d) { return a } }
        return Ayarlar()
    }
    static func yaz(_ a: Ayarlar) {
        guard let d = try? JSONEncoder().encode(a) else { return }
        let f = FileManager.default
        if let eski = try? Data(contentsOf: dosya(0)) {
            if eski == d { return }
            if (try? JSONDecoder().decode(Ayarlar.self, from: eski)) != nil { try? f.removeItem(at: dosya(2)); try? f.moveItem(at: dosya(1), to: dosya(2)); try? f.copyItem(at: dosya(0), to: dosya(1)) }
        }
        try? d.write(to: dosya(0), options: .atomic)
    }
}
