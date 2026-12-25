// Oyun kolu (Bluetooth, Xbox düzeni) → girdi. Uygulama yalnız tuşların o anki durumunu verir; hangi tuşun ne yaptığı burada yazar.
struct KolDurum: Equatable {
    var x = 0, y = 0                    // sol çubuk, −100…100 (y yukarı)
    var yx = 0, yy = 0                  // yön tuşları, −1…1
    var tus: Set<KolTus> = []
}
enum KolTus: String, CaseIterable { case a, b, x, y, lb, rb, lt, rt, l3, r3, menu, harita
    var ikon: String? { switch self { case .l3, .r3: return nil; default: return "tus_" + rawValue } }
}
/// Yazıların içindeki {vur} gibi sözler ve tuş ekranı buradan okur
enum Eylem: String, CaseIterable { case vur, agir, kac, karsila, zipla, ruh, yetenek, degis, iksir, kullan
    var ad: String { ["HAFİF VURUŞ", "AĞIR VURUŞ", "KAÇIN", "KARŞILA · BASILI: SİPER", "ZIPLA", "RUH: İPTAL · HASAT", "YETENEK · YUKARI İLE İKİNCİ", "SİLAH DEĞİŞTİR", "İKSİR", "KULLAN"][Eylem.allCases.firstIndex(of: self)!] }
}
enum KolVeri {
    /// 0: yüz tuşlarıyla vur (hızlı aksiyon) · 1: omuz tuşlarıyla vur
    static let duzenAd = ["YÜZ TUŞLARI", "OMUZ TUŞLARI"]
    static let duzen: [[KolTus: UInt16]] = [
        [.a: Girdi.zipla, .x: Girdi.saldir, .y: Girdi.agir, .b: Girdi.kacin, .lb: Girdi.karsila, .rb: Girdi.yet1, .lt: Girdi.degis, .rt: Girdi.ruh, .r3: Girdi.iksir],
        [.a: Girdi.zipla, .x: Girdi.iksir, .y: Girdi.ruh, .b: Girdi.kacin, .lb: Girdi.karsila, .rb: Girdi.saldir, .lt: Girdi.yet1, .rt: Girdi.agir, .r3: Girdi.degis],
    ]
    static let bit: [Eylem: UInt16] = [.vur: Girdi.saldir, .agir: Girdi.agir, .kac: Girdi.kacin, .karsila: Girdi.karsila, .zipla: Girdi.zipla, .ruh: Girdi.ruh, .yetenek: Girdi.yet1, .degis: Girdi.degis, .iksir: Girdi.iksir]
    static func ikon(_ e: Eylem, _ duz: Int) -> String {
        if e == .kullan { return "tus_ust" }
        if let t = duzen[duz].first(where: { $0.value == bit[e] })?.key, let i = t.ikon { return i }
        return "tus_ust"                 // iksir: yön tuşu yukarı
    }
    static let olu = 34, dik = 52
}
struct Kol {
    var once = KolDurum(), sonra = 0
    /// Oyun girdisi. yonHareket: yön tuşları da yürütür; kapalıyken yukarı iksir, yanlar silah, aşağı ikinci yetenek
    mutating func girdi(_ k: KolDurum, duzen: Int, yonHareket: Bool) -> Girdi {
        var g = Girdi()
        if abs(k.x) > KolVeri.olu { g.x = isaretli(k.x) }
        if abs(k.y) > KolVeri.dik, abs(k.y) * 10 > abs(k.x) * 8 { g.y = isaretli(k.y) }
        for (t, b) in KolVeri.duzen[duzen] where k.tus.contains(t) { g.basili |= b }
        if yonHareket { if k.yx != 0 { g.x = k.yx }; if k.yy != 0 { g.y = k.yy } }
        else { if k.yy > 0 { g.basili |= Girdi.iksir }; if k.yy < 0 { g.basili |= Girdi.yet2 }; if k.yx != 0 { g.basili |= Girdi.degis } }
        return g
    }
    /// Menüde: yön (basılı tutunca yineler) ve yeni basılan tuşlar
    mutating func menu(_ k: KolDurum) -> (Int, Int, Set<KolTus>) {
        func yon(_ d: KolDurum) -> (Int, Int) { if d.yx != 0 || d.yy != 0 { return (d.yx, d.yx != 0 ? 0 : d.yy) }; if abs(d.x) > 55 || abs(d.y) > 55 { return abs(d.x) > abs(d.y) ? (isaretli(d.x), 0) : (0, isaretli(d.y)) }; return (0, 0) }
        let y = yon(k), o = yon(once); var ver = (0, 0)
        if y != (0, 0) { if y != o { ver = y; sonra = 22 } else { sonra -= 1; if sonra <= 0 { ver = y; sonra = 7 } } }
        return (ver.0, ver.1, k.tus.subtracting(once.tus))
    }
}
