// Dünyanın çizim listesi: arkadan öne. Kural içermez, yalnız durumu gösterir.
/// Bölge havası: arka plan öneki, karanlık, meşale ışığı, sis; gök ışığı: ay ya da ufuk, ekrandaki yeri ve rengi
struct Tema { var on: String, karanlik: Int, isik: UInt32, parca: String, adim: String, sis: UInt32, sisGuc: Int, ay: (x: Int, y: Int, renk: UInt32)?, ort: UInt32, pus: UInt32, pusGuc: Int      // pus: arka planla oyun katmanı arasındaki hava
    static let hepsi: [String: Tema] = [
        "mezarlik": Tema(on: "mezarlik", karanlik: 34, isik: 0xffb060, parca: "kul", adim: "adim", sis: 0x9a90d8, sisGuc: 30, ay: (306, 60, 0xc8c0f0), ort: 0xd8d0ff, pus: 0x5a5090, pusGuc: 20),
        "mahzen": Tema(on: "mahzen", karanlik: 62, isik: 0xffa050, parca: "toz", adim: "adim_tas", sis: 0xc07878, sisGuc: 14, ay: nil, ort: 0xffd8d0, pus: 0x4a2838, pusGuc: 12),
        "ocak": Tema(on: "ocak", karanlik: 48, isik: 0xff7a30, parca: "kor", adim: "adim_tas", sis: 0xff8038, sisGuc: 20, ay: (222, 260, 0xff8a3c), ort: 0xffd0a8, pus: 0x8a3c20, pusGuc: 28),
        "avlu": Tema(on: "avlu", karanlik: 30, isik: 0xffb878, parca: "kar", adim: "adim_kar", sis: 0xc8e0ff, sisGuc: 34, ay: (322, 66, 0xd8ecff), ort: 0xd4e6ff, pus: 0x5878a8, pusGuc: 18),
        "manastir": Tema(on: "manastir", karanlik: 58, isik: 0xffb468, parca: "damla", adim: "adim_su", sis: 0x70d0b8, sisGuc: 26, ay: nil, ort: 0xc8f4e4, pus: 0x1e5a54, pusGuc: 14),
        "ucurum": Tema(on: "ucurum", karanlik: 30, isik: 0xffc080, parca: "yaprak", adim: "adim_tahta", sis: 0xf0a878, sisGuc: 24, ay: (222, 190, 0xffb880), ort: 0xffe0d0, pus: 0x7a4a70, pusGuc: 32),
        "saray": Tema(on: "saray", karanlik: 46, isik: 0xffd080, parca: "toz", adim: "adim_tas", sis: 0xb088c8, sisGuc: 14, ay: nil, ort: 0xffe4e0, pus: 0x502c4c, pusGuc: 14),
    ]
}
/// Bir ışık kaynağı, ekran biriminde. boy: 0 küçük, 1 orta, 2 büyük
struct IsikYeri { var x: Int, y: Int, boy: Int, guc: Int, renk: UInt32, etki = false      // etki: vuruşun bir anlık ışığı
    static let yaricap = [26, 58, 100]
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
        case .tutulu: return "\(on)_vuruldu_\(k / 9 % 2)"
        case .dinlen: return "\(on)_dinlen_\(k < 10 ? 0 : 1)"
        case .hareket:
            if o.h.dalis && o.y > o.zem && k >= o.h.hazirlik { return "\(on)_cakma_\(2 + kare / 3 % 2)" }
            return Dunya.hareketGorsel(o.silah, o.h, k)
        }
    }
    func dusmanGorsel(_ q: Dusman) -> String {
        if q.v.boss { if let a = bossGorsel(q) { return a } } else if let a = imzaGorsel(q) { return a }
        let v = q.v, g = v.boss ? bossOn(q) : (q.im.silahsiz ? "ors_s" : v.gorsel), k = q.kare
        if q.tur == .kukla {
            guard q.salinim > 40, q.hal == .vuruldu || q.hal == .dolan else { return "kukla_bekle_0" }
            let yas = q.donma > 0 ? 0 : 90 - q.salinim + (q.hal == .vuruldu ? q.kare : q.sersemSure)
            return yas > 34 ? "kukla_bekle_0" : "kukla_\(["vyukari", "vorta", "vasagi"][q.poz.rawValue])_\(yas < 8 ? 0 : (yas < 18 ? 1 : 2))"
        }
        switch q.hal {
        case .dogus: return "\(g)_cokus_\(max(0, 3 - k / 9))"
        case .dolan, .yaklas: return q.yururken ? "\(g)_yuru_\(((q.yuruKare / 6) % 6 + 6) % 6)" : "\(g)_bekle_\((k + q.no * 13) / 11 % 4)"
        case .saldiri: return q.im.silahsiz && q.s.gorsel == "tepme" ? "ors_s" + q.s.kareAdi(v, k).dropFirst(3) : q.s.kareAdi(v, k)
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
            huzmeCiz(&l, kx, zy)
            nesneCiz(b, &l, ex, ey, kx, zy)
        } else {
            var x = (-kx % 384) - 384; while x < EKRAN_G { if x + 384 > 0 { l.append(.gorsel("bolge1_zemin", x, zy - 6)) }; x += 384 }
            // oda kenarı: taş direk
            for (kenar, y) in [(0, -1), (genislik, 1)] { let e = kenar - kx; if e > -20 && e < EKRAN_G + 20 { let a = y < 0 ? e - 14 : e; l.append(.kutu(a, zy - 96, 14, 98, 0x3b3560)); l.append(.kutu(a + (y < 0 ? 11 : 0), zy - 96, 3, 98, 0x5a5284)); l.append(.kutu(a - 3, zy - 102, 20, 7, 0x5a5284)); l.append(.kutu(a - 3, zy - 102, 20, 1, 0x8a80b0)) } }
        }
        bossArka(&l, ex, ey)
        // gölgeler
        let isiklar = isikTopla(ex, ey, tm)
        zeminIsik(&l, isiklar, kx, zy); havaCiz(&l, isiklar, kx, zy, on: false)
        // gölge ışığın tersine uzar, yükseldikçe daralır
        func golgeCiz(_ x: Int, _ y: Int, _ zem: Int, _ g: Int) {
            guard y - zem < px(150), y >= zem - px(4) else { return }
            let h = piksel(y - zem), g = max(6, g - h / 6), Y = ey(zem), X = ex(x), k = (Dunya.isikVuran(X, Y - 24, isiklar, tm)?.kay ?? 0) * g / 24, s = max(20, 55 - h / 3)
            l.append(.kutu(X - g / 2 + min(0, k * 2), Y, g + abs(k) * 2, 1, 0x0d0b18, saydam: s / 2)); l.append(.kutu(X - g / 2 + min(0, k), Y, g + abs(k), 2, 0x0d0b18, saydam: s)); l.append(.kutu(X - g / 2 + 2 + min(0, k), Y + 2, g - 4 + abs(k), 1, 0x0d0b18, saydam: s))
        }
        /// Kişi: arkasında ışığın geldiği yanda bir piksel kenar ışığı, üstünde bölgenin havası
        func kisi(_ c: Cizim, _ boy: Int, hava: Bool = true) {
            if !c.parla, c.saydam == 100, let v = Dunya.isikVuran(c.x, c.y - boy / 2, isiklar, tm) { var k = Cizim.gorsel(c.ad, c.x + v.dx, c.y + v.dy, ters: c.ters, saydam: v.guc); k.siluet = true; k.ton = v.renk; l.append(k)
                if let u = Dunya.karsiIsik(c.x, c.y - boy / 2, v.dx, isiklar, tm) { var k = Cizim.gorsel(c.ad, c.x - v.dx, c.y, ters: c.ters, saydam: u.guc); k.siluet = true; k.ton = u.renk; l.append(k) } }      // öbür yanda ikinci, sönük ışık
            l.append(hava && c.tonGuc == 0 && !c.parla && bolum != nil ? c.tonla(tm.ort, 45) : c)
        }
        for q in d where q.hal != .dogus && !q.gorunmez && !q.bh.sak && !q.im.dalgic && q.im.kopya == 0 && gor(q.x, q.y) { golgeCiz(q.x, q.y, q.zem, max(16, q.v.govde.x1 * 2 + 8)) }
        golgeCiz(o.x, o.y, o.zem, 24)
        for a in alanlar where gor(a.x, a.y) { alanCiz(a, &l, ex(a.x), ey(a.y)) }
        mermiYerIsareti(&l, ex, ey); imzaArka(&l, ex, ey)
        for g in golgeler { l.append(.gorsel(g.gorsel, ex(g.x), ey(g.y), ters: g.yon < 0, saydam: max(8, 42 - g.kare * 3)).tonla(0x9a80ff, 60)) }
        for p in patlamalar { if let g = p.golge { l.append(.gorsel(g, ex(p.x), ey(p.y) + 22, ters: p.yon < 0, saydam: 40 + p.kare % 6 * 4).tonla(0x9a80ff, 80)) }; if p.tas { l.append(.gorsel("mezartasi_0", ex(p.x), ey(p.y) + 14, parla: p.bekle < 24 && p.bekle / 3 % 2 == 0)) } }
        for y in yankilar where y.bekle == 0 { let h = SilahVeri.tablo[y.silah.rawValue][y.ad.rawValue]; l.append(.gorsel(Dunya.hareketGorsel(y.silah, h, y.kare), ex(y.x), ey(y.y), ters: y.yon < 0, saydam: 58).tonla(0x60e8e8, 85)); if h.kutu.x1 > 0, let g = Dunya.izGorsel(izAdi(y.silah, h), y.kare - h.hazirlik) { l.append(.gorsel(g, ex(y.x), ey(y.y), ters: y.yon < 0, saydam: 60).tonla(0x60e8e8, 60)) } }
        // koruyandan koruduklarına akan ışık
        for p in d where p.huy == .koruyan && p.canli { for q in d where q.canli && q.no != p.no && koruyan(q)?.no == p.no {
            let ux = piksel(q.x - p.x), uy = piksel(q.y - p.y), n = max(3, (abs(ux) + abs(uy)) / 5), bas = kare / 2 % (n + 6)
            for j in 0...n { let kavis = (n * n / 4 - (j - n / 2) * (j - n / 2)) * 26 / max(1, n * n), X = ex(p.x) + ux * j / n, Y = ey(p.y) - 30 - uy * j / n - kavis, on = abs(j - bas) < 2; l.append(.kutu(on ? X - 1 : X, on ? Y - 1 : Y, on ? 4 : 2, on ? 4 : 2, on ? 0xfff6d0 : SeckinHuy.koruyan.renk, saydam: on ? 100 : 70)) }
        } }
        // düşmanlar: saldıran en önde
        for q in d.sorted(by: { ($0.saldiriyor ? 1 : 0, $0.no) < ($1.saldiriyor ? 1 : 0, $1.no) }) where gor(q.x, q.y, 110) && !q.gorunmez && !q.bh.sak && !q.im.dalgic {
            if q.hal == .olu && q.kare > (q.v.boss ? 110 : 40) && q.kare % 4 < 2 { continue }
            let t = q.donma > 0 && q.hal != .saldiri || q.irkil > 0 ? (kare % 2 == 0 ? 1 : -1) : 0        // duraksamada yalnız vurulan titrer
            var c = Cizim.gorsel(dusmanGorsel(q), ex(q.x) + t, ey(q.y), ters: q.yon < 0, parla: q.parla > 0)
            let kor = q.huy == nil && q.canli && koruyan(q) != nil; if let h = kor ? .koruyan : q.huy, q.canli, !(q.uyku && q.tur == .yalan) { for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] { var k = Cizim.gorsel(c.ad, c.x + dx, c.y + dy, ters: c.ters, saydam: (kor ? 34 : 62) + kare / 7 % 4 * 9); k.siluet = true; k.ton = h.renk; l.append(k) } }      // seçkinin ve korunanın çevresi parlar
            if q.durum[1] > 0 { c = c.tonla(0x8cc0ff, 75) } else if q.durum[0] > 0 { c = c.tonla(0xffa060, 30 + kare / 5 % 3 * 12) } else if q.durum[2] > 0 { c = c.tonla(0xe090e0, 32) } else if q.durum[3] > 0 { c = c.tonla(0xffe08c, 40) } else if q.hal == .kukre { c = c.tonla(0xffc080, 40) } else if q.v.boss { c = bossTon(q, c) } else { c = imzaTon(q, c) }
            kisi(c, q.govde.y1); if q.canli { isaretlerCiz(q, &l, ex(q.x), ey(q.y)) }; savurusCiz(q, &l, ex(q.x), ey(q.y)); bossEtki(q, &l, ex(q.x), ey(q.y))
            if q.koruma > 0 { l.append(.gorsel("kalkanruh_\(kare / 6 % 3)", ex(q.x), ey(q.y) - q.v.govde.y1 / 2, saydam: 45 + q.koruma * 12)) }
            if q.hal == .saldiri, q.s.ozel == .bekle, q.kare < q.s.hazirlik, q.kare > 8 { let y = ey(q.y) - 30, X = ex(q.x) + q.yon * 14, en = 300; l.append(.kutu(q.yon > 0 ? X : X - en, y, en, 1, 0xffc850, saydam: q.s.hazirlik - q.kare < 10 ? 90 : 35)) }      // nişan çizgisi
        }
        mermiCiz(&l, ex, ey); hayaletCiz(&l, ex, ey); yoldasCiz(&l, ex, ey)
        // oyuncu ve silah izi
        let yanip = o.dokunulmaz > 0 && o.karsilaAni == 0 && o.hal != .karsila && o.hal != .yarali && kare % 6 < 2, oy = ey(o.y - o.kayY)
        var oc = Cizim.gorsel(oyuncuGorsel(), ex(o.x), oy, ters: o.yon < 0, parla: o.parla > 0, saydam: yanip ? 45 : 100); if o.yavas > 0 { oc = oc.tonla(0x9cc8ff, 55) }
        kisi(oc, 50, hava: false)
        if o.kalkan { l.append(.gorsel("kalkanruh_\(kare / 6 % 3)", ex(o.x), oy - 24, saydam: 55).tonla(0xf7e8c0, 80)) }
        if let i = iz, let g = Dunya.izGorsel(i.ad, i.kare) { var c = Cizim.gorsel(g, ex(i.x), i.bagli ? oy : ey(i.y), ters: i.yon < 0); l.append(c); c.ekle = true; c.saydam = IsikHavasi.izParlama; l.append(c) }      // iz kendi ışığıyla parlar
        if o.hal == .hareket && o.h.dalis && o.cakmaDus { l.append(.gorsel("iz_\(o.silah == .tirpan ? "" : o.silah.on + "_")cakma_\(kare / 2 % 2)", ex(o.x), oy + 4, ters: o.yon < 0)) }
        if o.hal == .hareket && o.ad == .hafif2 && o.parlamaSayac >= OyuncuVeri.parlamaBasla && o.parlamaSayac < OyuncuVeri.parlamaBasla + 10 { l.append(.gorsel("parilti_\(min(4, (o.parlamaSayac - 3) / 2))", ex(o.x) + o.yon * 14, oy - 64)) }
        if o.critHazir > 0 || o.gecisCrit > 0, kare % 8 < 4 { l.append(.gorsel("parilti_\(kare / 8 % 2)", ex(o.x) + o.yon * 10, oy - 50)) }
        if imz.calinti > 0 { calintiCiz(&l, ex(o.x), oy) }
        gostergeCiz(&l, ex(o.x), oy); baglarCiz(&l, ex, ey, oy)
        if o.karsilik > 0 { let a = o.karsilik * 14 / OyuncuVeri.karsilikSure; l.append(.kutu(ex(o.x) - a, oy + 4, a * 2, 1, 0xfff0b0)) }
        if o.hal == .tutulu, let q = d.first(where: { $0.no == o.tutan }) {      // ⛓: bağ, kalan süre ve işaret
            let X = ex(o.x), Y = oy - 28, dx = ex(q.x) + q.yon * 8 - X, dy = ey(q.y) - q.v.govde.y1 * 6 / 10 - Y, n = max(2, abs(dx) / 6)
            for i in 0...n { let sark = i * (n - i) * 6 / max(1, n * n / 2), a = X + dx * i / n, b = Y + dy * i / n + sark + (o.kare < 8 ? 0 : kare / 2 % 2); l.append(.kutu(a - 2, b - 1, i % 2 == 0 ? 5 : 3, i % 2 == 0 ? 2 : 3, 0x35305c)); l.append(.kutu(a - 1, b - 1, i % 2 == 0 ? 3 : 1, 1, 0xc3d2e8)) }
            let kal = max(0, q.tutSure - o.kare) * 22 / max(1, q.tutSure); l.append(.gorsel("isaret_tut_\(o.kare / 5 % 2 + 1)", X, oy - 66)); l.append(.kutu(X - 12, oy - 54, 24, 3, 0x120d26, saydam: 85)); l.append(.kutu(X - 11, oy - 53, kal, 1, 0xfff0b0))
        }
        for e in efektler where gor(e.x, e.y, 90) { l.append(.gorsel("\(e.ad)_\(min(e.son - 1, e.kare / e.tut))", ex(e.x), ey(e.y), ters: e.yon < 0)) }
        bossOnde(&l, ex, ey); isikCiz(&l, isiklar, ex, ey)
        for p in parcalar { let b = p.omur < 6 ? 1 : p.boy; l.append(.kutu(ex(p.x), ey(p.y) - b, b, b, p.renk)) }
        for p in kuller { let X = ex(p.x), Y = ey(p.y); l.append(.kutu(X - 1, Y - 1, 2, 2, 0xf7f0dc)); l.append(.kutu(X - piksel(p.vx) / 2, Y + piksel(p.vy) / 2, 1, 1, 0x9af6ee)) }
        havaCiz(&l, isiklar, kx, zy, on: true)
        if bolum != nil || karartma > 0 { karanlikCiz(&l, ex, oy, tm) }; if bs != nil { karanlikIsaret(&l, ex(o.x), oy) }
        parlamaCiz(&l, isiklar, ex(o.x)); vinyetCiz(&l)
        for q in d where q.canli && !q.gorunmez && !q.bh.sak && !q.im.dalgic && !q.uyku && gor(q.x, q.y, 60) && (q.tur != .kukla || q.gorunCubuk > 0) { ustCiz(q, &l, ex(q.x), ey(q.y) - q.govde.y1) }
        for s in sayilar {
            let y = ey(s.y) - (s.kare < 6 ? s.kare * 3 : 18 + (s.kare - 6) / 4)
            if s.crit { l.append(.gorsel("parilti_\(s.kare < 5 ? 1 : 0)", ex(s.x) - Yazi.en("\(s.deger)") / 2 - 7, y + 7)) }
            Yazi.yaz("\(s.deger)\(s.crit ? "!" : "")", ex(s.x), y - (s.crit ? 3 : 0), ton: s.crit ? "k" : "a", orta: true, &l)
            if !s.etiket.isEmpty { Yazi.yaz(s.etiket, ex(s.x), y - 16, ton: "r", orta: true, saydam: s.kare > 26 ? 50 : 100, &l) }
        }
        if bolum == nil { var x = -(kx * 5 / 4) % 700; while x < EKRAN_G { l.append(.gorsel("bolge1_on", x, 212)); x += 700 } }
        if kutular { kutuCiz(&l, ex, ey) }
    }
    /// Gök ve kayan katmanlar
    func arkaPlan(_ l: inout [Cizim], _ tm: Tema, _ sx: Int, _ sy: Int) {
        l.append(.gorsel("\(tm.on)_gok", (EKRAN_G - Yerlesim.enCok) / 2, 0))
        gokHale(&l, tm, 100)
        let akan = piksel(bs?.tur == .atli ? bs!.kay : 0), dikey = bolum == nil ? 0 : sinirla(piksel(kamY) - 100, -160, 420)
        let ilkel = tm.on == "bolge1"      // eski mezarlık katmanları 190 px; yeniler yukarı ve aşağı taşar
        for (ad, bol, en, y) in ilkel ? [("uzak", 6, 640, -8), ("orta", 3, 640, -4), ("yakin", 2, 800, -1)] : [("uzak", 6, 640, -50), ("orta", 3, 640, -80), ("yakin", 2, 800, -110)] {
            let kay = bolum == nil ? 0 : dikey / (bol * 2)
            var x = -((piksel(kamX) + akan) / bol + (bol == 2 ? 120 : 60)) % en; if x > 0 { x -= en }
            while x < EKRAN_G { if x + en > 0 { l.append(.gorsel("\(tm.on)_\(ad)", x + (bol == 2 ? sx : 0), y + kay + (bol == 2 ? sy : 0))) }; x += en }
            if bol == 3 { gokHale(&l, tm, 40) }      // ışık orta katmanın kenarlarına taşar
            // katmanların arasında ağır ağır kayan sis: yakın ile uzağı ayırır
            if bolum != nil, bol < 6 { let e = 640; var x = -(piksel(kamX) / bol + kare / (bol == 2 ? 7 : -11)) % e; if x > 0 { x -= e }; while x < EKRAN_G { l.append(.gorsel("sis_0", x, (bol == 2 ? 196 : 166) + kay, saydam: tm.sisGuc).tonla(tm.sis, 100)); x += e } }
        }
        if bolum != nil { l.append(.gorsel("pus_0", (EKRAN_G - Yerlesim.enCok) / 2, 50, saydam: tm.pusGuc).tonla(tm.pus, 100)) }
    }
    /// Karanlık: oyuncunun çevresi açık, uzaklar koyu
    func karanlikCiz(_ l: inout [Cizim], _ ex: (Int) -> Int, _ oy: Int, _ tm: Tema) {
        func ort(_ ad: String, _ s: Int) {      // örtü 940 birim: oyuncu uzun ekranın ucundayken öbür uç açık kalmasın
            let x = ex(o.x); l.append(.gorsel(ad, x, oy - 26, saydam: s))
            if x > 470 { l.append(.kutu(0, 0, x - 470, EKRAN_Y, 0x07060f, saydam: s)) }; if x + 470 < EKRAN_G { l.append(.kutu(x + 470, 0, EKRAN_G - x - 470, EKRAN_Y, 0x07060f, saydam: s)) }
        }
        if bolum != nil { ort("karanlik_0", min(100, tm.karanlik + (sahneKare > 0 ? 30 : 0))) }
        if karartma > 0 { ort("karanlik_1", karartma * 95 / KuyuVeri.karanlik) }      // karanlık dalga: fenerden ötesi görünmez
    }
    /// Işıklar: meşale, sunak, mermi, vuruş. Altındakine eklenir; kişilerin kenar ışığını ve gölge yönünü de bunlar belirler.
    func isikTopla(_ ex: (Int) -> Int, _ ey: (Int) -> Int, _ tm: Tema) -> [IsikYeri] {
        var r: [IsikYeri] = []
        func ekle(_ boy: Int, _ x: Int, _ y: Int, _ guc: Int, _ renk: UInt32) { if guc > 0 { r.append(IsikYeri(x: x, y: y, boy: boy, guc: guc, renk: renk)) } }
        for e in efektler where e.kare < 8 {
            switch e.ad {
            case "kiv_orta", "kiv_agir", "kiv_crit", "kiv_son", "patlama", "halka": ekle(1, ex(e.x), ey(e.y), 46 - e.kare * 5, 0xffc070)
            case "patlama_ruh": ekle(1, ex(e.x), ey(e.y), 46 - e.kare * 5, 0x70f0f0)
            case "patlama_buz": ekle(1, ex(e.x), ey(e.y), 40 - e.kare * 5, 0xb0d8ff)
            default: break
            }
        }
        if let i = iz, i.kare >= 0, i.kare < 6 { ekle(1, ex(i.x) + i.yon * 26, ey(i.y) - 28, IsikHavasi.izHale - i.kare * 3, 0x80d8ff) }      // savuruş çevresini aydınlatır
        for i in r.indices { r[i].etki = true }
        for m in mermiler where m.bekle == 0 {
            switch m.tur {
            case .alev, .kor, .mum: ekle(0, ex(m.x), ey(m.y) - (m.tur == .kor ? 20 : 0), 40, 0xff9040)
            case .ruhTopu, .hilal, .cark, .halka: ekle(0, ex(m.x), ey(m.y), 34, m.bizim || m.tur == .hilal || m.tur == .cark ? 0x70f0f0 : 0xc090ff)
            case .simsek, .yildirim: ekle(1, ex(m.x), ey(m.y) - 40, 50, 0xc0d0ff)
            case .dalga where m.sarsinti: ekle(0, ex(m.x), ey(m.y) - 8, 30, 0xff9040)
            default: break
            }
        }
        for q in d where q.canli && q.hal == .saldiri {
            let k = q.kare - q.s.hazirlik; if q.s.agir, q.s.kutu.x1 > 34, k >= 0, k < 6 { ekle(1, ex(q.x) + q.yon * 34, ey(q.y) - 26, 36 - k * 6, 0xffa040) }
            guard q.v.boss, k >= 0, k < q.s.etkin else { continue }
            if q.tur == .ana && q.s.gorsel == "nefes" { for i in 0..<3 { ekle(1, ex(q.x) + q.yon * (80 + i * 52), ey(q.y) - 44, 34 + kare / 2 % 3 * 3, 0xff8a38) } }
            if q.tur == .eskiCirak && q.s.gorsel == "hasat" { ekle(2, ex(q.x), ey(q.y) - 30, 40, 0xff6070) }
        }
        guard let b = bolum else { return r }
        for q in b.nesneler {
            let X = ex(px(q.x)), Y = ey(px(q.y)); guard X > -110, X < EKRAN_G + 110, Y > -110, Y < EKRAN_Y + 130 else { continue }
            let t = (kare / 5 + q.x) % 5
            switch q.tur {
            case .sunak: ekle(2, X, Y - 30, 38 + t, 0x70f0f0)
            case .fener where q.durum == 0: ekle(1, X, Y - 24, 30 + t * 2, 0x70e8f0)
            case .mesale: ekle(1, X, Y - 10, 34 + t * 2, tm.isik)
            case .halka: ekle(1, X, Y, 30 + t * 2, 0x70f0f0)
            case .yuva: ekle(0, X, Y - 6, 30 + t, 0x70f0f0)
            case .kapi where q.hedef == KuyuVeri.ilkBolum: ekle(1, X, Y - 26, 42 + t * 2, 0x70e0f0)
            case .kapi: ekle(1, X + q.yon * 8, Y - 30, 26, kapali(q) ? 0xc090ff : 0x9ad0ff)
            case .kul: ekle(1, X, Y - 10, 34 + t * 2, 0x70f0f0)
            case .sandik where q.durum == 1 && q.kare < 60: ekle(1, X, Y - 14, 50 - q.kare / 2, 0x70f0f0)
            case .alev: let f = (kare + q.faz) % q.sure; if f >= 26 && f < 74 { ekle(1, X, Y - 24, 44, 0xff9040) }
            default: break
            }
        }
        return r
    }
    func isikCiz(_ l: inout [Cizim], _ I: [IsikYeri], _ ex: (Int) -> Int, _ ey: (Int) -> Int) {
        l.append(.isik("isik_1", ex(o.x), ey(o.y) - 26, saydam: 14, ton: 0x80c0ff))
        for i in I { l.append(.isik("isik_\(i.boy)", i.x, i.y, saydam: i.guc, ton: i.renk)) }
    }
    /// Ana ışığın karşı yanından gelen ikinci ışık: kişi arkadan iki renkle ayrılır
    static func karsiIsik(_ x: Int, _ y: Int, _ yon: Int, _ I: [IsikYeri], _ tm: Tema) -> (guc: Int, renk: UInt32)? {
        guard yon != 0 else { return nil }; var en = 0, r: UInt32 = 0
        for i in I where (i.x - x) * yon < -9 { let R = IsikYeri.yaricap[i.boy] * 2, u = abs(i.x - x) + abs(i.y - y) / 2; if u < R { let g = i.guc * (R - u) / R; if g > en { en = g; r = i.renk } } }
        if en > 5 { return (min(70, 20 + en * 2), r) }
        if let a = tm.ay, (a.x + Yerlesim.orta - x) * yon < 0 { return (30, a.renk) }
        return nil
    }
    /// Kişiye en çok vuran ışık: yakındaki kaynak, yoksa gökteki ay. yon: ışığın geldiği taraf
    static func isikVuran(_ x: Int, _ y: Int, _ I: [IsikYeri], _ tm: Tema) -> (dx: Int, dy: Int, kay: Int, guc: Int, renk: UInt32)? {
        var en = 0, s: IsikYeri?
        for i in I { let R = IsikYeri.yaricap[i.boy] * 2, u = abs(i.x - x) + abs(i.y - y) / 2; if u < R { let g = i.guc * (R - u) / R; if g > en { en = g; s = i } } }
        func yap(_ X: Int, _ Y: Int, _ g: Int, _ r: UInt32) -> (Int, Int, Int, Int, UInt32) { let dx = X - x, dy = Y - y; return (abs(dx) > 9 ? isaretli(dx) : 0, abs(dy) > abs(dx) / 3 || abs(dx) <= 9 ? isaretli(dy) : 0, sinirla(-dx / 9, -8, 8), g, r) }
        if let i = s, en > 5 { return yap(i.x, i.y, min(90, 28 + en * 2), i.renk) }
        if let a = tm.ay { return yap(a.x + Yerlesim.orta, a.y, 46, a.renk) }
        return nil
    }
    /// Kapı, sunak, sandık, tuzak…
    func nesneCiz(_ b: Bolum, _ l: inout [Cizim], _ ex: (Int) -> Int, _ ey: (Int) -> Int, _ kx: Int, _ zy: Int) {
        for (n, q) in b.nesneler.enumerated() {
            let X = q.x - kx, Y = zy - q.y; guard X > -90, X < EKRAN_G + 90, Y > -20, Y < EKRAN_Y + 230 else { continue }
            switch q.tur {
            case .kapi where q.hedef == KuyuVeri.ilkBolum: l.append(.gorsel("kuyu_\(kare / 9 % 4)", X, Y))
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
                let ek = alevEki(q); if ek != 0, f >= 26, f < 74 { for i in 1...3 { l.append(.gorsel("alev_\((kare / 4 + i) % 4)", X + ek * i / 3, Y - 12)) } }; if f < 26 { if f % 8 < 4 { l.append(.kutu(X - 4, Y - 6 - f / 6, 8, 2, 0xffc850, saydam: 70)) } } else if f < 74 { l.append(.gorsel("korsutun_\(f < 30 ? 0 : 1 + f / 3 % 3)", X, Y)) }
            case .balta:
                let (bx, by) = baltaYeri(q), ux = bx - kx, uy = zy - by; for i in 0..<max(1, q.h / 12) { let t = i * 12; l.append(.gorsel("baltazincir_0", X + (ux - X) * t / q.h, Y + (uy - Y) * t / q.h)) }
                l.append(.gorsel("balta_\(sinirla((bx - q.x) * 5 / max(1, q.h) + 2, 0, 4))", ux, uy))
            case .sarkit: if q.durum < 2 { l.append(.gorsel("sarkit_0", X + (q.durum == 1 && q.kare <= 22 ? kare % 4 / 2 : 0), Y + piksel(q.deger))) }
            case .kul: l.append(.gorsel("kulyigin_\(kare / 9 % 4)", X, Y))
            case .kirik: if q.durum == 0 { for y in 0..<q.h { for x in 0..<q.g { l.append(.gorsel("kirikduvar_\(min(2, q.deger))", (q.sure + x) * KARO - kx, zy - (q.faz + y + 1) * KARO)) } } }
            case .engel:
                let v = GizliVeri.kapi[SilahAd(rawValue: q.silah) ?? .tirpan], asama = q.silah == SilahAd.fener.rawValue ? kare / 12 % 2 : (q.deger * 2 >= (v?.gerek ?? 1) ? 1 : 0)
                if q.durum == 0 { for y in 0..<q.h { for x in 0..<q.g { l.append(.gorsel("engel_\(q.silah)_\(asama)", (q.sure + x) * KARO - kx, zy - (q.faz + y + 1) * KARO)) } } }
                if q.hedef > 0 { l.append(.gorsel("nisan_\(q.durum > 0 ? 2 : (kare % 150 < 8 ? 1 : 0))", q.hedef - kx, zy - q.hedefKapi - 12)) }
            case .halka:
                if o.halkaKare > 0, o.halka == n { let ax = piksel(o.x) + o.yon * 6 - kx, ay = zy - piksel(o.y) - 30, m = max(1, max(abs(X - ax), abs(Y - ay)) / 6); for i in 0...m { l.append(.kutu(ax + (X - ax) * i / m - 1, ay + (Y - ay) * i / m - 1, 3, i % 2 == 0 ? 3 : 1, i % 2 == 0 ? 0xc8d4e8 : 0x6a7290)) } }
                l.append(.gorsel("ruhhalka_\(kare / 8 % 4)", X, Y - (kare / 20 % 2)))
            case .yuva: l.append(.gorsel("yuva_\(kare / 24 % 2)", X, Y + 1))
            }
            if b.yakin == n, o.hal != .dinlen { let u = Y - (q.tur == .sunak || q.tur == .kapi ? 70 : 46) - (kare / 14 % 2); l.append(.gorsel("kullan_0", X, u)) }
        }
        // kilitli alan: iki yanda ruh perdesi
        if let a = arena { for (x, y) in [(a.x0, -1), (a.x1, 1)] { let X = x - kx; if X > -30, X < EKRAN_G + 30 { for i in 0..<9 { l.append(.gorsel("perde_\((kare / 6 + i) % 4)", X, zy - a.y0 - i * 32, ters: y > 0, saydam: 85 - i * 8)) } } } }
        if ruzgarVar != 0 { let y = isaretli(ruzgarVar); for i in 0..<14 { let h = 5 + i % 4, t = (kare * h + i * 97) % 560, X = (y > 0 ? t : 560 - t) - 60; l.append(.kutu(X, (i * 53 + kare / 9) % 210, 14 + i % 5 * 5, 1, 0xd8e0f0, saydam: 26)) } }
    }
    /// Düşman savuruşunun izi: biçimi saldırının adından (y yatay, u üstten, a yerden, s saplama), boyu erişiminden, rengi işaretinden gelir. Bedeniyle vuranın izi yoktur.
    static let izBicim: [String: Character] = ["savur": "y", "kilic": "y", "kes": "y", "balta": "y", "ikili": "y", "uclu": "y", "asa": "y", "asaikili": "y", "geri": "y", "kosu": "y", "pence": "y", "golge": "y", "kaybol": "y",
        "indir": "u", "cakma": "u", "agir": "u", "cak": "u", "el": "u", "hukum": "u", "sahte": "u", "supur": "a", "sapla": "s", "durt": "s", "hamle": "s", "mizrak": "s", "hucum": "s"]
    static let izBoy = [46, 62, 80, 100, 118]
    static func isaretRenk(_ i: Isaret) -> UInt32 { switch i { case .karsila: return 0xfff0dc; case .kac: return 0xffb048; case .zipla: return 0xd8a0ff; case .boz: return 0xf7f0dc; case .tut: return 0xc3d2e8 } }
    /// ◯ çevresindeki on iki nokta (saat yönünde)
    static let bozHalka = [(0, -13), (6, -11), (11, -6), (13, 0), (11, 6), (6, 11), (0, 13), (-6, 11), (-11, 6), (-13, 0), (-11, -6), (-6, -11)]
    func savurusCiz(_ q: Dusman, _ l: inout [Cizim], _ X: Int, _ Y: Int) {
        guard q.hal == .saldiri, q.s.kutu.x1 > 34, !cirakIzi(q, &l, X, Y) else { return }
        let s = q.s, u = s.kutu
        guard let b: Character = q.tur == .duellocu || q.tur == .kont && s.gorsel == "atilma" ? "s" : Dunya.izBicim[s.gorsel] else { return }
        for t in s.temaslar where q.kare >= t && q.kare < t + max(7, s.etkin) {
            let k = q.kare - t, f = s.etkin > 8 && k < s.etkin - 4 ? k / 2 % 2 : [0, 0, 1, 1, 2, 3, 4][min(6, k - max(0, s.etkin - 7))], R = Dunya.izBoy.min { abs($0 - u.x1) < abs($1 - u.x1) }!
            let h = b == "a" ? 0 : (b == "u" ? max(q.v.govde.y1, R) * 48 / 100 : (b == "s" ? (u.y0 + u.y1) / 2 : max((u.y0 + u.y1) * 45, R * 36) / 100))      // ucu yere girmez
            l.append(.gorsel("izd_\(b)\(R)_\(f)", X, Y - h, ters: q.yon < 0).tonla(Dunya.isaretRenk(s.isaretAl(q.kare)), 100))
        }
    }
    /// Bedene sığmayan boss etkileri: nefes ve tam dönüş
    func bossEtki(_ q: Dusman, _ l: inout [Cizim], _ X: Int, _ Y: Int) {
        guard q.v.boss, q.hal == .saldiri else { return }
        let k = q.kare - q.s.hazirlik; guard k >= 0 else { return }
        if q.tur == .ana && q.s.gorsel == "nefes" && k < q.s.etkin + 4 { l.append(.gorsel("nefes_\(k / 3 % 4)", X + q.yon * 54, Y - 46, ters: q.yon < 0, saydam: k < q.s.etkin ? 100 : 45)) }
        if q.tur == .eskiCirak && q.s.gorsel == "hasat" && k < 13 { l.append(.gorsel("hasathalka_\(min(4, k / 2))", X, Y, ters: q.yon < 0)) }
    }
    func alanCiz(_ a: Alan, _ l: inout [Cizim], _ X: Int, _ Y: Int) {
        let s = min(100, a.omur * 3)
        switch a.tur {
        case .iz: l.append(.kutu(X - a.yar, Y - 1, a.yar * 2, 2, 0x9060c8, saydam: s * 7 / 10)); l.append(.kutu(X - a.yar + (kare / 3 + a.x) % (a.yar * 2), Y - 4 - kare % 3, 2, 3, 0xc494f0, saydam: s))
        case .kan: l.append(.kutu(X - a.yar, Y, a.yar * 2, 2, 0x7a3f8c, saydam: s * 8 / 10)); l.append(.kutu(X - a.yar + 5, Y - 1, a.yar * 2 - 12, 1, 0xc494f0, saydam: s * 7 / 10))
        case .kor: for i in 0..<2 { l.append(.gorsel("alev_\((kare / 5 + i * 2) % 4)", X - 6 + i * 12, Y - 5, saydam: s)) }; if a.yar > 20 { for i in [-a.yar + 6, a.yar - 6] { l.append(.gorsel("alev_\((kare / 5 + i) % 4 < 0 ? 0 : (kare / 5 + i) % 4)", X + i, Y - 4, saydam: s)) } }      // körüğün uzattığı alev
        default: imzaAlanCiz(a, &l, X, Y, s)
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
            let duran = m.tur == .kazik && m.vx < v.etkin - 12, f = v.etkin > 0 ? min(v.kareSay - (duran ? 2 : 1), m.vx / max(1, v.kareSure)) : m.kare / v.kareSure % v.kareSay   // kazık çiti ayakta dururken çatlak karesine geçmez
            var c = Cizim.gorsel("\(m.sarsinti ? "yersars" : v.gorsel)_\(f)", X, Y, ters: m.yon < 0); if m.bizim && m.sahip != 0 { c = c.tonla(0x60f0e8, 80) }
            if v.etkin > 0 && m.vx > v.etkin { c.saydam = 50 }
            l.append(c)
            if m.tur == .okB || m.tur == .okAgir || m.tur == .delici || m.tur == .zipkin { let en = m.tur == .okB ? 16 : 30, dx = m.vx == 0 ? 1 : abs(m.vx), s = m.vy * en / dx; l.append(.kutu(m.yon > 0 ? X - 10 - en : X + 10, Y + s / 2, en, 1, m.crit ? 0xfff0b0 : 0x58e0e0, saydam: 60)) }
        }
    }
    /// Düşmanın üstündekiler: işaret, sersem yıldızı, can ve denge
    func ustCiz(_ q: Dusman, _ l: inout [Cizim], _ X: Int, _ ust: Int) {
        if q.uyandi > 0 { Yazi.yaz("!", X, ust - 20 - max(0, q.uyandi - 34), ton: "k", orta: true, &l) }
        if q.hal == .saldiri, !q.v.boss || !karanlikIz(q, &l, X, ust) {
            let k = q.kare
            for (n, t) in q.s.temaslar.enumerated() {
                let bas = n == 0 ? 0 : q.s.temaslar[n - 1] + q.s.etkin
                if k >= bas && k < t { let kal = t - k; l.append(.gorsel("isaret_\(q.s.isaretAl(k).rawValue)_\(n == 0 && k < 4 ? 0 : (kal < 8 && kal / 2 % 2 == 0 ? 2 : 1))", X, ust - 22)); break }
            }
            // ◯: turuncu hazırlık soldan sağa dolar, vurdukça karşıdan camgöbeği gelir; hangisi önce kapatırsa
            if q.s.isaret == .boz, k < q.s.hazirlik {
                let dolu = 12 * (k + 1) / q.s.hazirlik, kirik = min(12, 12 * q.bozDenge / max(1, q.s.boz))
                for (i, p) in Dunya.bozHalka.enumerated() { let bizim = 11 - i < kirik, onun = i < dolu; l.append(.kutu(X + p.0 - 1, ust - 22 + p.1 - 1, 3, 3, 0x120d26, saydam: 80)); l.append(.kutu(X + p.0 - (bizim || onun ? 1 : 0), ust - 22 + p.1 - (bizim || onun ? 1 : 0), bizim || onun ? 2 : 1, bizim || onun ? 2 : 1, bizim ? 0x9af6ee : (onun ? (q.s.hazirlik - k < 14 && k / 2 % 2 == 0 ? 0xfff0b0 : 0xffb048) : 0x737b98))) }
            }
        }
        if q.hal == .sersem { let g = q.v.boss ? 24 : 15; for i in 0..<3 { let f = (kare * 2 + i * 40) % 120, a = f < 60 ? f : 120 - f; l.append(.kutu(X - g + a * g / 30, ust - 8 + (f < 60 ? 2 : -1), 3, 3, 0xffc850)); l.append(.kutu(X - g + 1 + a * g / 30, ust - 7 + (f < 60 ? 2 : -1), 1, 1, 0xfff0b0)) }; if o.yerde && abs(q.x - o.x) < px(DusmanVeri.infazMenzil + (q.v.boss ? 24 : 0)) && kare / 6 % 2 == 0 { l.append(.gorsel("parilti_1", X, ust - 24)) } }
        if !q.v.boss { imzaUst(q, &l, X, ust) }
        if let h = q.huy { Yazi.yaz(q.adi.isEmpty ? SeckinHuy.adlar[h.rawValue] : q.adi, X, ust - 24 - (q.hal == .saldiri ? 14 : 0), ton: "k", orta: true, &l) }
        if q.gorunCubuk > 0 && q.tur != .kukla && !q.v.boss || q.huy != nil {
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
