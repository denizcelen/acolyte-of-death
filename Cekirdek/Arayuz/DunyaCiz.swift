// Dünyanın çizim listesi: arkadan öne. Kural içermez, yalnız durumu gösterir.
/// Bölge havası: arka plan öneki, karanlık, ışık rengi
struct Tema { var on: String, karanlik: Int, isik: UInt32, parca: String, adim: String
    static let hepsi: [String: Tema] = [
        "mezarlik": Tema(on: "mezarlik", karanlik: 34, isik: 0xffb060, parca: "kul", adim: "adim"),
        "mahzen": Tema(on: "mahzen", karanlik: 62, isik: 0xffa050, parca: "toz", adim: "adim_tas"),
        "ocak": Tema(on: "ocak", karanlik: 48, isik: 0xff7a30, parca: "kor", adim: "adim_tas"),
        "avlu": Tema(on: "avlu", karanlik: 30, isik: 0xa8d0ff, parca: "kar", adim: "adim_kar"),
        "manastir": Tema(on: "manastir", karanlik: 58, isik: 0x80e0e0, parca: "damla", adim: "adim_su"),
        "ucurum": Tema(on: "ucurum", karanlik: 30, isik: 0xffc080, parca: "yaprak", adim: "adim_tahta"),
        "saray": Tema(on: "saray", karanlik: 46, isik: 0xffd080, parca: "toz", adim: "adim_tas"),
    ]
}
extension Dunya {
    var tema: Tema { Tema.hepsi[bolum?.v.tema ?? "mezarlik"] ?? Tema.hepsi["mezarlik"]! }
    /// Hareketin yaşına göre görsel sırası
    static func sira(_ tut: [Int], _ k: Int) -> Int { var t = 0; for (i, n) in tut.enumerated() { t += n; if k < t { return i } }; return tut.count - 1 }
    static func hareketGorsel(_ s: SilahAd, _ h: Hareket, _ k: Int) -> String { let i = sira(h.tut, max(0, k - 1)); return "\(s.on)_\(h.gorsel)_\(h.sira?[i] ?? i)" }      // kare adımda ilerledi; temas pozu temas karesinde görünür
    /// Silah izi: beş kare, sekiz adımda söner. Tırpan dışındakilerin çakma izi yalnız iki karedir
    static func izGorsel(_ ad: String, _ k: Int) -> String? { guard k >= 0 else { return nil }; let n = [0, 0, 1, 1, 2, 3, 4, 4][min(7, k)]; return n > 1 && ad.hasSuffix("_cakma") ? nil : "iz_\(ad)_\(n)" }
    func oyuncuGorsel() -> String {
        let k = o.kare, on = o.silah.on
        switch o.hal {
        case .yer:
            if o.konma > 0 && o.gx == 0 { return "\(on)_kon_\(o.konma > 3 ? 0 : 1)" }
            if o.bakis > 24 { return "\(on)_kon_0" }
            return abs(o.vx) > 160 ? "\(on)_kos_\(o.kosuKare * abs(o.vx) / 610 / 4 % 8)" : "\(on)_bekle_\(k / 9 % 6)"
        case .hava:
            if o.duvar != 0 && o.vy < 0 { return "\(on)_duvar_\(k / 8 % 2)" }
            return "\(on)_zipla_\(o.vy > 500 ? 0 : (o.vy > -500 ? 1 : 2))"
        case .kacin: return "\(on)_kacin_\(k < 3 ? 0 : (k < 11 ? 1 : (k < 17 ? 2 : 3)))"
        case .karsila: return o.karsilaAni > 0 ? "\(on)_karsila_2" : "\(on)_karsila_\(k < 2 ? 0 : 1)"
        case .siper: return "\(on)_siper_\(k < 8 && o.vx != 0 ? 1 : 0)"
        case .yarali: return "\(on)_vuruldu_\(k < 12 ? 0 : 1)"
        case .sersem: return "\(on)_sersem_\(k / 10 % 2)"
        case .iksir: return "\(on)_iksir_\(k < 14 ? 0 : 1)"
        case .olu: return "\(on)_olum_\(min(5, k / 6))"
        case .dinlen: return "\(on)_dinlen_\(k < 10 ? 0 : 1)"
        case .hareket:
            if o.h.dalis && o.y > o.zem && k >= o.h.hazirlik { return "\(on)_cakma_\(2 + kare / 3 % 2)" }
            return Dunya.hareketGorsel(o.silah, o.h, k)
        }
    }
    func dusmanGorsel(_ q: Dusman) -> String {
        let v = q.v, g = v.gorsel, k = q.kare
        if q.tur == .kukla {
            guard q.salinim > 40, q.hal == .vuruldu || q.hal == .dolan else { return "kukla_bekle_0" }
            let yas = q.donma > 0 ? 0 : 90 - q.salinim + (q.hal == .vuruldu ? q.kare : q.sersemSure)
            return yas > 34 ? "kukla_bekle_0" : "kukla_\(["vyukari", "vorta", "vasagi"][q.poz.rawValue])_\(yas < 8 ? 0 : (yas < 18 ? 1 : 2))"
        }
        switch q.hal {
        case .dogus: return "\(g)_cokus_\(max(0, 3 - k / 9))"
        case .dolan, .yaklas: return q.yururken ? "\(g)_yuru_\(((q.yuruKare / 6) % 6 + 6) % 6)" : "\(g)_bekle_\((k + q.no * 13) / 11 % 4)"
        case .saldiri: let i = Dunya.sira(q.s.tut, k); return "\(g)_\(q.s.gorsel)_\(q.s.sira?[i] ?? i)"
        case .vuruldu: return "\(g)_\(["vyukari", "vorta", "vasagi"][q.poz.rawValue])_0"
        case .acik: return "\(g)_acik_\(k < 14 ? 0 : 1)"
        case .siper: return q.tur == .kalkanli ? "\(g)_itme_1" : "\(g)_vorta_0"
        case .havada: return "\(g)_havada_\(q.vy > 0 ? 0 : 1)"
        case .yerde: return k < 18 ? "\(g)_yerde_0" : "\(g)_cokus_1"
        case .sersem: return "\(g)_sersem_\(k / 14 % 2)"
        case .kukre: return "\(g)_kukre_\(k < 12 ? 0 : (k < 22 ? 1 : 2))"
        case .sicra: return q.tur == .okcu ? "\(g)_sicra_\(q.y > q.zem ? 1 : (k < 6 ? 0 : 2))" : "\(g)_yuru_\(q.y > q.zem ? 2 : 0)"
        case .olu:
            if q.y > q.zem { return "\(g)_havada_\(q.vy > 0 ? 0 : 1)" }
            return "\(g)_\(q.infazla ? "cokus" : "olum")_\(min(3, k / (v.boss ? 14 : 6)))"
        }
    }

    /// Verilen ekran çemberinin altında canlı biri var mı (düğmeler buna göre solar).
    func ekranda(_ x: Int, _ y: Int, _ r: Int) -> Bool {
        func var_(_ ax: Int, _ ay: Int) -> Bool { let e = piksel(ax - kamX), t = Dunya.zeminY - piksel(ay - kamY); return abs(e - x) < r + 16 && t + r - 8 > y && t - 62 - r < y }
        return var_(o.x, o.y) || d.contains { $0.canli && !$0.uyku && var_($0.x, $0.y) }
    }

    func ciz(_ l: inout [Cizim], kutular: Bool = false) {
        let (sx, sy) = sarsKayma, kx = piksel(kamX) - sx, ky = sy + piksel(kamY), zy = Dunya.zeminY + ky, tm = tema
        func ex(_ x: Int) -> Int { piksel(x) - kx }
        func ey(_ y: Int) -> Int { zy - piksel(y) }
        func gor(_ x: Int, _ y: Int, _ p: Int = 70) -> Bool { let a = ex(x), b = ey(y); return a > -p && a < EKRAN_G + p && b > -p && b < EKRAN_Y + p + 40 }
        arkaPlan(&l, tm, sx, sy)
        if let b = bolum {
            l.append(.gorsel("bolum_\(b.v.no)", -kx, zy))
            nesneCiz(b, &l, ex, ey, kx, zy)
        } else {
            var x = (-kx % 384) - 384; while x < EKRAN_G { if x + 384 > 0 { l.append(.gorsel("bolge1_zemin", x, zy - 6)) }; x += 384 }
            // oda kenarı: taş direk
            for (kenar, y) in [(0, -1), (genislik, 1)] { let e = kenar - kx; if e > -20 && e < EKRAN_G + 20 { let a = y < 0 ? e - 14 : e; l.append(.kutu(a, zy - 96, 14, 98, 0x3b3560)); l.append(.kutu(a + (y < 0 ? 11 : 0), zy - 96, 3, 98, 0x5a5284)); l.append(.kutu(a - 3, zy - 102, 20, 7, 0x5a5284)); l.append(.kutu(a - 3, zy - 102, 20, 1, 0x8a80b0)) } }
        }
        // gölgeler
        func golgeCiz(_ x: Int, _ y: Int, _ zem: Int, _ g: Int) { guard y - zem < px(150), y >= zem - px(4) else { return }; let g = max(6, g - piksel(y - zem) / 6), Y = ey(zem); l.append(.kutu(ex(x) - g / 2, Y, g, 2, 0x0d0b18, saydam: 55)); l.append(.kutu(ex(x) - g / 2 + 2, Y + 2, g - 4, 1, 0x0d0b18, saydam: 55)) }
        for q in d where q.hal != .dogus && !q.gorunmez && gor(q.x, q.y) { golgeCiz(q.x, q.y, q.zem, max(16, q.v.govde.x1 * 2 + 8)) }
        golgeCiz(o.x, o.y, o.zem, 24)
        for a in alanlar where gor(a.x, a.y) { alanCiz(a, &l, ex(a.x), ey(a.y)) }
        mermiYerIsareti(&l, ex, ey)
        for g in golgeler { l.append(.gorsel(g.gorsel, ex(g.x), ey(g.y), ters: g.yon < 0, saydam: max(8, 42 - g.kare * 3)).tonla(0x9a80ff, 60)) }
        for p in patlamalar { if let g = p.golge { l.append(.gorsel(g, ex(p.x), ey(p.y) + 22, ters: p.yon < 0, saydam: 40 + p.kare % 6 * 4).tonla(0x9a80ff, 80)) }; if p.tas { l.append(.gorsel("mezartasi_0", ex(p.x), ey(p.y) + 14, parla: p.bekle < 24 && p.bekle / 3 % 2 == 0)) } }
        for y in yankilar where y.bekle == 0 { let h = SilahVeri.tablo[y.silah.rawValue][y.ad.rawValue]; l.append(.gorsel(Dunya.hareketGorsel(y.silah, h, y.kare), ex(y.x), ey(y.y), ters: y.yon < 0, saydam: 58).tonla(0x60e8e8, 85)); if h.kutu.x1 > 0, let g = Dunya.izGorsel(izAdi(y.silah, h), y.kare - h.hazirlik) { l.append(.gorsel(g, ex(y.x), ey(y.y), ters: y.yon < 0, saydam: 60).tonla(0x60e8e8, 60)) } }
        // düşmanlar: saldıran en önde
        for q in d.sorted(by: { ($0.saldiriyor ? 1 : 0, $0.no) < ($1.saldiriyor ? 1 : 0, $1.no) }) where gor(q.x, q.y, 110) && !q.gorunmez {
            if q.hal == .olu && q.kare > (q.v.boss ? 110 : 40) && q.kare % 4 < 2 { continue }
            let t = q.donma > 0 && q.hal != .saldiri || q.irkil > 0 ? (kare % 2 == 0 ? 1 : -1) : 0        // duraksamada yalnız vurulan titrer
            var c = Cizim.gorsel(dusmanGorsel(q), ex(q.x) + t, ey(q.y), ters: q.yon < 0, parla: q.parla > 0)
            if q.durum[1] > 0 { c = c.tonla(0x8cc0ff, 75) } else if q.durum[0] > 0 { c = c.tonla(0xffa060, 30 + kare / 5 % 3 * 12) } else if q.durum[2] > 0 { c = c.tonla(0xe090e0, 32) } else if q.durum[3] > 0 { c = c.tonla(0xffe08c, 40) } else if q.hal == .kukre { c = c.tonla(0xffc080, 40) }
            l.append(c)
            if q.koruma > 0 { l.append(.gorsel("kalkanruh_\(kare / 6 % 3)", ex(q.x), ey(q.y) - q.v.govde.y1 / 2, saydam: 45 + q.koruma * 12)) }
            if q.hal == .saldiri, q.s.ozel == .bekle, q.kare < q.s.hazirlik, q.kare > 8 { let y = ey(q.y) - 30, X = ex(q.x) + q.yon * 14, en = 300; l.append(.kutu(q.yon > 0 ? X : X - en, y, en, 1, 0xffc850, saydam: q.s.hazirlik - q.kare < 10 ? 90 : 35)) }      // nişan çizgisi
        }
        mermiCiz(&l, ex, ey)
        // oyuncu ve silah izi
        let yanip = o.dokunulmaz > 0 && o.karsilaAni == 0 && o.hal != .karsila && o.hal != .yarali && kare % 6 < 2, oy = ey(o.y - o.kayY)
        var oc = Cizim.gorsel(oyuncuGorsel(), ex(o.x), oy, ters: o.yon < 0, parla: o.parla > 0, saydam: yanip ? 45 : 100); if o.yavas > 0 { oc = oc.tonla(0x9cc8ff, 55) }
        l.append(oc)
        if o.kalkan { l.append(.gorsel("kalkanruh_\(kare / 6 % 3)", ex(o.x), oy - 24, saydam: 55).tonla(0xf7e8c0, 80)) }
        if let i = iz, let g = Dunya.izGorsel(i.ad, i.kare) { l.append(.gorsel(g, ex(i.x), i.bagli ? oy : ey(i.y), ters: i.yon < 0)) }
        if o.hal == .hareket && o.h.dalis && o.cakmaDus { l.append(.gorsel("iz_\(o.silah == .tirpan ? "" : o.silah.on + "_")cakma_\(kare / 2 % 2)", ex(o.x), oy + 4, ters: o.yon < 0)) }
        if o.hal == .hareket && o.ad == .hafif2 && o.parlamaSayac >= OyuncuVeri.parlamaBasla && o.parlamaSayac < OyuncuVeri.parlamaBasla + 10 { l.append(.gorsel("parilti_\(min(4, (o.parlamaSayac - 3) / 2))", ex(o.x) + o.yon * 14, oy - 64)) }
        if o.critHazir > 0 || o.gecisCrit > 0, kare % 8 < 4 { l.append(.gorsel("parilti_\(kare / 8 % 2)", ex(o.x) + o.yon * 10, oy - 50)) }
        if o.karsilik > 0 { let a = o.karsilik * 14 / OyuncuVeri.karsilikSure; l.append(.kutu(ex(o.x) - a, oy + 4, a * 2, 1, 0xfff0b0)) }
        for e in efektler where gor(e.x, e.y, 90) { l.append(.gorsel("\(e.ad)_\(min(e.son - 1, e.kare / e.tut))", ex(e.x), ey(e.y), ters: e.yon < 0)) }
        isikCiz(&l, ex, ey, tm)
        for p in parcalar { let b = p.omur < 6 ? 1 : p.boy; l.append(.kutu(ex(p.x), ey(p.y) - b, b, b, p.renk)) }
        for p in kuller { let X = ex(p.x), Y = ey(p.y); l.append(.kutu(X - 1, Y - 1, 2, 2, 0xf7f0dc)); l.append(.kutu(X - piksel(p.vx) / 2, Y + piksel(p.vy) / 2, 1, 1, 0x9af6ee)) }
        if bolum != nil { karanlikCiz(&l, ex, oy, tm) }
        for q in d where q.canli && !q.gorunmez && !q.uyku && gor(q.x, q.y, 60) && (q.tur != .kukla || q.gorunCubuk > 0) { ustCiz(q, &l, ex(q.x), ey(q.y) - q.v.govde.y1) }
        for s in sayilar {
            let y = ey(s.y) - (s.kare < 6 ? s.kare * 2 : 12 + (s.kare - 6) / 4)
            if s.crit { l.append(.gorsel("parilti_\(s.kare < 5 ? 1 : 0)", ex(s.x) - Yazi.en("\(s.deger)") / 2 - 7, y + 7)) }
            Yazi.yaz("\(s.deger)\(s.crit ? "!" : "")", ex(s.x), y - (s.crit ? 3 : 0), ton: s.crit ? "k" : "a", orta: true, &l)
            if !s.etiket.isEmpty { Yazi.yaz(s.etiket, ex(s.x), y - 16, ton: "r", orta: true, saydam: s.kare > 26 ? 50 : 100, &l) }
        }
        if bolum == nil { var x = -(kx * 5 / 4) % 700; while x < EKRAN_G { l.append(.gorsel("bolge1_on", x, 212)); x += 700 } }
        if kutular { kutuCiz(&l, ex, ey) }
    }
    /// Gök ve kayan katmanlar
    func arkaPlan(_ l: inout [Cizim], _ tm: Tema, _ sx: Int, _ sy: Int) {
        l.append(.gorsel("\(tm.on)_gok", 0, 0))
        let dikey = bolum == nil ? 0 : sinirla(piksel(kamY) - 100, -160, 420)
        let ilkel = tm.on == "bolge1"      // eski mezarlık katmanları 190 px; yeniler yukarı ve aşağı taşar
        for (ad, bol, en, y) in ilkel ? [("uzak", 6, 640, -8), ("orta", 3, 640, -4), ("yakin", 2, 800, -1)] : [("uzak", 6, 640, -50), ("orta", 3, 640, -80), ("yakin", 2, 800, -110)] {
            let kay = bolum == nil ? 0 : dikey / (bol * 2)
            var x = -(piksel(kamX) / bol + (bol == 2 ? 120 : 60)) % en; if x > 0 { x -= en }
            while x < EKRAN_G { if x + en > 0 { l.append(.gorsel("\(tm.on)_\(ad)", x + (bol == 2 ? sx : 0), y + kay + (bol == 2 ? sy : 0))) }; x += en }
        }
    }
    /// Karanlık: oyuncunun çevresi açık, uzaklar koyu
    func karanlikCiz(_ l: inout [Cizim], _ ex: (Int) -> Int, _ oy: Int, _ tm: Tema) {
        let k = min(100, tm.karanlik + (sahneKare > 0 ? 30 : 0)); l.append(.gorsel("karanlik_0", ex(o.x), oy - 26, saydam: k))
    }
    /// Işıklar: meşale, sunak, mermi, vuruş. Altındakine eklenir.
    func isikCiz(_ l: inout [Cizim], _ ex: (Int) -> Int, _ ey: (Int) -> Int, _ tm: Tema) {
        l.append(.isik("isik_1", ex(o.x), ey(o.y) - 26, saydam: 14, ton: 0x80c0ff))
        for e in efektler where e.kare < 8 {
            switch e.ad {
            case "kiv_orta", "kiv_agir", "kiv_crit", "kiv_son", "patlama", "halka": l.append(.isik("isik_1", ex(e.x), ey(e.y), saydam: 46 - e.kare * 5, ton: 0xffc070))
            case "patlama_ruh": l.append(.isik("isik_1", ex(e.x), ey(e.y), saydam: 46 - e.kare * 5, ton: 0x70f0f0))
            default: break
            }
        }
        for m in mermiler where m.bekle == 0 { switch m.tur { case .alev, .kor, .mum: l.append(.isik("isik_0", ex(m.x), ey(m.y) - (m.tur == .kor ? 20 : 0), saydam: 40, ton: 0xff9040)); case .ruhTopu, .hilal, .cark, .halka: l.append(.isik("isik_0", ex(m.x), ey(m.y), saydam: 34, ton: 0x70f0f0)); case .simsek: l.append(.isik("isik_1", ex(m.x), ey(m.y) - 40, saydam: 50, ton: 0xc0d0ff)); default: break } }
        guard let b = bolum else { return }
        for q in b.nesneler {
            let X = ex(px(q.x)), Y = ey(px(q.y)); guard X > -110, X < EKRAN_G + 110, Y > -110, Y < EKRAN_Y + 130 else { continue }
            let t = (kare / 5 + q.x) % 5
            switch q.tur {
            case .sunak: l.append(.isik("isik_2", X, Y - 30, saydam: 38 + t, ton: 0x70f0f0))
            case .fener where q.durum == 0: l.append(.isik("isik_1", X, Y - 24, saydam: 30 + t * 2, ton: tm.isik))
            case .mesale: l.append(.isik("isik_1", X, Y - 10, saydam: 34 + t * 2, ton: tm.isik))
            case .kapi: l.append(.isik("isik_1", X + q.yon * 8, Y - 30, saydam: 26, ton: kapali(q) ? 0xc090ff : 0x9ad0ff))
            case .kul: l.append(.isik("isik_1", X, Y - 10, saydam: 34 + t * 2, ton: 0x70f0f0))
            case .sandik where q.durum == 1 && q.kare < 60: l.append(.isik("isik_1", X, Y - 14, saydam: 50 - q.kare / 2, ton: 0x70f0f0))
            case .alev: let f = (kare + q.faz) % q.sure; if f >= 26 && f < 74 { l.append(.isik("isik_1", X, Y - 24, saydam: 44, ton: 0xff9040)) }
            default: break
            }
        }
    }
    /// Kapı, sunak, sandık, tuzak…
    func nesneCiz(_ b: Bolum, _ l: inout [Cizim], _ ex: (Int) -> Int, _ ey: (Int) -> Int, _ kx: Int, _ zy: Int) {
        for (n, q) in b.nesneler.enumerated() {
            let X = q.x - kx, Y = zy - q.y; guard X > -90, X < EKRAN_G + 90, Y > -20, Y < EKRAN_Y + 230 else { continue }
            switch q.tur {
            case .kapi: l.append(.gorsel("kapi_\(kapali(q) ? 4 : kare / 8 % 4)", X, Y, ters: q.yon < 0))
            case .sunak: l.append(.gorsel("sunak_\(kare / 9 % 4)", X, Y))
            case .sandik: l.append(.gorsel("sandik_\(q.durum == 0 ? 0 : (q.durum == 1 && q.kare < 8 ? 1 : 2))", X, Y))
            case .kisayol: let k = q.durum == 0 ? 0 : (q.durum == 1 ? min(3, q.kare / 7) : 3); if k < 3 { l.append(.gorsel("gecit_\(k)", X, Y, ters: q.yon < 0)) } else { l.append(.gorsel("gecit_3", X, Y, ters: q.yon < 0)) }
            case .fener: l.append(.gorsel(q.durum == 0 ? "fener_\(kare / 8 % 2)" : "fener_2", X, Y))
            case .hac: l.append(.gorsel("hac_\(q.durum == 0 ? 0 : 1)", X, Y))
            case .mesale: l.append(.gorsel("mesale_\((kare / 6 + q.x) % 4)", X, Y))
            case .yazi: if q.y > 0 { l.append(.gorsel("tabela_0", X, Y)) }
            case .alev:
                l.append(.gorsel("alevagzi_0", X, Y)); let f = (kare + q.faz) % q.sure
                if f < 26 { if f % 8 < 4 { l.append(.kutu(X - 4, Y - 6 - f / 6, 8, 2, 0xffc850, saydam: 70)) } } else if f < 74 { l.append(.gorsel("korsutun_\(f < 30 ? 0 : 1 + f / 3 % 3)", X, Y)) }
            case .balta:
                let (bx, by) = baltaYeri(q), ux = bx - kx, uy = zy - by; for i in 0..<max(1, q.h / 12) { let t = i * 12; l.append(.gorsel("baltazincir_0", X + (ux - X) * t / q.h, Y + (uy - Y) * t / q.h)) }
                l.append(.gorsel("balta_\(sinirla((bx - q.x) * 5 / max(1, q.h) + 2, 0, 4))", ux, uy))
            case .sarkit: if q.durum < 2 { l.append(.gorsel("sarkit_0", X + (q.durum == 1 && q.kare <= 22 ? kare % 4 / 2 : 0), Y + piksel(q.deger))) }
            case .kul: l.append(.gorsel("kulyigin_\(kare / 9 % 4)", X, Y))
            case .kirik: if q.durum == 0 { for y in 0..<q.h { for x in 0..<q.g { l.append(.gorsel("kirikduvar_\(min(2, q.deger))", (q.sure + x) * KARO - kx, zy - (q.faz + y + 1) * KARO)) } } }
            }
            if b.yakin == n { let u = Y - (q.tur == .sunak || q.tur == .kapi ? 70 : 46) - (kare / 14 % 2); l.append(.gorsel("kullan_0", X, u)) }
        }
        // kilitli alan: iki yanda ruh perdesi
        if let a = arena { for (x, y) in [(a.x0, -1), (a.x1, 1)] { let X = x - kx; if X > -30, X < EKRAN_G + 30 { for i in 0..<9 { l.append(.gorsel("perde_\((kare / 6 + i) % 4)", X, zy - a.y0 - i * 32, ters: y > 0, saydam: 85 - i * 8)) } } } }
        if ruzgarVar != 0 { let y = isaretli(ruzgarVar); for i in 0..<14 { let h = 5 + i % 4, t = (kare * h + i * 97) % 560, X = (y > 0 ? t : 560 - t) - 60; l.append(.kutu(X, (i * 53 + kare / 9) % 210, 14 + i % 5 * 5, 1, 0xd8e0f0, saydam: 26)) } }
    }
    func alanCiz(_ a: Alan, _ l: inout [Cizim], _ X: Int, _ Y: Int) {
        let s = min(100, a.omur * 3)
        switch a.tur {
        case .iz: l.append(.kutu(X - a.yar, Y - 1, a.yar * 2, 2, 0x9060c8, saydam: s * 7 / 10)); l.append(.kutu(X - a.yar + (kare / 3 + a.x) % (a.yar * 2), Y - 4 - kare % 3, 2, 3, 0xc494f0, saydam: s))
        case .kan: l.append(.kutu(X - a.yar, Y, a.yar * 2, 2, 0x7a3f8c, saydam: s * 8 / 10)); l.append(.kutu(X - a.yar + 5, Y - 1, a.yar * 2 - 12, 1, 0xc494f0, saydam: s * 7 / 10))
        case .kor: for i in 0..<2 { l.append(.gorsel("alev_\((kare / 5 + i * 2) % 4)", X - 6 + i * 12, Y - 5, saydam: s)) }
        }
    }
    /// Düşecek ya da çıkacak şeyin yerdeki izi: şekil + daralan çizgi
    func mermiYerIsareti(_ l: inout [Cizim], _ ex: (Int) -> Int, _ ey: (Int) -> Int) {
        for m in mermiler {
            let v = m.v
            if m.tur == .yerOku, m.omur >= Mermi.yerEtkin {
                let k = Mermi.yerGecikme + Mermi.yerEtkin - m.omur, w = Mermi.yerGenis, X = ex(m.x), Y = ey(m.y)
                l.append(.kutu(X - w, Y + 3, w * 2, 2, 0x9060c8, saydam: 80)); let iç = w * k / Mermi.yerGecikme; l.append(.kutu(X - iç, Y + 3, iç * 2, 2, 0xf0d8ff))
                l.append(.gorsel("isaret_zipla_\(k / 4 % 2 + 1)", X, Y - 14))
            } else if m.bekle > 0, v.iz, !m.bizim {
                let yer = v.etkin > 0 ? m.y : zeminAl(m.x, m.y, px(3)), w = v.kutu.x1 + 3, X = ex(m.x), Y = ey(yer), top = max(1, v.bekle), iç = w * max(0, top - m.bekle) / top
                l.append(.kutu(X - w, Y + 1, w * 2, 2, v.isaret == .kac ? 0xe88828 : 0x9060c8, saydam: 80)); l.append(.kutu(X - iç, Y + 1, iç * 2, 2, v.isaret == .kac ? 0xfff0b0 : 0xf0d8ff))
                if v.isaret != .karsila { l.append(.gorsel("isaret_\(v.isaret.rawValue)_\(m.bekle < 9 && m.bekle / 2 % 2 == 0 ? 2 : 1)", X, Y - 14)) }
            }
        }
    }
    func mermiCiz(_ l: inout [Cizim], _ ex: (Int) -> Int, _ ey: (Int) -> Int) {
        for m in mermiler where m.tur != .yerOku {
            let v = m.v, X = ex(m.x), Y = ey(m.y); guard X > -60, X < EKRAN_G + 60 else { continue }
            if m.bekle > 0 { if v.etkin == 0, !m.bizim || m.tur != .yagmur { l.append(.gorsel("\(v.gorsel)_0", X + (m.bekle < 8 ? kare % 2 : 0), Y, saydam: min(100, 30 + (v.bekle - min(v.bekle, m.bekle)) * 4))) }; continue }
            if m.tur == .ok { l.append(.gorsel(m.bizim ? "ok_geri_0" : "ok_0", X, Y, ters: m.yon < 0)); if m.bizim { l.append(.kutu(X - m.yon * 34, Y, 22, 1, 0x58e0e0)) }; continue }
            let f = v.etkin > 0 ? min(v.kareSay - 1, m.vx / max(1, v.kareSure)) : m.kare / v.kareSure % v.kareSay
            var c = Cizim.gorsel("\(v.gorsel)_\(f)", X, Y, ters: m.yon < 0); if m.bizim && m.sahip != 0 { c = c.tonla(0x60f0e8, 80) }
            if v.etkin > 0 && m.vx > v.etkin { c.saydam = 50 }
            l.append(c)
            if m.tur == .okB || m.tur == .okAgir || m.tur == .delici || m.tur == .zipkin { let en = m.tur == .okB ? 16 : 30, dx = m.vx == 0 ? 1 : abs(m.vx), s = m.vy * en / dx; l.append(.kutu(m.yon > 0 ? X - 10 - en : X + 10, Y + s / 2, en, 1, m.crit ? 0xfff0b0 : 0x58e0e0, saydam: 60)) }
        }
    }
    /// Düşmanın üstündekiler: işaret, sersem yıldızı, can ve denge
    func ustCiz(_ q: Dusman, _ l: inout [Cizim], _ X: Int, _ ust: Int) {
        if q.uyandi > 0 { Yazi.yaz("!", X, ust - 20 - max(0, q.uyandi - 34), ton: "k", orta: true, &l) }
        if q.hal == .saldiri {
            let k = q.kare
            for (n, t) in q.s.temaslar.enumerated() {
                let bas = n == 0 ? 0 : q.s.temaslar[n - 1] + q.s.etkin
                if k >= bas && k < t { let kal = t - k; l.append(.gorsel("isaret_\(q.s.isaretAl(k).rawValue)_\(n == 0 && k < 4 ? 0 : (kal < 8 && kal / 2 % 2 == 0 ? 2 : 1))", X, ust - 22)); break }
            }
        }
        if q.hal == .sersem { let g = q.v.boss ? 24 : 15; for i in 0..<3 { let f = (kare * 2 + i * 40) % 120, a = f < 60 ? f : 120 - f; l.append(.kutu(X - g + a * g / 30, ust - 8 + (f < 60 ? 2 : -1), 3, 3, 0xffc850)); l.append(.kutu(X - g + 1 + a * g / 30, ust - 7 + (f < 60 ? 2 : -1), 1, 1, 0xfff0b0)) }; if o.yerde && abs(q.x - o.x) < px(DusmanVeri.infazMenzil + (q.v.boss ? 24 : 0)) && kare / 6 % 2 == 0 { l.append(.gorsel("parilti_1", X, ust - 24)) } }
        if q.gorunCubuk > 0 && q.tur != .kukla && !q.v.boss {
            let g = 26, y = ust - 9; l.append(.kutu(X - g / 2 - 1, y - 1, g + 2, 7, 0x0d0b18)); l.append(.kutu(X - g / 2, y, g * max(0, q.gecikenCan) / q.enCok, 3, 0xf7f0dc)); l.append(.kutu(X - g / 2, y, max(1, g * max(0, q.can) / q.enCok), 3, 0xc494f0))
            l.append(.kutu(X - g / 2, y + 4, g * min(q.v.dengeEnCok, q.denge) / q.v.dengeEnCok, 1, 0xffc850))
        }
        if q.gorunCubuk > 0 || q.v.boss { var x = X - 13; for k in 0..<4 { if q.durum[k] > 0 { l.append(.gorsel("durum_\(k)", x + 4, ust - 16)); x += 9 } else if q.birikim[k] > 0 && !q.v.boss { l.append(.kutu(x, ust - 13, 7, 1, 0x3b3560)); l.append(.kutu(x, ust - 13, max(1, 7 * min(100, q.birikim[k]) / 100), 1, Oz(rawValue: k)!.renk)); x += 9 } } }
    }
    /// Deneme kipi: gövde, vuruş kutusu, duraksama
    func kutuCiz(_ l: inout [Cizim], _ ex: (Int) -> Int, _ ey: (Int) -> Int) {
        func c(_ k: Kutu, _ r: UInt32) { let a = ex(px(k.x0)), b = ey(px(k.y1)), g = k.x1 - k.x0, h = k.y1 - k.y0; for (x, y, w, z) in [(a, b, g, 1), (a, b + h, g, 1), (a, b, 1, h), (a + g, b, 1, h)] { l.append(.kutu(x, y, w, z, r)) } }
        c(o.govde, 0x58e0e0)
        for q in d where q.canli { c(q.govdeK, 0xc494f0); if q.hal == .saldiri, q.s.etkinMi(q.kare) { c(q.s.kutu.tasi(piksel(q.x), piksel(q.y), q.yon), 0xff8040) } }
        for m in mermiler where m.bekle == 0 { c(m.v.kutu.tasi(piksel(m.x), piksel(m.y), m.yon), m.bizim ? 0xffc850 : 0xff8040) }
        if o.hal == .hareket, o.kare > o.h.hazirlik - 1, o.kare <= o.h.hazirlik + o.h.etkin { c(o.h.kutu.tasi(piksel(o.x), piksel(o.y), o.yon), 0xffc850) }
    }
}
