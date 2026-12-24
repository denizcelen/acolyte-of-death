/// Bir benzetim karesinin girdisi. Kayıt dosyası bunların dizisidir.
struct Girdi: Equatable {
    var x = 0            // -1, 0, 1
    var y = 0            // -1 aşağı, 1 yukarı
    var basili: UInt16 = 0
    static let saldir: UInt16 = 1, kacin: UInt16 = 2, karsila: UInt16 = 4, zipla: UInt16 = 8
    static let ruh: UInt16 = 16, iksir: UInt16 = 32
    /// Saldır üstünde kaydırma: tek karelik işaret
    static let kaldir: UInt16 = 64, cak: UInt16 = 128
    static let hepsi: UInt16 = 255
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
