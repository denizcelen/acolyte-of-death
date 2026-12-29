// Oyun kabuğu: ekranlar arası akış, girdi birleştirme, bölüm geçişi, ölüm, kayıt. Uygulama yalnız dokunuş ve kol verir; çizim listesi ve olay alır.
// Oyun içi göstergeler: Gosterge.swift · menüler: Ekranlar.swift
struct Ayarlar: Codable, Equatable {
    var surum = 2
    var oyun = OyunAyar()
    var duzen = Duzen()
    var enIyiTur = 0
    var kah = Kahraman()                 // yolculuk
    var kolDuzen = 0, kolYon = false     // oyun kolu: tuş düzeni; yön tuşları yürütür mü
    var ipucu: [String: Int] = [:]       // ipucu kodu → kaç kez çıktı (IpucuVeri.bitti: yapıldı)
    var kuyu: KuyuKayit? = nil           // Dipsiz Kuyu'da yarım kalan iniş
    var test = TestKurulum()             // test odasının son kurulumu; yolculuktan ayrı
    init() {}
    init(from d: Decoder) throws { let c = try d.container(keyedBy: CodingKeys.self); surum = 2; oyun = c.al(.oyun, OyunAyar()); duzen = c.al(.duzen, Duzen()); enIyiTur = c.al(.enIyiTur, 0); kah = c.al(.kah, Kahraman()); kolDuzen = min(1, max(0, c.al(.kolDuzen, 0))); kolYon = c.al(.kolYon, false); ipucu = c.al(.ipucu, [:]); kuyu = (try? c.decodeIfPresent(KuyuKayit.self, forKey: .kuyu)) ?? nil; test = c.al(.test, TestKurulum()) }
}
/// Eksik ya da bozuk alan varsayılana düşer: yeni sürüm eski kaydı hep açar.
extension KeyedDecodingContainer { func al<T: Decodable>(_ k: Key, _ v: T) -> T { ((try? decodeIfPresent(T.self, forKey: k)) ?? nil) ?? v } }

enum Ekran: CaseIterable { case baslik, oyun, duraklat, ayar, duzen, tuslar, sunak, seviye, agac, dovme, donanim, yolculuk, harita, son, onay, kuyu, lutuf, kuyuSon, kayit, test, iade }

final class Oyun {
    var w: Dunya
    var ayar: Ayarlar { didSet { if w.test != nil { testKural() } else { w.ayar = ayar.oyun } } }
    var ayarDegisti = false
    var yigin: [Ekran] = [.oyun] { didSet { if yigin.last != oldValue.last { odak = nil; ekranKare = 0 } } }
    var kuyuBasliktan = false                                  // kuyuya açılış ekranından inildi: çıkış da oraya
    var ekranKare = 0                                          // üstteki ekran kaç karedir açık
    var ekran: Ekran { yigin.last ?? .oyun }
    var dok = Dokunma(), kolu = Kol(), kolda = false          // kolda: son girdi koldan geldi, dokunma düğmeleri gizli
    var kolBagli = false
    var secili = DugmeAd.saldir, suruklenen: Int? = nil
    var tohum: UInt64
    var kutular = false, kapanis = 0, sayac = 0
    var kayit: Kayit
    var ekOlay: [Olay] = [], duyuru: Bildirim? = nil
    var gecis: (() -> Void)? = nil, gecisKare = 0
    var deneme: Kahraman? = nil                                // test odasındaki kahraman; yolculuğa yazılmaz
    var testDonus: (Int, Int)? = nil, testGirdi = Girdi(), testSay = 0      // test odası: dinlenilen sunak; ağır çekimde biriken girdi
    // kayıt aktarma (KayitAktar.swift)
    var kabukIstek: KabukIstek? = nil, gelenKayit: Ayarlar? = nil, kayitNot = ""
    // menü durumu
    var odak: Int? = nil, secSilah = 0, secYuva = 0, bakBicim = 0, bakGel = 0, secYol = 0, secDugum = "", secTilsim: Int? = nil, secBolum = 0, basiliBolge: Kutu? = nil
    var gercekSon = false                // son ekranı: dördüncü mührün ardı
    /// Dövüş katmanı açık mı: canlı düşman varken müzik kalınlaşır.
    var dovusSuruyor: Bool { ekran == .oyun && w.o.hal != .olu && (w.arena != nil || w.d.contains { $0.canli && !$0.uyku && $0.tur != .kukla && abs($0.x - w.o.x) < px(300) && abs($0.y - w.o.y) < px(120) }) }
    /// Çalan parça: sakin katman ve varsa dövüş katmanı
    var muzik: (String, String?) {
        if yigin.first == .baslik || ekran == .son { return ("giris_sakin", nil) }
        guard let b = w.bolum else { return ("mezarlik_sakin", "mezarlik_dovus") }
        if b.arenalar.contains(where: { $0.boss && $0.durum == 1 }) { return (b.v.no >= 8 || b.v.no == 4 ? "boss2_dovus" : "boss1_dovus", nil) }
        return b.v.no == 0 ? ("siginak_sakin", nil) : ("\(b.v.tema)_sakin", "\(b.v.tema)_dovus")
    }
    var ortam: String? { w.bolum.map { "ortam_\($0.v.tema)" } }

    /// sahne verilmezse açılış ekranı gelir; 0 test odası, 1… tur, 100+ bölüm
    init(ayar: Ayarlar = Ayarlar(), tohum: UInt64 = 1, sahne: Int? = nil) {
        self.ayar = ayar; self.tohum = tohum; let s = sahne ?? 100
        w = Dunya(tohum: tohum, sahne: s, ayar: ayar.oyun, kah: s >= 100 ? ayar.kah : nil); kayit = Kayit(tohum: tohum, sahne: s)
        if sahne == nil { baslikKur() } else { w.bolumKur(kapi: 1) }
    }
    var surum = ""                       // açılış ekranında görünür: deneyen hangi derlemede olduğunu söyleyebilsin
    // ipuçları (Ipucu.swift)
    var ipucu: Ipucu?, ipucuAra = 0, yuruKare = 0, asagiKare = 0
    var kah: Kahraman { deneme ?? ayar.kah }
    /// Gelişimi değiştir: kayda ve oynanan dünyaya birlikte yazılır
    func kahYaz(_ f: (inout Kahraman) -> Void) {
        var k = kah; f(&k); if deneme != nil { deneme = k; ayar.test.kah = k; ayarDegisti = true } else { ayar.kah = k; ayarDegisti = true }
        w.donat(k)
    }
    func degis(_ f: (inout Ayarlar) -> Void) { f(&ayar); ayarDegisti = true; cal("menu") }
    func cal(_ s: String, _ t: Olay.Titresim = .hafif) { ekOlay.append(Olay(ses: s, titresim: t)) }
    func ac(_ e: Ekran) { yigin.append(e); dok.birak(); cal("menu") }
    func geri() { if yigin.count > 1 { yigin.removeLast(); cal("geri") } }
    func yeniTohum() { tohum = tohum &* 6364136223846793005 &+ 1442695040888963407 }

    // MARK: sahneler
    func baslikKur() {
        yeniTohum(); w = Dunya(tohum: tohum, sahne: 100, ayar: ayar.oyun, kah: ayar.kah); w.bolumKur(sunak: 0); w.o.hal = .dinlen; w.o.kare = 30; w.bolum!.adKare = 0; deneme = nil; yigin = [.baslik]
    }
    /// Test odası ve turlar: kalıcı gelişimden ayrı
    func git(_ sahne: Int) {
        if sahne == 0 { testBasla(); return }; yeniTohum()
        w = Dunya(tohum: tohum, sahne: sahne, ayar: ayar.oyun, kah: deneme); kayit = Kayit(tohum: tohum, sahne: sahne); kapanis = 14; dok.birak(); yigin = [.oyun]
    }
    /// Bölüme gir. tasi: can, Ruh ve iksir kapıdan geçerken korunur
    func bolumeGir(_ no: Int, kapi: Int? = nil, sunak: Int? = nil, tasi: Bool) {
        yeniTohum(); let e = w, test = w.test != nil && deneme != nil; if !test { deneme = nil }
        w = Dunya(tohum: tohum, sahne: 100 + no, ayar: ayar.oyun, kah: kah); if test { w.test = ayar.test.kural; testKural(); w.olcer = e.olcer.tasi(); w.olcum = e.olcum }
        if tasi, e.bolum != nil { w.o.can = max(1, min(e.o.can, w.nit.can)); w.o.gecikenCan = w.o.can; w.o.ruh = e.o.ruh; w.o.iksir = e.o.iksir; w.o.elde = min(e.o.elde, w.o.silahlar.count - 1); w.ahenk = e.ahenk; w.ahenkBekle = 120 }
        else if w.nit.irade10 { w.o.ruh = 100 }
        w.bolumKur(kapi: kapi, sunak: sunak); kayit = Kayit(tohum: tohum, sahne: w.sahne); kapanis = 14; dok.birak(); yigin = [.oyun]
    }
    func sonSunaga() { if w.test != nil { testDonAdim(); return }; let k = ayar.kah; if k.sunak < 0 { bolumeGir(max(1, k.bolum), kapi: 1, tasi: false) } else { bolumeGir(k.bolum, sunak: k.sunak, tasi: false) } }
    /// Yolculuk başlamadan kuyuya inildiyse kazanılanlar durur; baştan başlarken yalnız kuyu rekoru kalır
    func yeniYolculuk() { if ayar.kah.basladi { let r = ayar.kah.kuyuRekor; ayar.kah = Kahraman(); ayar.kah.kuyuRekor = r }; ayar.kuyu = nil; ayar.kah.basladi = true; ayar.kah.bolum = 1; ayar.kah.sunak = -1; ayarDegisti = true; karart { [self] in sonSunaga() } }
    /// Yenilen kraldan sonra: donanım kalır, dünya baştan ve daha sert
    func yeniTur() { kahYaz { $0.tur += 1; $0.bayrak = $0.bayrak.filter { $0.hasPrefix("*") }; $0.bolum = 1; $0.sunak = -1; $0.sunaklar = []; $0.dusenBolum = -1; $0.dusenKul = 0; $0.bitti = false }; karart { [self] in sonSunaga() } }
    func karart(_ f: @escaping () -> Void) { if gecis == nil { gecis = f; gecisKare = 0; dok.birak() } }

    // MARK: kare
    /// Bir kare. Dışarıdan girdi (kayıt, bot) ve kol durumu dokunuşla birleşir.
    func adim(_ ek: Girdi = Girdi(), kol: KolDurum? = nil) -> [Olay] {
        sayac += 1; ekranKare += 1; if kapanis > 0 { kapanis -= 1 }
        var g = Girdi()
        if let k = kol {
            if k != kolu.once, k != KolDurum() { if !kolda { kolda = true; dok.birak() } }
            if kolda { kolIsle(k, &g) }
            kolu.once = k
        }
        if let d = duyuru { duyuru!.kare += 1; if d.kare > 150 { duyuru = nil } }
        if let f = gecis { gecisKare += 1; if gecisKare >= 12 { gecis = nil; gecisKare = 0; f() } }
        var e = ekOlay; ekOlay = []
        switch ekran {
        case .oyun: break
        case .baslik, .sunak, .seviye, .agac, .dovme, .yolculuk, .son:      // arkada dünya yaşar, zaman geçmez
            _ = dok.al(); if yigin.first == .baslik || w.o.hal == .dinlen { w.adim(Girdi()); w.olaylar = []; w.istek = nil }; return e
        default: _ = dok.al(); return e
        }
        let t = dok.al(); g.basili |= t.basili | ek.basili; if t.x != 0 { g.x = t.x }; if t.y != 0 { g.y = t.y }; if ek.x != 0 { g.x = ek.x }; if ek.y != 0 { g.y = ek.y }
        if gecis != nil { g = Girdi() }
        if w.test != nil { guard let y = testYavas(g) else { return e }; g = y }
        if w.bolum == nil { if turAkisi(g) { return e } } else if bolumAkisi(g) { return e }
        if kayit.kareler.count < 60 * 600 { kayit.kareler.append(g) }
        w.adim(g); e += w.olaylar; ipucuAdim(g)
        if w.bolum != nil { bolumSonrasi() }
        if !w.kah.iadeSoz.isEmpty, w.kuyu == nil, w.test == nil, let b = w.bolum, b.adKare == 0, w.arena == nil, w.o.yerde, w.o.hal == .yer, !w.dovuste, gecis == nil { ac(.iade) }      // eski kayda geri verilenler bir kez söylenir
        return e
    }
    private func turAkisi(_ g: Girdi) -> Bool {
        if w.test != nil, w.o.hal == .olu, w.olumSayac > 45, g.basili != 0 || w.olumSayac > 150 { testBasla(); return true }
        if w.test == nil && w.o.hal == .olu && w.olumSayac > 45 && (g.basili & (Girdi.saldir | Girdi.zipla) != 0 || w.olumSayac > 240) { git(w.sahne); return true }
        if w.turBitti == 110 { let s = w.sahne; if s > ayar.enIyiTur { ayar.enIyiTur = s; ayarDegisti = true }; let c = w.nit.can, can = min(c, w.o.can + 35), r = w.o.ruh, ik = w.o.iksir; git(s + 1); w.o.can = can; w.o.gecikenCan = can; w.o.ruh = r; w.o.iksir = max(1, ik) }
        return false
    }
    private func bolumAkisi(_ g: Girdi) -> Bool {
        let boss = w.bossta && w.kuyu == nil && w.test == nil      // boss'a yenilen kapının önünden, en çok üç saniyede yeniden dövüşür
        if w.o.hal == .olu && gecis == nil && (w.olumSayac > (boss ? BossKuralVeri.donusBas : 62) && g.basili != 0 || w.olumSayac > (boss ? BossKuralVeri.donusKendi : 230)) {
            if w.kuyu != nil { karart { [self] in kuyuBitti() }; return false }
            if w.test != nil { karart { [self] in testDonAdim() }; return false }
            guard boss else { karart { [self] in sonSunaga() }; return false }
            let no = w.bolum!.v.no, n = w.kah.bossOlum[no], t = w.d.first { $0.v.boss }?.tur ?? .bekci
            karart { [self] in
                bolumeGir(no, sunak: ayar.kah.bolum == no && ayar.kah.sunak >= 0 ? ayar.kah.sunak : 0, tasi: false); w.testKapida(); w.bolum!.adKare = 0; kapanis = 8
                if n == BossKuralVeri.ipucuEsik { duyuru = Bildirim(ad: "İPUCU", alt: BossKuralVeri.ogret(t).ipucu, ikon: "") }
                if n == BossKuralVeri.sakinEsik, ayar.oyun.zorluk != .sakin { duyuru = Bildirim(ad: "SAKİN KİP DE VAR", alt: "Duraklat, AYARLAR: vuruşlar daha az acıtır.", ikon: "") }
            }
        }
        if w.o.hal == .dinlen && w.o.kare > 26 && gecis == nil { yigin = [.oyun, .sunak]; return true }
        return false
    }
    private func bolumSonrasi() {
        if w.kuyu != nil { if w.o.hal == .olu { kuyuSil() } else if w.kuyuDurak { kuyuYaz() } }
        if w.test != nil { testIstek(); return }
        if w.kare % 60 == 0 { w.kah.sure += 1 }
        if w.enAhenk > w.kah.enIyiAhenk { w.kah.enIyiAhenk = w.enAhenk; w.kahDegisti = true }
        if let i = w.istek {
            w.istek = nil
            switch i {
            case .gecis(KuyuVeri.ilkBolum, _): kahKaydet(); ac(.kuyu)
            case .lutuf: dok.birak(); yigin = [.oyun, .lutuf]
            case .kuyuKat: karart { [self] in kuyuIn() }
            case .gecis(let b, let k): kahKaydet(); karart { [self] in if b >= BolumVeri.hepsi.count { sonaGel(gercek: k == 2) } else { bolumeGir(b, kapi: k, tasi: true) } }
            case .dinlen(let s): dinlen(s)
            case .sonSahne: karart { [self] in sonaGel(gercek: false) }
            }
        }
        if w.kahDegisti { kahKaydet() }
    }
    /// Kral'ın ardındaki kapı (99.1) ya da Taçsız'ın ardındaki (99.2). Gerçek son yıldızlı bayrakla sonraki yolculuklarda da bilinir
    func sonaGel(gercek: Bool) { gercekSon = gercek; kahYaz { $0.bitti = true; if gercek, !$0.bayrak.contains("*gercek") { $0.bayrak.append("*gercek") } }; yigin = [.son] }
    func kahKaydet() { w.kahDegisti = false; if deneme == nil { ayar.kah = w.kah; ayarDegisti = true } }
    /// Sunakta otur: can, iksir dolar; burası yeni başlangıç olur
    func dinlen(_ s: Int) {
        let no = w.bolum!.v.no, ad = "\(no).\(s)"; if w.test != nil { testDonus = (no, s) }
        w.kah.bolum = no; w.kah.sunak = s; if !w.kah.sunaklar.contains(ad) { w.kah.sunaklar.append(ad); w.kah.sunaklar.sort { a, b in let p = a.split(separator: ".").compactMap { Int($0) }, q = b.split(separator: ".").compactMap { Int($0) }; return p[0] != q[0] ? p[0] < q[0] : p[1] < q[1] } }
        w.o.can = w.nit.can; w.o.gecikenCan = w.nit.can; w.o.iksir = max(w.o.iksir, w.kah.iksir + (w.kah.nitelik[2] >= 10 ? 1 : 0)); w.d = w.d.filter { $0.tur == .kukla }; w.mermiler = []; w.alanlar = []; w.patlamalar = []; w.yankilar = []; w.yoldaslar = []
        kahKaydet()
    }
    // MARK: Dipsiz Kuyu
    /// İniş hep dolu can ve iksirle başlar; topladığın kül her durumda sende kalır
    func kuyuyaGir(_ ilk: Int) { deneme = nil; kuyuSil(); kuyuDunya(Kuyu(ilk: ilk, rekor: ayar.kah.kuyuRekor), nil) }
    private func kuyuIn() { guard var k = w.kuyu else { return }; k.derinlik += 1; k.gecildi = false; kuyuDunya(k, w) }
    func kuyuDunya(_ k: Kuyu, _ e: Dunya?, kayit q: KuyuKayit? = nil) {
        if e != nil { kahKaydet() }; yeniTohum(); deneme = nil; if let t = q?.tohum, t != 0 { tohum = UInt64(bitPattern: Int64(t)) }
        w = Dunya(tohum: tohum, sahne: 100 + KuyuVeri.bolum(k.derinlik), ayar: ayar.oyun, kah: ayar.kah); w.kuyu = k; w.nitKur(); w.o.can = w.nit.can; w.o.hak = w.nit.kacinHak
        if let e { w.o.can = max(1, min(e.o.can, w.nit.can)); w.o.ruh = e.o.ruh; w.o.iksir = e.o.iksir; w.o.silahlar = e.o.silahlar; w.o.elde = e.o.elde; w.ahenk = e.ahenk; w.ahenkBekle = 200 }
        if let q { w.o.can = min(q.can, w.nit.can); w.o.ruh = q.ruh; w.o.iksir = q.iksir; w.o.silahlar = q.silahlar.compactMap(SilahAd.init(rawValue:)); w.o.elde = q.elde }
        w.o.gecikenCan = w.o.can; w.bolumKur(); kayit = Kayit(tohum: tohum, sahne: w.sahne); kapanis = 14; dok.birak(); yigin = [.oyun]
    }
    func kuyuBitti() { kahKaydet(); kuyuSil(); yigin = [.oyun, .kuyuSon] }
    func lutufSec(_ i: Int) { w.lutufAl(i); cal("seviye", .cift); kahKaydet(); kuyuYaz(); if w.istek == .lutuf { w.istek = nil; ekranKare = 0; odak = nil } else { yigin = [.oyun]; kapanis = 0 } }

    /// Sunaktan kalk: dünya yeniden kurulur, biçilenler geri gelir
    func kalk() { cal("geri"); karart { [self] in sonSunaga() } }
    func kapatMenu() { if yigin.contains(.sunak) { kalk() } else { yigin = [.oyun]; cal("geri") } }

    // MARK: kol
    private func kolIsle(_ k: KolDurum, _ g: inout Girdi) {
        let yeni = k.tus.subtracting(kolu.once.tus)
        if ekran == .oyun {
            if yeni.contains(.menu) { duraklat(); return }
            if yeni.contains(.harita), w.test != nil { ac(.test); return }
            if yeni.contains(.harita), w.bolum != nil, w.kuyu == nil { ac(.harita); return }
            g = kolu.girdi(k, duzen: ayar.kolDuzen, yonHareket: ayar.kolYon)
            // menüyü kapatan tuş oyuna sızmaz: bırakılana dek yok sayılır
            if !sizan.isEmpty { sizan.formIntersection(k.tus); for t in sizan { if let b = KolVeri.duzen[ayar.kolDuzen][t] { g.basili &= ~b } } }
            return
        }
        let (x, y, t) = kolu.menu(k)
        if x != 0 || y != 0 { odakTasi(x, y) }
        if t.contains(.a) { sizan = k.tus; let b = bolgeler(); if b.isEmpty { return }; let i = min(odak ?? b.firstIndex { $0.ilk } ?? 0, b.count - 1); if b[i].acik { b[i].eylem() } else { cal("bos") } }
        else if t.contains(.b) || t.contains(.menu) && yigin.first != .baslik || t.contains(.harita) && (ekran == .harita || ekran == .test) { sizan = k.tus; kolGeri(tam: t.contains(.menu)) }
        else if t.contains(.lb) || t.contains(.rb) { sekme(t.contains(.rb) ? 1 : -1) }
    }
    private(set) var sizan = Set<KolTus>()
    private func kolGeri(tam: Bool) {
        switch ekran {
        case .baslik, .son, .lutuf, .kuyuSon: break
        case .iade: iadeKapat()
        case .sunak: kalk()
        case .duraklat: kapatMenu()
        default: if tam && !yigin.contains(.sunak) && yigin.first != .baslik { kapatMenu() } else { if ekran == .duzen { ayarDegisti = true }; geri() }
        }
    }
    private func sekme(_ d: Int) {
        switch ekran {
        case .agac: secYol = (secYol + d + 3) % 3; secDugum = ""; cal("menu")
        case .dovme: let s = kah.silahlar.sorted(); secSilah = s[((s.firstIndex(of: secSilah) ?? 0) + d + s.count) % s.count]; cal("menu")
        case .donanim: secYuva = 1 - secYuva; cal("menu")
        case .test: let n = TestVeri.sekmeler.count; degis { $0.test.sekme = ($0.test.sekme + d + n) % n }; odak = nil
        default: break
        }
    }
    /// Odağı o yöndeki en yakın düğmeye taşır
    func odakTasi(_ dx: Int, _ dy: Int) {
        let b = bolgeler(); guard !b.isEmpty else { return }
        guard let o = odak, o < b.count else { odak = b.firstIndex { $0.ilk } ?? 0; cal("tak"); return }
        let k = b[o].k; var en: Int? = nil, puan = Int.max
        for (i, q) in b.enumerated() where i != o {
            let ux = q.k.ortaX - k.ortaX, uy = k.ortaY - q.k.ortaY, ileri = dx != 0 ? ux * dx : uy * dy
            let dik = max(q.k.y0 - k.y1, k.y0 - q.k.y1), yan = dx != 0 ? (dik >= 0 ? dik * 3 + 24 : 0) + abs(uy) / 2 : max(0, max(q.k.x0 - k.x1, k.x0 - q.k.x1)) * 3 + abs(ux) / 2
            guard ileri > 3, dx != 0 ? (dx > 0 ? q.k.x1 > k.x1 : q.k.x0 < k.x0) : (dy > 0 ? q.k.y0 < k.y0 : q.k.y1 > k.y1) else { continue }
            if ileri + yan < puan { puan = ileri + yan; en = i }
        }
        if let i = en { odak = i; cal("tak") }
    }
    func duraklat() { guard ekran == .oyun, gecis == nil, w.o.hal != .olu || w.bolum == nil else { return }; ac(.duraklat) }

    // MARK: dokunuş
    func basla(_ id: Int, _ x: Int, _ y: Int) {
        if kolda { kolda = false }
        guard gecis == nil else { return }
        if ekran == .duzen, y > 40 { if let b = DugmeAd.allCases.min(by: { uz($0, x, y) < uz($1, x, y) }), uz(b, x, y) < 40 * 40 { secili = b; suruklenen = id }; return }
        for b in bolgeler().reversed() where b.k.x0 - 2 <= x && x <= b.k.x1 + 2 && b.k.y0 - 2 <= y && y <= b.k.y1 + 2 { odak = nil; if b.acik { b.eylem() } else { cal("bos") }; return }
        guard ekran == .oyun else { return }
        dok.gizli = gizliDugmeler
        if ayar.duzen.bul(x, y, gizli: dok.gizli) == .dur { duraklat(); return }
        dok.basla(id, x, y, ayar.duzen)
    }
    /// O an işe yaramayan düğme ekranda durmaz
    var gizliDugmeler: Set<DugmeAd> { var s = Set<DugmeAd>(); if w.bolum?.yakin == nil { s.insert(.kullan) }; if w.o.silahlar.count < 2 { s.insert(.degis) }; return s }
    func uz(_ a: DugmeAd, _ x: Int, _ y: Int) -> Int { let b = ayar.duzen.al(a); return (b.x - x) * (b.x - x) + (b.y - y) * (b.y - y) }
    func sur(_ id: Int, _ x: Int, _ y: Int) {
        if ekran == .duzen { if suruklenen == id { let r = ayar.duzen.al(secili).r; ayar.duzen.yer[secili.rawValue] = DugmeYeri(x: Duzen.tasarima(sinirla(x, r + Yerlesim.sol, EKRAN_G - r - Yerlesim.sol)), y: sinirla(y, r, EKRAN_Y - r), r: r) }; return }
        if ekran == .oyun { dok.sur(id, x, y, ayar.duzen) }
    }
    func bitir(_ id: Int) { if suruklenen == id { suruklenen = nil; ayarDegisti = true }; dok.bitir(id) }
    func arkaPlan() { dok.birak(); if ekran == .oyun, w.sahne > 0, w.o.hal != .dinlen { duraklat() }; if w.bolum != nil, deneme == nil, ekran != .baslik, w.o.hal != .olu { kahKaydet(); kuyuAra() } }
    /// bildir: açılışta zaten bağlı olan kol yalnız açılış ekranında görünür
    func kolBaglandi(_ v: Bool, bildir: Bool = true) { kolBagli = v; if !bildir { return }; duyuru = Bildirim(ad: v ? "KOL BAĞLANDI" : "KOL AYRILDI", alt: v ? "Tuşlar: duraklat, sonra TUŞLAR." : "Dokunma düğmeleri açık.", ikon: ""); if !v { kolda = false; duraklat() } }
}

extension Dunya {
    /// Menüde değişen gelişimi oynanan dünyaya geçir
    func donat(_ k: Kahraman) {
        let eskiCan = nit.can; kah = k; nitKur()
        let elde = o.silah; o.silahlar = k.takili.compactMap(SilahAd.init(rawValue:)); if o.silahlar.isEmpty { o.silahlar = [.tirpan] }; o.elde = o.silahlar.firstIndex(of: elde) ?? 0
        if nit.can != eskiCan { o.can = o.hal == .dinlen ? nit.can : max(1, min(nit.can, o.can + max(0, nit.can - eskiCan))); o.gecikenCan = o.can }
        o.hak = min(o.hak, nit.kacinHak)
    }
}
