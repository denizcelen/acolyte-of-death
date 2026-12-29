// Silah kuralının görünen yanı: düşmandaki iz, dikiş, ok ve bağ; ayağın altındaki gösterge; fenerin hayaleti.
// İşaretler biçimle ayrılır (çizgi · çarpı · ok · halka), renk yalnız destekler.
extension Dunya {
    /// Eğik çizgi: n nokta, adım (dx, dy)
    private func cizgi(_ l: inout [Cizim], _ x: Int, _ y: Int, _ n: Int, _ dx: Int, _ dy: Int, _ r: UInt32, golge: Bool = true) {
        if golge { for i in 0..<n { l.append(.kutu(x + i * dx - 1, y + i * dy - 1, 3, 3, 0x120d26, saydam: 80)) } }
        for i in 0..<n { l.append(.kutu(x + i * dx, y + i * dy, 1, 1, r)) }
    }
    func isaretlerCiz(_ q: Dusman, _ l: inout [Cizim], _ X: Int, _ Y: Int) {
        let boy = q.v.govde.y1, son = { (s: Int) in s > 0 && s < 90 && self.kare / 5 % 2 == 0 }      // sönerken yanıp söner
        if q.iz > 0, !son(q.izSayac) { for n in 0..<q.iz { cizgi(&l, X - 8 + n * 4 - q.iz * 2 + 4, Y - boy * 5 / 10 + 4 - n % 2 * 3, 7, 1, -1, n % 2 == 0 ? 0x9af6ee : 0xffffff) } }
        if q.dikis > 0, !son(q.dikisSayac) {
            let g = min(6, q.dikis); for n in 0..<q.dikis { let x = X - g * 5 / 2 + n % 6 * 5, y = Y - boy * 4 / 10 - n / 6 * 6; l.append(.kutu(x - 1, y - 1, 5, 5, 0x120d26, saydam: 80)); for (a, b) in [(0, 0), (2, 0), (1, 1), (0, 2), (2, 2)] { l.append(.kutu(x + a, y + b, 1, 1, 0xf0d8ff)) } }
        }
        for n in 0..<q.ok {      // saplı oklar gövdeye dağılır
            let y = Y - 8 - (n * 37 + 5) % max(8, boy - 14), yan = n % 3 == 2 ? 1 : -1, x = X + yan * (2 + n * 5 % 6)
            for i in 0..<9 { l.append(.kutu(x + yan * i, y - i / 3, 1, 1, i > 6 ? 0x9af6ee : 0xf7f0dc)) }; l.append(.kutu(x + yan * 8, y - 4, 1, 3, 0x58e0e0))
        }
    }
    /// Kancadan bağlı düşmana zincir
    func baglarCiz(_ l: inout [Cizim], _ ex: (Int) -> Int, _ ey: (Int) -> Int, _ oy: Int) {
        guard o.silah == .zincir, o.bagSayac > 0, o.bagSayac > 50 || o.bagSayac / 4 % 2 == 0 else { return }
        for i in bagliler {
            let q = d[i], X = ex(o.x) + o.yon * 8, Y = oy - 28, dx = ex(q.x) - X, dy = ey(q.y) - q.v.govde.y1 / 2 - Y, n = max(2, (abs(dx) + abs(dy)) / 5), sark = max(0, 60 - abs(dx) / 3)
            for i in 0...n { let a = X + dx * i / n, b = Y + dy * i / n + i * (n - i) * sark / max(1, n * n); l.append(.kutu(a - 1, b - 1, 4, 3, 0x120d26, saydam: 90)); l.append(.kutu(a, b, i % 2 == 0 ? 2 : 1, 1, i % 2 == 0 ? 0xc3d2e8 : 0x9c93a4)) }
            let a = X + dx, b = Y + dy; for (x, y) in [(-4, 0), (4, 0), (0, -4), (0, 4), (-3, -3), (3, -3), (-3, 3), (3, 3)] { l.append(.kutu(a + x, b + y, 2, 2, 0x9af6ee)) }      // kelepçe halkası
        }
    }
    func hayaletCiz(_ l: inout [Cizim], _ ex: (Int) -> Int, _ ey: (Int) -> Int) {
        guard let h = hayalet else { return }
        let X = ex(h.x), sal = [0, 1, 1, 2, 2, 1, 1, 0][kare / 7 % 8]
        guard let ad = h.ad, !h.yolda else { l.append(.gorsel(h.yolda ? "oyuncu_kos_\(kare / 3 % 8)" : "oyuncu_bekle_\(kare / 9 % 6)", X, ey(h.y) - 3 - sal, ters: h.yon < 0, saydam: 62).tonla(0x60e8e8, 85)); l.append(.kutu(X - 7, ey(h.zeminY(self)), 14, 1, 0x58e0e0, saydam: 40)); return }
        let v = SilahVeri.tablo[0][ad.rawValue]; l.append(.gorsel(Dunya.hareketGorsel(.tirpan, v, h.kare), X, ey(h.y) - 2, ters: h.yon < 0, saydam: 78).tonla(0x60e8e8, 85))
        if let g = Dunya.izGorsel(izAdi(.tirpan, v), h.kare - v.hazirlik) { l.append(.gorsel(g, X, ey(h.y) - 2, ters: h.yon < 0, saydam: 80).tonla(0x60e8e8, 50)) }
    }
    /// Çağıranın hayaletleri: biçilen düşmanın kendi görüntüsü, ruh renginde; süresi azalan solar
    func yoldasCiz(_ l: inout [Cizim], _ ex: (Int) -> Int, _ ey: (Int) -> Int) {
        for (n, y) in yoldaslar.enumerated() {
            let X = ex(y.x), sal = [0, 1, 1, 2, 2, 1, 1, 0][(kare + n * 19) / 7 % 8], can = min(100, y.omur * 2), s = (y.vurus >= 0 ? 80 : 56) * can / 100
            l.append(.kutu(X - 7, ey(harita == nil ? 0 : zeminAl(y.x, y.y + px(4), px(3), canli: false)), 14, 1, 0x58e0e0, saydam: 34 * can / 100)); l.append(.gorsel(yoldasGorsel(y), X, ey(y.y) - 3 - sal, ters: y.yon < 0, saydam: s).tonla(0x60e8e8, 80))
            if y.tur == nil || y.s == nil, y.vurus >= y.temas - 1, let g = Dunya.izGorsel(izAdi(.tirpan, SilahVeri.tablo[0][HareketAd.hafif3.rawValue]), y.vurus - y.temas + 1) { l.append(.gorsel(g, X, ey(y.y) - 2, ters: y.yon < 0, saydam: 70).tonla(0x60e8e8, 60)) }
        }
    }
    /// Ayağın altında, elde tutulan silahın göstergesi
    func gostergeCiz(_ l: inout [Cizim], _ X: Int, _ oy: Int) {
        guard o.hal != .olu, o.hal != .dinlen else { return }
        let y = oy + 7
        func cubuk(_ dolu: Int, _ en: Int, _ r: UInt32, isaret: Int? = nil) {
            let g = 28; l.append(.kutu(X - g / 2 - 1, y - 1, g + 2, 4, 0x120d26, saydam: 80)); l.append(.kutu(X - g / 2, y, g * min(dolu, en) / max(1, en), 2, r)); if let s = isaret { l.append(.kutu(X - g / 2 + g * s / en, y - 2, 1, 6, 0xf7f0dc)) }
        }
        switch o.silah {
        case .tokmak where o.hal == .hareket && o.ad == .agir && (o.agirTut || o.kurulus > 0):
            // üç tık: geçilen dolu, tutulacak an çerçevesi parlar
            for n in 0..<3 { let x = X - 13 + n * 10, t = oy - 66, dolu = o.kurulus > 0 ? n < o.kurulus : n < o.kurTik, an = kurAcik == n + 1 && o.agirTut || o.kurulus == n + 1
                l.append(.kutu(x - 1, t - 1, 8, 8, an ? 0xffffff : 0x120d26, saydam: an ? 100 : 85)); l.append(.kutu(x + 1, t + 1, 4, 4, dolu ? 0xffc850 : 0x5a5284)) }
        case .mizrak where o.uc > 0:
            let n = KuralVeri.ucEnCok + (hal(.mizrak).guclu ? 2 : 0); for i in 0..<n { let x = X - n * 2 + i * 4; l.append(.kutu(x - 1, y - 3, 4, 6, 0x120d26, saydam: 80)); l.append(.kutu(x, i < o.uc ? y - 2 : y + 1, 2, i < o.uc ? 4 : 1, i < o.uc ? 0x9af6ee : 0x737b98)) }
        case .yumruk where o.nabiz > 0 || o.ustaKare > 0:
            let en = KuralVeri.nabizEnCok, at = kare / (o.nabiz > 160 ? 8 : 16) % 2; cubuk(o.nabiz, en, o.nabiz < 90 && kare / 4 % 2 == 0 ? 0x737b98 : 0xff8a48); l.append(.kutu(X - 19 - at, y - 1 - at, 3 + at, 3 + at, 0xffc850))
        case .can:
            // iki çizgi ortada buluşunca bas
            let b = tempoBoy, u = o.ritim == 0 ? 0 : b - o.ritim, ac = tempoFark <= tempoPencere || o.ustaKare > 0, x = 2 + u * 22 / b
            l.append(.kutu(X - 24, y, 48, 1, 0x3b3560, saydam: 70)); l.append(.kutu(X - 1, y - 3, 3, 7, ac ? 0xffffff : 0x9c93a4)); for s in [-1, 1] { l.append(.kutu(X + s * x + (s < 0 ? -1 : 0), y - 2, 2, 5, ac ? 0xfff0b0 : 0xffc850)) }
            for i in 0..<min(4, o.dizi) { l.append(.kutu(X - 9 + i * 5, y + 6, 3, 2, i == 3 ? 0xffffff : 0xffc850)) }
        case .tabut where o.sakli > 0: cubuk(o.sakli, depo, o.sakli * 100 >= depo * 70 ? (kare / 4 % 2 == 0 ? 0xffffff : 0xffc850) : 0xc494f0, isaret: depo * 70 / 100)
        case .testere where o.isi > 0: let t = tamSicak; cubuk(o.isi, isiKilit, t ? (kare / 2 % 2 == 0 ? 0xffffff : 0xff6040) : 0xff9a50, isaret: KuralVeri.isiDolu); if t { for i in 0..<3 { l.append(.kutu(X - 5 + i * 4, y - 7, 2, 3, 0xfff0b0)) } }
        default: break
        }
        if o.agit > 0 { for i in 0..<o.agit { l.append(.kutu(X - o.agit * 2 + i * 4, oy - 62, 3, 3, 0x9af6ee)) } }
    }
}
extension Hayalet { func zeminY(_ w: Dunya) -> Int { w.zeminAl(x, y + px(6), px(4)) } }
