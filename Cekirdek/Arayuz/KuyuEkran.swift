// Dipsiz Kuyu'nun ekranları: giriş, dalga arası lütuf seçimi, iniş sonu; oyun içi derinlik göstergesi.
extension Oyun {
    /// Lütuf ekranı, dövüş biterken basılan düğmeyle yanlışlıkla seçilmesin diye biraz sonra açılır
    static let lutufKilit = 26
    static func odulYaz(_ s: String) -> String { s.split(separator: " ").map { p in let q = p.split(separator: ":"), n = q.count > 1 ? Int(q[1]) ?? 1 : 1, ad = q[0] == "silah" ? SilahAd.allCases.first { "\($0)" == String(q[1]) }.map { SilahVeri.bilgi[$0.rawValue].ad } ?? "" : ["tas": "DÖVME TAŞI", "puan": "YOL PUANI", "kul": "KÜL"][String(q[0])] ?? ""; return n > 1 ? "\(n) \(ad)" : ad }.joined(separator: ", ") }

    // MARK: giriş
    func kuyuEkrani(_ u: Ui) {
        let r = ayar.kah.kuyuRekor, b = Array(KuyuVeri.baslar(r).suffix(5)); u.panel(62, 26, 320, 198, "DİPSİZ KUYU"); u.gorsel("ayrac_0", 222, 50)
        u.metin("Dibi yok. Her dalgadan sonra bir lütuf seçersin, her beşinci dalgada bir boss bekler. Düşersen topladığın kül sende kalır.", 222, 60, 290, orta: true)
        u.yazi("REKOR", 84, 106, "s"); u.yazi(r > 0 ? "DERİNLİK \(r)" : "HENÜZ YOK", 360, 106, "k", sag: true)
        if let (d, s) = KuyuVeri.esik.first(where: { $0.0 > ayar.kah.kuyuEsik }) { u.yazi("DERİNLİK \(d) ÖDÜLÜ", 84, 122, "s"); u.yazi(Oyun.odulYaz(s), 360, 122, "r", sag: true) }
        let q = ayar.kuyu; u.yazi(q != nil ? "YENİ İNİŞ YARIM KALANI SİLER" : (b.count > 1 ? "NEREDEN BAŞLA" : "HAZIR OLUNCA"), 222, 143, "s", orta: true)
        let g = b.count > 1 ? 52 : 140, x0 = 222 - (b.count * (g + 6) - 6) / 2
        for (i, d) in b.enumerated() { u.dugme(b.count > 1 ? "\(d)" : "KUYUYA İN", x0 + i * (g + 6), 159, g, 26, ilk: q == nil && i == b.count - 1) { [self] in cal("basla", .orta); kuyuBasliktan = yigin.first == .baslik; karart { [self] in kuyuyaGir(d) } } }
        if let q { u.dugme("İNİŞE DEVAM ET · \(q.derinlik)", 84, 192, 170, 26, ilk: true) { [self] in kuyuSurdur() }; u.dugme("VAZGEÇ", 262, 192, 98, 26) { [self] in geri() } } else { u.dugme("VAZGEÇ", 172, 192, 100) { [self] in geri() } }
    }

    // MARK: lütuf
    func lutufEkrani(_ u: Ui) {
        guard let k = w.kuyu else { return }
        let hazir = ekranKare > Oyun.lutufKilit, n = k.secenek.count, g = 130, ara = 8, x0 = 222 - (n * (g + ara) - ara) / 2
        if u.cizer { adYaz(k.buyuk ? "BÜYÜK GÜÇ" : "LÜTUF SEÇ", 10, 100, &u.l) }
        u.yazi(k.gecildi ? "DERİNLİK \(k.derinlik) GEÇİLDİ" : "ATLADIĞIN KATLARIN HAKKI: \(k.secim)", 222, 36, "s", orta: true)
        for (i, l) in k.secenek.enumerated() {
            let x = x0 + i * (g + ara), y = 52 + max(0, 12 + i * 4 - ekranKare) * 4, h = 160, once = l.kume.map { w.kumeSay($0) } ?? 0, say = k.say(l), b = !u.cizer || u.odak == nil || u.odak == i
            u.kutu(x, y, g, h, 0x120e26, saydam: 95); u.kutu(x + 1, y + 1, g - 2, 15, l.renk, saydam: 22); u.cerceve(x, y, g, h, l.renk, saydam: b ? 100 : 55); u.cerceve(x + 2, y + 2, g - 4, h - 4, 0x2c2552)
            u.yazi(l.tur, x + g / 2, y + 3, "s", orta: true)
            if u.cizer { u.l.append(.isik("isik_0", x + g / 2, y + 36, saydam: 34 + sayac / 7 % 4 * 5, ton: l.renk)) }
            u.gorsel(l.ikon, x + g / 2 - 11, y + 25); if say > 0 { u.yazi("\(say + 1)", x + g / 2 + 16, y + 34, "r") }
            u.metin(l.ad, x + g / 2, y + 54, g - 10, "k", orta: true, ara: 12); u.metin(l.acik, x + g / 2, y + (Yazi.sar(Yazi.buyuk(l.ad), g - 10).count > 1 ? 79 : 69), g - 12, "a", orta: true, ara: 11)
            if let q = l.kume { u.kutu(x + 8, y + h - 29, g - 16, 1, once > 0 ? 0xffc850 : 0x352e58); u.yazi("\(q.ad) \(once + 1)", x + g / 2, y + h - 26, once > 0 ? "k" : "s", orta: true); u.yazi(once > 0 ? "KÜMESİ %\(KumeVeri.artis) BÜYÜR" : "YENİ KÜME", x + g / 2, y + h - 14, once > 0 ? "a" : "s", orta: true) }      // aynı kümenin ikincisi birinciyi büyütür
            u.bolge(x, y, g, h, acik: hazir, ilk: i == min(1, n - 1)) { [self] in lutufSec(i) }
        }
        let b = KuyuVeri.yenileBedel(k.yenile, k.derinlik); u.dugme("BAŞKA ÜÇ: \(b) KÜL", 14, 218, 118, 22, acik: hazir && w.kah.kul >= b) { [self] in w.lutufYenile(); kahKaydet(); kuyuYaz(); cal("menu"); ekranKare = 8 }
        let s = "\(w.kah.kul)"; u.yazi(s, 430, 222, "r", sag: true); u.gorsel("kul_ikon", 416 - Yazi.en(s), 225)
        lutufDizisi(u, 262, 218, 216)
    }
    /// Toplanan lütuflar yan yana; sığmazsa üst üste kayar
    func lutufDizisi(_ u: Ui, _ orta: Int, _ y: Int, _ en: Int) {
        guard let k = w.kuyu, !k.lutuflar.isEmpty else { return }
        var l: [(Lutuf, Int)] = []; for q in k.lutuflar { if let i = l.firstIndex(where: { $0.0 == q }) { l[i].1 += 1 } else { l.append((q, 1)) } }
        let ara = min(25, (en - 22) / max(1, l.count - 1)), x0 = orta - ((l.count - 1) * ara + 22) / 2
        for (i, q) in l.enumerated() { u.gorsel(q.0.ikon, x0 + i * ara, y); if q.1 > 1 { u.yazi("\(q.1)", x0 + i * ara + 15, y + 11, "k") } }
    }

    // MARK: iniş sonu
    func kuyuSonEkrani(_ u: Ui) {
        guard let k = w.kuyu else { return }
        let yeni = k.gecilen > k.eskiRekor && k.gecilen > 0; u.panel(72, 14, 300, 222); if u.cizer { adYaz("DERİNLİK \(k.gecilen)", 26, 100, &u.l) }
        u.yazi(yeni ? "YENİ REKOR" : "REKOR: DERİNLİK \(max(k.eskiRekor, k.gecilen))", 222, 54, yeni ? "k" : "s", orta: true)
        for (i, (a, b)) in [("BİÇİLEN", "\(k.bicilen)"), ("TOPLANAN KÜL", "\(k.kul)"), ("KUSURSUZ DALGA", "\(k.kusursuz)"), ("SÜRE", "\(k.sure / 3600) DK \(k.sure / 60 % 60) SN")].enumerated() { u.yazi(a, 100, 74 + i * 15, "s"); u.yazi(b, 344, 74 + i * 15, "k", sag: true) }
        if k.lutuflar.isEmpty { u.metin("Her geçilen dalga bir lütuf verir.", 222, 146, 270, "s", orta: true) } else { u.yazi("TOPLADIKLARIN", 222, 138, "s", orta: true); lutufDizisi(u, 222, 156, 270) }
        let ac = ekranKare > 20
        u.dugme("BİR DAHA", 90, 194, 128, 28, acik: ac, ilk: true) { [self] in cal("basla", .orta); karart { [self] in kuyuyaGir(k.ilk) } }
        u.dugme(kuyuBasliktan ? "AÇILIŞ" : "SIĞINAK", 228, 194, 128, 28, acik: ac) { [self] in cal("menu"); karart { [self] in if kuyuBasliktan { baslikKur() } else { bolumeGir(0, kapi: 5, tasi: false) } } }
    }

    // MARK: oyun içi
    func kuyuHud(_ k: Kuyu, _ b: Bolum, _ l: inout [Cizim]) {
        Yazi.yaz("DERİNLİK \(k.derinlik)", 222, 7, ton: k.derinlik > k.eskiRekor && k.eskiRekor > 0 ? "k" : "a", orta: true, &l)
        for i in 0..<KuyuVeri.kat {      // katın dalgaları: biten dolu, süren yanıp söner, sonuncusu boss
            let x = 196 + i * 12, dolu = i < k.dalgaNo || i == k.dalgaNo && k.gecildi, bu = i == k.dalgaNo && !k.gecildi
            if i == KuyuVeri.kat - 1 { l.append(.gorsel("harita_boss", x, 22, saydam: dolu || bu && sayac / 12 % 2 == 0 ? 100 : 40)) }
            else { l.append(.kutu(x, 23, 6, 5, 0x0d0b18)); l.append(.kutu(x + 1, 24, 4, 3, dolu || bu && sayac / 12 % 2 == 0 ? (k.olaylar.indices.contains(i) && k.olaylar[i] != nil ? 0xffc850 : 0x58e0e0) : (k.olaylar.indices.contains(i) && k.olaylar[i] != nil ? 0x8a6428 : 0x453d70))) }
        }
        if k.faz == .bekle, b.adKare == 0, b.bossKare == 0, w.o.hal != .olu, k.secim == 0 { adYaz("DERİNLİK \(k.derinlik)", b.bildirimler.isEmpty ? 74 : 104, min(100, k.kare * 7, (KuyuVeri.bekle + 14 - k.kare) * 7), &l) }
    }
}
