// Boss kurallarının görünüşü: ışık konisi, duvardaki gölge, su, platformlar, çanlar, bacalar, akan ekran, ayna, taçlar. Kural içermez.
extension Dunya {
    /// Seride kareden görsel sırasına: gövde yalan söylerken gerçek saldırının yaşı yalanınkine uydurulur
    private func yalanKare(_ q: Dusman) -> (DusmanSaldiri, Int)? {
        let s = q.s; guard bs != nil, q.tur == .golge, q.evre == 2, q.hal == .saldiri, q.kare < s.hazirlik - 5 else { return nil }
        let y = q.v.saldirilar[min(q.bh.yalan, q.v.saldirilar.count - 1)]; return (y, q.kare * y.hazirlik / max(1, s.hazirlik))
    }
    /// Başka görsellerle gelen boss'lar: yaya Atlı, senin silahlarınla Eski Çırak, anıların bedeni
    func bossGorsel(_ q: Dusman) -> String? {
        if let (s, k) = yalanKare(q) { return s.kareAdi(q.v, k) }
        guard q.tur == .eskiCirak, q.bh.silah != .tirpan, q.hal != .saldiri else { return nil }
        let on = q.bh.silah.on, k = q.kare
        switch q.hal {
        case .dogus: return "\(on)_kon_0"
        case .dolan, .yaklas: return q.yururken ? "\(on)_kos_\(((q.yuruKare / 5) % 8 + 8) % 8)" : "\(on)_bekle_\(k / 9 % 6)"
        case .vuruldu: return "\(on)_vuruldu_\(k < 12 ? 0 : 1)"
        case .acik, .sicra: return "\(on)_vuruldu_1"
        case .siper: return "\(on)_siper_0"
        case .havada: return "\(on)_zipla_\(q.vy > 0 ? 1 : 2)"
        case .yerde: return "\(on)_olum_4"
        case .sersem: return "\(on)_sersem_\(k / 14 % 2)"
        case .kukre: return "\(on)_karsila_\(k < 22 ? 0 : 1)"
        case .olu: return "\(on)_olum_\(min(5, k / 10))"
        default: return nil
        }
    }
    /// Görsel takımının adı
    func bossOn(_ q: Dusman) -> String { q.yaya ? "atliyaya" : (q.tur == .ayna ? q.s.on ?? q.v.gorsel : q.v.gorsel) }
    func bossTon(_ q: Dusman, _ c: Cizim) -> Cizim {
        if q.tur == .eskiCirak, q.bh.silah != .tirpan { return c.tonla(0xff8a90, 62) }
        if q.tur == .ayna { return c.tonla(0xa8e8f4, 46) }
        if karanlikta(q), q.canli { var c = c; c.saydam = 55; return c }
        return c
    }
    /// Taşların arkasında kalanlar
    func bossArka(_ l: inout [Cizim], _ ex: (Int) -> Int, _ ey: (Int) -> Int) {
        guard let b = bs else { return }
        let Z = ey(b.zem), S = ex(px(b.sol)), G = b.sag - b.sol
        switch b.tur {
        case .atli where b.kayHiz > 60 || b.bitti > 0:      // koşan yol: zeminin üstü akar, hız çizgileri geçer
            let k = piksel(b.kay), g = min(100, b.kayHiz / 8)
            var x = -(k % 128); while x < G { let a = max(0, x), s = min(G, x + 128); if s - a == 128, S + x > -140, S + x < EKRAN_G + 10 { l.append(.gorsel("akan_0", S + x, Z - 5, saydam: g)) }; x += 128 }
            for i in 0..<9 { let h = 60 + i * 23, t = (k * (2 + i % 3) + i * 131) % (EKRAN_G + 160); l.append(.kutu(EKRAN_G + 60 - t, h * 7 % 190 + 10, 26 + i % 4 * 12, 1, 0xf0e0f0, saydam: min(34, b.kayHiz / 60))) }
        case .zangoc:
            let z = d.first { $0.tur == .zangoc && $0.canli }, T = z.map { BossKuralVeri.tempo[min(2, $0.evre - 1)] } ?? 48, f = z.map { $0.bh.tempo % T } ?? 99
            for q in b.canlar {
                let X = ex(q.x), Y = ey(q.y) - 26, sal = q.salla > 0 ? [0, 1, 2, 1][q.salla / 6 % 4] : 1; for i in 1..<14 where Y - i * 12 > -20 { l.append(.gorsel("baltazincir_0", X, Y - i * 12)) }
                l.append(.gorsel("arenacan_\(q.bekle > 0 && q.salla == 0 ? 3 : sal)", X, Y))
                if q.bekle == 0 { l.append(.isik("isik_1", X, Y + 14, saydam: f < 8 ? 44 - f * 3 : 18, ton: 0xffc850)) }
            }
        case .ana:
            for q in b.bacalar {
                let X = ex(q.x); l.append(.gorsel("baca_\(q.kapali > 0 ? 1 : 0)", X, Z)); guard q.kare >= 0 else { continue }
                if q.kare <= BossKuralVeri.bacaUyari { if q.kare % 8 < 4 { l.append(.kutu(X - 5, Z - 8 - q.kare / 6, 10, 2, 0xffc850, saydam: 80)) }; l.append(.gorsel("isaret_kac_\(q.kare / 5 % 2 + 1)", X, Z - 30)) } else { l.append(.gorsel("korsutun_\(1 + q.kare / 3 % 3)", X, Z)); l.append(.isik("isik_1", X, Z - 24, saydam: 40, ton: 0xff9040)) }
            }
            let y = b.yangin - BossKuralVeri.yanginSure      // yerden gelen alev: önce kızarır, sonra bir an parlar
            if y >= -BossKuralVeri.yanginUyari, y < 0 { let s = 24 + (y + BossKuralVeri.yanginUyari); l.append(.kutu(S, Z - 2, G, 3, y / 4 % 2 == 0 ? 0xffc850 : 0xff8038, saydam: s)); if let p = d.first(where: { $0.tur == .ana }) { l.append(.gorsel("isaret_zipla_\(kare / 5 % 2 + 1)", ex(o.x), ey(o.y) - 76)); l.append(.isik("isik_2", ex(p.x), Z - 20, saydam: s / 2, ton: 0xff7030)) } }
            else if y >= 0, y < 20 { for x in stride(from: 0, to: G, by: 14) { let X = S + x + 7; if X > -20, X < EKRAN_G + 20 { l.append(.gorsel("alev_\((kare / 3 + x) % 4)", X, Z - 6, saydam: 100 - y * 4)) } } }
        case .ayna:
            let X = ex(px((b.sol + b.sag) / 2)), top = b.cevap.reduce(0, +)
            l.append(.isik("hale_0", X, Z - 60, saydam: 26 + (b.sonuc > 0 && b.sonucIyi ? b.sonuc : 0), ton: 0x80d8f0)); if b.bitti == 0 || b.bitti < 60 { l.append(.gorsel("ayna_\(b.bitti > 0 ? 4 : min(3, top * 4 / (aniSay * BossKuralVeri.aniCevap)))", X, Z)) }
        case .golge: duvarGolgesi(&l, ex, ey)
        case .tacsiz where b.asama == 4 && b.bitti == 0:      // fırtına: eğik yağan ince çizgiler
            for i in 0..<26 { let y = (kare * (7 + i % 3) + i * 83) % (EKRAN_Y + 40) - 20, x = Dunya.sar(i * 61 - kare * 3, EKRAN_G + 20) - 10; l.append(.kutu(x, y, 1, 7 + i % 3 * 3, 0xb8c8f0, saydam: 26)); l.append(.kutu(x - 1, y + 7 + i % 3 * 3, 1, 4, 0xb8c8f0, saydam: 18)) }
        default: break
        }
        for z in zeminler {
            let a = ex(z.x0), s = ex(z.x1), Y = ey(z.y), son = z.omur > 0 && z.omur < 60 && z.omur / 4 % 2 == 0; guard s > -20, a < EKRAN_G + 20, !son else { continue }
            switch z.tur {
            case .basamak: l.append(.gorsel("basamak_0", (a + s) / 2, Y))
            case .raf: l.append(.gorsel("raf_0", (a + s) / 2, Y))
            case .el: l.append(.kutu(a, Y, s - a, 1, 0xffd8a0, saydam: 70))      // eli basılabilir gösteren ince kenar
            case .buz, .zipkin: break      // suyla birlikte önde çizilir
            }
        }
    }
    /// Celladın Gölgesi: duvardaki gölge doğruyu söyler
    private func duvarGolgesi(_ l: inout [Cizim], _ ex: (Int) -> Int, _ ey: (Int) -> Int) {
        guard let q = d.first(where: { $0.tur == .golge && $0.canli && !$0.uyku }), q.evre < 3, bs!.bitti == 0 else { return }
        let X = ex(q.x) - q.yon * 26, Y = ey(q.y) - 34, ad = q.hal == .saldiri ? q.s.kareAdi(q.v, q.kare) : dusmanGorsel(q)
        l.append(.isik("hale_0", X, Y - 38, saydam: q.evre == 2 ? 46 : 26, ton: 0xffb070)); l.append(.isik("isik_2", X, Y - 38, saydam: q.evre == 2 ? 40 : 20, ton: 0xffb070))
        for (dx, dy, s) in [(-2, 0, 40), (2, -2, 40), (0, -1, 92)] { var c = Cizim.gorsel(ad, X + dx, Y + dy, ters: q.yon < 0, saydam: q.evre == 2 ? s : s / 2); c.siluet = true; c.ton = 0x0a0714; l.append(c) }
        if q.evre == 2, q.hal == .saldiri { let s = q.s, k = q.kare; for (n, t) in s.temaslar.enumerated() where k < t { let kal = t - k; l.append(.gorsel("isaret_\(s.isaretAl(k).rawValue)_\(n == 0 && k < 4 ? 0 : (kal < 8 && kal / 2 % 2 == 0 ? 2 : 1))", X, Y - q.v.govde.y1 - 16)); break } }
    }
    /// Kişilerin önünde kalanlar
    func bossOnde(_ l: inout [Cizim], _ ex: (Int) -> Int, _ ey: (Int) -> Int) {
        guard let b = bs else { return }
        let Z = ey(b.zem), S = ex(px(b.sol)), G = b.sag - b.sol
        for q in d where q.v.boss && q.canli && !q.gizli {
            let X = ex(q.x), Y = ey(q.y)
            switch q.tur {
            case .bekci where q.evre < 3 && b.bitti == 0:      // fenerinin aydınlattığı yer: yalnız burayı görür
                let boy = BossKuralVeri.isikBoy[min(2, q.evre - 1)], bas = 16, g = q.bh.gor ? 15 : 10, r: UInt32 = q.bh.gor ? 0xffd890 : 0xffb060
                for i in stride(from: 0, to: boy - bas, by: 6) { let y = min(50, 8 + i * 46 / 90), alt = min(36, 4 + i * 40 / 80), x = X + q.yon * (bas + i); l.append(.kutu(q.yon > 0 ? x : x - 6, Y - 36 - y / 2 - (y / 2 - alt / 2), 6, y / 2 + alt / 2 + y / 2, r, saydam: max(3, g - i * g / boy))) }
                l.append(.isik("isik_1", X + q.yon * 24, Y - 38, saydam: 34, ton: r)); if !q.bh.gor, q.hal == .dolan || q.hal == .yaklas { Yazi.yaz("?", X, Y - q.v.govde.y1 - 22, ton: "k", orta: true, &l) }
            case .bekci where b.bitti == 0: if q.bh.duydu > 0, kare / 5 % 2 == 0 { Yazi.yaz("!", X, Y - q.v.govde.y1 - 34, ton: "k", orta: true, &l) }
            case .orsAbi, .orsKardes:
                if !q.bh.miras, b.sira != q.no, q.hal == .dolan || q.hal == .yaklas, d.filter({ $0.v.boss && $0.canli }).count > 1 { let y = Y - q.v.govde.y1 - 12 - kare / 10 % 2; for (i, w) in [7, 5, 3, 1].enumerated() { l.append(.kutu(X - w / 2 - 1, y + i, w + 2, 1, 0x120d26)); l.append(.kutu(X - w / 2, y + i, w, 1, i == 0 ? 0xfff0b0 : 0xffb048)) } }      // sıra onda
                if q.bh.miras, q.hal == .saldiri, q.s.kosul == .miras { mirasCiz(q, &l, X, Y) }
            case .kral where q.bh.kilit && q.evre < 3 || q.evre >= 3 && q.bh.kilit:
                let y = Y - q.v.govde.y1 - 4; l.append(.isik("isik_1", X, y, saydam: 40 + kare / 4 % 4 * 6, ton: q.evre == 1 ? 0xfff0c0 : (q.evre == 2 ? 0xffb050 : 0x70f0f0))); l.append(.gorsel("parilti_\(kare / 6 % 3)", X + (kare / 18 % 3 - 1) * 9, y))
            case .tacsiz: l.append(.isik("isik_1", X, Y - q.v.govde.y1, saydam: 34 + kare / 6 % 4 * 4, ton: [0xffc850, 0x60d8e0, 0x9a80ff, 0xd0e0ff][min(3, q.evre - 1)]))      // hangi mührün kuralı sürüyor
            case .eskiCirak where q.bh.okunan >= 0: Yazi.yaz("OKUDU: " + BossKuralVeri.okuAd[q.bh.okunan], X, Y - q.v.govde.y1 - 44, ton: "k", orta: true, &l)
            default: break
            }
        }
        if b.tacKare > 0 {      // kopan taç havada döner, düşer
            if let q = d.first(where: { $0.tur == .kral }) { let t = 90 - b.tacKare, h = 104 + t * 3 - t * t / 14; if h > 0 { l.append(.gorsel("tac_\(t / 5 % 2)", ex(q.x) - q.yon * t, ey(q.y) - h, ters: t / 10 % 2 == 0)) } }
        }
        if b.tur == .kont, let q = d.first(where: { $0.tur == .kont && $0.canli }), q.evre >= 3, b.bitti == 0 { for i in 0..<4 { let x = Dunya.sar(i * 190 + kare / 3 * (i % 2 == 0 ? 1 : -1), 760) - 160; l.append(.gorsel("sis_0", x, Z - 20 - i * 6, saydam: 26).tonla(0xc07090, 100)) } }
        guard b.tur == .basrahip || b.tur == .tacsiz && b.su > 0 else { return }
        // su: üstü dalgalı, altı koyulaşan örtü; donan yer buz
        let h = piksel(b.su), Y = Z - h
        if h > 1 {
            l.append(.kutu(S, Y + 2, G, max(0, h - 2), 0x1c6a78, saydam: suda ? 34 : 46)); if h > 40 { l.append(.kutu(S, Z - (h - 40), G, h - 40, 0x0c2a48, saydam: 26)) }
            for x in stride(from: 0, to: G, by: 8) { let X = S + x; if X > -8, X < EKRAN_G { let d = Dunya.soluk(kare / 5 + x / 5, 6) / 3; l.append(.kutu(X, Y + d, min(8, G - x), 1, 0xa8f0e8, saydam: 85)); l.append(.kutu(X, Y + d + 1, min(8, G - x), 1, 0x50b8b8, saydam: 70)) } }
        }
        for z in zeminler where z.tur == .buz {
            let a = ex(z.x0), s = ex(z.x1), Y = ey(z.y); if z.omur < 90, z.omur / 5 % 2 == 0 { continue }
            var x = a; while x < s { if x > -20, x < EKRAN_G { l.append(.gorsel("buzkat_\(x == a ? 0 : (x + 16 >= s ? 2 : 1))", min(x, s - 16), Y)) }; x += 16 }
        }
        for k in b.kabarciklar { let X = ex(k.x) + Dunya.soluk(k.kare / 4, 4) - 2, Y = ey(k.y), r = 6; for (x, y, g, h) in [(-r + 2, -r, r * 2 - 4, 1), (-r + 2, r, r * 2 - 4, 1), (-r, -r + 2, 1, r * 2 - 4), (r, -r + 2, 1, r * 2 - 4)] { l.append(.kutu(X + x, Y + y, g, h, 0xc8fff4)) }; l.append(.kutu(X - 3, Y - 4, 2, 2, 0xffffff)); l.append(.isik("isik_0", X, Y, saydam: 34, ton: 0x80f0e8)) }
        if suda, o.hal != .olu, b.bitti == 0 {      // nefes: başının üstünde azalan çizgi
            let X = ex(o.x), Y = ey(o.y) - 64, g = 30, dolu = g * b.nefes / BossKuralVeri.nefes, az = b.nefes < BossKuralVeri.nefes / 4
            l.append(.kutu(X - g / 2 - 1, Y - 1, g + 2, 5, 0x0d0b18)); l.append(.kutu(X - g / 2, Y, g, 3, 0x1b2450)); if dolu > 0, !az || kare / 6 % 2 == 0 { l.append(.kutu(X - g / 2, Y, dolu, 3, az ? 0xffb048 : 0x9af6ee)) }
        }
    }
    /// Kalan kardeşin elindeki miras: abide zincir, kardeşte örs
    private func mirasCiz(_ q: Dusman, _ l: inout [Cizim], _ X: Int, _ Y: Int) {
        let s = q.s, k = q.kare - s.hazirlik
        if q.tur == .orsAbi {
            let en = k < 0 ? 22 : (k < s.etkin ? s.kutu.x1 * (k + 2) / (s.etkin + 1) : max(16, s.kutu.x1 - (k - s.etkin) * 14)), y = Y - 34 - (k < 0 ? 16 : 0)
            for i in stride(from: 12, to: min(en, s.kutu.x1), by: 6) { let x = X + q.yon * i, dy = k < 0 ? Dunya.soluk(q.kare / 2 + i, 5) : 0; l.append(.kutu(x - 3, y - 2 + dy, 6, i / 6 % 2 == 0 ? 4 : 3, 0x35305c)); l.append(.kutu(x - 2, y - 1 + dy, 4, 1, 0xc3d2e8)) }
        } else { let yuk = k < -8 ? 70 : (k < 0 ? 70 + k * 0 : 0); if k < 34 { l.append(.gorsel("ors_0", X + (k < 0 ? -q.yon * 6 : q.yon * 40), Y - yuk, ters: q.yon < 0)) } }
    }
    /// Karanlıkta gelen vuruş: ses ve titreşimin yanında, ışığın kenarında boss'un geldiği yanda işaret
    func karanlikIz(_ q: Dusman, _ l: inout [Cizim], _ X: Int, _ Y: Int) -> Bool {
        guard bs != nil, q.hal == .saldiri, q.tur == .golge && q.evre == 2 || karanlikta(q) else { return false }
        if q.evre == 2 { if yalanKare(q) != nil { Yazi.yaz("?", X, Y - 16, ton: "s", orta: true, &l); return true }; return q.kare < q.s.hazirlik }      // gövdenin işareti yoktur, gölgeye bak
        return true
    }
    func karanlikIsaret(_ l: inout [Cizim], _ ox: Int, _ oy: Int) {
        guard bs != nil, let q = d.first(where: { karanlikta($0) && $0.canli && $0.hal == .saldiri }) else { return }
        let s = q.s, k = q.kare, y = q.x >= o.x ? 1 : -1; guard let t = s.temaslar.first(where: { k < $0 }) else { return }
        let kal = t - k, X = ox + y * 46; guard kal < 34 else { return }
        for i in 0..<3 { l.append(.kutu(X + y * (12 + i * 5) - 1, oy - 40 + i * 4, 2, 24 - i * 8, 0xffd0a0, saydam: 90 - kal * 2)) }
        l.append(.gorsel("isaret_\(s.isaretAl(k).rawValue)_\(kal < 8 && kal / 2 % 2 == 0 ? 2 : 1)", X, oy - 28, saydam: min(100, 130 - kal * 3)))
    }
    /// Eski Çırak'ın elindeki silahın izi, kızıla çalar
    func cirakIzi(_ q: Dusman, _ l: inout [Cizim], _ X: Int, _ Y: Int) -> Bool {
        guard q.tur == .eskiCirak, let n = q.s.silah, n != .tirpan, q.hal == .saldiri else { return false }
        let h = SilahVeri.tablo[n.rawValue][q.s.hareket.rawValue]; guard h.kutu.x1 > 0 else { return true }
        for t in q.s.temaslar where q.kare >= t && q.kare < t + 8 { if let g = Dunya.izGorsel(izAdi(n, h), q.kare - t) { l.append(.gorsel(g, X, Y, ters: q.yon < 0).tonla(0xff7080, 80)) } }
        return true
    }
}
extension Oyun {
    /// Boss'un can çubuğu: Kont'un borcu, Kral'ın taçları, Ayna'nın yedi anısı, Zangoç'un vuruşu
    func bossHud(_ ad: String, _ l: inout [Cizim]) {
        let boss = w.d.filter { $0.v.boss && !$0.uyku }; guard !boss.isEmpty else { return }
        let top = 190, g = (top - (boss.count - 1) * 8) / boss.count
        for (i, q) in boss.enumerated() {
            let x = 210 - top / 2 + i * (g + 8), y = 238, c = g * max(0, q.can) / q.enCok; if boss.count == 1 || i == 0 { Yazi.yaz(ad, 210, y - 17, ton: "a", orta: true, &l) }
            l.append(.kutu(x - 2, y - 2, g + 4, 10, 0x0d0b18)); l.append(.kutu(x - 1, y - 1, g + 2, 8, 0x5a5284)); l.append(.kutu(x, y, g, 6, 0x1b1636))
            l.append(.kutu(x, y, g * max(0, q.gecikenCan) / q.enCok, 4, 0xf7f0dc)); l.append(.kutu(x, y, c, 4, 0xc494f0)); l.append(.kutu(x, y, c, 1, 0xf0d8ff))
            if q.bh.borc > 0, q.can > 0 { let b = min(c, max(2, g * q.bh.borc / q.enCok)); l.append(.kutu(x + c - b, y, b, 4, 0xe04868)); l.append(.kutu(x + c - b, y, b, 1, 0xff98a8)) }      // senden aldığı can
            if q.tur == .ayna { let n = w.aniSay; for k in 1..<n { l.append(.kutu(x + g * k / n, y, 1, 4, 0x0d0b18)) } } else { l.append(.kutu(x, y + 5, g * min(q.v.dengeEnCok, q.denge) / q.v.dengeEnCok, 1, 0xffc850)) }
            if q.tur == .kral { for k in 0..<3 { l.append(.gorsel("tac_2", x + g + 12 + k * 13, y + 7, saydam: k < 4 - q.evre ? 100 : 22)) } }
            if q.tur == .tacsiz { for k in 0..<4 { l.append(.gorsel("muhur", x + g + 6 + k * 19, y - 26, saydam: k < 5 - q.evre ? 100 : 22)) } }
            if q.tur == .atli, q.evre < 3 { for k in 0..<BossKuralVeri.dusur { l.append(.kutu(x + g + 8 + k * 9, y, 6, 4, k < q.bh.surus ? 0xffc850 : 0x3b3560)) } }
            if q.tur == .zangoc || q.tur == .tacsiz && q.evre == 1, w.bs != nil { let T = w.tempoBoyu(q), n = q.bh.tempo / T % 4, f = q.bh.tempo % T; for k in 0..<4 { let r = k == n && f < 10 ? 6 : 4; l.append(.kutu(x + g + 14 + k * 11 - r / 2, y + 2 - r / 2, r, r, k == n ? 0xffc850 : 0x5a5284)) } }
        }
    }
    /// Boss'un kural satırı gösterilecekse
    var bossYazisi: (String, Int)? { guard let b = w.bs, b.yaziKare > 0, !b.yazi.isEmpty, w.o.hal != .olu else { return nil }; return (b.yazi, min(12, b.yaziKare, BossKuralVeri.yaziSure - b.yaziKare + 1) * 100 / 12) }
}
