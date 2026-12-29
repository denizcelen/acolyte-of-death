// Gelişim: nitelik, silah özü, tılsım, seviye bedeli (docs/GELISIM.md). Etkiler tek yerde Nitelikler'e çevrilir.
enum NitelikAd: Int, CaseIterable { case guc, ceviklik, dayaniklilik, irade
    static let adlar = ["GÜÇ", "ÇEVİKLİK", "DAYANIKLILIK", "İRADE"]
    static let aciklar = ["Hasar ve denge hasarı", "Crit hasarı, kaçınma dolumu", "Can", "Ruh kazancı, yetenek hasarı"]
    static let esik = ["10: öldüren vuruş çevrenin dengesini sarsar", "10: üçüncü kaçınma hakkı", "10: bir iksir daha", "10: dinlenince bir Ruh ile kalkarsın"]
}
/// Silaha işlenen öz: vurdukça dolar, dolunca durumu başlatır
enum Oz: Int, CaseIterable { case kor, buz, kan, can
    static let adlar = ["KOR ÖZÜ", "BUZ ÖZÜ", "KAN ÖZÜ", "ÇAN ÖZÜ"]
    static let aciklar = ["Yanık: zamanla hasar", "Don: yavaşlar, ağır vuruş kırar", "Kanama: her vuruşta fazladan hasar", "Sarsıntı: dengesi çabuk kırılır"]
    var renk: UInt32 { [0xffc850, 0xc3d2e8, 0xc494f0, 0xffe08c][rawValue] }
}
enum TilsimAd: Int, CaseIterable { case catlakCan, kulKesesi, kanTasi, tuy, pasliHalka, korTanesi, ayKirigi, oluGoz, ruzgarDugumu, agirZincir, sisSisesi, aclik, yankiTasi, kemikZar, buzKalp, ilkKan, golgePelerin, olumYemini
    static let adlar = ["ÇATLAK ÇAN", "KÜL KESESİ", "KAN TAŞI", "KARGA TÜYÜ", "PASLI HALKA", "KOR TANESİ", "AY KIRIĞI", "ÖLÜ GÖZ", "RÜZGAR DÜĞÜMÜ", "AĞIR ZİNCİR", "SİS ŞİŞESİ", "AÇLIK", "YANKI TAŞI", "KEMİK ZAR", "BUZ KALP", "İLK KAN", "GÖLGE PELERİN", "ÖLÜM YEMİNİ"]
    static let aciklar = ["Karşılama penceresi 2 kare uzar.", "Biçtiklerinden %25 fazla kül.", "Son Vuruş 10 can verir.", "Daha yükseğe zıplarsın.", "Siper hasarın %85'ini keser.", "Yanık iki kat acıtır.", "Crit hasarı +%25.", "Canın %35'in altındayken hasar +%30.", "Kaçınma %30 daha çabuk dolar.", "Ağır vuruşun hasarı ve dengesi +%15.", "İksir iki kat çabuk içilir.", "Her 12 vuruşta 3 can.", "Yetenek %35 ihtimalle Ruh harcamaz.", "Öldürünce %15 ihtimalle bir Ruh.", "Kıl payı yakındakileri dondurur.", "Dokunulmamış düşmana ilk vuruş +%50.", "Kaçınma 3 kare daha uzun korur.", "Hasar +%25, can −%25."]
}
/// Kalıcı gelişim. Yeni alan eklenince eski kayıt da açılır (KeyedDecodingContainer.al).
struct Kahraman: Codable, Equatable {
    var seviye = 1, kul = 0, nitelik = [0, 0, 0, 0], agacPuan = 0
    var agac: [String] = []                                 // "0:00" = yol:düğüm
    var silahlar = [0], takili = [0]
    static let silahSayi = SilahAd.allCases.count
    var silahSeviye = [Int](repeating: 0, count: silahSayi), oz = [Int](repeating: -1, count: silahSayi), ozler: [Int] = []
    var bicim = [Int](repeating: -1, count: silahSayi), gelisim = [Int](repeating: -1, count: silahSayi)      // silah ağacı: +3 biçimi (0 A, 1 B), +4 yetenek geliştirmesi; -1 seçilmedi
    var tilsimlar: [Int] = [], takiliTilsim: [Int] = []
    var tas = 0                                             // dövme taşı
    var iksir = 3
    var beceri: [String] = []                               // duvar, cift
    var bayrak: [String] = []                               // yenilen boss, açılan kestirme, alınan hazine
    var bolum = 0, sunak = 0, sunaklar: [String] = []       // son dinlenilen yer
    var dusenBolum = -1, dusenX = 0, dusenY = 0, dusenKul = 0
    var gezilen: [String: [UInt64]] = [:]
    var sure = 0, olum = 0, oldurme = 0, enIyiAhenk = 0
    var basladi = false
    var tur = 0, bitti = false                              // kaçıncı yolculuk; kral yenildi mi
    var kuyuRekor = 0, kuyuEsik = 0                         // Dipsiz Kuyu: geçilen en derin dalga, ödülü alınan son eşik
    var bossOlum = [Int](repeating: 0, count: 12)           // bölüm başına boss'a yenilgi (5. yenilgide Sakin kip bir kez hatırlatılır)
    var imza: [String] = []                                 // tanıtılan düşman imzaları
    init() {}
    init(from d: Decoder) throws {
        let c = try d.container(keyedBy: CodingKeys.self), v = Kahraman()
        // bozuk sayı oyunu düşürmesin: her şey sınırına çekilir
        func sayi(_ k: CodingKeys, _ o: Int, _ a: ClosedRange<Int>) -> Int { sinirla(c.al(k, o), a.lowerBound, a.upperBound) }
        /// Eski kayıt kısaysa (yedi silah) kalanı varsayılanla uzar
        func dizi(_ k: CodingKeys, _ o: [Int], _ s: ClosedRange<Int>) -> [Int] { let a: [Int] = c.al(k, o); return o.indices.map { $0 < a.count ? sinirla(a[$0], s.lowerBound, s.upperBound) : o[$0] } }
        func gecerli(_ a: [Int], _ n: Int) -> [Int] { var g: [Int] = []; for x in a where x >= 0 && x < n && !g.contains(x) { g.append(x) }; return g }
        let bol = BolumVeri.hepsi.count - 1, cok = 1_000_000_000
        seviye = sayi(.seviye, 1, 1...Kahraman.enCokSeviye); kul = sayi(.kul, 0, 0...cok); agacPuan = sayi(.agacPuan, 0, 0...99); tas = sayi(.tas, 0, 0...999); iksir = sayi(.iksir, 3, 1...9)
        var var_ = Set<String>(); agac = c.al(.agac, [String]()).filter { AgacVeri.bul($0) != nil && var_.insert($0).inserted }
        nitelik = dizi(.nitelik, v.nitelik, 0...Kahraman.enCokNitelik); silahSeviye = dizi(.silahSeviye, v.silahSeviye, 0...Kahraman.enCokSilah); oz = dizi(.oz, v.oz, -1...3); bicim = dizi(.bicim, v.bicim, -1...1); gelisim = dizi(.gelisim, v.gelisim, -1...1)
        silahlar = gecerli(c.al(.silahlar, [0]), Kahraman.silahSayi); if silahlar.isEmpty { silahlar = [0] }
        takili = Array(gecerli(c.al(.takili, [0]), Kahraman.silahSayi).filter { silahlar.contains($0) }.prefix(2)); if takili.isEmpty { takili = [silahlar[0]] }
        ozler = gecerli(c.al(.ozler, []), 4); tilsimlar = gecerli(c.al(.tilsimlar, []), TilsimAd.allCases.count); takiliTilsim = Array(gecerli(c.al(.takiliTilsim, []), TilsimAd.allCases.count).filter { tilsimlar.contains($0) }.prefix(2))
        imza = c.al(.imza, [String]()).filter { BolumVeri.turAd[$0] != nil }; beceri = c.al(.beceri, []); bayrak = c.al(.bayrak, []); bolum = sayi(.bolum, 0, 0...bol); sunak = sayi(.sunak, 0, -1...9)
        for (b, s) in Kahraman.sonradan where bayrak.contains(b) && !silahlar.contains(s.rawValue) { silahlar.append(s.rawValue) }      // yerini çoktan geçmiş eski kayıt yeni silahına kavuşur
        sunaklar = c.al(.sunaklar, [String]()).filter { let p = $0.split(separator: ".").compactMap { Int($0) }; return p.count == 2 && p[0] >= 0 && p[0] <= bol && p[1] >= 0 && p[1] < 9 }
        dusenBolum = sayi(.dusenBolum, -1, -1...bol); dusenX = sayi(.dusenX, 0, 0...cok); dusenY = sayi(.dusenY, 0, 0...cok); dusenKul = sayi(.dusenKul, 0, 0...cok)
        gezilen = c.al(.gezilen, [:]); sure = sayi(.sure, 0, 0...cok); olum = sayi(.olum, 0, 0...cok); oldurme = sayi(.oldurme, 0, 0...cok); enIyiAhenk = sayi(.enIyiAhenk, 0, 0...cok); basladi = c.al(.basladi, false); tur = sayi(.tur, 0, 0...9); bitti = c.al(.bitti, false); bossOlum = dizi(.bossOlum, v.bossOlum, 0...9999); kuyuRekor = sayi(.kuyuRekor, 0, 0...9999); kuyuEsik = sayi(.kuyuEsik, 0, 0...9999)
        if kuyuEsik >= 15, !silahlar.contains(SilahAd.testere.rawValue) { silahlar.append(SilahAd.testere.rawValue) }
    }
    static let sonradan: [(String, SilahAd)] = [("5:boss1", .can), ("7:sandik1", .tabut), ("9:sandik1", .fener)]
    static func bedel(_ s: Int) -> Int { 40 + 24 * s + 4 * s * s }
    /// Yeni yolculukta (tur) düşmanların canı, hasarı ve külü artar (yüzde ek)
    static let turCan = 55, turHasar = 22, turKul = 60
    static let enCokSeviye = 40, enCokNitelik = 20, enCokSilah = 5, silahHasar = 6      // silahHasar: basamak başına yüzde; asıl kazanç ağaçta
    /// Silahın bir sonraki seviyesi: (kül, taş)
    static func dovBedeli(_ s: Int) -> (Int, Int) { [(100, 1), (220, 1), (440, 2), (800, 2), (1300, 3)][min(4, s)] }
    /// His odası ve denemeler için: her şey elde
    static var usta: Kahraman { var k = Kahraman(); k.silahlar = Array(0..<silahSayi); k.takili = [0, 1]; k.silahSeviye = [Int](repeating: 3, count: silahSayi); k.beceri = ["duvar", "cift"]; k.ozler = [0, 1, 2, 3]; k.tilsimlar = Array(0..<TilsimAd.allCases.count); return k }
}
/// Kahraman'dan ve takılı donanımdan çıkan sayılar; dövüş yalnız bunu okur.
struct Nitelikler: Equatable {
    var can = 100, hasar = 100, agir = 100, hava = 100, arka = 100, karsilik = 125, denge = 100, ruh = 100, yetenek = 100
    var kacinHak = OyuncuVeri.kacinHak, kacinDolum = OyuncuVeri.kacinDolum, crit = OyuncuVeri.critYuzde, durumSure = 100, kul = 100
    var iksirHiz = 1, siperKesme = OyuncuVeri.siperKesme, karsilaEk = 0, ziplama = OyuncuVeri.ziplama, dokunulmazEk = 0
    var duvar = false, cift = false, guc10 = false, irade10 = false
    var silah = [Int](repeating: 100, count: Kahraman.silahSayi), oz = [Oz?](repeating: nil, count: Kahraman.silahSayi), yet2 = [Bool](repeating: true, count: Kahraman.silahSayi)
    var hal = [SilahHal](repeating: SilahHal(), count: Kahraman.silahSayi)      // silah ağacı
    var etki = Set<DavranisEtki>(), tilsim = Set<TilsimAd>()
    init() {}
    init(_ k: Kahraman) {
        let n = k.nitelik
        hasar += 3 * n[0]; denge += 2 * n[0]; crit += 3 * n[1]; kacinDolum = kacinDolum * (100 - 2 * n[1]) / 100; can += 6 * n[2]; ruh += 3 * n[3]; yetenek += 4 * n[3]; durumSure += 2 * n[3]
        guc10 = n[0] >= 10; irade10 = n[3] >= 10; if n[1] >= 10 { kacinHak += 1 }
        for y in Yol.allCases { for q in AgacVeri.agac[y]! where k.agac.contains("\(y.rawValue):\(q.kod)") {
            switch q.etki {
            case .davranis(let e), .buyuk(let e): etki.insert(e)
            case .sayi(let s, let v):
                switch s { case .hasar: hasar += v; case .denge: denge += v; case .can: can += v; case .ruhKazanci: ruh += v; case .karsilamaHasari: karsilik += v; case .havaHasari: hava += v; case .arkaHasari: arka += v; case .kacinDolum: kacinDolum = kacinDolum * (100 - v) / 100; case .durumSuresi: durumSure += v; case .agirHasar: agir += v }
            }
        } }
        for i in k.takiliTilsim { if let t = TilsimAd(rawValue: i), tilsim.insert(t).inserted { tilsimSay(t) } }
        for i in 0..<Kahraman.silahSayi { let sv = k.silahSeviye[i]; silah[i] = 100 + Kahraman.silahHasar * sv; oz[i] = Oz(rawValue: k.oz[i]); yet2[i] = sv >= 2; hal[i] = SilahHal(sv: sv, bicim: k.bicim[i], gel: k.gelisim[i]) }
        duvar = k.beceri.contains("duvar"); cift = k.beceri.contains("cift")
    }
    /// Tılsımın sayıları; davranışları dövüşün içinde `tilsim`den okunur
    mutating func tilsimSay(_ t: TilsimAd) {
        switch t {
        case .catlakCan: karsilaEk = 2
        case .kulKesesi: kul += 25
        case .tuy: ziplama = 1700
        case .pasliHalka: siperKesme = 85
        case .ayKirigi: crit += 25
        case .ruzgarDugumu: kacinDolum = kacinDolum * 70 / 100
        case .agirZincir: agir += 15
        case .sisSisesi: iksirHiz = 2
        case .golgePelerin: dokunulmazEk = 3
        case .olumYemini: hasar += 25; can = can * 75 / 100
        default: break
        }
    }
}
