// Oyun kabuğu: dünya + ayarlar + arayüz. Uygulama yalnız dokunuş verir, çizim listesi ve olay alır.
struct Ayarlar: Codable, Equatable {
    var surum = 1
    var oyun = OyunAyar()
    var duzen = Duzen()
    var enIyiTur = 0
    init() {}
    init(from d: Decoder) throws { let c = try d.container(keyedBy: CodingKeys.self); surum = c.al(.surum, 1); oyun = c.al(.oyun, OyunAyar()); duzen = c.al(.duzen, Duzen()); enIyiTur = c.al(.enIyiTur, 0) }
}
/// Eksik ya da bozuk alan varsayılana düşer: yeni sürüm eski kaydı hep açar.
extension KeyedDecodingContainer { func al<T: Decodable>(_ k: Key, _ v: T) -> T { ((try? decodeIfPresent(T.self, forKey: k)) ?? nil) ?? v } }

final class Oyun {
    var w: Dunya
    var ayar: Ayarlar { didSet { w.ayar = ayar.oyun } }
    var ayarDegisti = false
    var dok = Dokunma()
    var menu = false, duzenle = false, secili = DugmeAd.saldir, suruklenen: Int? = nil
    var tohum: UInt64
    var kutular = false, kapanis = 0, sayac = 0
    var kayit: Kayit
    var ekOlay: [Olay] = []
    /// Dövüş katmanı açık mı: odada canlı düşman varken müzik kalınlaşır.
    var dovusSuruyor: Bool { !menu && w.o.hal != .olu && w.d.contains { $0.canli && $0.tur != .kukla } }
    struct Bolge { var k: Kutu; var is_: () -> Void }

    init(ayar: Ayarlar = Ayarlar(), tohum: UInt64 = 1, sahne: Int = 0) {
        self.ayar = ayar; self.tohum = tohum; w = Dunya(tohum: tohum, sahne: sahne, ayar: ayar.oyun); kayit = Kayit(tohum: tohum, sahne: sahne)
    }
    func git(_ sahne: Int) {
        tohum = tohum &* 6364136223846793005 &+ 1442695040888963407
        w = Dunya(tohum: tohum, sahne: sahne, ayar: ayar.oyun); kayit = Kayit(tohum: tohum, sahne: sahne); kapanis = 10; dok.birak()
    }
    func degis(_ f: (inout Ayarlar) -> Void) { f(&ayar); ayarDegisti = true; ekOlay.append(Olay(ses: "menu", titresim: .hafif)) }

    func boyut(_ d: Int) { var y = ayar.duzen.al(secili); y.r = sinirla(y.r + d, Duzen.enKucuk(secili), 36); degis { [secili] in $0.duzen.yer[secili.rawValue] = y } }

    /// Bir kare. Dışarıdan girdi verilirse (kayıt, bot, oyun kolu) dokunuşla birleşir.
    func adim(_ ek: Girdi = Girdi()) -> [Olay] {
        sayac += 1; if kapanis > 0 { kapanis -= 1 }
        var e = ekOlay; ekOlay = []
        if menu { _ = dok.al(); return e }
        var g = dok.al(); g.basili |= ek.basili; if ek.x != 0 { g.x = ek.x }; if ek.y != 0 { g.y = ek.y }
        if w.o.hal == .olu && w.olumSayac > 45 && (g.basili & (Girdi.saldir | Girdi.zipla) != 0 || w.olumSayac > 240) { git(w.sahne); return e }
        if w.turBitti == 110 { let s = w.sahne; if s > ayar.enIyiTur { ayar.enIyiTur = s; ayarDegisti = true }; let can = min(100, w.o.can + 35), r = w.o.ruh, ik = w.o.iksir; git(s + 1); w.o.can = can; w.o.gecikenCan = can; w.o.ruh = r; w.o.iksir = max(1, ik) }
        if kayit.kareler.count < 60 * 600 { kayit.kareler.append(g) }
        w.adim(g); e += w.olaylar
        return e
    }

    // MARK: dokunuş
    func basla(_ id: Int, _ x: Int, _ y: Int) {
        if duzenle, y > 40 { if let b = DugmeAd.allCases.min(by: { uz($0, x, y) < uz($1, x, y) }), uz(b, x, y) < 40 * 40 { secili = b; suruklenen = id }; return }
        for b in bolgeler().reversed() where b.k.x0 <= x && x <= b.k.x1 && b.k.y0 <= y && y <= b.k.y1 { b.is_(); return }
        if menu { return }
        if ayar.duzen.bul(x, y) == .dur { menu = true; dok.birak(); ekOlay.append(Olay(ses: "menu")); return }
        dok.basla(id, x, y, ayar.duzen)
    }
    func uz(_ a: DugmeAd, _ x: Int, _ y: Int) -> Int { let b = ayar.duzen.al(a); return (b.x - x) * (b.x - x) + (b.y - y) * (b.y - y) }
    func sur(_ id: Int, _ x: Int, _ y: Int) {
        if duzenle { if suruklenen == id { let r = ayar.duzen.al(secili).r; ayar.duzen.yer[secili.rawValue] = DugmeYeri(x: sinirla(x, r, EKRAN_G - r), y: sinirla(y, r, EKRAN_Y - r), r: r) }; return }
        if !menu { dok.sur(id, x, y, ayar.duzen) }
    }
    func bitir(_ id: Int) { if suruklenen == id { suruklenen = nil; ayarDegisti = true }; dok.bitir(id) }
    func arkaPlan() { dok.birak(); if w.sahne > 0 { menu = true } }

    // MARK: menü
    /// Dokunulan yerler ve çizimleri aynı listeden gelir; görünen ile basılan ayrışmaz.
    func bolgeler(_ ciz: ((String, Kutu, Bool) -> Void)? = nil, _ yazi: ((String, Int, Int, Character) -> Void)? = nil) -> [Bolge] {
        var r: [Bolge] = []
        func dg(_ s: String, _ x: Int, _ y: Int, _ g: Int, _ h: Int = 25, sec: Bool = false, _ f: @escaping () -> Void) { let k = Kutu(x, y, x + g, y + h); r.append(Bolge(k: k, is_: f)); ciz?(s, k, sec) }
        if duzenle {
            dg("-", 8, 8, 30) { [self] in boyut(-2) }
            dg("+", 42, 8, 30) { [self] in boyut(2) }
            dg("SAYDAMLIK \(ayar.duzen.saydamlik)", 78, 8, 100) { [self] in degis { $0.duzen.saydamlik = $0.duzen.saydamlik >= 100 ? 30 : $0.duzen.saydamlik + 14 } }
            dg("SIFIRLA", 184, 8, 66) { [self] in degis { $0.duzen.yer = Duzen.varsayilan } }
            dg("TAMAM", 256, 8, 66, sec: true) { [self] in duzenle = false; ayarDegisti = true; ekOlay.append(Olay(ses: "menu")) }
            return r
        }
        if menu {
            yazi?("VURUŞ HİSSİ", 20, 34, "r")
            for h in HisAyar.Hazir.allCases { dg(HisAyar.adlar[h.rawValue], 20 + h.rawValue * 64, 50, 60, sec: ayar.oyun.his.hazir == h) { [self] in degis { $0.oyun.his.hazir = h } } }
            for (i, (ad, yol)) in [("DURAKSAMA", \HisAyar.duraksama), ("SARSINTI", \HisAyar.sarsinti), ("TİTREŞİM", \HisAyar.titresim), ("SES", \HisAyar.ses), ("MÜZİK", \HisAyar.muzik)].enumerated() {
                let y = 81 + i * 26; yazi?(ad, 20, y + 6, "a"); yazi?("%\(ayar.oyun.his[keyPath: yol])", 122, y + 6, "k")
                dg("-", 88, y, 28, 24) { [self] in degis { $0.oyun.his[keyPath: yol] = max(0, $0.oyun.his[keyPath: yol] - 25) } }
                dg("+", 156, y, 28, 24) { [self] in degis { $0.oyun.his[keyPath: yol] = min(150, $0.oyun.his[keyPath: yol] + 25) } }
            }
            yazi?("ZORLUK", 232, 34, "r")
            for z in Zorluk.allCases { dg(Zorluk.adlar[z.rawValue], 232 + z.rawValue * 64, 50, 60, sec: ayar.oyun.zorluk == z) { [self] in degis { $0.oyun.zorluk = z } } }
            dg("YUMUŞAK NİŞAN: \(ayar.oyun.yumusakNisan ? "AÇIK" : "KAPALI")", 232, 84, 188) { [self] in degis { $0.oyun.yumusakNisan.toggle() } }
            dg("OTOMATİK VURUŞ: \(ayar.oyun.otoVurus ? "AÇIK" : "KAPALI")", 232, 115, 188) { [self] in degis { $0.oyun.otoVurus.toggle() } }
            dg("ÇUBUK: \(ayar.duzen.sabitCubuk ? "SABİT" : "PARMAĞIN DEĞDİĞİ YER")", 232, 146, 188) { [self] in degis { $0.duzen.sabitCubuk.toggle() } }
            dg("DÜĞMELERİ TAŞI", 232, 177, 188) { [self] in duzenle = true; ekOlay.append(Olay(ses: "menu")) }
            dg("DEVAM", 20, 214, 128, 28, sec: true) { [self] in menu = false; ekOlay.append(Olay(ses: "menu")) }
            dg(w.sahne == 0 ? "DÖVÜŞE GİT" : "HİS ODASI", 158, 214, 128, 28) { [self] in menu = false; git(w.sahne == 0 ? 1 : 0) }
            dg("YENİDEN BAŞLA", 296, 214, 124, 28) { [self] in menu = false; git(w.sahne) }
            return r
        }
        if w.sahne == 0 && w.kare > 1 {
            for h in HisAyar.Hazir.allCases { dg(HisAyar.adlar[h.rawValue], 126 + h.rawValue * 62, 32, 58, 24, sec: ayar.oyun.his.hazir == h) { [self] in degis { $0.oyun.his.hazir = h } } }
            dg("DÖVÜŞ >", 316, 32, 62, 24) { [self] in git(1) }
        }
        return r
    }

    // MARK: çizim
    func ciz() -> [Cizim] {
        var l: [Cizim] = []; l.reserveCapacity(260)
        w.ciz(&l, kutular: kutular)
        hud(&l)
        if menu && !duzenle { l.append(.kutu(0, 0, EKRAN_G, EKRAN_Y, 0x0d0b18, saydam: 82)); Yazi.yaz("ACOLYTE OF DEATH", 222, 10, ton: "a", orta: true, &l) }
        if !menu || duzenle { dugmeler(&l) }
        _ = bolgeler({ s, k, sec in
            l.append(.kutu(k.x0, k.y0, k.x1 - k.x0, k.y1 - k.y0, sec ? 0x9af6ee : 0x5a5284)); l.append(.kutu(k.x0 + 1, k.y0 + 1, k.x1 - k.x0 - 2, k.y1 - k.y0 - 2, sec ? 0x1f4a5c : 0x231c46))
            if sec { l.append(.kutu(k.x0 + 1, k.y1 - 4, k.x1 - k.x0 - 2, 3, 0x58e0e0)) }
            Yazi.yaz(s, k.ortaX, k.ortaY - 7, ton: sec ? "r" : "a", orta: true, &l)
        }, { s, x, y, t in Yazi.yaz(s, x, y, ton: t, &l) })
        if kapanis > 0 { l.append(.kutu(0, 0, EKRAN_G, EKRAN_Y, 0x0d0b18, saydam: kapanis * 10)) }
        return l
    }
    func hud(_ l: inout [Cizim]) {
        let o = w.o, g = 104
        l.append(.kutu(9, 9, g + 4, 11, 0x0d0b18)); l.append(.kutu(10, 10, g + 2, 9, 0x5a5284)); l.append(.kutu(11, 11, g, 7, 0x1b1636))
        l.append(.kutu(11, 11, g * o.gecikenCan / 100, 7, 0xf7f0dc)); if o.can > 0 { l.append(.kutu(11, 11, max(1, g * o.can / 100), 7, 0x8a78c8)); l.append(.kutu(11, 11, max(1, g * o.can / 100), 2, 0xc494f0)) }
        if o.siperDenge < 100 { l.append(.kutu(11, 20, g * o.siperDenge / 100, 2, 0xffc850)) }
        for i in 0..<5 { let dolu = o.ruh >= (i + 1) * 100; l.append(.gorsel("ruh_\(dolu ? 1 : 0)", 17 + i * 14, 31 + (o.ruh >= 500 && (sayac / 6 + i) % 5 == 0 ? -1 : 0))); if !dolu && o.ruh > i * 100 { let k = (o.ruh - i * 100) / 14; l.append(.kutu(14 + i * 14, 36 - k, 7, k, 0x2aa6b4)) } }
        for i in 0..<OyuncuVeri.kacinHak { l.append(.kutu(90 + i * 9, 27, 7, 3, 0x0d0b18)); l.append(.kutu(90 + i * 9, 27, i < o.hak ? 7 : (i == o.hak ? 7 * (OyuncuVeri.kacinDolum - o.hakDolum) / OyuncuVeri.kacinDolum : 0), 3, i < o.hak ? 0xf7f0dc : 0x7e8cb0)) }
        if w.sahne > 0 { Yazi.yaz("TUR \(w.sahne)", 222, 6, ton: "s", orta: true, &l) } else { Yazi.yaz("HİS ODASI", 252, 14, ton: "s", orta: true, &l) }
        if w.sahne > 0 && w.turSayac < 70 { Yazi.yaz("TUR \(w.sahne)", 222, 70, ton: "a", orta: true, &l) }
        if w.turBitti > 24 { Yazi.yaz("TEMİZ", 222, 66, ton: "r", orta: true, &l); Yazi.yaz("SIRADAKİ GELİYOR", 222, 82, ton: "s", orta: true, &l) }
        if w.o.hal == .olu && w.olumSayac > 36 || w.o.hal == .olu && w.sahne == 0 { Yazi.yaz("BİÇİLDİN", 222, 64, ton: "a", orta: true, &l); if w.olumSayac > 45 { Yazi.yaz("SALDIR: BİR DAHA", 222, 82, ton: sayac / 20 % 2 == 0 ? "k" : "a", orta: true, &l) } }
    }
    func dugmeler(_ l: inout [Cizim]) {
        let z = ayar.duzen, b = dok.parmak.values
        if let c = b.first(where: \.cubuk) { let dx = sinirla(c.x - dok.cx, -26, 26), dy = sinirla(c.y - dok.cy, -26, 26); l.append(.gorsel("cubuk_0", dok.cx, dok.cy, saydam: z.saydamlik)); l.append(.gorsel("cubuk_top_0", dok.cx + dx, dok.cy + dy, saydam: z.saydamlik)) }
        else { l.append(.gorsel("cubuk_0", Duzen.cubukX, Duzen.cubukY, saydam: z.saydamlik / 2)); l.append(.gorsel("cubuk_top_0", Duzen.cubukX, Duzen.cubukY, saydam: z.saydamlik / 2)) }
        for a in DugmeAd.allCases {
            let y = z.al(a), bas = b.contains { $0.dugme == a }
            var s = bas ? 100 : z.saydamlik
            if (a == .ruh && w.o.ruh < 100) || (a == .iksir && w.o.iksir == 0) || (a == .kacin && w.o.hak == 0) { s = s * 45 / 100 }
            // altında dövüşen varsa düğme solar: işaret ve vuruş görünür kalır
            if !bas && !duzenle && !menu && w.ekranda(y.x, y.y, y.r) { s = s * 45 / 100 }
            var c = Cizim.gorsel("dugme_\(a.rawValue)_\(bas ? 1 : 0)", y.x, y.y, saydam: s); c.g = y.r; l.append(c)       // g: istenen yarıçap (0 = görselin boyu)
            if a == .iksir { Yazi.yaz("\(w.o.iksir)", y.x + 9, y.y + 2, ton: "k", &l) }
            if a == .ruh && w.o.ruh >= 500 { l.append(.gorsel("parilti_\(sayac / 8 % 3)", y.x + 11, y.y - 11)) }
            if duzenle && a == secili { for q in [(-1, -1), (1, -1), (-1, 1), (1, 1)] { l.append(.kutu(y.x + q.0 * y.r - 2, y.y + q.1 * y.r - 2, 5, 5, 0xffc850)) } }
        }
    }
}
