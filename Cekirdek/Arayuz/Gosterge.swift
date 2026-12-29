// Oyun içi göstergeler: can, Ruh, silahlar, kül, ahenk, boss, bildirim, tabela yazısı, dokunma düğmeleri.
extension Oyun {
    /// Yazı içindeki {vur} gibi sözlerin resmi: dokunmada düğmenin küçüğü, kolda tuşun kendisi
    func sozIkon(_ s: String) -> (String, Int)? {
        if s.hasPrefix("i_") { return ("isaret_\(s.dropFirst(2))_1", 18) }
        guard let e = Eylem(rawValue: s) else { return nil }
        if !kolda { return e == .yetenek ? ("yet_\(w.o.silah.rawValue)_0", 21) : ("mini_" + (e == .agir ? "vur" : e.rawValue), 11) }      // yetenek düğmesinde silahın kendi simgesi durur
        let i = KolVeri.ikon(e, ayar.kolDuzen); return (i, ["tus_lb", "tus_rb", "tus_lt", "tus_rt"].contains(i) ? 17 : 13)
    }
    func panelCiz(_ l: inout [Cizim], _ x: Int, _ y: Int, _ g: Int, _ h: Int, saydam: Int = 82, kose: Bool = false) {
        l.append(.kutu(x, y, g, h, 0x0d0b18, saydam: saydam)); l.append(.kutu(x, y, g, 1, 0x5a5284, saydam: saydam)); l.append(.kutu(x, y + h - 1, g, 1, 0x5a5284, saydam: saydam)); l.append(.kutu(x, y, 1, h, 0x5a5284, saydam: saydam)); l.append(.kutu(x + g - 1, y, 1, h, 0x5a5284, saydam: saydam))
        if kose { l.append(.gorsel("kose_0", x - 2, y - 2)); l.append(.gorsel("kose_0", x + g + 2, y - 2, ters: true)) }
    }
    /// Sol üst can ve Ruh, sağ üst kül ve ahenk kendi kenarına yaslanır; yazılar ve boss canı ortada durur
    func hud(_ l: inout [Cizim]) {
        if ekran != .duzen { Yerlesim.kaydir(Yerlesim.sol, &l) { canHud(&$0) } }      // düğmeler taşınırken o köşede ayar satırı durur
        if let b = w.bolum { if w.test == nil { Yerlesim.kaydir(Yerlesim.sag, &l) { kulHud(&$0) } }; Yerlesim.kaydir(Yerlesim.orta, &l) { bolumHud(b, &$0) } } else { Yerlesim.kaydir(Yerlesim.orta, &l) { turHud(&$0) } }
        if w.ahenkSeviye > 0 { Yerlesim.kaydir(Yerlesim.sag, &l) { ahenkHud(&$0) } }
        if w.test?.olcum == true, ekran == .oyun { Yerlesim.kaydir(Yerlesim.sol, &l) { olcumHud(&$0) }; Yerlesim.kaydir(Yerlesim.orta, &l) { zamanlamaHud(&$0) } }
    }
    private func canHud(_ l: inout [Cizim]) {
        let o = w.o, g = min(160, 104 * w.nit.can / 100), en = max(1, w.nit.can)
        l.append(.kutu(9, 9, g + 4, 11, 0x0d0b18)); l.append(.kutu(10, 10, g + 2, 9, 0x5a5284)); l.append(.kutu(11, 11, g, 7, 0x1b1636))
        l.append(.kutu(11, 11, g * min(en, o.gecikenCan) / en, 7, 0xf7f0dc)); if o.can > 0 { let k = max(1, g * min(en, o.can) / en), az = o.can * 100 / en <= 28 && sayac / 10 % 2 == 0; l.append(.kutu(11, 11, k, 7, az ? 0xb06a9c : 0x8a78c8)); l.append(.kutu(11, 11, k, 2, 0xc494f0)) }
        // Ruh yolu: geri gelebilecek can, eşik çizgisi, tutulan yangın, taşan Ruh, hayaletler
        if o.adakBorc > 0 { let a = max(0, g * o.can / en), k = min(g - a, max(1, g * o.adakBorc / en)); l.append(.kutu(11 + a, 11, k, 7, sayac / 8 % 2 == 0 ? 0xd05068 : 0x8a3048)) }
        if w.nit.etki.contains(.esikte) { l.append(.kutu(11 + g / 2, 9, 1, 11, w.esikte ? 0xffc850 : 0x9a90c0)) }
        if o.yangin > 0 { l.append(.kutu(10, 41, 70, 2, 0x0d0b18)); l.append(.kutu(10, 41, 70 * o.yangin / RuhVeri.yangin, 2, o.yangin == RuhVeri.yangin && sayac / 8 % 2 == 0 ? 0xfff0c0 : 0xff9040)) }
        if o.tasan > 0, o.ruh >= OyuncuVeri.ruhEnCok { l.append(.kutu(10, 39, 70 * min(o.tasan, RuhVeri.tasma) / RuhVeri.tasma, 1, 0x9af6ee)) }
        for (n, y) in w.yoldaslar.enumerated() { l.append(.kutu(90 + n * 9, 33, 7, 5, 0x0d0b18)); l.append(.kutu(91 + n * 9, 34, 5, 3, y.omur < 120 && sayac / 6 % 2 == 0 ? 0x2a6a76 : 0x60e8e8)) }
        if o.siperDenge < 100 { l.append(.kutu(11, 20, g * o.siperDenge / 100, 2, 0xffc850)) }
        for i in 0..<5 { let dolu = o.ruh >= (i + 1) * 100; l.append(.gorsel("ruh_\(dolu ? 1 : 0)", 17 + i * 14, 31 + (o.ruh >= 500 && (sayac / 6 + i) % 5 == 0 ? -1 : 0))); if !dolu && o.ruh > i * 100 { let k = (o.ruh - i * 100) / 14; l.append(.kutu(14 + i * 14, 36 - k, 7, k, 0x2aa6b4)) } }
        if w.sustu { l.append(.kutu(9, 30, 74, 1, 0x120d26)); l.append(.kutu(9, 31, 74, 2, sayac / 10 % 2 == 0 ? 0xc494f0 : 0x9060c8)); l.append(.kutu(9, 33, 74, 1, 0x120d26)) }      // Suskun: Ruh'un üstü çizik
        for i in 0..<w.nit.kacinHak { l.append(.kutu(90 + i * 9, 27, 7, 3, 0x0d0b18)); l.append(.kutu(90 + i * 9, 27, i < o.hak ? 7 : (i == o.hak ? 7 * (w.nit.kacinDolum - o.hakDolum) / max(1, w.nit.kacinDolum) : 0), 3, i < o.hak ? 0xf7f0dc : 0x7e8cb0)) }
        if kolda { kolGosterge(&l) }
    }
    private func kulHud(_ l: inout [Cizim]) { let k = "\(w.kah.kul)", X = 374 - Yazi.en(k); l.append(.gorsel("kul_ikon", X - 12, 12 - (w.kulParla > 20 ? 1 : 0))); Yazi.yaz(k, X, 9, ton: w.kulParla > 0 ? "r" : "a", &l) }
    private func ahenkHud(_ l: inout [Cizim]) {
        let s = w.ahenkSeviye, e = EtkiVeri.ahenkEsik, alt = e[s], ust = s + 1 < e.count ? e[s + 1] : EtkiVeri.ahenkEnCok, ad = EtkiVeri.ahenkAd[s], x = 374 - Yazi.en(ad), y = 26 - (w.ahenkParla > 16 ? 2 : 0)
        Yazi.yaz(ad, x, y, ton: w.ahenkParla > 0 && w.ahenkParla / 3 % 2 == 0 ? "a" : (s >= 4 ? "k" : "r"), &l); l.append(.kutu(334, 40, 40, 2, 0x1b1636)); l.append(.kutu(334, 40, 40 * min(ust - alt, w.ahenk - alt) / max(1, ust - alt), 2, s >= 4 ? 0xffc850 : 0x58e0e0))
    }
    /// Kolla oynarken düğmelerin yerine: takılı silahlar, yetenekler, iksir
    private func kolGosterge(_ l: inout [Cizim]) {
        let o = w.o, s = o.silah.rawValue
        l.append(.gorsel("silah_\(s)", 12, 42)); if o.silahlar.count > 1 { l.append(.gorsel("silah_\(o.silahlar[1 - o.elde].rawValue)", 38, 42, saydam: 40)); l.append(.gorsel(KolVeri.ikon(.degis, ayar.kolDuzen), 40, 62, saydam: 70)) }
        let h = SilahVeri.tablo[s][HareketAd.yet1.rawValue]; l.append(.gorsel("yet_\(s)_0", 68, 42, saydam: w.kanBedel(h.bedel) != nil ? 100 : 35)); l.append(.gorsel(KolVeri.ikon(.yetenek, ayar.kolDuzen), 69, 62, saydam: 70))
        l.append(.gorsel("iksir", 96, 42, saydam: o.iksir > 0 ? 100 : 35)); Yazi.yaz("\(o.iksir)", 112, 50, ton: "k", &l); l.append(.gorsel(KolVeri.ikon(.iksir, ayar.kolDuzen), 100, 63, saydam: 70))
    }
    private func bolumHud(_ b: Bolum, _ l: inout [Cizim]) {
        // boss canı: ayak çizgisinin altında, ortada
        if b.arenalar.contains(where: { $0.boss && $0.durum == 1 }) { bossHud(b.bossAd, &l) }
        if let k = w.kuyu { kuyuHud(k, b, &l) }
        // bölüm adı; bildirim varsa onun altında durur
        let bildirim = b.bildirimler.first ?? duyuru, kural = bossYazisi, baslikY = bildirim == nil && kural == nil ? 74 : 104
        if b.adKare > 0, b.bossKare == 0, w.o.hal != .olu { let s = min(100, min(b.adKare * 4, (151 - min(150, b.adKare)) * 5)); adYaz(b.v.ad, baslikY, s, &l) }
        if b.bossKare > 0 { let s = min(100, min(b.bossKare * 4, (170 - b.bossKare) * 6)); adYaz(b.bossAd, baslikY, s, &l) }
        // bildirim: bulunan eşya, açılan yol
        if let q = bildirim { bildirimCiz(q, &l) }
        else if let k = kural { yaziPanel(k.0, k.1, &l) }
        else if b.yaziKare > 0, !b.yazi.isEmpty, b.adKare < 20 || b.v.no != 0 { yaziPanel(b.yazi, b.yaziKare * 100 / 12, &l) }
        else if let i = ipucu, b.adKare < 20 { yaziPanel(i.satir.metin, min(12, i.kare, IpucuVeri.sure - i.kare) * 100 / 12, &l) }
        if b.kararma > 0 { l.append(.kutu(-Yerlesim.orta, 0, EKRAN_G, EKRAN_Y, 0x0d0b18, saydam: min(100, b.kararma * 9))) }
        if w.o.hal == .olu, w.olumSayac > 26 {
            let s = min(100, (w.olumSayac - 26) * 4); l.append(.kutu(-Yerlesim.orta, 58, EKRAN_G, 46, 0x0d0b18, saydam: s * 7 / 10)); adYaz("BİÇİLDİN", 68, s, &l)
            if w.olumSayac > (w.bossta && w.kuyu == nil ? 34 : 62) { Yazi.yaz(w.kuyu != nil ? "KÜLÜN SENDE KALDI" : (w.kah.dusenKul > 0 ? (w.bossta ? "KÜLÜN KAPININ İÇİNDE, BİR DAHA" : "KÜLÜN DÜŞTÜĞÜN YERDE BEKLİYOR") : "BİR DAHA"), 222, 88, ton: sayac / 20 % 2 == 0 ? "s" : "a", orta: true, &l) }
        }
    }
    /// Tabela ve ipucu yazısı
    private func yaziPanel(_ m: String, _ a: Int, _ l: inout [Cizim]) {
        let s = Yazi.sar(m, 236, sozIkon), h = s.count * 14 + 8, en = (s.map { Yazi.satirEn($0) }.max() ?? 0) + 18
        let pay = !kolda && m.contains("{yetenek}") ? 3 : 0      // silah simgesi satırdan uzun
        panelCiz(&l, 215 - en / 2, 46 - pay, en, h + pay * 2, saydam: a * 78 / 100); for (i, r) in s.enumerated() { Yazi.yazSatir(r, 215, 50 + i * 14, orta: true, saydam: a, &l) }
    }
    /// Harfleri aralıklı büyük başlık, altında süs çizgisi
    func adYaz(_ s: String, _ y: Int, _ saydam: Int, _ l: inout [Cizim]) {
        let ara = s.count > 18 ? 1 : 3; var g = 0; for h in s { g += Yazi.en(String(h)) + ara }; var x = 222 - (g - ara) / 2
        for h in s { Yazi.yaz(String(h), x, y, ton: "a", saydam: saydam, &l); x += Yazi.en(String(h)) + ara }
        l.append(.gorsel("ayrac_0", 222, y + 19, saydam: saydam))
    }
    func bildirimCiz(_ q: Bildirim, _ l: inout [Cizim]) {
        let ac = min(8, q.kare), alt = Yazi.sar(Yazi.buyuk(q.alt), 190), ik = !q.ikon.isEmpty, en = max(120, max(Yazi.en(q.ad), alt.map { Yazi.satirEn($0) }.max() ?? 0) + (ik ? 50 : 24)), h = 20 + (q.alt.isEmpty ? 0 : alt.count * 13), x = 215 - en / 2, y = 38 + ac
        panelCiz(&l, x, y, en, h, saydam: ac * 11, kose: q.buyuk); guard ac >= 5 else { return }
        if ik { l.append(.gorsel(q.ikon, x + 8, y + (h - 22) / 2)); if q.buyuk { l.append(.isik("isik_0", x + 19, y + h / 2, saydam: 30 + sayac / 6 % 3 * 4, ton: 0xffd080)) } }
        let mx = ik ? x + 36 : 215; Yazi.yaz(q.ad, mx, y + 3, ton: "k", orta: !ik, &l); if !q.alt.isEmpty { for (i, r) in alt.enumerated() { Yazi.yazSatir(r, mx, y + 17 + i * 13, orta: !ik, &l) } }
    }
    private func turHud(_ l: inout [Cizim]) {
        if w.sahne > 0 { Yazi.yaz("TUR \(w.sahne)", 222, 6, ton: "s", orta: true, &l) }
        if w.sahne > 0 && w.turSayac < 70 { Yazi.yaz("TUR \(w.sahne)", 222, 70, ton: "a", orta: true, &l) }
        if w.turBitti > 24 { Yazi.yaz("TEMİZ", 222, 66, ton: "r", orta: true, &l); Yazi.yaz("SIRADAKİ GELİYOR", 222, 82, ton: "s", orta: true, &l) }
        if w.o.hal == .olu && w.olumSayac > 36 || w.o.hal == .olu && w.sahne == 0 { Yazi.yaz("BİÇİLDİN", 222, 64, ton: "a", orta: true, &l); if w.olumSayac > 45 { Yazi.yaz("BİR DAHA", 222, 82, ton: sayac / 20 % 2 == 0 ? "k" : "a", orta: true, &l) } }
        if w.bs != nil, let q = w.d.first(where: { $0.v.boss && !$0.uyku }) { bossHud(w.d.contains { $0.tur == .orsAbi } && w.d.contains { $0.tur == .orsKardes } ? "ÖRS KARDEŞLER" : q.v.ad, &l) }
        if let d = duyuru { bildirimCiz(d, &l) } else if let k = bossYazisi { yaziPanel(k.0, k.1, &l) }
    }
    func dugmeler(_ l: inout [Cizim]) {
        let z = ayar.duzen, b = dok.parmak.values, tasi = ekran == .duzen, gizli = tasi ? [] : gizliDugmeler, o = w.o
        func cubuk(_ x: Int, _ y: Int, _ dx: Int, _ dy: Int, _ s: Int) { for (ad, u, v, r) in [("cubuk_0", x, y, 30), ("cubuk_top_0", x + dx, y + dy, 12)] { var c = Cizim.gorsel(ad, u, v, saydam: s); if TABLET { c.g = r * 3 / 4 }; l.append(c) } }
        if let c = b.first(where: \.cubuk) { let e = Dokunma.enUzak; cubuk(dok.cx, dok.cy, sinirla(c.x - dok.cx, -e, e), sinirla(c.y - dok.cy, -e, e), z.saydamlik) } else { cubuk(Duzen.cubukX, Duzen.cubukY, 0, 0, z.saydamlik / 2) }
        for a in DugmeAd.allCases where !gizli.contains(a) {
            let y = z.al(a), bas = b.contains { $0.dugme == a }
            var s = bas ? 100 : z.saydamlik
            let yet = SilahVeri.tablo[o.silah.rawValue][HareketAd.yet1.rawValue]
            if (a == .ruh && o.ruh < 100 && !w.adakOlur) || (a == .yetenek && w.kanBedel(yet.bedel) == nil) || (a == .iksir && o.iksir == 0) || (a == .kacin && o.hak == 0) { s = s * 45 / 100 }
            // altında dövüşen varsa düğme solar: işaret ve vuruş görünür kalır
            if !bas && !tasi && w.ekranda(y.x, y.y, y.r) { s = s * 45 / 100 }
            if a == .kullan && !tasi { s = 80 + sayac / 8 % 3 * 10 }
            var ad = a.rawValue, ust: String? = nil
            switch a {      // silaha göre değişen düğmeler: boş taban + simge
            case .saldir where o.silah != .tirpan: ad = "bos25"; ust = "silah_\(o.silah.rawValue)"
            case .yetenek: ad = "bos17"; ust = "yet_\(o.silah.rawValue)_0"
            case .degis: ad = "bos17"; ust = "silah_\(o.silahlar.count > 1 ? o.silahlar[1 - o.elde].rawValue : 1)"
            default: break
            }
            if !tasi, let i = ipucu, i.satir.dugme == a, i.kare < IpucuVeri.sure - 12 {      // ipucunun düğmesi: genişleyip sönen halka, tam görünür düğme
                let n = sayac % 40; s = 100; var h = Cizim.gorsel("dugme_bos\(y.r > 21 ? 25 : 17)_1", y.x, y.y, saydam: 90 - n * 2).tonla(0xffc850, 70); h.g = y.r + 2 + n / 5; l.append(h)
            }
            var c = Cizim.gorsel("dugme_\(ad)_\(bas ? 1 : 0)", y.x, y.y, saydam: s); c.g = y.r; l.append(c)       // g: istenen yarıçap (0 = görselin boyu)
            if let u = ust { l.append(.gorsel(u, y.x - 11, y.y - 11, saydam: min(100, s + 14))) }
            if a == .iksir { Yazi.yaz("\(o.iksir)", y.x + 9, y.y + 2, ton: "k", &l) }
            if a == .degis { l.append(.gorsel("mini_degis", y.x + 5, y.y + 5, saydam: s)) }
            if a == .ruh && o.ruh >= 500 { l.append(.gorsel("parilti_\(sayac / 8 % 3)", y.x + 11, y.y - 11)) }
            if tasi && a == secili { for q in [(-1, -1), (1, -1), (-1, 1), (1, 1)] { l.append(.kutu(y.x + q.0 * y.r - 2, y.y + q.1 * y.r - 2, 5, 5, 0xffc850)) } }
        }
    }
}
