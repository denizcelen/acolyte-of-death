// Menüler. Her ekran tek bir kurucu: aynı kod hem çizer hem dokunulacak yerleri verir; görünen ile basılan ayrışmaz. Kolda odak aynı listede gezer.
struct Bolge { var k: Kutu, acik = true, ilk = false, eylem: () -> Void }
final class Ui {
    var l: [Cizim] = [], b: [Bolge] = []
    let cizer: Bool, odak: Int?, sayac: Int
    init(ciz: Bool, odak: Int?, sayac: Int) { cizer = ciz; self.odak = odak; self.sayac = sayac }
    /// Ekranın bütün enini kaplayan kutu
    func tam(_ y: Int, _ h: Int, _ r: UInt32, saydam: Int = 100) { kutu(-Yerlesim.orta, y, EKRAN_G, h, r, saydam: saydam) }
    func kutu(_ x: Int, _ y: Int, _ g: Int, _ h: Int, _ r: UInt32, saydam: Int = 100) { if cizer { l.append(.kutu(x, y, g, h, r, saydam: saydam)) } }
    func gorsel(_ ad: String, _ x: Int, _ y: Int, saydam: Int = 100, ters: Bool = false) { if cizer { l.append(.gorsel(ad, x, y, ters: ters, saydam: saydam)) } }
    func yazi(_ s: String, _ x: Int, _ y: Int, _ t: Character = "a", orta: Bool = false, sag: Bool = false, saydam: Int = 100) { if cizer { Yazi.yaz(s, sag ? x - Yazi.en(s) : x, y, ton: t, orta: orta, saydam: saydam, &l) } }
    /// Sarılan metin; dönen: satır sayısı
    @discardableResult func metin(_ s: String, _ x: Int, _ y: Int, _ en: Int, _ t: Character = "a", orta: Bool = false, ara: Int = 13, ikon: (String) -> (String, Int)? = { _ in nil }) -> Int { let r = Yazi.sar(Yazi.buyuk(s), en, ikon); if cizer { for (i, q) in r.enumerated() { Yazi.yazSatir(q, x, y + i * ara, ton: t, orta: orta, &l) } }; return r.count }
    func cerceve(_ x: Int, _ y: Int, _ g: Int, _ h: Int, _ r: UInt32, saydam: Int = 100) { kutu(x, y, g, 1, r, saydam: saydam); kutu(x, y + h - 1, g, 1, r, saydam: saydam); kutu(x, y, 1, h, r, saydam: saydam); kutu(x + g - 1, y, 1, h, r, saydam: saydam) }
    func panel(_ x: Int, _ y: Int, _ g: Int, _ h: Int, _ baslik: String = "") {
        kutu(x, y, g, h, 0x120e26, saydam: 93); cerceve(x, y, g, h, 0x5a5284); cerceve(x + 2, y + 2, g - 4, h - 4, 0x2c2552)
        gorsel("kose_0", x - 2, y - 2); gorsel("kose_0", x + g + 2, y - 2, ters: true)
        if !baslik.isEmpty { yazi(baslik, x + g / 2, y + 5, "k", orta: true) }
    }
    /// Basılacak yer; odaktaysa çerçevesi altın
    func bolge(_ x: Int, _ y: Int, _ g: Int, _ h: Int, acik: Bool = true, ilk: Bool = false, _ f: @escaping () -> Void) { if odak == b.count { let p = sayac / 10 % 2; cerceve(x - 1 - p, y - 1 - p, g + 2 + p * 2, h + 2 + p * 2, 0xffc850); cerceve(x, y, g, h, 0xffe08c) }; b.append(Bolge(k: Kutu(x, y, x + g, y + h), acik: acik, ilk: ilk, eylem: f)) }
    func dugme(_ s: String, _ x: Int, _ y: Int, _ g: Int, _ h: Int = 24, sec: Bool = false, acik: Bool = true, ilk: Bool = false, ikon: String? = nil, _ f: @escaping () -> Void) {
        kutu(x, y, g, h, sec ? 0x1f4a5c : (acik ? 0x231c46 : 0x18132e)); cerceve(x, y, g, h, sec ? 0x9af6ee : (acik ? 0x5a5284 : 0x352e58)); if sec { kutu(x + 1, y + h - 3, g - 2, 2, 0x58e0e0) }
        if let i = ikon { gorsel(i, x + 5, y + (h - 22) / 2, saydam: acik ? 100 : 35); yazi(s, x + 32, y + h / 2 - 7, sec ? "r" : (acik ? "a" : "s")) } else { yazi(s, x + g / 2, y + h / 2 - 7, sec ? "r" : (acik ? "a" : "s"), orta: true) }
        bolge(x, y, g, h, acik: acik, ilk: ilk, f)
    }
    /// Kare simge düğmesi
    func simge(_ ad: String, _ x: Int, _ y: Int, _ b: Int = 28, sec: Bool = false, var_: Bool = true, isaret: Bool = false, ilk: Bool = false, _ f: @escaping () -> Void) {
        kutu(x, y, b, b, sec ? 0x1f4a5c : 0x1b1636); cerceve(x, y, b, b, sec ? 0x9af6ee : (isaret ? 0xffc850 : 0x453d70)); if var_ { gorsel(ad, x + (b - 22) / 2, y + (b - 22) / 2) } else { yazi("?", x + b / 2, y + b / 2 - 7, "s", orta: true, saydam: 50) }
        bolge(x, y, b, b, acik: var_, ilk: ilk, f)
    }
}

extension Oyun {
    /// Menüler 445'lik tasarımda kurulur; uzun ekranda ortaya kayar
    func bolgeler() -> [Bolge] { let u = Ui(ciz: false, odak: nil, sayac: sayac), k = Yerlesim.orta; ekranKur(u); return k == 0 ? u.b : u.b.map { var b = $0; b.k.x0 += k; b.k.x1 += k; return b } }
    func ciz() -> [Cizim] {
        var l: [Cizim] = []; l.reserveCapacity(320)
        if ekran == .baslik || yigin.first == .baslik { baslikKamera() }
        w.ciz(&l, kutular: kutular || w.test?.kutu == true)
        let u = Ui(ciz: true, odak: kolda ? odak : nil, sayac: sayac)
        if ekran == .oyun || ekran == .duzen { hud(&l) }
        if ekran != .oyun, ekran != .baslik, ekran != .duzen { l.append(.kutu(0, 0, EKRAN_G, EKRAN_Y, 0x0d0b18, saydam: ekran == .harita ? 92 : 62)) }
        if ekran == .oyun && !kolda || ekran == .duzen { dugmeler(&l) }
        Yerlesim.kaydir(Yerlesim.orta, &l) { l in ekranKur(u); l += u.l }
        let k = gecis != nil ? min(100, gecisKare * 9) : min(100, kapanis * 8); if k > 0 { l.append(.kutu(0, 0, EKRAN_G, EKRAN_Y, 0x0d0b18, saydam: k)) }
        return l
    }
    private func baslikKamera() { if let q = w.bolum?.nesneler.first(where: { $0.tur == .sunak }) { w.kamX = px(q.x - 118 - Yerlesim.orta); w.kamY = px(q.y - 8) } }
    private func ekranKur(_ u: Ui) {
        switch ekran {
        case .baslik: baslikEkrani(u)
        case .oyun: testDugmeleri(u)
        case .duraklat: duraklatEkrani(u)
        case .ayar: ayarEkrani(u)
        case .duzen: duzenEkrani(u)
        case .tuslar: tuslarEkrani(u)
        case .sunak: sunakEkrani(u)
        case .seviye: seviyeEkrani(u)
        case .agac: agacEkrani(u)
        case .dovme: dovmeEkrani(u)
        case .donanim: donanimEkrani(u)
        case .yolculuk: yolculukEkrani(u)
        case .harita: haritaEkrani(u)
        case .son: sonEkrani(u)
        case .onay: onayEkrani(u)
        case .kuyu: kuyuEkrani(u)
        case .lutuf: lutufEkrani(u)
        case .kuyuSon: kuyuSonEkrani(u)
        case .kayit: kayitEkrani(u)
        case .test: testEkrani(u)
        case .iade: iadeEkrani(u)
        }
    }
    private func geriDugme(_ u: Ui, _ x: Int = 12, _ y: Int = 220) { u.dugme("< GERİ", x, y, 64) { [self] in geri() } }

    // MARK: açılış
    private func baslikEkrani(_ u: Ui) {
        for i in 0..<6 { u.kutu(222 + i * 6, 0, EKRAN_G - Yerlesim.orta - 222 - i * 6, EKRAN_Y, 0x0d0b18, saydam: 14) }
        u.gorsel("logo_0", 315, 60); u.gorsel("ayrac_0", 315, 108)
        var y = 122; func d(_ s: String, ilk: Bool = false, _ f: @escaping () -> Void) { u.dugme(s, 239, y, 152, 25, ilk: ilk, f); y += 31 }
        if ayar.kah.basladi { d("DEVAM ET", ilk: true) { [self] in cal("basla", .orta); karart { [self] in sonSunaga() } } } else { d("YOLCULUĞA BAŞLA", ilk: true) { [self] in cal("basla", .orta); yeniYolculuk() } }
        if ayar.kuyu != nil { u.dugme("İNİŞE DEVAM ET", 239, y, 106, 25) { [self] in kuyuSurdur() }; u.dugme("KUYU", 351, y, 40, 25) { [self] in ac(.kuyu) }; y += 31 } else { d("DİPSİZ KUYU") { [self] in ac(.kuyu) } }
        if ayar.kah.basladi { d("YENİ YOLCULUK") { [self] in ac(.onay) } }
        u.dugme("TEST ODASI", 239, y, 73, 25) { [self] in cal("menu"); karart { [self] in testBasla(); yigin = [.oyun, .test] } }; u.dugme("AYARLAR", 318, y, 73, 25) { [self] in ac(.ayar) }
        if !ayar.kah.basladi { y += 31; d("KAYDINI GETİR") { [self] in gelenKayit = nil; kayitNot = ""; ac(.kayit) } }
        if kolBagli { u.gorsel("tus_a", 12, 214); u.yazi("KOL BAĞLI", 30, 214, "r") }
        if !surum.isEmpty { u.yazi(surum, 12, 8, "s") }
        if ayar.kah.basladi { let k = ayar.kah; u.yazi(Oyun.ozet(k), 12, 232, "s") }
    }
    static func sureYaz(_ s: Int) -> String { s >= 3600 ? "\(s / 3600) SA \(s / 60 % 60) DK" : "\(s / 60) DK" }
    private func onayEkrani(_ u: Ui) {
        u.panel(92, 70, 260, 104, "YENİ YOLCULUK"); u.metin("Şimdiki yolculuk silinir: seviye, silahlar, açılan yollar.", 222, 92, 230, orta: true)
        u.dugme("VAZGEÇ", 104, 138, 112, ilk: true) { [self] in geri() }; u.dugme("BAŞTAN BAŞLA", 228, 138, 112) { [self] in cal("basla", .orta); yeniYolculuk() }
    }
    private func sonEkrani(_ u: Ui) {
        let k = ayar.kah; u.panel(72, 26, 300, 198, gercekSon ? "DÖRT MÜHÜR KIRILDI" : "ÖLÜMSÜZLÜK BİÇİLDİ"); u.gorsel("ayrac_0", 222, 50)
        for (i, (a, b)) in [("SÜRE", Oyun.sureYaz(k.sure)), ("BİÇİLEN", "\(k.oldurme)"), ("BİÇİLDİĞİN", "\(k.olum)"), ("SEVİYE", "\(k.seviye)"), ("EN YÜKSEK AHENK", k.enIyiAhenk > 0 ? EtkiVeri.ahenkAd[min(5, k.enIyiAhenk)] : "-"), ("BULUNAN TILSIM", "\(k.tilsimlar.count)/\(TilsimAd.allCases.count)")].enumerated() { u.yazi(a, 100, 64 + i * 16, "s"); u.yazi(b, 344, 64 + i * 16, "k", sag: true) }
        let m = w.muhurSay; if !gercekSon { u.metin(m < 4 ? "Mühür \(m)/4: tahtın ardındaki kapı dördünü de ister." : "Dört mühür sende: tahtın ardındaki kapı açık.", 222, 160, 290, "k", orta: true) } else { u.metin("Taç yok, mühür yok. Gerçek sona vardın.", 222, 160, 290, "r", orta: true) }
        u.metin("Her şeyin kalır, boss'lar yeni hareket öğrenir.", 222, 175, 290, "s", orta: true)
        u.dugme("YENİ YOLCULUK +", 90, 194, 128, ilk: true) { [self] in cal("basla", .orta); yeniTur() }; u.dugme("SIĞINAĞA DÖN", 228, 194, 128) { [self] in cal("menu"); karart { [self] in bolumeGir(0, sunak: 0, tasi: false) } }
    }

    // MARK: duraklatma, ayar, tuşlar
    private func duraklatEkrani(_ u: Ui) {
        let b = w.bolum; u.panel(20, 18, 160, 214, b?.v.ad ?? (w.sahne == 0 ? "TEST ODASI" : "TUR \(w.sahne)"))
        var y = 38; func d(_ s: String, ilk: Bool = false, acik: Bool = true, _ f: @escaping () -> Void) { u.dugme(s, 32, y, 136, 23, acik: acik, ilk: ilk, f); y += 27 }
        d("DEVAM", ilk: true) { [self] in kapatMenu() }
        if w.test != nil { d("TEST PANELİ") { [self] in ac(.test) } }
        if b != nil, w.kuyu == nil { d("HARİTA") { [self] in ac(.harita) } }
        if w.test == nil { d("DONANIM", acik: w.arena == nil) { [self] in ac(.donanim) } }; d("TUŞLAR") { [self] in ac(.tuslar) }; d("AYARLAR") { [self] in ac(.ayar) }
        if w.test != nil { d("YENİDEN BAŞLA") { [self] in cal("menu"); testBasla() }; if b == nil { d("DÖVÜŞ TURLARI") { [self] in cal("menu"); git(1) } } }
        else if w.kuyu != nil { d("İNİŞİ BİTİR") { [self] in cal("menu"); karart { [self] in kuyuBitti() } } }
        else if b != nil { d("SON SUNAĞA DÖN") { [self] in cal("menu"); w.kah.kul = w.kah.kul; kahKaydet(); karart { [self] in sonSunaga() } } } else { d(w.sahne == 0 ? "DÖVÜŞE GİT" : "YENİDEN BAŞLA") { [self] in cal("menu"); git(max(1, w.sahne)) }; if w.sahne > 0 { d("TEST ODASI") { [self] in cal("menu"); testBasla() } } }
        d(w.kuyu != nil ? "ÇIK, SONRA SÜRDÜR" : "AÇILIŞ EKRANI") { [self] in cal("menu"); if deneme == nil { kahKaydet(); kuyuAra() }; karart { [self] in baslikKur() } }
        durumPaneli(u, 192, 18, 236, 214)
    }
    /// Kahramanın özeti: duraklatma ve sunakta yan panel
    private func durumPaneli(_ u: Ui, _ x: Int, _ y: Int, _ g: Int, _ h: Int) {
        let k = kah, n = w.kuyu != nil ? w.nit : Nitelikler(k); u.panel(x, y, g, h, "SEVİYE \(k.seviye)\(k.tur > 0 ? " · YOLCULUK \(k.tur + 1)" : "")")
        for i in 0..<4 { let X = x + 12 + i % 2 * 112, Y = y + 24 + i / 2 * 26; u.gorsel("nitelik_\(i)", X, Y); u.yazi(NitelikAd.adlar[i], X + 26, Y - 1, "s"); u.yazi("\(k.nitelik[i])", X + 26, Y + 10, "k") }
        var Y = y + 80; for (i, s) in k.takili.enumerated() { let X = x + 12 + i * 112; u.gorsel("silah_\(s)", X, Y); u.metin(SilahVeri.bilgi[s].ad, X + 26, Y - 2, 84, ara: 11); if k.silahSeviye[s] > 0 { u.yazi("+\(k.silahSeviye[s])", X + 14, Y + 14, "k") } }
        Y += 30; for i in 0..<2 { let X = x + 12 + i * 112; if i < k.takiliTilsim.count { let t = k.takiliTilsim[i]; u.gorsel("tilsim_\(t)", X, Y); u.metin(TilsimAd.adlar[t], X + 26, Y - 2, 84, ara: 11) } else { u.cerceve(X, Y, 22, 22, 0x453d70); u.yazi("BOŞ", X + 26, Y + 4, "s") } }
        Y += 30; for (i, (a, b)) in [("CAN", "\(n.can)"), ("HASAR", "%\(n.hasar)"), ("CRIT", "%\(n.crit)"), ("RUH", "%\(n.ruh)"), ("KÜL", "\(k.kul)"), ("TAŞ", "\(k.tas)")].enumerated() { let X = x + 12 + i % 3 * 74; u.yazi(a, X, Y + i / 3 * 15, "s"); u.yazi(b, X + 66, Y + i / 3 * 15, "a", sag: true) }
        Y += 34; if w.kuyu != nil { lutufDizisi(u, x + g / 2, Y, g - 20); return }
        if !k.beceri.isEmpty { var X = x + 12; for b in k.beceri { u.gorsel("beceri_\(b)", X, Y); X += 28 } }; for i in 0..<4 { let v = k.bayrak.filter { $0.contains(":muhur") }.count > i; u.gorsel("muhur", x + 116 + i * 28, Y, saydam: v ? 100 : 22) }
    }
    private func ayarEkrani(_ u: Ui) {
        u.panel(8, 6, 429, 238); u.yazi("VURUŞ HİSSİ", 20, 18, "r")
        for h in HisAyar.Hazir.allCases { u.dugme(HisAyar.adlar[h.rawValue], 20 + h.rawValue * 62, 37, 58, 22, sec: ayar.oyun.his.hazir == h, ilk: h == ayar.oyun.his.hazir) { [self] in degis { $0.oyun.his.hazir = h } } }
        for (i, (ad, yol)) in [("DURAKSAMA", \HisAyar.duraksama), ("SARSINTI", \HisAyar.sarsinti), ("TİTREŞİM", \HisAyar.titresim), ("SES", \HisAyar.ses), ("MÜZİK", \HisAyar.muzik)].enumerated() {
            let y = 66 + i * 26; u.yazi(ad, 20, y + 4, "a"); u.yazi("%\(ayar.oyun.his[keyPath: yol])", 144, y + 4, "k", orta: true)
            u.dugme("-", 92, y, 28, 22) { [self] in degis { $0.oyun.his[keyPath: yol] = max(0, $0.oyun.his[keyPath: yol] - 25) } }
            u.dugme("+", 172, y, 28, 22) { [self] in degis { $0.oyun.his[keyPath: yol] = min(150, $0.oyun.his[keyPath: yol] + 25) } }
        }
        u.yazi("ZORLUK", 236, 18, "r")
        for z in Zorluk.allCases { u.dugme(Zorluk.adlar[z.rawValue], 236 + z.rawValue * 64, 37, 60, 22, sec: ayar.oyun.zorluk == z) { [self] in degis { $0.oyun.zorluk = z } } }
        var y = 66; func d(_ s: String, _ f: @escaping () -> Void) { u.dugme(s, 236, y, 188, 22, f); y += 26 }
        d("YUMUŞAK NİŞAN: \(ayar.oyun.yumusakNisan ? "AÇIK" : "KAPALI")") { [self] in degis { $0.oyun.yumusakNisan.toggle() } }
        d("OTOMATİK VURUŞ: \(ayar.oyun.otoVurus ? "AÇIK" : "KAPALI")") { [self] in degis { $0.oyun.otoVurus.toggle() } }
        d("ÇUBUK: \(ayar.duzen.sabitCubuk ? "SABİT" : "PARMAĞIN DEĞDİĞİ YER")") { [self] in degis { $0.duzen.sabitCubuk.toggle() } }
        d("DÜĞMELERİ TAŞI") { [self] in ac(.duzen) }
        d("KOL: \(KolVeri.duzenAd[ayar.kolDuzen])") { [self] in degis { $0.kolDuzen = 1 - $0.kolDuzen } }
        d("KOL YÖN TUŞU: \(ayar.kolYon ? "YÜRÜTÜR" : "KISAYOL")") { [self] in degis { $0.kolYon.toggle() } }
        geriDugme(u, 20, 214); u.dugme("KAYIT AKTAR", 92, 214, 108) { [self] in gelenKayit = nil; kayitNot = ""; ac(.kayit) }
    }
    private func duzenEkrani(_ u: Ui) {
        u.dugme("-", 8, 8, 30) { [self] in boyut(-2) }; u.dugme("+", 42, 8, 30) { [self] in boyut(2) }
        u.dugme("SAYDAMLIK \(ayar.duzen.saydamlik)", 78, 8, 100) { [self] in degis { $0.duzen.saydamlik = $0.duzen.saydamlik >= 100 ? 30 : $0.duzen.saydamlik + 14 } }
        u.dugme("SIFIRLA", 184, 8, 66) { [self] in degis { $0.duzen.yer = Duzen.varsayilan } }
        u.dugme("TAMAM", 256, 8, 66, sec: true, ilk: true) { [self] in ayarDegisti = true; geri() }
    }
    func boyut(_ d: Int) { var y = ayar.duzen.ham(secili); y.r = sinirla(y.r + d, Duzen.enKucuk(secili), 36); degis { [secili] in $0.duzen.yer[secili.rawValue] = y } }
    private func tuslarEkrani(_ u: Ui) {
        u.panel(8, 6, 429, 238); u.yazi("TUŞLAR", 20, 15, "k"); u.yazi("EKRAN", 152, 15, "r", orta: true); u.yazi("KOL", 190, 15, "r", orta: true)
        let ek = ["", "HAFİFİ BASILI TUT, PARLAYINCA BIRAK", "SON ANDA: ZAMAN YAVAŞLAR", "SON ANDA: KARŞILIK VURUŞU AÇILIR", "HAVADA VUR, AŞAĞI İLE ÇAK", "VURUŞU KES, DOLUYKEN HASAT", "EKRANDA: DÜĞMEYİ KAYDIR", "DÖVÜŞÜRKEN: GEÇİŞ VURUŞU", "", "ÇUBUK YUKARI"]
        for (i, e) in Eylem.allCases.enumerated() {
            let y = 34 + i * 18, s = e.ad.split(separator: "·").map { $0.split(separator: " ").joined(separator: " ") }
            u.yazi(s[0], 20, y, "a"); u.gorsel("mini_" + (e == .agir ? "vur" : e.rawValue), 147, y + 1); u.gorsel(KolVeri.ikon(e, ayar.kolDuzen), 183, y)
            u.yazi(ek[i].isEmpty && s.count > 1 ? s[1] : ek[i], 214, y, "s")
        }
        u.yazi("YUKARI + HAFİF: HAVAYA KALDIR   ·   HARİTA:", 92, 218, "s"); u.gorsel("tus_harita", 330, 218); u.yazi("DUR:", 354, 218, "s"); u.gorsel("tus_menu", 382, 218)
        geriDugme(u, 20, 214)
    }

    // MARK: sunak
    private func sunakEkrani(_ u: Ui) {
        let k = kah, b = Kahraman.bedel(k.seviye); u.panel(20, 14, 160, 222, w.bolum?.v.ad ?? "")
        var y = 34; func d(_ s: String, _ ikon: String, ilk: Bool = false, acik: Bool = true, _ f: @escaping () -> Void) { u.dugme(s, 30, y, 140, 28, acik: acik, ilk: ilk, ikon: ikon, f); y += 32 }
        d("SEVİYE", "nitelik_0", ilk: true) { [self] in ac(.seviye) }; if k.kul >= b && k.seviye < Kahraman.enCokSeviye { u.yazi("!", 162, 41, "k") }
        d("YOL AĞACI", "puan") { [self] in ac(.agac) }; if k.agacPuan > 0 { u.yazi("\(k.agacPuan)", 164, 73, "k", sag: true) }
        d("SİLAH AĞACI", "tas") { [self] in secSilah = kah.takili[0]; ac(.dovme) }; d("DONANIM", "silah_\(k.takili[0])") { [self] in ac(.donanim) }
        d("YOLCULUK", "beceri_cift") { [self] in secBolum = kah.bolum; ac(.yolculuk) }
        u.dugme("KALK", 30, y + 2, 140, 26) { [self] in kalk() }
        durumPaneli(u, 192, 14, 236, 222)
    }
    private func ustSerit(_ u: Ui, _ ad: String) { u.panel(8, 6, 429, 238, ad); let k = "\(kah.kul)"; u.yazi(k, 426, 11, "r", sag: true); u.gorsel("kul_ikon", 412 - Yazi.en(k), 14) }
    private func seviyeEkrani(_ u: Ui) {
        let k = kah, b = Kahraman.bedel(k.seviye), yeter = k.kul >= b && k.seviye < Kahraman.enCokSeviye; ustSerit(u, "SEVİYE \(k.seviye)")
        u.yazi("SONRAKİ SEVİYE", 20, 30, "s"); u.yazi("\(b) KÜL", 122, 30, yeter ? "k" : "s"); let kalan = Kahraman.puanSeviye - k.seviye % Kahraman.puanSeviye; u.yazi(k.seviye >= Kahraman.enCokSeviye ? "EN ÜST SEVİYE" : (kalan == 1 ? "+1 NİTELİK, +1 YOL PUANI" : "+1 NİTELİK · \(kalan) SEVİYEDE YOL PUANI"), 424, 30, kalan == 1 ? "k" : "s", sag: true)
        for i in 0..<4 {
            let y = 50 + i * 41, dolu = k.nitelik[i] >= Kahraman.enCokNitelik; u.kutu(20, y, 405, 37, 0x1b1636, saydam: 80); u.cerceve(20, y, 405, 37, 0x352e58); u.gorsel("nitelik_\(i)", 28, y + 7)
            u.yazi(NitelikAd.adlar[i], 58, y + 4, "a"); u.yazi("\(k.nitelik[i])", 146, y + 4, "k"); u.yazi(Yazi.buyuk(NitelikAd.aciklar[i]), 172, y + 4, "s"); u.yazi(Yazi.buyuk(NitelikAd.esik[i]), 58, y + 19, k.nitelik[i] >= 10 ? "r" : "s")
            u.dugme("+", 382, y + 5, 36, 27, acik: yeter && !dolu, ilk: i == 0) { [self] in kahYaz { $0.seviyeAtla(i) }; cal("seviye", .cift) }
        }
        geriDugme(u, 20, 217)
    }
    /// Üç sütun, aşağıdan yukarı dört sıra: her hücrede simge, ad ve ne işe yaradığı; dokununca tam kuralı altta
    private func agacEkrani(_ u: Ui) {
        let k = kah, yol = Yol(rawValue: secYol)!, on = "\(secYol):", acik = Set(k.agac.filter { $0.hasPrefix(on) }.map { String($0.dropFirst(on.count)) }), g = AgacVeri.agac[yol]!, son = AgacVeri.siraSayisi - 1
        u.panel(8, 6, 429, 238); for y in Yol.allCases { u.dugme(Yol.adlar[y.rawValue], 16 + y.rawValue * 66, 11, 62, 20, sec: y == yol) { [self] in secYol = y.rawValue; secDugum = ""; cal("menu") } }
        u.yazi("YOL PUANI", 366, 15, "s", sag: true); u.yazi("\(k.agacPuan)", 374, 15, k.agacPuan > 0 ? "k" : "s"); u.yazi("\(k.agac.count) AÇIK", 428, 15, "s", sag: true)
        for q in g {
            let x = 14 + q.sutun * 140, y = 45 + (son - q.sira) * 37, v = acik.contains(q.kod), olur = AgacVeri.acilir(yol, q, acik), al = olur && k.agacPuan > 0, sec = secDugum == q.kod
            if q.sira == son { u.yazi(q.kume.ad, x + 68, 33, "r", orta: true) } else { u.kutu(x + 14, y - 2, 2, 2, acik.contains("\(q.sira + 1)\(q.sutun)") ? 0x9af6ee : 0x453d70) }
            u.kutu(x, y, 137, 36, sec ? 0xffffff : (v ? 0x9af6ee : (al ? 0xffc850 : 0x352e58))); u.kutu(x + 1, y + 1, 135, 34, v ? 0x1f4a5c : 0x1b1636); if q.buyuk { u.cerceve(x + 2, y + 2, 133, 32, v ? 0x58e0e0 : 0x453d70) }
            u.gorsel(q.ikon, x + 5, y + 7, saydam: v || olur ? 100 : 50); u.yazi(q.ad, x + 32, y + 2, v ? "r" : (olur ? "k" : "s")); u.metin(q.kisa, x + 32, y + 13, 103, v || olur ? "a" : "s", ara: 10)
            u.bolge(x, y, 137, 36, ilk: q.sira == 0 && q.sutun == 0) { [self] in if secDugum == q.kod && al { dugumAc(on + q.kod) } else { secDugum = q.kod; cal("tak") } }
        }
        let q = g.first { $0.kod == secDugum }
        if let q { u.metin(q.acik, 16, 195, 414, acik.contains(q.kod) ? "r" : "a", ara: 10) } else { u.metin("Yol aşağıdan yukarı açılır. Üst sıradaki üç büyük güçten yalnız biri senindir. Geri almak ücretsiz.", 16, 195, 414, "s", ara: 10) }
        let v = q.map { acik.contains($0.kod) } ?? false, olur = q.map { AgacVeri.acilir(yol, $0, acik) } ?? false
        geriDugme(u, 14, 217); u.dugme("PUANLARI GERİ AL", 84, 217, 134, acik: !k.agac.isEmpty) { [self] in kahYaz { $0.agacPuan += $0.agac.count; $0.agac = [] }; cal("geri") }
        u.dugme(q == nil ? "BİR GÜCE DOKUN" : (v ? "AÇIK" : (olur ? (k.agacPuan > 0 ? "AÇ" : "PUANIN YOK") : (q!.buyuk && acik.contains("\(son - 1)\(q!.sutun)") ? "YOLDA TEK BÜYÜK GÜÇ" : "ÖNCE ALTINDAKİ"))), 224, 217, 207, acik: olur && k.agacPuan > 0) { [self] in dugumAc(on + q!.kod) }
    }
    /// Eski ağaçla yazılmış kayıt ilk açıldığında bir kez
    private func iadeEkrani(_ u: Ui) {
        let q = kah.iadeSoz.count == 2 ? kah.iadeSoz : [0, 0]; u.panel(72, 34, 300, 182, "YOL AĞACI YENİLENDİ")
        u.metin("Ağaçta artık 36 güç var, hepsi yeni bir davranış. Yüzdeler niteliklere geçti.", 222, 58, 270, orta: true, ara: 12)
        u.gorsel("puan", 104, 96); u.yazi("\(q[0]) YOL PUANI GERİ GELDİ", 134, 101, "k"); u.gorsel("tas", 104, 122); u.yazi("\(q[1]) DÖVME TAŞI, KÜLÜYLE", 134, 127, "k")
        u.metin("Sunakta yolunu yeniden seç, silahlarını yeniden döv.", 222, 152, 270, "s", orta: true, ara: 12)
        u.dugme("ANLADIM", 152, 184, 140, ilk: true) { [self] in iadeKapat() }
    }
    func iadeKapat() { kahYaz { $0.iadeSoz = [] }; geri() }
    private func dugumAc(_ kod: String) { kahYaz { if $0.agacPuan > 0, !$0.agac.contains(kod) { $0.agac.append(kod); $0.agacPuan -= 1 } }; cal("seviye", .cift) }
    /// Silah ağacı: solda kural, ilk yetenek, öz; sağda beş basamak. Açılmamış biçim ve geliştirme de okunur, seçim ücretsiz değişir
    private func dovmeEkrani(_ u: Ui) {
        let k = kah, s = k.silahlar.contains(secSilah) ? secSilah : k.silahlar[0], v = SilahVeri.bilgi[s], q = KuralVeri.hepsi[s], sv = k.silahSeviye[s]; ustSerit(u, "SİLAH AĞACI"); u.gorsel("tas", 20, 7); u.yazi("\(k.tas)", 46, 11, "k")
        for i in 0..<Kahraman.silahSayi { let var_ = k.silahlar.contains(i); u.simge("silah_\(i)", 18 + i * 37, 25, 30, sec: i == s, var_: var_, isaret: k.takili.contains(i), ilk: i == s) { [self] in secSilah = i; bakBicim = 0; bakGel = 0; cal("tak") } }
        u.yazi(v.ad, 20, 60, "k"); u.yazi("+\(sv)", 186, 60, "r", sag: true); u.metin(q.ad + ": " + q.acik, 20, 74, 168, "a", ara: 11)
        u.gorsel("yet_\(s)_0", 20, 145); u.yazi(v.yetAd[0], 46, 144, "a"); u.yazi(q.isler[0].ad, 46, 156, "r")
        u.dugme("ÖZ YOK", 20, 172, 48, 26, sec: k.oz[s] < 0) { [self] in kahYaz { $0.oz[s] = -1 }; cal("tak") }
        for i in 0..<4 { u.simge("oz_\(i)", 71 + i * 29, 172, 26, sec: k.oz[s] == i, var_: k.ozler.contains(i)) { [self] in kahYaz { $0.oz[s] = i }; cal("tak", .orta) } }
        if let o = Oz(rawValue: k.oz[s]) { u.yazi(Yazi.buyuk(String(Oz.aciklar[o.rawValue].split(separator: ":")[0])), 20, 202, "s") }
        geriDugme(u, 20, 216)
        if sv < Kahraman.enCokSilah { let (kb, tb) = Kahraman.dovBedeli(sv), yeter = k.kul >= kb && k.tas >= tb; u.yazi("\(kb) KÜL", 90, 202, k.kul >= kb ? "k" : "s"); u.yazi("\(tb) TAŞ", 186, 202, k.tas >= tb ? "k" : "s", sag: true); u.dugme("+\(sv + 1) DÖV", 90, 216, 97, 24, acik: yeter) { [self] in kahYaz { $0.dov(s) }; cal("dov", .guclu) } } else { u.yazi("USTALAŞTIN", 138, 222, "k", orta: true) }
        // beş basamak
        for (i, (y, h)) in [(58, 25), (83, 36), (119, 45), (164, 45), (209, 32)].enumerated() { let ac = sv > i, bekler = ac && (i == 2 && k.bicim[s] < 0 || i == 3 && k.gelisim[s] < 0); u.kutu(194, y, 233, h - 2, ac ? 0x1b2a48 : 0x1b1636, saydam: 70); u.cerceve(194, y, 233, h - 2, i == sv || bekler ? 0xffc850 : (ac ? 0x2f6f80 : 0x352e58)); u.yazi("+\(i + 1)", 199, y + 3, ac ? "r" : (i == sv ? "k" : "s")) }
        func ton(_ i: Int) -> Character { sv > i ? "a" : "s" }
        u.metin(q.guclu, 219, 59, 206, ton(0), ara: 10)
        u.gorsel("yet_\(s)_1", 217, 89, saydam: sv > 1 ? 100 : 40); u.yazi(v.yetAd[1] + " · " + q.isler[1].ad, 243, 84, sv > 1 ? "r" : "s"); u.metin(v.yetAcik[1], 243, 95, 183, ton(1), ara: 10)
        for (n, y, sec, bak, l) in [(2, 119, k.bicim[s], bakBicim, q.bicim.map { ($0.ad, $0.acik) }), (3, 164, k.gelisim[s], bakGel, q.gel.map { ($0.ad, $0.acik) })] {
            let ac = sv > n, goster = ac && sec >= 0 ? sec : bak
            for i in 0..<2 { u.dugme(l[i].0, 218 + i * 104, y + 1, 103, 20, sec: ac ? sec == i : bak == i) { [self] in if n == 2 { bakBicim = i; if ac { kahYaz { $0.bicim[s] = i } } } else { bakGel = i; if ac { kahYaz { $0.gelisim[s] = i } } }; cal(ac ? "dov" : "tak", ac ? .orta : .hafif) } }
            u.metin(l[goster].1, 199, y + 21, 226, ac && sec < 0 ? "k" : ton(n), ara: 10)
        }
        u.metin(q.usta, 219, 210, 206, ton(4), ara: 10)
    }
    private func donanimEkrani(_ u: Ui) {
        let k = kah; ustSerit(u, "DONANIM"); u.yazi("SİLAH", 20, 28, "r"); u.yazi("TILSIM", 236, 28, "r")
        let yuva = min(secYuva, 1)
        for i in 0..<2 { let v = i < k.takili.count; u.simge("silah_\(v ? k.takili[i] : 0)", 20 + i * 40, 42, 34, sec: i == yuva, var_: v) { [self] in secYuva = i; cal("tak") }; u.b[u.b.count - 1].acik = true; if !v { u.b[u.b.count - 1].eylem = { [self] in secYuva = i; cal("tak") } } }
        u.metin("Üstteki yuvayı, sonra silahı seç.", 104, 46, 118, "s", ara: 12)
        for i in 0..<Kahraman.silahSayi { let v = k.silahlar.contains(i); u.simge("silah_\(i)", 20 + i % 6 * 34, 84 + i / 6 * 34, 30, sec: secTilsim == nil && secSilah == i, var_: v, isaret: k.takili.contains(i), ilk: i == 0) { [self] in secTilsim = nil; secSilah = i; silahTak(i) } }
        for i in 0..<2 { let v = i < k.takiliTilsim.count; u.simge("tilsim_\(v ? k.takiliTilsim[i] : 0)", 236 + i * 40, 42, 34, var_: v) { [self] in let t = k.takiliTilsim[i]; kahYaz { $0.takiliTilsim.removeAll { $0 == t } }; secTilsim = t; cal("geri") } }
        for i in 0..<TilsimAd.allCases.count { let v = k.tilsimlar.contains(i); u.simge("tilsim_\(i)", 236 + i % 7 * 27, 82 + i / 7 * 30, 26, sec: secTilsim == i, var_: v, isaret: k.takiliTilsim.contains(i)) { [self] in secTilsim = i; kahYaz { if let j = $0.takiliTilsim.firstIndex(of: i) { $0.takiliTilsim.remove(at: j) } else { $0.takiliTilsim.append(i); if $0.takiliTilsim.count > 2 { $0.takiliTilsim.removeFirst() } } }; cal("tak", .orta) } }
        u.kutu(20, 176, 405, 36, 0x1b1636, saydam: 70); u.cerceve(20, 176, 405, 36, 0x352e58)
        if let t = secTilsim, k.tilsimlar.contains(t) { u.yazi(TilsimAd.adlar[t], 28, 179, "k"); u.metin(TilsimAd.aciklar[t], 28, 194, 390) }
        else { let s = k.silahlar.contains(secSilah) ? secSilah : k.takili[0], v = SilahVeri.bilgi[s]; u.yazi(v.ad + " · " + KuralVeri.hepsi[s].ad, 28, 179, "k"); u.yazi("CRIT: " + Yazi.buyuk(v.critAcik), 418, 179, "s", sag: true); u.yazi(Yazi.buyuk(v.acik), 28, 194, "a") }
        geriDugme(u, 20, 217)
    }
    /// Seçili yuvaya tak; silah öbür yuvadaysa yer değiştirirler
    private func silahTak(_ i: Int) {
        kahYaz { let y = min(self.secYuva, $0.takili.count); if let j = $0.takili.firstIndex(of: i) { if y < $0.takili.count { $0.takili.swapAt(j, y) } } else if y < $0.takili.count { $0.takili[y] = i } else { $0.takili.append(i) } }
        cal("tak", .orta)
    }

    // MARK: harita ve yolculuk
    /// Dünya haritasındaki yerler: bölüm no → yer
    static let dunyaYer = [0: (212, 126), 1: (138, 126), 2: (78, 148), 3: (78, 186), 4: (146, 186), 5: (282, 98), 6: (350, 98), 7: (150, 84), 8: (222, 62), 9: (282, 152), 10: (346, 172), 11: (398, 138), 22: (214, 164), 23: (300, 62), 24: (398, 182)]
    static let dunyaYol = [(0, 1), (1, 2), (2, 3), (3, 4), (4, 0), (0, 5), (5, 6), (6, 0), (0, 7), (7, 8), (8, 0), (0, 9), (9, 10), (10, 11), (0, 22), (5, 23), (11, 24)]
    private func gorulen(_ n: Int) -> Bool { kah.gezilen["\(n)"] != nil }
    private func yolculukEkrani(_ u: Ui) {
        let k = kah; u.panel(8, 6, 429, 238, "YOLCULUK"); func yer(_ i: Int) -> (Int, Int) { let p = Oyun.dunyaYer[i] ?? (0, 0); return (p.0 + 8, p.1 - 24) }
        for (a, b) in Oyun.dunyaYol where gorulen(a) || gorulen(b) { let p = yer(a), q = yer(b), n = max(abs(p.0 - q.0), abs(p.1 - q.1)) / 6; for i in 1..<max(2, n) { u.kutu(p.0 + (q.0 - p.0) * i / n, p.1 + (q.1 - p.1) * i / n, 2, 2, gorulen(a) && gorulen(b) ? 0x8a80b0 : 0x352e58) } }
        for v in BolumVeri.yolculuk { let i = v.no, (x, y) = yer(i), g = gorulen(i); guard g || Oyun.dunyaYol.contains(where: { ($0.0 == i && gorulen($0.1)) || ($0.1 == i && gorulen($0.0)) }) else { continue }
            let var_ = k.sunaklar.contains { $0.hasPrefix("\(i).") }, sec = secBolum == i
            u.kutu(x - 12, y - 9, 24, 18, sec ? 0x1f4a5c : 0x1b1636); u.cerceve(x - 12, y - 9, 24, 18, sec ? 0x9af6ee : (var_ ? 0xffc850 : 0x453d70)); u.gorsel(g ? (k.bayrak.contains("\(i):boss1") ? "harita_boss" : (i == 0 ? "harita_sunak" : "harita_kapi")) : "harita_kapi", x - 3, y - 3, saydam: g ? 100 : 30)
            if k.bolum == i { u.gorsel("harita_sen", x - 3, y - 18 - sayac / 16 % 2) }
            u.bolge(x - 14, y - 11, 28, 22, ilk: sec) { [self] in secBolum = i; cal("tak") }
        }
        let i = BolumVeri.varMi(secBolum) ? secBolum : 0; u.kutu(16, 192, 413, 46, 0x1b1636, saydam: 80); u.cerceve(16, 192, 413, 46, 0x352e58); u.yazi(gorulen(i) ? BolumVeri.hepsi[i].ad : "BİLİNMEYEN YER", 26, 196, "k")
        let s = k.sunaklar.filter { $0.hasPrefix("\(i).") }; if s.isEmpty { u.yazi("BURADA YAKTIĞIN SUNAK YOK", 26, 214, "s") }
        for (j, a) in s.enumerated() { let n = Int(a.split(separator: ".")[1]) ?? 0; u.dugme(i == 0 || i >= KuyuVeri.ilkBolum ? "SUNAK" : (n == 0 ? "GİRİŞ SUNAĞI" : (i == 10 && n == 1 ? "ORTA SUNAK" : "BOSS SUNAĞI")), 26 + j * 112, 211, 106, 22) { [self] in cal("kapi", .orta); karart { [self] in kahYaz { $0.bolum = i; $0.sunak = n }; bolumeGir(i, sunak: n, tasi: false) } } }
        geriDugme(u, 356, 212)
    }
    private func haritaEkrani(_ u: Ui) {
        guard let b = w.bolum else { geriDugme(u); return }
        // haritanın resmi 2 piksel = 1 karo; oyuncu ortada, kenarda durur
        let g = b.v.g * 2, h = b.v.h * 2, ox = piksel(w.o.x) * 2 / KARO, oy = piksel(w.o.y) * 2 / KARO, alan = Kutu(8 - Yerlesim.orta + Yerlesim.sol, 22, 437 + Yerlesim.orta - Yerlesim.sol, 212)
        let x0 = g <= alan.x1 - alan.x0 ? alan.ortaX - g / 2 : sinirla(alan.ortaX - ox, alan.x1 - g, alan.x0), y0 = h <= 190 ? alan.ortaY - h / 2 : sinirla(alan.ortaY - (h - oy), alan.y1 - h, alan.y0)      // sol üst
        u.gorsel("harita_\(b.v.no)", x0, y0)
        func e(_ px_: Int, _ py: Int) -> (Int, Int) { (x0 + px_ * 2 / KARO, y0 + h - py * 2 / KARO) }
        let gz = w.kah.gezilen["\(b.v.no)"] ?? []; func acik(_ cx: Int, _ cy: Int) -> Bool { cy >= 0 && cy < gz.count && cx >= 0 && cx < 64 && gz[cy] >> UInt64(cx) & 1 == 1 }
        for q in b.nesneler { let (x, y) = e(q.x, q.y); guard acik(q.x / KARO / 8, q.y / KARO / 8) else { continue }; switch q.tur { case .sunak: u.gorsel("harita_sunak", x - 3, y - 7); case .kapi: u.gorsel("harita_kapi", x - 3, y - 7); case .sandik where q.durum == 0: u.gorsel("harita_sandik", x - 3, y - 7); case .kul: u.gorsel("kul_ikon", x - 4, y - 8); default: break } }
        for a in b.arenalar where a.boss && a.durum != 2 && acik(a.k.ortaX / KARO / 8, a.k.y0 / KARO / 8) { let (x, y) = e(a.k.ortaX, a.k.y0); u.gorsel("harita_boss", x - 3, y - 14) }
        // görülmeyen yerler karanlık
        for cy in 0...(b.v.h / 8) { var cx = 0; let en = (b.v.g + 7) / 8; while cx < en { if acik(cx, cy) { cx += 1; continue }; var s = cx; while s < en && !acik(s, cy) { s += 1 }; let ust = y0 + h - (cy + 1) * 16, uy = max(y0, ust); u.kutu(x0 + cx * 16, uy, min(g - cx * 16, (s - cx) * 16), 16 - (uy - ust), 0x0f0c1e); cx = s } }
        if sayac / 12 % 3 != 0 { let (x, y) = e(piksel(w.o.x), piksel(w.o.y)); u.gorsel("harita_sen", x - 3, y - 7) }
        u.tam(0, 20, 0x0d0b18, saydam: 80); u.yazi(b.v.ad, 222, 4, "k", orta: true)
        let sn = b.nesneler.filter { $0.tur == .sandik }; u.tam(214, 36, 0x0d0b18, saydam: 80); u.yazi("SANDIK \(sn.filter { $0.durum != 0 }.count)/\(sn.count)", 100, 224, "s"); u.gorsel("harita_sen", 190, 227); u.yazi("SEN", 201, 224, "s"); u.gorsel("harita_sunak", 236, 227); u.yazi("SUNAK", 247, 224, "s"); u.gorsel("harita_kapi", 296, 227); u.yazi("KAPI", 307, 224, "s"); u.gorsel("harita_boss", 346, 227); u.yazi("BOSS", 357, 224, "s")
        u.dugme("< GERİ", 12, 220, 64, ilk: true) { [self] in geri() }
    }
}
