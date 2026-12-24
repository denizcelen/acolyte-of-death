// Dünyanın çizim listesi: arkadan öne. Kural içermez, yalnız durumu gösterir.
extension Dunya {
    /// Hareketin yaşına göre görsel sırası
    static func sira(_ tut: [Int], _ k: Int) -> Int { var t = 0; for (i, n) in tut.enumerated() { t += n; if k < t { return i } }; return tut.count - 1 }
    func oyuncuGorsel() -> String {
        let k = o.kare
        switch o.hal {
        case .yer:
            if o.konma > 0 && o.gx == 0 { return "oyuncu_kon_\(o.konma > 3 ? 0 : 1)" }
            return abs(o.vx) > 160 ? "oyuncu_kos_\(o.kosuKare * abs(o.vx) / 610 / 4 % 8)" : "oyuncu_bekle_\(k / 9 % 6)"
        case .hava: return "oyuncu_zipla_\(o.vy > 500 ? 0 : (o.vy > -500 ? 1 : 2))"
        case .kacin: return "oyuncu_kacin_\(k < 3 ? 0 : (k < 11 ? 1 : (k < 17 ? 2 : 3)))"
        case .karsila: return o.karsilaAni > 0 ? "oyuncu_karsila_2" : "oyuncu_karsila_\(k < 2 ? 0 : 1)"
        case .siper: return "oyuncu_siper_\(k < 8 && o.vx != 0 ? 1 : 0)"
        case .yarali: return "oyuncu_vuruldu_\(k < 12 ? 0 : 1)"
        case .sersem: return "oyuncu_sersem_\(k / 10 % 2)"
        case .iksir: return "oyuncu_iksir_\(k < 14 ? 0 : 1)"
        case .olu: return "oyuncu_olum_\(min(5, k / 6))"
        case .hareket:
            if o.ad == .cakma && o.y > 0 && k >= o.h.hazirlik { return "oyuncu_cakma_\(2 + kare / 3 % 2)" }
            return "oyuncu_\(o.h.gorsel)_\(Dunya.sira(o.h.tut, max(0, k - 1)))"      // kare adımda ilerledi; temas pozu temas karesinde görünür
        }
    }
    func dusmanGorsel(_ q: Dusman) -> String {
        let g = q.v.gorsel, k = q.kare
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
        case .sicra: return "\(g)_sicra_\(q.y > 0 ? 1 : (k < 6 ? 0 : 2))"
        case .olu:
            if q.y > 0 { return "\(g)_havada_\(q.vy > 0 ? 0 : 1)" }
            return "\(g)_\(q.infazla ? "cokus" : "olum")_\(min(3, k / 6))"
        }
    }

    /// Verilen ekran çemberinin altında canlı biri var mı (düğmeler buna göre solar).
    func ekranda(_ x: Int, _ y: Int, _ r: Int) -> Bool {
        func var_(_ ax: Int, _ ay: Int) -> Bool { let e = piksel(ax - kamX), t = Dunya.zeminY - piksel(ay); return abs(e - x) < r + 16 && t + r - 8 > y && t - 62 - r < y }
        return var_(o.x, o.y) || d.contains { $0.canli && var_($0.x, $0.y) }
    }

    func ciz(_ l: inout [Cizim], kutular: Bool = false) {
        let (sx, sy) = sarsKayma, kx = piksel(kamX) - sx, ky = sy, zy = Dunya.zeminY + ky
        func ex(_ x: Int) -> Int { piksel(x) - kx }
        func ey(_ y: Int) -> Int { zy - piksel(y) }
        // arka plan
        l.append(.gorsel("bolge1_gok", 0, 0))
        for (ad, bol, en, y) in [("uzak", 6, 640, -8), ("orta", 3, 640, -4), ("yakin", 2, 800, -1)] {
            var x = -(piksel(kamX) / bol + (bol == 2 ? 120 : 60)) % en; while x < EKRAN_G { if x + en > 0 { l.append(.gorsel("bolge1_\(ad)", x + (bol == 2 ? sx : 0), y + (bol == 2 ? ky : 0))) }; x += en }
        }
        var x = (-kx % 384) - 384; while x < EKRAN_G { if x + 384 > 0 { l.append(.gorsel("bolge1_zemin", x, zy - 6)) }; x += 384 }
        // oda kenarı: taş direk
        for (kenar, y) in [(0, -1), (genislik, 1)] { let e = kenar - kx; if e > -20 && e < EKRAN_G + 20 { let a = y < 0 ? e - 14 : e; l.append(.kutu(a, zy - 96, 14, 98, 0x3b3560)); l.append(.kutu(a + (y < 0 ? 11 : 0), zy - 96, 3, 98, 0x5a5284)); l.append(.kutu(a - 3, zy - 102, 20, 7, 0x5a5284)); l.append(.kutu(a - 3, zy - 102, 20, 1, 0x8a80b0)) } }
        // gölgeler
        func golgeCiz(_ x: Int, _ y: Int, _ g: Int) { let g = max(6, g - piksel(y) / 6); l.append(.kutu(ex(x) - g / 2, zy, g, 2, 0x0d0b18, saydam: 55)); l.append(.kutu(ex(x) - g / 2 + 2, zy + 2, g - 4, 1, 0x0d0b18, saydam: 55)) }
        for q in d where q.hal != .dogus { golgeCiz(q.x, q.y, 26) }
        golgeCiz(o.x, o.y, 24)
        for m in mermiler where m.tur == .yerOku && m.omur >= Mermi.yerEtkin {      // düşecek yer: şekil + daralan çizgi
            let k = Mermi.yerGecikme + Mermi.yerEtkin - m.omur, w = Mermi.yerGenis
            l.append(.kutu(ex(m.x) - w, zy + 3, w * 2, 2, 0x9060c8, saydam: 80)); let iç = w * k / Mermi.yerGecikme; l.append(.kutu(ex(m.x) - iç, zy + 3, iç * 2, 2, 0xf0d8ff))
            l.append(.gorsel("isaret_zipla_\(k / 4 % 2 + 1)", ex(m.x), zy - 14))
        }
        for g in golgeler { l.append(.gorsel(g.gorsel, ex(g.x), ey(g.y), ters: g.yon < 0, saydam: max(8, 42 - g.kare * 3))) }
        // düşmanlar: saldıran en önde
        for q in d.sorted(by: { ($0.saldiriyor ? 1 : 0, $0.no) < ($1.saldiriyor ? 1 : 0, $1.no) }) {
            if q.hal == .olu && q.kare > 40 && q.kare % 4 < 2 { continue }
            let t = q.donma > 0 && q.hal != .saldiri ? (kare % 2 == 0 ? 1 : -1) : 0        // duraksamada yalnız vurulan titrer
            l.append(.gorsel(dusmanGorsel(q), ex(q.x) + t, ey(q.y), ters: q.yon < 0, parla: q.parla > 0))
        }
        for m in mermiler where m.tur == .ok { l.append(.gorsel(m.bizim ? "ok_geri_0" : "ok_0", ex(m.x), ey(m.y), ters: m.yon < 0)); if m.bizim { l.append(.kutu(ex(m.x) - m.yon * 34 - (m.yon < 0 ? 0 : 0), ey(m.y), 22, 1, 0x58e0e0)) } }
        // oyuncu ve silah izi
        let yanip = o.dokunulmaz > 0 && o.karsilaAni == 0 && o.hal != .karsila && o.hal != .yarali && kare % 6 < 2
        l.append(.gorsel(oyuncuGorsel(), ex(o.x), ey(o.y), ters: o.yon < 0, parla: o.parla > 0, saydam: yanip ? 45 : 100))
        if let i = iz { l.append(.gorsel("iz_\(i.ad)_\([0, 0, 1, 1, 2, 3, 4, 4][min(7, i.kare)])", ex(i.x), ey(i.y), ters: i.yon < 0)) }
        if o.hal == .hareket && o.ad == .cakma && o.cakmaDus { l.append(.gorsel("iz_cakma_\(kare / 2 % 2)", ex(o.x), ey(o.y) + 4, ters: o.yon < 0)) }
        if o.hal == .hareket && o.ad == .hafif2 && o.parlamaSayac >= OyuncuVeri.parlamaBasla && o.parlamaSayac < OyuncuVeri.parlamaBasla + 10 { l.append(.gorsel("parilti_\(min(4, (o.parlamaSayac - 3) / 2))", ex(o.x) + o.yon * 14, ey(o.y) - 64)) }
        if o.critHazir > 0 && kare % 8 < 4 { l.append(.gorsel("parilti_\(kare / 8 % 2)", ex(o.x) + o.yon * 10, ey(o.y) - 50)) }
        for e in efektler { l.append(.gorsel("\(e.ad)_\(min(e.son - 1, e.kare / e.tut))", ex(e.x), ey(e.y), ters: e.yon < 0)) }
        for p in parcalar { let b = p.omur < 6 ? 1 : p.boy; l.append(.kutu(ex(p.x), ey(p.y) - b, b, b, p.renk)) }
        // işaret, sersem, can
        for q in d where q.canli && q.tur != .kukla || q.tur == .kukla && q.gorunCubuk > 0 {
            let X = ex(q.x), ust = ey(q.y) - q.v.govde.y1
            if q.hal == .saldiri && q.kare < q.s.hazirlik { let kal = q.s.hazirlik - q.kare; l.append(.gorsel("isaret_\(q.s.isaret.rawValue)_\(q.kare < 4 ? 0 : (kal < 8 && kal / 2 % 2 == 0 ? 2 : 1))", X, ust - 22)) }
            if q.hal == .saldiri, let b = q.s.ikinci, q.kare >= q.s.hazirlik + q.s.etkin, q.kare < b { l.append(.gorsel("isaret_\(q.s.isaret.rawValue)_\((b - q.kare) < 8 && (b - q.kare) / 2 % 2 == 0 ? 2 : 1)", X, ust - 22)) }
            if q.hal == .sersem { for i in 0..<3 { let f = (kare * 2 + i * 40) % 120, a = f < 60 ? f : 120 - f; l.append(.kutu(X - 15 + a / 2, ust - 8 + (f < 60 ? 2 : -1), 3, 3, 0xffc850)); l.append(.kutu(X - 14 + a / 2, ust - 7 + (f < 60 ? 2 : -1), 1, 1, 0xfff0b0)) }; if o.yerde && abs(q.x - o.x) < px(DusmanVeri.infazMenzil) && kare / 6 % 2 == 0 { l.append(.gorsel("parilti_1", X, ust - 24)) } }
            if q.gorunCubuk > 0 && q.tur != .kukla {
                let g = 26, y = ust - 9; l.append(.kutu(X - g / 2 - 1, y - 1, g + 2, 7, 0x0d0b18)); l.append(.kutu(X - g / 2, y, g * q.gecikenCan / q.enCok, 3, 0xf7f0dc)); l.append(.kutu(X - g / 2, y, max(1, g * q.can / q.enCok), 3, 0xc494f0))
                l.append(.kutu(X - g / 2, y + 4, g * min(100, q.denge) / 100, 1, 0xffc850))
            }
        }
        for s in sayilar { let y = ey(s.y) - (s.kare < 6 ? s.kare * 2 : 12 + (s.kare - 6) / 4); if s.crit { l.append(.gorsel("parilti_\(s.kare < 5 ? 1 : 0)", ex(s.x) - Yazi.en("\(s.deger)") / 2 - 7, y + 7)) }; Yazi.yaz("\(s.deger)\(s.crit ? "!" : "")", ex(s.x), y - (s.crit ? 3 : 0), ton: s.crit ? "k" : "a", orta: true, &l) }
        x = -(kx * 5 / 4) % 700; while x < EKRAN_G { l.append(.gorsel("bolge1_on", x, 212)); x += 700 }
        if kutular { kutuCiz(&l, ex, ey) }
    }
    /// Deneme kipi: gövde, vuruş kutusu, duraksama
    func kutuCiz(_ l: inout [Cizim], _ ex: (Int) -> Int, _ ey: (Int) -> Int) {
        func c(_ k: Kutu, _ r: UInt32) { let a = ex(px(k.x0)), b = ey(px(k.y1)), g = k.x1 - k.x0, h = k.y1 - k.y0; for (x, y, w, z) in [(a, b, g, 1), (a, b + h, g, 1), (a, b, 1, h), (a + g, b, 1, h)] { l.append(.kutu(x, y, w, z, r)) } }
        c(o.govde, 0x58e0e0)
        for q in d where q.canli { c(q.govdeK, 0xc494f0); if q.hal == .saldiri, q.s.etkinMi(q.kare) { c(q.s.kutu.tasi(piksel(q.x), piksel(q.y), q.yon), 0xff8040) } }
        if o.hal == .hareket, o.kare > o.h.hazirlik - 1, o.kare <= o.h.hazirlik + o.h.etkin { c(o.h.kutu.tasi(piksel(o.x), piksel(o.y), o.yon), 0xffc850) }
    }
}
