// Kaydı cihazdan cihaza taşıma: ağ yok. Kayıt bir mesaja sığan metne çevrilir, oyuncu kendine yollar, öbür cihazda panodan okunur.
/// Kabuktan istenen iş: paylaşma penceresini aç, panodaki yazıyı getir (cevabı: kayitGeldi)
enum KabukIstek { case kayitPaylas, panoOku }

/// "[AOD1 <base64> <denetim>]": önünde arkasında yazı olabilir, mesaj uygulamasının böldüğü satırlar sorun çıkarmaz. Biçimlendirme sayılan * _ ~ hiç geçmez.
enum KayitMetni {
    static let bas = Array("[AOD1".utf8), abc = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/".utf8), enCok = 400_000
    static func denetim(_ b: [UInt8]) -> UInt32 { var c = ~UInt32(0); for x in b { c ^= UInt32(x); for _ in 0..<8 { c = c >> 1 ^ (c & 1 == 1 ? 0xedb8_8320 : 0) } }; return ~c }
    static func yaz(_ b: [UInt8]) -> String {
        var r = bas + [32]; var i = 0
        while i < b.count { let n = min(3, b.count - i), v = UInt32(b[i]) << 16 | (n > 1 ? UInt32(b[i + 1]) << 8 : 0) | (n > 2 ? UInt32(b[i + 2]) : 0); for j in 0...n { r.append(abc[Int(v >> UInt32(18 - 6 * j) & 63)]) }; i += 3 }
        r.append(32); let d = denetim(b); for j in (0..<8).reversed() { r.append(Array("0123456789abcdef".utf8)[Int(d >> UInt32(j * 4) & 15)]) }
        return String(decoding: r + [93], as: UTF8.self)
    }
    /// Metindeki son sağlam kayıt; yoksa nil (eksik kopyalanmış, değişmiş ya da başka bir yazı)
    static func oku(_ s: String) -> [UInt8]? {
        let m = Array(s.utf8.prefix(enCok)); var son: [UInt8]? = nil, i = 0
        while i + bas.count < m.count {
            guard m[i] == 91, Array(m[i..<i + bas.count]) == bas else { i += 1; continue }
            var j = i + bas.count, v: [UInt8] = []; while j < m.count, m[j] != 93, m[j] != 91 { if let k = abc.firstIndex(of: m[j]) { v.append(UInt8(k)) }; j += 1 }
            if j < m.count, m[j] == 93, let b = coz(v) { son = b }; i = j
        }
        return son
    }
    private static func coz(_ v: [UInt8]) -> [UInt8]? {
        guard v.count > 8, (v.count - 8) % 4 != 1 else { return nil }; let g = v.dropLast(8); var d: UInt32 = 0
        for k in v.suffix(8) { let c = abc[Int(k)]; guard let n = c >= 48 && c <= 57 ? c - 48 : (c >= 97 && c <= 102 ? c - 87 : nil) else { return nil }; d = d << 4 | UInt32(n) }
        var r: [UInt8] = [], t: UInt32 = 0, bit = 0; for k in g { t = t << 6 | UInt32(k); bit += 6; if bit >= 8 { bit -= 8; r.append(UInt8(truncatingIfNeeded: t >> UInt32(bit))) } }
        return denetim(r) == d ? r : nil
    }
}

extension Oyun {
    /// Yolculuğun tek satırlık özeti
    static func ozet(_ k: Kahraman) -> String { k.basladi ? "SEVİYE \(k.seviye) · \(sureYaz(k.sure))\(k.tur > 0 ? " · YOLCULUK \(k.tur + 1)" : "")" : (k.kuyuRekor > 0 ? "KUYU REKORU \(k.kuyuRekor)" : "YOLCULUK YOK") }
    /// Gönderilecek kayıt hazır olsun diye önce oynanan bölümdeki son hâl kayda geçer
    func kayitGonder() { if deneme == nil, w.bolum != nil, yigin.first != .baslik { kahKaydet() }; kayitNot = ""; kabukIstek = .kayitPaylas }
    /// Mesajın bütünü: ne olduğu, öbür cihazda ne yapılacağı, kaydın kendisi
    func paylasMetni(_ kayit: [UInt8]) -> String { "Acolyte of Death kaydı · \(Oyun.ozet(ayar.kah))\nBu mesajın tamamını kopyala. Öbür cihazda oyunu aç: AYARLAR, KAYIT AKTAR, PANODAN AL.\n\n" + KayitMetni.yaz(kayit) }
    /// Kabuk panodaki ya da paylaşılan yazıyı getirdi. Hiçbir şey değişmez: oyuncu iki kaydı yan yana görüp onaylar.
    func kayitGeldi(_ metin: String?, _ coz: ([UInt8]) -> Ayarlar?) {
        if ekran != .kayit { if gecis != nil { return }; duraklat(); ac(.kayit) }
        gelenKayit = nil; guard let m = metin, !m.isEmpty else { kayitNot = "Panoda yazı yok. Önce mesajı kopyala."; cal("bos"); return }
        guard let b = KayitMetni.oku(m), let a = coz(b), a.kah.basladi || a.kah.kuyuRekor > 0 else { kayitNot = "Kopyalanan yazıda sağlam bir kayıt yok. Mesajın tamamını kopyala."; cal("bos"); return }
        gelenKayit = a; kayitNot = ""; odak = nil; cal("menu", .orta)
    }
    /// Yolculuk ve zorluk gelir; düğme yerleri, ses ve his bu cihazın kendisinde kalır
    func kayitKullan() {
        guard let g = gelenKayit, gecis == nil else { return }; cal("basla", .orta)
        karart { [self] in gelenKayit = nil; ayar.kah = g.kah; ayar.enIyiTur = max(ayar.enIyiTur, g.enIyiTur); ayar.ipucu = g.ipucu; ayar.kuyu = g.kuyu; ayar.oyun.zorluk = g.oyun.zorluk; ayarDegisti = true; baslikKur(); cal("seviye", .cift) }
    }
    func kayitEkrani(_ u: Ui) {
        u.panel(62, 26, 320, 198, "KAYIT AKTAR"); let var_ = ayar.kah.basladi || ayar.kah.kuyuRekor > 0
        if let g = gelenKayit {
            for (i, (a, k)) in [("GELEN KAYIT", g.kah), ("BU CİHAZDAKİ", ayar.kah)].enumerated() { let y = 54 + i * 46; u.kutu(76, y, 292, 38, 0x1b1636, saydam: 80); u.cerceve(76, y, 292, 38, i == 0 ? 0x9af6ee : 0x352e58); u.yazi(a, 86, y + 5, i == 0 ? "r" : "s"); u.yazi(Oyun.ozet(k), 86, y + 19, i == 0 ? "k" : "a") }
            u.metin(var_ ? "Kullanırsan bu cihazdaki yolculuğun yerine geçer." : "Kullanınca DEVAM ET ile kaldığın yerden sürer.", 222, 150, 290, "s", orta: true)
            u.dugme("VAZGEÇ", 76, 190, 140, ilk: true) { [self] in gelenKayit = nil; cal("geri") }; u.dugme("BUNU KULLAN", 228, 190, 140) { [self] in kayitKullan() }
            return
        }
        u.yazi("BU CİHAZDA: \(Oyun.ozet(ayar.kah))", 222, 48, "k", orta: true)
        u.dugme("KAYDI GÖNDER", 76, 66, 292, 25, acik: var_) { [self] in kayitGonder() }; u.metin("Kaydını kendine mesaj ya da e-posta olarak yolla.", 222, 95, 290, "s", orta: true)
        u.dugme("PANODAN AL", 76, 124, 292, 25, ilk: true) { [self] in kayitNot = ""; kabukIstek = .panoOku }
        u.metin(kayitNot.isEmpty ? "Öbür cihazdan gelen mesajı kopyala, sonra buna bas." : kayitNot, 222, 153, 290, kayitNot.isEmpty ? "s" : "a", orta: true)
        u.dugme("< GERİ", 76, 190, 64) { [self] in kayitNot = ""; geri() }
    }
}
