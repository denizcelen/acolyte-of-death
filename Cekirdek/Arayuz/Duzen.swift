// Düğme düzeni ve dokunuş → girdi. Ekran birimi 445×250; telefonda 1 birim = 1,5 nokta.
enum DugmeAd: String, Codable, CaseIterable { case saldir, kacin, karsila, zipla, ruh, iksir, dur
    var bit: UInt16 { switch self { case .saldir: return Girdi.saldir; case .kacin: return Girdi.kacin; case .karsila: return Girdi.karsila; case .zipla: return Girdi.zipla; case .ruh: return Girdi.ruh; case .iksir: return Girdi.iksir; case .dur: return 0 } }
}
struct DugmeYeri: Codable, Equatable { var x: Int, y: Int, r: Int }       // r görünen yarıçap; görsel boyu sabit, r ile ölçeklenir
struct Duzen: Codable, Equatable {
    var yer: [String: DugmeYeri] = Duzen.varsayilan
    var saydamlik = 62            // yüzde görünürlük
    var sabitCubuk = false
    init() {}
    init(from d: Decoder) throws { let c = try d.container(keyedBy: CodingKeys.self); yer = c.al(.yer, Duzen.varsayilan); saydamlik = c.al(.saydamlik, 62); sabitCubuk = c.al(.sabitCubuk, false) }
    /// Saldır ≥72 nokta (r 24+), çevresi ≥58 (r 19,5+), üst yay ≥48 (r 16+); araları ≥10 nokta
    static let varsayilan: [String: DugmeYeri] = ["saldir": .init(x: 396, y: 201, r: 25), "kacin": .init(x: 341, y: 215, r: 20), "karsila": .init(x: 352, y: 162, r: 20), "zipla": .init(x: 405, y: 147, r: 20), "ruh": .init(x: 361, y: 111, r: 17), "iksir": .init(x: 393, y: 18, r: 14), "dur": .init(x: 426, y: 16, r: 12)]
    static let cubukX = 62, cubukY = 196
    func al(_ a: DugmeAd) -> DugmeYeri { yer[a.rawValue] ?? Duzen.varsayilan[a.rawValue]! }
    /// Dokunma alanı görünenden %20 geniş; iki alan kesişirse yakın olan kazanır.
    func bul(_ x: Int, _ y: Int) -> DugmeAd? {
        var en: DugmeAd? = nil, puan = Int.max
        for a in DugmeAd.allCases { let b = al(a), u = (x - b.x) * (x - b.x) + (y - b.y) * (y - b.y), r = b.r * 6 / 5; if u <= r * r, u * 100 / (r * r) < puan { puan = u * 100 / (r * r); en = a } }
        return en
    }
    static func enKucuk(_ a: DugmeAd) -> Int { a == .saldir ? 24 : (a == .iksir || a == .dur ? 11 : (a == .ruh ? 16 : 20)) }
}

/// Çoklu dokunuşu kare girdisine çevirir. İki kare arasında basılıp bırakılan düğme kaybolmaz.
struct Dokunma {
    struct Parmak { var bx: Int, by: Int, x: Int, y: Int, dugme: DugmeAd?, cubuk: Bool, kaydi = false }
    var parmak: [Int: Parmak] = [:]
    var kenar: UInt16 = 0
    var cx = Duzen.cubukX, cy = Duzen.cubukY
    static let olu = 7, enUzak = 26, kaydirma = 13
    mutating func basla(_ id: Int, _ x: Int, _ y: Int, _ z: Duzen) {
        if let b = z.bul(x, y) { parmak[id] = Parmak(bx: x, by: y, x: x, y: y, dugme: b, cubuk: false); kenar |= b.bit; return }
        guard x < EKRAN_G / 2, !parmak.values.contains(where: \.cubuk) else { return }
        if z.sabitCubuk { cx = Duzen.cubukX; cy = Duzen.cubukY } else { cx = max(30, x); cy = sinirla(y, 40, EKRAN_Y - 24) }
        parmak[id] = Parmak(bx: cx, by: cy, x: x, y: y, dugme: nil, cubuk: true)
    }
    mutating func sur(_ id: Int, _ x: Int, _ y: Int, _ z: Duzen) {
        guard var p = parmak[id] else { return }
        p.x = x; p.y = y
        if p.cubuk {      // çubuk parmağı izler
            let d = x - cx; if !z.sabitCubuk && abs(d) > Dokunma.enUzak { cx += d - isaretli(d) * Dokunma.enUzak }
        } else if p.dugme == .saldir, !p.kaydi, abs(y - p.by) > Dokunma.kaydirma, abs(y - p.by) > abs(x - p.bx) * 5 / 4, z.bul(x, y).map({ $0 == .saldir }) ?? true {
            p.kaydi = true; kenar |= y < p.by ? Girdi.kaldir : Girdi.cak
        } else if let b = z.bul(x, y), b != p.dugme, b != .dur, b != .iksir { p.dugme = b; p.bx = x; p.by = y; p.kaydi = false; kenar |= b.bit }     // parmak kalkmadan kayarak basma
        parmak[id] = p
    }
    mutating func bitir(_ id: Int) { parmak[id] = nil }
    mutating func birak() { parmak = [:]; kenar = 0 }
    mutating func al() -> Girdi {
        var g = Girdi(); g.basili = kenar; kenar = 0
        for p in parmak.values {
            if p.cubuk { let dx = p.x - cx, dy = cy - p.y; if abs(dx) > Dokunma.olu { g.x = isaretli(dx) }; if abs(dy) > 17 && abs(dy) > abs(dx) { g.y = isaretli(dy) } }
            else if let b = p.dugme, !(p.kaydi && b == .saldir) { g.basili |= b.bit }
        }
        return g
    }
}
