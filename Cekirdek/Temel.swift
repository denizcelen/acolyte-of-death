// Belirlenimci temel: konum ve hız tam sayı, 1 piksel = 256 birim. Kayan nokta yok.
let BIR = 256
func px(_ v: Int) -> Int { v * BIR }
/// Aşağı yuvarlayarak piksele çevirir (eksi değerlerde de düzgün).
func piksel(_ v: Int) -> Int { v >> 8 }
func isaretli(_ v: Int) -> Int { v > 0 ? 1 : (v < 0 ? -1 : 0) }
func sinirla(_ v: Int, _ a: Int, _ b: Int) -> Int { min(max(v, a), b) }

/// Tohumlu rastgelelik (SplitMix64): aynı tohum, aynı dövüş.
struct Rastgele {
    var durum: UInt64
    init(_ tohum: UInt64) { durum = tohum &+ 0x9E37_79B9_7F4A_7C15 }
    mutating func ham() -> UInt64 {
        durum = durum &+ 0x9E37_79B9_7F4A_7C15
        var z = durum
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
    /// a...b (ikisi dahil)
    mutating func arasi(_ a: Int, _ b: Int) -> Int { a + Int(ham() % UInt64(b - a + 1)) }
    mutating func yuzde(_ p: Int) -> Bool { arasi(1, 100) <= p }
}

/// Piksel cinsinden kutu; y yukarı.
struct Kutu: Equatable {
    var x0, y0, x1, y1: Int
    init(_ x0: Int, _ y0: Int, _ x1: Int, _ y1: Int) { self.x0 = x0; self.y0 = y0; self.x1 = x1; self.y1 = y1 }
    func kesisir(_ o: Kutu) -> Bool { x0 < o.x1 && o.x0 < x1 && y0 < o.y1 && o.y0 < y1 }
    /// Sağa bakan yerel kutuyu dünyaya taşır.
    func tasi(_ x: Int, _ y: Int, _ yon: Int) -> Kutu {
        yon >= 0 ? Kutu(x + x0, y + y0, x + x1, y + y1) : Kutu(x - x1, y + y0, x - x0, y + y1)
    }
    var ortaX: Int { (x0 + x1) / 2 }
    var ortaY: Int { (y0 + y1) / 2 }
}
