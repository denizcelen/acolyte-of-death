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
    static let adlar = ["ÇATLAK ÇAN", "KÜL KESESİ", "KAN TAŞI", "KARGA TÜYÜ", "PASLI HALKA", "KOR TANESİ", "AY KIRIĞI", "ÖLÜ GÖZ", "RÜZGÂR DÜĞÜMÜ", "AĞIR ZİNCİR", "SİS ŞİŞESİ", "AÇLIK", "YANKI TAŞI", "KEMİK ZAR", "BUZ KALP", "İLK KAN", "GÖLGE PELERİN", "ÖLÜM YEMİNİ"]
    static let aciklar = ["Karşılama penceresi 2 kare uzar.", "Biçtiklerinden %25 fazla kül.", "Son Vuruş 10 can verir.", "Daha yükseğe zıplarsın.", "Siper hasarın %85'ini keser.", "Yanık iki kat acıtır.", "Crit hasarı +%25.", "Canın %35'in altındayken hasar +%30.", "Kaçınma %30 daha çabuk dolar.", "Ağır vuruşun hasarı ve dengesi +%15.", "İksir iki kat çabuk içilir.", "Her 12 vuruşta 3 can.", "Yetenek %35 ihtimalle Ruh harcamaz.", "Öldürünce %15 ihtimalle bir Ruh.", "Kıl payı yakındakileri dondurur.", "Dokunulmamış düşmana ilk vuruş +%50.", "Kaçınma 3 kare daha uzun korur.", "Hasar +%25, can −%25."]
}
/// Kalıcı gelişim. Yeni alan eklenince eski kayıt da açılır (KeyedDecodingContainer.al).
struct Kahraman: Codable, Equatable {
    var seviye = 1, kul = 0, nitelik = [0, 0, 0, 0], agacPuan = 0
    var agac: [String] = []                                 // "0:00" = yol:düğüm
    var silahlar = [0], takili = [0]
    var silahSeviye = [Int](repeating: 0, count: 7), oz = [Int](repeating: -1, count: 7), ozler: [Int] = []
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
    init() {}
    init(from d: Decoder) throws {
        let c = try d.container(keyedBy: CodingKeys.self), v = Kahraman()
        seviye = max(1, c.al(.seviye, 1)); kul = max(0, c.al(.kul, 0)); agacPuan = c.al(.agacPuan, 0); agac = c.al(.agac, []); tas = c.al(.tas, 0); iksir = c.al(.iksir, 3)
        func dizi(_ k: CodingKeys, _ o: [Int]) -> [Int] { let a: [Int] = c.al(k, o); return a.count == o.count ? a : o }
        nitelik = dizi(.nitelik, v.nitelik); silahSeviye = dizi(.silahSeviye, v.silahSeviye); oz = dizi(.oz, v.oz)
        func gecerli(_ a: [Int], _ n: Int) -> [Int] { var g: [Int] = []; for x in a where x >= 0 && x < n && !g.contains(x) { g.append(x) }; return g }
        silahlar = gecerli(c.al(.silahlar, [0]), 7); if silahlar.isEmpty { silahlar = [0] }
        takili = Array(gecerli(c.al(.takili, [0]), 7).filter { silahlar.contains($0) }.prefix(2)); if takili.isEmpty { takili = [silahlar[0]] }
        ozler = gecerli(c.al(.ozler, []), 4); tilsimlar = gecerli(c.al(.tilsimlar, []), TilsimAd.allCases.count); takiliTilsim = Array(gecerli(c.al(.takiliTilsim, []), TilsimAd.allCases.count).filter { tilsimlar.contains($0) }.prefix(2))
        beceri = c.al(.beceri, []); bayrak = c.al(.bayrak, []); bolum = c.al(.bolum, 0); sunak = c.al(.sunak, 0); sunaklar = c.al(.sunaklar, [])
        dusenBolum = c.al(.dusenBolum, -1); dusenX = c.al(.dusenX, 0); dusenY = c.al(.dusenY, 0); dusenKul = c.al(.dusenKul, 0)
        gezilen = c.al(.gezilen, [:]); sure = c.al(.sure, 0); olum = c.al(.olum, 0); oldurme = c.al(.oldurme, 0); enIyiAhenk = c.al(.enIyiAhenk, 0); basladi = c.al(.basladi, false); tur = min(9, max(0, c.al(.tur, 0))); bitti = c.al(.bitti, false)
    }
    static func bedel(_ s: Int) -> Int { 40 + 24 * s + 4 * s * s }
    /// Yeni yolculukta (tur) düşmanların canı, hasarı ve külü artar (yüzde ek)
    static let turCan = 55, turHasar = 22, turKul = 60
    static let enCokSeviye = 40, enCokNitelik = 20, enCokSilah = 5
    /// Silahın bir sonraki seviyesi: (kül, taş)
    static func dovBedeli(_ s: Int) -> (Int, Int) { [(120, 1), (260, 1), (520, 2), (950, 2), (1600, 3)][min(4, s)] }
    /// His odası ve denemeler için: her şey elde
    static var usta: Kahraman { var k = Kahraman(); k.silahlar = Array(0..<7); k.takili = [0, 1]; k.silahSeviye = [Int](repeating: 3, count: 7); k.beceri = ["duvar", "cift"]; k.ozler = [0, 1, 2, 3]; k.tilsimlar = Array(0..<TilsimAd.allCases.count); return k }
}
/// Kahraman'dan ve takılı donanımdan çıkan sayılar; dövüş yalnız bunu okur.
struct Nitelikler {
    var can = 100, hasar = 100, agir = 100, hava = 100, arka = 100, karsilik = 125, denge = 100, ruh = 100, yetenek = 100
    var kacinHak = OyuncuVeri.kacinHak, kacinDolum = OyuncuVeri.kacinDolum, crit = OyuncuVeri.critYuzde, durumSure = 100, kul = 100
    var iksirHiz = 1, siperKesme = OyuncuVeri.siperKesme, karsilaEk = 0, ziplama = OyuncuVeri.ziplama, dokunulmazEk = 0
    var duvar = false, cift = false, guc10 = false, irade10 = false
    var silah = [Int](repeating: 100, count: 7), oz = [Oz?](repeating: nil, count: 7), yet2 = [Bool](repeating: true, count: 7)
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
        for i in k.takiliTilsim { if let t = TilsimAd(rawValue: i) { tilsim.insert(t) } }
        if tilsim.contains(.catlakCan) { karsilaEk = 2 }; if tilsim.contains(.kulKesesi) { kul += 25 }; if tilsim.contains(.tuy) { ziplama = 1700 }; if tilsim.contains(.pasliHalka) { siperKesme = 85 }
        if tilsim.contains(.ayKirigi) { crit += 25 }; if tilsim.contains(.ruzgarDugumu) { kacinDolum = kacinDolum * 70 / 100 }; if tilsim.contains(.agirZincir) { agir += 15 }; if tilsim.contains(.sisSisesi) { iksirHiz = 2 }
        if tilsim.contains(.golgePelerin) { dokunulmazEk = 3 }; if tilsim.contains(.olumYemini) { hasar += 25; can = can * 75 / 100 }
        for i in 0..<7 { silah[i] = 100 + 10 * k.silahSeviye[i]; oz[i] = Oz(rawValue: k.oz[i]); yet2[i] = k.silahSeviye[i] >= 2 }
        duvar = k.beceri.contains("duvar"); cift = k.beceri.contains("cift")
    }
}
