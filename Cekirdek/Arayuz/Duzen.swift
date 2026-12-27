// Düğme düzeni ve dokunuş → girdi. Yerler 445×250 tasarımda saklanır, uzun ekranda kendi kenarına yaslanır; 1 birim ≈ 1,5 nokta.
/// Büyük ekran (Android tablet): kabuk açılışta söyler; iPhone'da hep kapalı
nonisolated(unsafe) var TABLET = false
enum DugmeAd: String, Codable, CaseIterable { case saldir, kacin, karsila, zipla, ruh, iksir, dur, yetenek, degis, kullan
    var bit: UInt16 { switch self { case .saldir: return Girdi.saldir; case .kacin: return Girdi.kacin; case .karsila: return Girdi.karsila; case .zipla: return Girdi.zipla; case .ruh: return Girdi.ruh; case .iksir: return Girdi.iksir; case .degis: return Girdi.degis; case .kullan: return Girdi.kullan; case .yetenek, .dur: return 0 } }
}
struct DugmeYeri: Codable, Equatable { var x: Int, y: Int, r: Int }       // r görünen yarıçap; görsel boyu sabit, r ile ölçeklenir
struct Duzen: Codable, Equatable {
    var yer: [String: DugmeYeri] = Duzen.varsayilan
    var saydamlik = 62            // yüzde görünürlük
    var sabitCubuk = false
    init() {}
    init(from d: Decoder) throws { let c = try d.container(keyedBy: CodingKeys.self); yer = c.al(.yer, Duzen.varsayilan); if yer == Duzen.ilkYerler { yer = Duzen.varsayilan }; saydamlik = c.al(.saydamlik, 62); sabitCubuk = c.al(.sabitCubuk, false) }
    /// Saldır çevresinde iki yay. İç: kaçın, karşıla, zıpla. Dış: yetenek, ruh, silah değiştir. Kullan yalnız gerekince görünür.
    /// Saldır ≥72 nokta (r 24+), çevresi ≥58 (r 19,5+), dış yay ≥48 (r 16+); araları ≥10 nokta
    static var varsayilan: [String: DugmeYeri] { TABLET ? tabletYer : telefonYer }
    static let telefonYer: [String: DugmeYeri] = ["saldir": .init(x: 402, y: 206, r: 25), "kacin": .init(x: 348, y: 213, r: 20), "karsila": .init(x: 365, y: 166, r: 20), "zipla": .init(x: 412, y: 153, r: 20), "yetenek": .init(x: 318, y: 173, r: 17), "ruh": .init(x: 376, y: 118, r: 17), "degis": .init(x: 421, y: 108, r: 17), "kullan": .init(x: 324, y: 128, r: 18), "iksir": .init(x: 393, y: 18, r: 14), "dur": .init(x: 426, y: 16, r: 12)]
    /// Tablette bir birim telefondakinin iki katı yer tutar: aynı yay sağ alt köşeye doğru dörtte bir küçülür, başparmak hepsine yetişir
    static let tabletYer: [String: DugmeYeri] = telefonYer.mapValues { y in y.y < 60 ? y : DugmeYeri(x: Yerlesim.tasarim - (Yerlesim.tasarim - y.x) * 3 / 4, y: EKRAN_Y - (EKRAN_Y - y.y) * 3 / 4, r: y.r * 3 / 4) }
    /// İlk prototipin yerleri: değiştirilmemişse yeni yerleşime geçilir
    static let ilkYerler: [String: DugmeYeri] = ["saldir": .init(x: 396, y: 201, r: 25), "kacin": .init(x: 341, y: 215, r: 20), "karsila": .init(x: 352, y: 162, r: 20), "zipla": .init(x: 405, y: 147, r: 20), "ruh": .init(x: 361, y: 111, r: 17), "iksir": .init(x: 393, y: 18, r: 14), "dur": .init(x: 426, y: 16, r: 12)]
    static let cubukY = 196
    static var cubukX: Int { 62 + Yerlesim.sol }
    /// Tasarımdaki yeri
    func ham(_ a: DugmeAd) -> DugmeYeri { yer[a.rawValue] ?? Duzen.varsayilan[a.rawValue]! }
    /// Ekrandaki yeri
    func al(_ a: DugmeAd) -> DugmeYeri { var y = ham(a); y.x += y.x < Yerlesim.tasarim / 2 ? Yerlesim.sol : Yerlesim.sag; return y }
    /// Ekrandan tasarıma: düğme bırakıldığı yarının kenarına bağlanır
    static func tasarima(_ x: Int) -> Int { x < EKRAN_G / 2 ? min(Yerlesim.tasarim / 2 - 1, x - Yerlesim.sol) : max(Yerlesim.tasarim / 2, x - Yerlesim.sag) }
    /// Dokunma alanı görünenden %20 geniş; iki alan kesişirse yakın olan kazanır.
    func bul(_ x: Int, _ y: Int, gizli: Set<DugmeAd> = []) -> DugmeAd? {
        var en: DugmeAd? = nil, puan = Int.max
        for a in DugmeAd.allCases where !gizli.contains(a) { let b = al(a), u = (x - b.x) * (x - b.x) + (y - b.y) * (y - b.y), r = b.r * 6 / 5; if u <= r * r, u * 100 / (r * r) < puan { puan = u * 100 / (r * r); en = a } }
        return en
    }
    static func enKucuk(_ a: DugmeAd) -> Int { let r = enKucukTelefon(a); return TABLET ? r * 2 / 3 : r }
    private static func enKucukTelefon(_ a: DugmeAd) -> Int { switch a { case .saldir: return 24; case .iksir, .dur: return 11; case .ruh, .yetenek, .degis, .kullan: return 16; default: return 20 } }
}

/// Çoklu dokunuşu kare girdisine çevirir. İki kare arasında basılıp bırakılan düğme kaybolmaz.
struct Dokunma {
    struct Parmak { var bx: Int, by: Int, x: Int, y: Int, dugme: DugmeAd?, cubuk: Bool, kaydi = false, kare = 0 }
    var parmak: [Int: Parmak] = [:]
    var kenar: UInt16 = 0
    var cx = Duzen.cubukX, cy = Duzen.cubukY
    var gizli = Set<DugmeAd>()              // o an ekranda olmayan düğmeler
    /// Parmağın gittiği yol (birim); tablette birim büyük, aynı hareket daha az birim eder
    static var olu: Int { TABLET ? 4 : 7 }; static var enUzak: Int { TABLET ? 18 : 26 }; static var kaydirma: Int { TABLET ? 8 : 13 }; static var dikey: Int { TABLET ? 11 : 17 }
    static let basiliYetenek = 11
    mutating func basla(_ id: Int, _ x: Int, _ y: Int, _ z: Duzen) {
        if let b = z.bul(x, y, gizli: gizli) { parmak[id] = Parmak(bx: x, by: y, x: x, y: y, dugme: b, cubuk: false); kenar |= b.bit; return }
        guard x < EKRAN_G / 2, !parmak.values.contains(where: \.cubuk) else { return }
        if z.sabitCubuk { cx = Duzen.cubukX; cy = Duzen.cubukY } else { cx = max(30, x); cy = sinirla(y, 40, EKRAN_Y - 24) }
        parmak[id] = Parmak(bx: cx, by: cy, x: x, y: y, dugme: nil, cubuk: true)
    }
    mutating func sur(_ id: Int, _ x: Int, _ y: Int, _ z: Duzen) {
        guard var p = parmak[id] else { return }
        p.x = x; p.y = y
        if p.cubuk {      // çubuk parmağı izler
            let d = x - cx; if !z.sabitCubuk && abs(d) > Dokunma.enUzak { cx += d - isaretli(d) * Dokunma.enUzak }
        } else if p.dugme == .saldir, !p.kaydi, abs(y - p.by) > Dokunma.kaydirma, abs(y - p.by) > abs(x - p.bx) * 5 / 4, z.bul(x, y, gizli: gizli).map({ $0 == .saldir }) ?? true {
            p.kaydi = true; kenar |= y < p.by ? Girdi.kaldir : Girdi.cak
        } else if p.dugme == .yetenek { if !p.kaydi, abs(y - p.by) > Dokunma.kaydirma { p.kaydi = true; kenar |= Girdi.yet2 } }      // kaydırma = ikinci yetenek
        else if let b = z.bul(x, y, gizli: gizli), b != p.dugme, ![.dur, .iksir, .yetenek, .kullan, .degis].contains(b) { p.dugme = b; p.bx = x; p.by = y; p.kaydi = false; kenar |= b.bit }     // parmak kalkmadan kayarak basma
        parmak[id] = p
    }
    mutating func bitir(_ id: Int) { if let p = parmak[id], p.dugme == .yetenek, !p.kaydi { kenar |= Girdi.yet1 }; parmak[id] = nil }
    mutating func birak() { parmak = [:]; kenar = 0 }
    mutating func al() -> Girdi {
        for (i, p) in parmak where p.dugme == .yetenek && !p.kaydi { parmak[i]!.kare += 1; if p.kare >= Dokunma.basiliYetenek { parmak[i]!.kaydi = true; kenar |= Girdi.yet1 } }
        var g = Girdi(); g.basili = kenar; kenar = 0
        for p in parmak.values {
            if p.cubuk { let dx = p.x - cx, dy = cy - p.y; if abs(dx) > Dokunma.olu { g.x = isaretli(dx) }; if abs(dy) > Dokunma.dikey && abs(dy) > abs(dx) { g.y = isaretli(dy) } }
            else if let b = p.dugme, !(p.kaydi && b == .saldir) { g.basili |= b.bit }
        }
        return g
    }
}
