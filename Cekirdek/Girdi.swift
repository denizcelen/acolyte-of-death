/// Bir benzetim karesinin girdisi. Kayıt dosyası bunların dizisidir.
struct Girdi: Equatable {
    var x = 0            // -1, 0, 1
    var y = 0            // -1 aşağı, 1 yukarı
    var basili: UInt16 = 0
    static let saldir: UInt16 = 1, kacin: UInt16 = 2, karsila: UInt16 = 4, zipla: UInt16 = 8
    static let ruh: UInt16 = 16, iksir: UInt16 = 32
    /// Saldır üstünde kaydırma: tek karelik işaret
    static let kaldir: UInt16 = 64, cak: UInt16 = 128
    /// İkinci prototip: ağır (kolda ayrı düğme), silah değiştir, yetenek 1 ve 2, kullan (kapı, sunak, sandık)
    static let agir: UInt16 = 256, degis: UInt16 = 512, yet1: UInt16 = 1024, yet2: UInt16 = 2048, kullan: UInt16 = 4096
    static let hepsi: UInt16 = 8191
    init(x: Int = 0, y: Int = 0, _ basili: UInt16 = 0) { self.x = x; self.y = y; self.basili = basili }
    func var_(_ d: UInt16) -> Bool { basili & d != 0 }
    var kod: Int { (x + 1) | (y + 1) << 2 | Int(basili) << 4 }
    init(kod: Int) { x = (kod & 3) - 1; y = (kod >> 2 & 3) - 1; basili = UInt16(truncatingIfNeeded: kod >> 4) }
}

/// Girdi kaydı: tohum + sahne + tekrar sıkıştırmalı kareler. Hata bildirimi = bu metin.
struct Kayit {
    var tohum: UInt64
    var sahne: Int
    var kareler: [Girdi] = []
    var metin: String {
        var r = "AOD1 \(tohum) \(sahne)"
        var i = 0
        while i < kareler.count {
            var n = 1
            while i + n < kareler.count && kareler[i + n] == kareler[i] { n += 1 }
            r += " \(kareler[i].kod)x\(n)"
            i += n
        }
        return r
    }
    init(tohum: UInt64, sahne: Int) { self.tohum = tohum; self.sahne = sahne }
    init?(metin: String) {
        let p = metin.split(separator: " ")
        guard p.count >= 3, p[0] == "AOD1", let t = UInt64(p[1]), let s = Int(p[2]) else { return nil }
        tohum = t; sahne = s
        for q in p.dropFirst(3) {
            let k = q.split(separator: "x")
            guard k.count == 2, let c = Int(k[0]), let n = Int(k[1]), n > 0, n < 1_000_000 else { return nil }
            kareler += Array(repeating: Girdi(kod: c), count: n)
        }
    }
}

/// Senaryo dili: "20 S:1 30 r:12" → 20 kare boş, Saldır 1 kare, 30 boş, sağa 12 kare. Harfler: S saldır K kaçın C karşıla Z zıpla R ruh X iksir ^ kaldır v çak A ağır D silah değiştir Y yetenek T ikinci yetenek E kullan; r l u d yön. Birlikte: rS:3
func senaryo(_ s: String) -> [Girdi] {
    var r: [Girdi] = []
    for p in s.split(separator: " ") {
        let q = p.split(separator: ":"); if q.count == 1, let n = Int(q[0]) { r += Array(repeating: Girdi(), count: n); continue }
        var g = Girdi(); for c in q[0] { switch c { case "S": g.basili |= Girdi.saldir; case "K": g.basili |= Girdi.kacin; case "C": g.basili |= Girdi.karsila; case "Z": g.basili |= Girdi.zipla; case "R": g.basili |= Girdi.ruh; case "X": g.basili |= Girdi.iksir; case "^": g.basili |= Girdi.kaldir; case "v": g.basili |= Girdi.cak; case "A": g.basili |= Girdi.agir; case "D": g.basili |= Girdi.degis; case "Y": g.basili |= Girdi.yet1; case "T": g.basili |= Girdi.yet2; case "E": g.basili |= Girdi.kullan; case "r": g.x = 1; case "l": g.x = -1; case "u": g.y = 1; case "d": g.y = -1; default: break } }
        r += Array(repeating: g, count: Int(q[1]) ?? 1)
    }
    return r
}
