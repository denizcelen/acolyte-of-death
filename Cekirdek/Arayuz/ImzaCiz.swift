// Düşman imzalarının çizimi: özel pozlar, ipler, yerde kalanlar, dost etkileri. Kuralları: Dovus/Imza.swift, Dovus/Bolgesel.swift. İşaretler şekille ayrılır, renk yalnız yardımcıdır.
extension Dunya {
    /// İmzaya özgü poz; yoksa nil
    func imzaGorsel(_ q: Dusman) -> String? {
        let k = q.kare
        switch q.tur {
        case .yansima: return yansimaGorsel(q)
        case .muhafiz where q.im.pusu > 0 && q.hal == .siper: return "muhafiz_karsi_\(k < 3 ? 0 : 1)"
        case .duellocu where q.im.selam > 0: let g = ImzaVeri.selam - q.im.selam; return "duellocu_selam_\(g < 8 || q.im.selam < 8 ? 0 : 1)"
        case .madenci where q.im.asili && [.dolan, .yaklas].contains(q.hal): return "madenci_asili_\(q.yururken ? (q.yuruKare / 9) & 1 : 0)"
        case .nobetci where q.im.donuk: return "nobetci_heykel_0"
        case .ipteki where q.im.asili && [.dolan, .yaklas].contains(q.hal): return "ipteki_asili_\((kare + q.no * 17) / 22 % 2)"
        case .yalan where q.uyku: return "sandik_\((kare + q.no * 37) % ImzaVeri.yalanNefes < 14 ? 1 : 0)"      // kapağı arada nefes alır
        default: return nil
        }
    }
    /// Yansıma senin silahınla ve pozlarınla görünür
    private func yansimaGorsel(_ q: Dusman) -> String {
        let on = o.silah.on, k = q.kare
        switch q.hal {
        case .dogus: return "\(on)_olum_\(max(0, 5 - k / 6))"
        case .dolan, .yaklas: return q.y > q.zem ? "\(on)_zipla_\(q.vy > 500 ? 0 : (q.vy > -500 ? 1 : 2))" : (q.yururken ? "\(on)_kos_\((q.yuruKare / 4 % 8 + 8) % 8)" : "\(on)_bekle_\(k / 9 % 6)")
        case .saldiri: let h = SilahVeri.tablo[o.silah.rawValue][HareketAd.hafif1.rawValue], z = q.s.hazirlik; return Dunya.hareketGorsel(o.silah, h, k < z ? min(h.hazirlik - 1, max(1, k * h.hazirlik / z)) : h.hazirlik + k - z + 1)
        case .vuruldu, .siper: return "\(on)_vuruldu_\(k < 12 ? 0 : 1)"
        case .havada, .sicra: return "\(on)_vuruldu_0"
        case .yerde: return "\(on)_olum_\(k < 18 ? 4 : 2)"
        case .acik, .sersem, .kukre: return "\(on)_sersem_\(k / 14 % 2)"
        case .olu: return "\(on)_olum_\(min(5, k / 6))"
        }
    }
    /// Kişinin tonu: soğuk donukluk, çan zırhı, düello dışında kalanlar
    func imzaTon(_ q: Dusman, _ c: Cizim) -> Cizim {
        guard q.canli else { return q.tur == .yansima ? c.tonla(0x7fd8ff, 70) : c }
        if q.tur == .yansima { var a = c.tonla(0x7fd8ff, 62); a.saydam = 88; return a }
        if q.im.donuk { return c.tonla(0xa8d0f8, 58) }
        if q.im.zirh > 0 { return c.tonla(0xffe0a0, 34 + kare / 8 % 3 * 5) }
        if imz.duello != 0, imz.duello != q.no, !q.v.boss { return c.tonla(0x5a5688, 55) }
        if q.im.hiz > 0, kare % 10 < 5 { return c.tonla(0xffb0a0, 26) }
        return c
    }
    /// İki nokta arası ince bağ
    private func bag(_ l: inout [Cizim], _ ax: Int, _ ay: Int, _ bx: Int, _ by: Int, _ renk: UInt32, sark: Int = 0) {
        let n = max(1, max(abs(bx - ax), abs(by - ay)) / 3)
        for i in 0...n { let s = sark * 4 * i * (n - i) / (n * n), x = ax + (bx - ax) * i / n, y = ay + (by - ay) * i / n + s; l.append(.kutu(x - 1, y - 1, 3, 4, 0x120d26, saydam: 85)); l.append(.kutu(x, y - 1, 1, 3, i % 2 == 0 ? renk : 0x5a4636)) }
    }
    private func noktalar(_ l: inout [Cizim], _ ax: Int, _ ay: Int, _ bx: Int, _ by: Int, _ renk: UInt32, _ parlak: UInt32, kavis: Int) {
        let n = max(4, (abs(bx - ax) + abs(by - ay)) / 7), bas = kare / 2 % (n + 4)
        for i in 0...n { let y = kavis * 4 * i * (n - i) / (n * n), on = abs(i - bas) < 2, x = ax + (bx - ax) * i / n, Y = ay + (by - ay) * i / n - y; l.append(.kutu(x - (on ? 1 : 0), Y - (on ? 1 : 0), on ? 4 : 2, on ? 4 : 2, on ? parlak : renk, saydam: on ? 100 : 75)) }
    }
    /// Kişilerin arkasında: ip, su altındaki iz, düşülecek yer, duvardaki zıpkın
    func imzaArka(_ l: inout [Cizim], _ ex: (Int) -> Int, _ ey: (Int) -> Int) {
        for z in zeminler where z.tur == .zipkin && !(z.omur < 60 && z.omur / 4 % 2 == 0) {
            let a = ex(z.x0), s = ex(z.x1), Y = ey(z.y); l.append(.kutu(a - 1, Y - 1, s - a + 2, 6, 0x120d26)); l.append(.kutu(a, Y, s - a, 1, 0xe2f0ff)); l.append(.kutu(a, Y + 1, s - a, 2, 0x7e8cb0)); l.append(.kutu(a, Y + 3, s - a, 1, 0x414a6b)); for x in stride(from: a + 5, to: s - 3, by: 11) { l.append(.kutu(x, Y + 1, 3, 3, 0xab7c58)) }
        }
        for q in d where q.canli && !q.uyku || q.canli && q.im.asili {
            let X = ex(q.x), Y = ey(q.y); guard X > -80, X < EKRAN_G + 80 else { continue }
            if q.im.asili {
                if q.tur == .ipteki { let ax = ex(q.im.capaX), ay = ey(q.im.capaY); bag(&l, X, Y - q.v.govde.y1 + 2, ax, ay, 0xc09a56); l.append(.kutu(ax - 5, ay - 2, 11, 4, 0x120d26)); l.append(.kutu(ax - 4, ay - 1, 9, 2, 0x7e5444)) }
                else if harita == nil { bag(&l, X, Y - q.v.govde.y1, X, 0, 0x8a93b8) }
            }
            if q.im.dalgic {      // suyun altında: yalnız halka ve kabarcık
                let f = (kare + q.no * 7) % 40, g = 6 + f / 3; l.append(.kutu(X - g, Y - 1, g * 2, 1, 0x9af6ee, saydam: 90 - f * 2)); l.append(.kutu(X - 9, Y - 2, 18, 3, 0x14334a, saydam: 85)); l.append(.kutu(X - 7, Y - 3, 14, 1, 0x7ea9b6, saydam: 80))
                l.append(.kutu(X - 4 + f / 5 % 3 * 3, Y - 4 - f / 6, 2, 2, 0xe2fffa, saydam: 80)); if q.hal == .saldiri { l.append(.kutu(X - 13, Y - 2, 26, 2, q.kare / 3 % 2 == 0 ? 0xe2fffa : 0x58e0e0)) }
            }
            if q.tur == .madenci, q.hal == .saldiri, q.s.ozel == .dus, q.kare < q.s.hazirlik {      // düşeceği yer
                let Z = ey(q.zem), ic = 15 * q.kare / max(1, q.s.hazirlik); l.append(.kutu(X - 15, Z + 1, 30, 2, 0xe88828, saydam: 80)); l.append(.kutu(X - ic, Z + 1, ic * 2, 2, 0xfff0b0)); l.append(.gorsel("isaret_\(q.s.isaret.rawValue)_\(q.s.hazirlik - q.kare < 9 && q.kare / 2 % 2 == 0 ? 2 : 1)", X, Z - 60))
            }
            if q.tur == .agitci, q.hal == .saldiri, q.s.ozel == .dirilt, q.kare < q.s.hazirlik, let a = imz.olenler.first(where: { $0.no == q.im.hedef }) {      // hangi ölü kalkacak
                let ax = ex(a.x), ay = ey(a.y), g = 14 * q.kare / max(1, q.s.hazirlik); noktalar(&l, X, Y - 34, ax, ay - 6, 0x9060c8, 0xf0d8ff, kavis: 18); l.append(.kutu(ax - g, ay - 1, g * 2, 2, 0xc494f0)); for i in 0..<3 { let h = (kare + i * 13) % 34; l.append(.kutu(ax - 9 + i * 8, ay - 3 - h, 2, 4, 0xe2fffa, saydam: 90 - h * 2)) }
            }
            if susturur(q) {      // susturan halka: içinde Ruh işareti sönük
                let r = ImzaVeri.susUzak, dolu = q.hal == .saldiri && q.s.ozel == .sus && q.kare < q.s.hazirlik ? 64 * q.kare / max(1, q.s.hazirlik) : 0
                for n in 0..<64 { let a = n * 2 + kare / 8 % 2, x = X + Dunya.dalga(a + 32) * r / 256, y = Y - 26 + Dunya.dalga(a) * r * 6 / 2560 - 0, on = n < dolu; l.append(.kutu(x, y, on ? 3 : 2, on ? 3 : 1, on ? 0xf0d8ff : 0x9060c8, saydam: on ? 95 : 55)) }
            }
            if q.tur == .usak, q.hal == .saldiri, q.s.ozel == .kanIc, q.kare < q.s.hazirlik, let a = d.first(where: { $0.no == q.im.hedef && $0.canli }) { noktalar(&l, ex(a.x), ey(a.y) - a.v.govde.y1 / 2, X + q.yon * 6, Y - 32, 0x9a2b5e, 0xf0a8d0, kavis: 12) }
            if q.tur == .yigincik, q.im.sayac > ImzaVeri.birlesBas / 2, let a = d.first(where: { $0.no == q.im.hedef && $0.canli }), q.no < a.no { noktalar(&l, X, Y - 14, ex(a.x), ey(a.y) - 14, 0x9c93a4, 0xf7f0dc, kavis: 10) }
        }
        if imz.ruzgarKare > 0 { let X = ex(imz.ruzgarX), Z = ey(o.zem); for i in 0..<9 { let t = (kare * 7 + i * 41) % ImzaVeri.ufleUzak, x = X + imz.ruzgar * (16 + t); l.append(.kutu(x - 10, Z - 8 - i * 6 % 44, 14 + i % 3 * 5, 1, i % 2 == 0 ? 0xf7f0dc : 0xffb870, saydam: 70 - t * 50 / ImzaVeri.ufleUzak)) } }
    }
    /// Yerde kalanlar
    func imzaAlanCiz(_ a: Alan, _ l: inout [Cizim], _ X: Int, _ Y: Int, _ s: Int) {
        switch a.tur {
        case .cukur: l.append(.gorsel("cukur_\(a.kare < 6 ? 0 : 1)", X, Y, saydam: s))
        case .su, .buzlu:
            let buz = a.tur == .buzlu, w = a.yar * min(10, a.kare + 2) / 10
            l.append(.kutu(X - w, Y - 1, w * 2, 3, 0x14334a, saydam: s * 8 / 10)); l.append(.kutu(X - w + 3, Y - 1, w * 2 - 6, 1, buz ? 0xf0ffff : 0x7ea9b6, saydam: s))
            if buz { for i in 0..<5 { let x = X - w + 5 + i * (w * 2 - 10) / 4, h = 3 + i * 7 % 5; l.append(.kutu(x, Y - 1 - h, 2, h, 0xaee2f0, saydam: s)); l.append(.kutu(x, Y - 2 - h, 1, 1, 0xffffff, saydam: s)) } }
            else { let f = (kare / 2 + a.x) % (max(1, w) * 2 - 6); l.append(.kutu(X - w + f, Y - 1, 7, 1, 0xe2fffa, saydam: s)) }
        case .kapan: let kur = a.kare > ImzaVeri.kapanKur; l.append(.gorsel("kapanyer_\(a.can <= 0 ? 2 : (kur ? 1 : 0))", X, Y, saydam: s)); if a.can > 0, kur, kare / 10 % 3 == 0 { l.append(.kutu(X - 1, Y - 5, 2, 1, 0xfff0b0)) }
        case .ors: l.append(.gorsel("orsyer_0", X, Y, saydam: s)); if kare / 12 % 2 == 0 { l.append(.gorsel("parilti_0", X + 5, Y - 18)) }
        case .cubuk: l.append(.gorsel("cubuk_\(a.kare < 12 ? 0 : 1 + kare / 5 % 2)", X, Y - max(0, 40 - a.kare * 5), saydam: s))
        case .sancak: l.append(.gorsel("sancak_\(a.can <= 0 ? 3 : kare / 8 % 3)", X, Y, saydam: s)); if a.can > 0 { let g = ImzaVeri.sancakUzak, t = kare * 2 % 60; l.append(.kutu(X - g * t / 60, Y + 1, g * t / 30, 1, 0xffd870, saydam: 60 - t)); for i in 0..<a.can { l.append(.kutu(X - a.can * 3 + i * 6 + 1, Y - 74, 4, 3, 0xffd870)) } }
        default: break
        }
    }
    /// Düşmanın üstünde: dostundan aldığı güç, elindeki bıçaklar, taklit edeceği silah
    func imzaUst(_ q: Dusman, _ l: inout [Cizim], _ X: Int, _ ust: Int) {
        var x = X + 17
        if q.im.zirh > 0 { l.append(.gorsel("imza_0", x, ust - 4)); x += 11 }
        if q.im.sancak > 0 { l.append(.gorsel("imza_1", x, ust - 4)); x += 11 }
        if q.im.hiz > 0 { l.append(.gorsel("imza_2", x, ust - 4)) }
        if q.tur == .soytari, !q.im.dalgic { for i in 0..<q.im.bicak { let a = (kare * 2 + i * 128 / 3) % 128, c = Dunya.dalga(a), s = Dunya.dalga(a + 32); l.append(.gorsel("soybicak_\((kare / 4 + i) % 4)", X + s * 15 / 256, ust - 10 + c * 7 / 256)) } }
        if q.tur == .cirak, q.hal == .saldiri, q.s.kosul == .imza, q.kare < q.s.hazirlik, let y = imz.sonYetenek { l.append(.gorsel("silah_\(y.silah.rawValue)", X, ust - 42)) }
        if q.tur == .yigincik, q.im.sayac > ImzaVeri.birlesBas / 2 { let n = min(12, q.im.alt > 0 ? 12 * q.im.alt / ImzaVeri.birlesSon : 0); for (i, p) in Dunya.bozHalka.enumerated() { l.append(.kutu(X + p.0 * 7 / 10, ust - 12 + p.1 * 7 / 10, i < n ? 2 : 1, i < n ? 2 : 1, i < n ? 0xffb048 : 0xd3c9bd)) } }
        if q.im.calinan > 0 { l.append(.kutu(X - 1, ust - 8 - kare / 6 % 2, 4, 4, 0x120d26)); l.append(.kutu(X, ust - 7 - kare / 6 % 2, 2, 2, 0x9af6ee)) }
        if q.no == imz.duello { l.append(.kutu(X - 12, ust - 5, 24, 1, 0xffd870, saydam: 90)) }
        if q.uyku == false, q.im.es != 0, q.hal == .dolan { l.append(.kutu(X + q.yon * 15 - 1, ust + 4, 2, 34, 0xffe08c, saydam: 40 + kare / 8 % 3 * 10)) }
    }
    static func dalga(_ a: Int) -> Int { let b = ((a % 128) + 128) % 128, c = b % 64, s = sinus[min(16, (c <= 32 ? c : 64 - c) / 2)]; return b < 64 ? s : -s }
    /// Çalınan bıçaklar çevrende döner; sonraki vuruşunla uçar
    func calintiCiz(_ l: inout [Cizim], _ X: Int, _ Y: Int) {
        for i in 0..<imz.calinti { let a = (kare * 2 + i * 128 / 3) % 128; l.append(.gorsel("soybicak_\((kare / 5 + i) % 4)", X + Dunya.dalga(a + 32) * 18 / 256, Y - 34 + Dunya.dalga(a) * 8 / 256, saydam: 90)) }
    }
}
