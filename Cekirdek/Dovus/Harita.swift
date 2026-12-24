// Karo harita: çarpışma ve arazi. Karo 16 piksel, y yukarı, (0,0) sol alt. Harita yoksa dünya düz bir odadır (his odası, turlar).
enum Karo: UInt8 { case bos = 0, dolu, tek, diken, kirilir, buz }
let KARO = 16
private let KB = 12                                // 16 piksel × 256 = 2^12
let DIPSIZ = -px(4000)

final class Harita {
    let g: Int, h: Int
    private(set) var k: [UInt8]
    init(g: Int, h: Int, k: [UInt8]) { self.g = g; self.h = h; self.k = k }
    @inline(__always) func al(_ x: Int, _ y: Int) -> UInt8 {
        if y < 0 || y >= h { return 0 }              // altı uçurum, üstü açık
        if x < 0 || x >= g { return 1 }
        return k[y * g + x]
    }
    func koy(_ x: Int, _ y: Int, _ v: Karo) { if x >= 0, y >= 0, x < g, y < h { k[y * g + x] = v.rawValue } }
    @inline(__always) static func dolu(_ v: UInt8) -> Bool { v == 1 || v == 4 || v == 5 }

    /// Ayağın altındaki en yüksek zemin (y ya da altında). tek: tek yönlü platformlar sayılır.
    func zemin(_ x: Int, _ y: Int, _ yar: Int, tek: Bool = true) -> Int {
        var en = DIPSIZ
        for tx in ((x - yar) >> KB)...((x + yar - 1) >> KB) {
            var ty = min(h - 1, (y - 1) >> KB)
            while ty >= 0 {
                let ust = (ty + 1) << KB
                if ust <= en { break }
                let v = al(tx, ty)
                if ust <= y && (Harita.dolu(v) || (tek && v == 2)) { en = ust; break }
                ty -= 1
            }
        }
        return en
    }
    /// Gövde (x±yar, y…y+boy) dolu karoya giriyor mu
    func carpar(_ x: Int, _ y: Int, _ yar: Int, _ boy: Int) -> Bool {
        let y0 = y >> KB, y1 = (y + boy - 1) >> KB
        for tx in ((x - yar) >> KB)...((x + yar - 1) >> KB) { var ty = y0; while ty <= y1 { if Harita.dolu(al(tx, ty)) { return true }; ty += 1 } }
        return false
    }
    /// Gövdenin değdiği karolarda bu tür var mı
    func deger(_ t: Karo, _ x: Int, _ y: Int, _ yar: Int, _ boy: Int) -> Bool {
        for tx in ((x - yar) >> KB)...((x + yar - 1) >> KB) { for ty in (y >> KB)...((y + boy - 1) >> KB) where al(tx, ty) == t.rawValue { return true } }
        return false
    }
    /// Ayağın hemen altındaki karo (en az bir ayak ucu değen)
    func altindaki(_ x: Int, _ y: Int, _ yar: Int) -> Karo {
        let ty = (y - 1) >> KB; var r = Karo.bos
        for tx in ((x - yar) >> KB)...((x + yar - 1) >> KB) { let v = Karo(rawValue: al(tx, ty)) ?? .bos; if v == .dolu || v == .kirilir { return v }; if v != .bos { r = v } }
        return r
    }
    /// Yatay ilerleme. basamak: bir karoluk basamağa yürüyerek çıkılır. Dönen: yeni x, yeni y, çarptığı yön (0 = çarpmadı)
    func yatay(_ x: Int, _ y: Int, _ vx: Int, _ yar: Int, _ boy: Int, basamak: Bool) -> (Int, Int, Int) {
        if vx == 0 { return (x, y, 0) }
        let n = x + vx
        if !carpar(n, y, yar, boy) { return (n, y, 0) }
        if basamak {
            let yeni = zemin(n, y + (1 << KB), yar, tek: false)
            if yeni > y, yeni <= y + (1 << KB), !carpar(n, yeni, yar, boy), !carpar(x, yeni, yar, boy) { return (n, yeni, 0) }
        }
        if vx > 0 { let e = (((n + yar - 1) >> KB) << KB) - yar; return (max(min(n, e), x), y, 1) }
        let e = ((((n - yar) >> KB) + 1) << KB) + yar; return (min(max(n, e), x), y, -1)
    }
    /// Yukarı giderken tavan: çarpıyorsa gövdenin durabileceği en yüksek y
    func tavan(_ x: Int, _ y: Int, _ yar: Int, _ boy: Int) -> Int? {
        let ty = (y + boy - 1) >> KB
        for tx in ((x - yar) >> KB)...((x + yar - 1) >> KB) where Harita.dolu(al(tx, ty)) { return (ty << KB) - boy }
        return nil
    }
    /// Hafifçe gömülen gövdeyi en yakın boşluğa iter (kapanan kapı, kırılan karo, köşe)
    func kurtar(_ x: Int, _ y: Int, _ yar: Int, _ boy: Int) -> (Int, Int) {
        if !carpar(x, y, yar, boy) { return (x, y) }
        for u in 1...40 { let a = u << 9; for (dx, dy) in [(0, a), (-a, 0), (a, 0), (-a, a), (a, a), (0, -a)] where !carpar(x + dx, y + dy, yar, boy) { return (x + dx, y + dy) } }
        return (x, y)
    }
    /// İki nokta arasında duvar var mı (görüş, mermi)
    func gorur(_ x0: Int, _ y0: Int, _ x1: Int, _ y1: Int) -> Bool {
        let n = max(abs(x1 - x0), abs(y1 - y0)) >> 11
        guard n > 0 else { return true }
        for i in 1..<max(2, n) { let x = x0 + (x1 - x0) * i / n, y = y0 + (y1 - y0) * i / n; if Harita.dolu(al(x >> KB, y >> KB)) { return false } }
        return true
    }
}
