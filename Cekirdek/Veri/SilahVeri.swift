// Yedi silah: her birinin kendi zinciri, crit koşulu, iki özel yeteneği (docs/DOVUS.md §6).
enum SilahAd: Int, Codable, CaseIterable { case tirpan, hancer, tokmak, mizrak, zincir, yay, yumruk
    /// Görsel öneki; tırpan ilk prototipten "oyuncu" adıyla gelir
    var on: String { ["oyuncu", "hancer", "tokmak", "mizrak", "zincir", "yay", "yumruk"][rawValue] }
}
enum CritKural { case parlama, arkadan, carpma, uc, cokluk, tamGeris, karsilik }
/// Vuruşun tok yanı: malzeme sesinin üstüne biner
enum Agiz: String { case kes, ez, del, yumruk }
struct Silah {
    var ad: String, acik: String, critAcik: String
    var crit: CritKural, agiz: Agiz
    var yetAd: [String], yetAcik: [String]
    var bozan: HareketAd? = nil          // ◯ işaretini tek değişte kıran yetenek
    var saldiriAra = 2                   // isabetten sonra sıradaki hafif vuruş kaç kare sonra çıkabilir
}
enum Kalip { case kisa, uzun, hava, cok }

enum SilahVeri {
    /// Görsel süreleri kalıptan çıkar: kısa = 2 hazırlık + temas + 3 bitiş, uzun = 4 + temas + 3, hava = 1 + temas + 2.
    static func h(_ g: String, _ k: Kalip, _ haz: Int, _ etk: Int, _ top: Int, _ kutu: Kutu, _ hasar: Int, _ denge: Int, _ s: VurusSinif, _ y: VurusYon, firlat: Int = 0, ilerle: [(Int, Int, Int)] = [], ara: Int = 36, itme: Int? = nil, tekrar: Int = 0, mermi: [OkAt] = [], kendiY: (Int, Int)? = nil, zirh: Bool = false, gecer: Bool = false, dalis: Bool = false, seker: Bool = false, cek: Bool = false, iz: String? = nil, bedel: Int = 0) -> Hareket {
        func bol(_ t: Int, _ n: Int) -> [Int] { (0..<n).map { t * ($0 + 1) / n - t * $0 / n } }
        var tut: [Int], sira: [Int]? = nil
        switch k {
        case .kisa: tut = bol(haz, 2) + [etk] + bol(top, 3)
        case .uzun: tut = bol(haz - 2, 3) + [2, etk] + bol(top, 3)
        case .hava: tut = [haz, etk] + bol(top, 2)
        case .cok:      // görseller: 0,1 hazırlık · 2…5 dönen vuruş · 6,7 bitiş
            let n = max(1, etk / max(2, tekrar / 2)); tut = bol(haz, 2) + bol(etk, n) + bol(top, 2); sira = [0, 1] + (0..<n).map { 2 + $0 % 4 } + [6, 7]
        }
        if dalis { tut = [haz / 2, haz - haz / 2, etk, 0, etk > 4 ? 0 : 0] ; tut = [haz / 2, haz - haz / 2, 0, 0, etk, top / 2, top - top / 2]; sira = nil }
        var r = Hareket(gorsel: g, hazirlik: haz, etkin: etk, toparlanma: top, tut: tut, kutu: kutu, hasar: hasar, denge: denge, sinif: s, yon: y, firlat: firlat, ilerle: ilerle, havada: k == .hava, ara: ara)
        r.sira = sira; r.itme = itme; r.tekrar = tekrar; r.mermi = mermi; r.kendiY = kendiY; r.zirh = zirh; r.gecer = gecer; r.dalis = dalis; r.seker = seker; r.cek = cek; r.iz = iz; r.bedel = bedel
        return r
    }
    /// Silah dengesi (yüzde hasar): test/calistir.sh boss sürelerini ±%15 içinde tutar
    static let guc = [98, 128, 86, 100, 104, 95, 104]
    static let bilgi: [Silah] = [
        Silah(ad: "ÇIRAK TIRPANI", acik: "Dengeli. Her mesafede işe yarar.", critAcik: "Ağız parlarken üçüncü vuruşu bas.", crit: .parlama, agiz: .kes, yetAd: ["HİLAL", "RUH ÇARKI"], yetAcik: ["Ruhtan bir ay uçar, önündekileri deler.", "Tırpan döne döne gider ve geri gelir."]),
        Silah(ad: "ÇİFT HANÇER", acik: "Çok hızlı, kısa. Düşmanın içinden geçer.", critAcik: "Arkadan ya da kıl payından sonra vur.", crit: .arkadan, agiz: .kes, yetAd: ["BİN KESİK", "GÖLGE ADIMI"], yetAcik: ["Önündeki herkesin içinden keserek geçersin.", "En yakın düşmanın arkasında belirip saplarsın."], saldiriAra: 1),
        Silah(ad: "TOKMAK", acik: "Yavaş ama dengeyi kırar, savurur.", critAcik: "Düşmanı duvara ya da başkasına çarptır.", crit: .carpma, agiz: .ez, yetAd: ["DEPREM", "METEOR"], yetAcik: ["Yer iki yana yarılır.", "Yükselip bütün ağırlığınla inersin."], bozan: .yet1, saldiriAra: 4),
        Silah(ad: "MIZRAK", acik: "Uzun menzil. Havadan inerken seker.", critAcik: "Tam ucuyla değdir.", crit: .uc, agiz: .del, yetAd: ["YILDIRIM HAMLESİ", "KAZIKLAR"], yetAcik: ["Bir solukta karşıya geçer, yolundakini deler.", "Önünde sırayla kemik kazıklar yükselir."]),
        Silah(ad: "ZİNCİRLİ TIRPAN", acik: "Uzaktan toplar, kendine çeker.", critAcik: "Tek savuruşta iki düşmana değ.", crit: .cokluk, agiz: .kes, yetAd: ["GİRDAP", "KANCA"], yetAcik: ["Dönerken herkesi içine çekersin.", "Uzaktakileri önüne getirir, sersemletir."], bozan: .yet1, saldiriAra: 3),
        Silah(ad: "KEMİK YAY", acik: "Uzaktan, güvenli, sabırlı.", critAcik: "Ağır atışı parladığı an bırak.", crit: .tamGeris, agiz: .del, yetAd: ["OK YAĞMURU", "DELİCİ OK"], yetAcik: ["Gökten sırayla ok yağar.", "Her şeyi delip geçen tek ok."], saldiriAra: 3),
        Silah(ad: "KEMİK YUMRUK", acik: "Karşılama ustasının silahı. Dibine girer.", critAcik: "Karşıladıktan hemen sonra vur.", crit: .karsilik, agiz: .yumruk, yetAd: ["YÜZ YUMRUK", "FIRLATMA"], yetAcik: ["Bitmeyen seri, sonu ağır.", "Yakaladığını ötekilerin üstüne atarsın."], bozan: .yet1, saldiriAra: 1),
    ]
    static let hancer: [HareketAd: Hareket] = [
        .hafif1: h("hafif1", .kisa, 3, 2, 10, Kutu(-4, 8, 42, 50), 6, 5, .hafif, .orta, ilerle: [(1, 4, 620)], ara: 26),
        .hafif2: h("hafif2", .kisa, 3, 2, 10, Kutu(-4, 6, 42, 54), 6, 5, .hafif, .yukari, ilerle: [(1, 4, 620)], ara: 26),
        .hafif3: h("hafif3", .kisa, 5, 8, 15, Kutu(-6, 2, 48, 54), 7, 9, .ucuncu, .asagi, ilerle: [(3, 10, 720)], ara: 28, itme: 6, tekrar: 4),
        .agir: h("agir", .uzun, 16, 5, 18, Kutu(-10, 0, 58, 54), 25, 26, .agir, .orta, ilerle: [(12, 22, 1700)], ara: 0, itme: 12, gecer: true),
        .agir2: h("agir2", .uzun, 9, 5, 15, Kutu(-10, 0, 52, 54), 15, 16, .ucuncu, .yukari, ilerle: [(5, 14, 1500)], ara: 0, itme: 3, gecer: true),
        .kaldir: h("kaldir", .kisa, 6, 3, 17, Kutu(-6, 0, 44, 80), 9, 10, .ucuncu, .yukari, firlat: 1330, ara: 26, kendiY: (6, 1240)),
        .hava1: h("hava1", .hava, 3, 2, 9, Kutu(-6, -4, 42, 56), 5, 5, .hafif, .orta, firlat: 600, ara: 26),
        .hava2: h("hava2", .hava, 3, 2, 9, Kutu(-6, -4, 42, 58), 5, 5, .hafif, .yukari, firlat: 640, ara: 26),
        .hava3: h("hava3", .hava, 5, 6, 13, Kutu(-20, -12, 46, 56), 7, 9, .ucuncu, .asagi, firlat: -1400, ara: 26, tekrar: 3),
        .cakma: h("cakma", .kisa, 6, 4, 14, Kutu(-26, -6, 40, 34), 15, 18, .ucuncu, .asagi, firlat: 480, dalis: true),
        .kosuv: h("kosuv", .kisa, 4, 6, 13, Kutu(-10, 0, 52, 44), 10, 11, .ucuncu, .orta, ilerle: [(0, 11, 1350)], ara: 0, itme: 3, gecer: true),
        .infaz: h("infaz", .uzun, 12, 4, 20, Kutu(-20, 0, 80, 56), 60, 0, .sonVurus, .orta, ilerle: [(9, 13, 900)], ara: 30),
        .hasat: h("hasat", .cok, 20, 32, 20, Kutu(-96, 0, 96, 84), 17, 20, .ucuncu, .orta, firlat: 300, itme: 0, tekrar: 8, zirh: true),
        .gecis: h("gecis", .kisa, 4, 5, 13, Kutu(-10, 0, 56, 50), 12, 14, .ucuncu, .orta, ilerle: [(0, 9, 1500)], ara: 0, itme: 4, gecer: true),
        .yet1: h("yet1", .cok, 8, 20, 16, Kutu(-14, 0, 50, 56), 11, 9, .ucuncu, .orta, ilerle: [(8, 27, 2000)], ara: 0, itme: 0, tekrar: 5, gecer: true, bedel: 100),
        .yet2: h("yet2", .uzun, 14, 4, 18, Kutu(-6, 0, 50, 56), 30, 34, .agir, .orta, ara: 20, itme: 10, bedel: 100),
    ]
    static let tokmak: [HareketAd: Hareket] = [
        .hafif1: h("hafif1", .kisa, 11, 4, 17, Kutu(-10, 0, 60, 64), 22, 24, .ucuncu, .orta, ilerle: [(7, 13, 520)], ara: 42),
        .hafif2: h("hafif2", .kisa, 11, 4, 18, Kutu(-6, 0, 60, 72), 24, 26, .ucuncu, .yukari, ilerle: [(7, 13, 520)], ara: 42),
        .hafif3: h("hafif3", .uzun, 17, 4, 26, Kutu(-14, -2, 72, 76), 42, 52, .agir, .asagi, ilerle: [(12, 19, 800)], ara: 50),
        .agir: h("agir", .uzun, 30, 5, 30, Kutu(-16, -2, 86, 84), 66, 90, .agir, .asagi, ilerle: [(26, 33, 900)], ara: 54, itme: 44, zirh: true),
        .agir2: h("agir2", .cok, 14, 22, 22, Kutu(-60, 2, 62, 54), 24, 26, .ucuncu, .orta, ilerle: [(12, 34, 420)], ara: 30, itme: 24, tekrar: 11, zirh: true),
        .kaldir: h("kaldir", .kisa, 12, 4, 22, Kutu(-8, 0, 58, 86), 24, 28, .ucuncu, .yukari, firlat: 1500, ilerle: [(9, 13, 300)], ara: 40),
        .hava1: h("hava1", .hava, 8, 4, 14, Kutu(-12, -8, 56, 66), 18, 18, .ucuncu, .orta, firlat: 520, ara: 40, itme: 5),
        .hava2: h("hava2", .hava, 8, 4, 14, Kutu(-10, -8, 56, 70), 18, 18, .ucuncu, .yukari, firlat: 580, ara: 40, itme: 5),
        .hava3: h("hava3", .hava, 11, 4, 18, Kutu(-14, -18, 62, 70), 30, 34, .agir, .asagi, firlat: -1900, ara: 40),
        .cakma: h("cakma", .kisa, 9, 5, 24, Kutu(-50, -6, 60, 42), 38, 48, .agir, .asagi, firlat: 700, dalis: true),
        .kosuv: h("kosuv", .kisa, 9, 5, 20, Kutu(-8, 0, 64, 54), 26, 30, .agir, .orta, ilerle: [(0, 13, 1000)], ara: 40),
        .infaz: h("infaz", .uzun, 14, 4, 24, Kutu(-20, 0, 84, 70), 60, 0, .sonVurus, .asagi, ilerle: [(10, 15, 900)], ara: 44),
        .hasat: h("hasat", .uzun, 28, 6, 30, Kutu(-120, -2, 124, 80), 82, 100, .sonVurus, .asagi, firlat: 1300, zirh: true),
        .gecis: h("gecis", .kisa, 9, 4, 20, Kutu(-10, 0, 66, 66), 28, 34, .agir, .asagi, ilerle: [(0, 11, 1000)], ara: 44),
        .yet1: h("yet1", .uzun, 22, 5, 26, Kutu(-20, -4, 66, 50), 34, 44, .agir, .asagi, firlat: 900, ara: 44, mermi: [OkAt(kare: 22, tur: .yarik, vx: 1300, hasar: 24, dy: 0), OkAt(kare: 22, tur: .yarik, vx: -1300, hasar: 24, dy: 0)], zirh: true, bedel: 100),
        .yet2: h("cakma", .kisa, 22, 6, 28, Kutu(-84, -6, 90, 60), 70, 90, .agir, .asagi, firlat: 1100, kendiY: (4, 2050), zirh: true, dalis: true, bedel: 200),
    ]
    static let mizrak: [HareketAd: Hareket] = [
        .hafif1: h("hafif1", .kisa, 6, 3, 12, Kutu(6, 14, 90, 36), 10, 9, .hafif, .orta, ilerle: [(3, 7, 380)], ara: 62),
        .hafif2: h("hafif2", .kisa, 6, 3, 12, Kutu(6, 20, 90, 46), 10, 9, .hafif, .yukari, ilerle: [(3, 7, 380)], ara: 62),
        .hafif3: h("hafif3", .uzun, 10, 4, 20, Kutu(-10, 0, 84, 62), 19, 22, .ucuncu, .asagi, ilerle: [(6, 11, 600)], ara: 58),
        .agir: h("agir", .uzun, 20, 8, 24, Kutu(0, 8, 94, 42), 32, 42, .agir, .orta, ilerle: [(18, 28, 1750)], ara: 50),
        .agir2: h("agir2", .uzun, 11, 4, 18, Kutu(-24, 0, 88, 70), 21, 26, .ucuncu, .yukari, ilerle: [(7, 12, 420)], ara: 58, itme: 38),
        .kaldir: h("kaldir", .kisa, 8, 4, 18, Kutu(-2, 0, 72, 94), 13, 14, .ucuncu, .yukari, firlat: 1400, ara: 46),
        .hava1: h("hava1", .hava, 4, 3, 11, Kutu(0, -14, 82, 34), 9, 8, .hafif, .asagi, firlat: 620, ara: 54),
        .hava2: h("hava2", .hava, 4, 3, 11, Kutu(0, 4, 84, 48), 9, 8, .hafif, .orta, firlat: 680, ara: 54),
        .hava3: h("hava3", .hava, 7, 4, 15, Kutu(-52, -20, 72, 62), 15, 16, .ucuncu, .asagi, firlat: -1500, ara: 50),
        .cakma: h("cakma", .kisa, 6, 4, 16, Kutu(-20, -8, 30, 36), 17, 20, .ucuncu, .asagi, firlat: 420, dalis: true, seker: true),
        .kosuv: h("kosuv", .kisa, 6, 9, 16, Kutu(0, 8, 90, 38), 15, 16, .ucuncu, .orta, ilerle: [(0, 14, 1300)], ara: 56, itme: 22),
        .infaz: h("infaz", .uzun, 13, 4, 22, Kutu(-20, 0, 104, 56), 60, 0, .sonVurus, .orta, ilerle: [(9, 14, 1100)], ara: 66),
        .hasat: h("hasat", .uzun, 24, 10, 26, Kutu(-20, 0, 150, 70), 58, 64, .sonVurus, .orta, firlat: 900, ilerle: [(22, 34, 2300)], ara: 0, gecer: true),
        .gecis: h("gecis", .kisa, 6, 5, 16, Kutu(0, 4, 94, 48), 15, 18, .ucuncu, .orta, ilerle: [(0, 9, 1200)], ara: 58),
        .yet1: h("yet1", .uzun, 14, 10, 22, Kutu(-10, 2, 96, 48), 40, 40, .agir, .orta, ilerle: [(12, 24, 3300)], ara: 0, itme: 8, gecer: true, bedel: 100),
        .yet2: h("yet2", .uzun, 18, 4, 26, Kutu(-6, 0, 44, 50), 14, 20, .ucuncu, .asagi, firlat: 600, mermi: [OkAt(kare: 18, tur: .kazik, vx: 0, hasar: 24, dy: 0)], bedel: 200),
    ]
    static let zincir: [HareketAd: Hareket] = [
        .hafif1: h("hafif1", .kisa, 8, 4, 13, Kutu(0, 4, 106, 50), 11, 9, .hafif, .orta, ara: 70, itme: -5),
        .hafif2: h("hafif2", .kisa, 8, 4, 13, Kutu(0, 4, 106, 64), 11, 10, .hafif, .yukari, ara: 70, itme: -5),
        .hafif3: h("hafif3", .cok, 10, 16, 19, Kutu(-94, 0, 98, 58), 12, 14, .ucuncu, .orta, ara: 50, itme: -8, tekrar: 8),
        .agir: h("agir", .uzun, 19, 7, 22, Kutu(10, 8, 158, 46), 22, 34, .agir, .orta, ara: 60, cek: true),
        .agir2: h("agir2", .uzun, 13, 4, 20, Kutu(-40, 0, 112, 76), 24, 30, .agir, .asagi, ara: 64),
        .kaldir: h("kaldir", .kisa, 9, 4, 18, Kutu(-6, 0, 86, 98), 12, 14, .ucuncu, .yukari, firlat: 1350, ara: 50),
        .hava1: h("hava1", .hava, 5, 4, 11, Kutu(-6, -20, 98, 44), 9, 8, .hafif, .asagi, firlat: 620, ara: 60, itme: -4),
        .hava2: h("hava2", .hava, 5, 4, 11, Kutu(-6, -10, 98, 58), 9, 8, .hafif, .yukari, firlat: 680, ara: 60, itme: -4),
        .hava3: h("hava3", .hava, 7, 5, 15, Kutu(-90, -28, 94, 52), 15, 16, .ucuncu, .asagi, firlat: -1500, ara: 50),
        .cakma: h("cakma", .kisa, 8, 4, 20, Kutu(-60, -6, 66, 36), 19, 24, .ucuncu, .asagi, firlat: 520, dalis: true),
        .kosuv: h("kosuv", .kisa, 7, 5, 16, Kutu(-10, 0, 98, 44), 13, 14, .ucuncu, .orta, ilerle: [(0, 10, 950)], ara: 60, itme: -6),
        .infaz: h("infaz", .uzun, 13, 4, 22, Kutu(-20, 0, 100, 60), 60, 0, .sonVurus, .orta, ilerle: [(9, 13, 800)], ara: 56),
        .hasat: h("hasat", .cok, 20, 40, 24, Kutu(-130, 0, 130, 84), 15, 18, .ucuncu, .orta, firlat: 200, itme: -10, tekrar: 8, zirh: true),
        .gecis: h("gecis", .kisa, 8, 4, 16, Kutu(-6, 0, 110, 58), 14, 18, .ucuncu, .orta, ilerle: [(0, 8, 700)], ara: 60, itme: -14),
        .yet1: h("yet1", .cok, 10, 48, 18, Kutu(-112, 0, 112, 66), 8, 9, .hafif, .orta, ara: 30, itme: -9, tekrar: 8, zirh: true, bedel: 100),
        .yet2: h("yet2", .uzun, 15, 8, 20, Kutu(8, 0, 225, 60), 24, 60, .agir, .orta, ara: 60, cek: true, bedel: 100),
    ]
    static let yay: [HareketAd: Hareket] = [
        .hafif1: h("hafif1", .kisa, 7, 2, 12, Kutu(0, 0, 0, 0), 0, 0, .hafif, .orta, ara: 0, mermi: [OkAt(kare: 7, tur: .okB, vx: 2500, hasar: 8, dy: 30)]),
        .hafif2: h("hafif2", .kisa, 6, 2, 12, Kutu(0, 0, 0, 0), 0, 0, .hafif, .orta, ara: 0, mermi: [OkAt(kare: 6, tur: .okB, vx: 2500, hasar: 8, dy: 34)]),
        .hafif3: h("hafif3", .kisa, 9, 2, 17, Kutu(0, 0, 0, 0), 0, 0, .ucuncu, .orta, ara: 0, mermi: [OkAt(kare: 9, tur: .okB, vx: 2600, vy: 180, hasar: 7, dy: 32), OkAt(kare: 9, tur: .okB, vx: 2600, hasar: 7, dy: 30), OkAt(kare: 9, tur: .okB, vx: 2600, vy: -180, hasar: 7, dy: 28)]),
        .agir: h("agir", .uzun, 28, 3, 20, Kutu(0, 0, 0, 0), 0, 0, .agir, .orta, ara: 0, mermi: [OkAt(kare: 28, tur: .okAgir, vx: 3400, hasar: 34, dy: 31)]),
        .agir2: h("agir2", .uzun, 9, 3, 20, Kutu(-6, 0, 40, 44), 10, 14, .ucuncu, .yukari, ilerle: [(2, 24, -760)], ara: 0, itme: 14, mermi: [OkAt(kare: 12, tur: .okB, vx: 2300, vy: -500, hasar: 9, dy: 30), OkAt(kare: 14, tur: .okB, vx: 2300, vy: -650, hasar: 9, dy: 30)], kendiY: (2, 1050)),
        .kaldir: h("kaldir", .kisa, 7, 4, 17, Kutu(-6, 0, 44, 70), 10, 16, .ucuncu, .yukari, firlat: 1380, ara: 28),
        .hava1: h("hava1", .hava, 5, 2, 10, Kutu(0, 0, 0, 0), 0, 0, .hafif, .orta, firlat: 420, ara: 0, mermi: [OkAt(kare: 5, tur: .okB, vx: 2100, vy: -900, hasar: 7, dy: 28)]),
        .hava2: h("hava2", .hava, 5, 2, 10, Kutu(0, 0, 0, 0), 0, 0, .hafif, .orta, firlat: 420, ara: 0, mermi: [OkAt(kare: 5, tur: .okB, vx: 2100, vy: -900, hasar: 7, dy: 28)]),
        .hava3: h("hava3", .hava, 8, 2, 14, Kutu(0, 0, 0, 0), 0, 0, .ucuncu, .orta, firlat: -900, ara: 0, mermi: [OkAt(kare: 8, tur: .okB, vx: 2100, vy: -600, hasar: 7, dy: 28), OkAt(kare: 8, tur: .okB, vx: 1900, vy: -1100, hasar: 7, dy: 28), OkAt(kare: 8, tur: .okB, vx: 1500, vy: -1600, hasar: 7, dy: 28)]),
        .cakma: h("cakma", .kisa, 6, 4, 16, Kutu(-24, -6, 34, 34), 14, 18, .ucuncu, .asagi, firlat: 500, dalis: true, seker: true),
        .kosuv: h("kosuv", .kisa, 6, 3, 15, Kutu(-6, 0, 40, 30), 8, 12, .ucuncu, .asagi, ilerle: [(0, 12, 1100)], ara: 30, mermi: [OkAt(kare: 9, tur: .okB, vx: 2500, hasar: 9, dy: 20)]),
        .infaz: h("infaz", .uzun, 13, 4, 22, Kutu(-20, 0, 90, 56), 60, 0, .sonVurus, .orta, ara: 40),
        .hasat: h("hasat", .uzun, 26, 4, 28, Kutu(-30, 0, 60, 70), 30, 40, .agir, .orta, mermi: [OkAt(kare: 26, tur: .yagmur, vx: 0, hasar: 16, dy: 60)], zirh: true),
        .gecis: h("gecis", .kisa, 6, 3, 15, Kutu(-6, 0, 42, 46), 8, 14, .ucuncu, .orta, ilerle: [(0, 8, -900)], ara: 0, itme: 18, mermi: [OkAt(kare: 6, tur: .okAgir, vx: 3000, hasar: 14, dy: 30)]),
        .yet1: h("yet1", .uzun, 16, 3, 20, Kutu(0, 0, 0, 0), 0, 0, .ucuncu, .yukari, ara: 0, mermi: [OkAt(kare: 16, tur: .yagmur, vx: 0, hasar: 9, dy: 60)], bedel: 100),
        .yet2: h("agir", .uzun, 26, 4, 24, Kutu(0, 0, 0, 0), 0, 0, .agir, .orta, ilerle: [(27, 34, -900)], ara: 0, mermi: [OkAt(kare: 26, tur: .delici, vx: 3900, hasar: 58, dy: 30)], bedel: 200),
    ]
    static let yumruk: [HareketAd: Hareket] = [
        .hafif1: h("hafif1", .kisa, 3, 2, 9, Kutu(-4, 14, 38, 46), 7, 8, .hafif, .orta, ilerle: [(1, 4, 700)], ara: 24),
        .hafif2: h("hafif2", .kisa, 3, 2, 9, Kutu(-4, 12, 38, 48), 7, 8, .hafif, .yukari, ilerle: [(1, 4, 700)], ara: 24),
        .hafif3: h("hafif3", .kisa, 6, 3, 15, Kutu(-6, 4, 44, 60), 15, 24, .ucuncu, .asagi, ilerle: [(3, 7, 900)], ara: 26),
        .agir: h("agir", .uzun, 20, 4, 20, Kutu(-6, 2, 54, 56), 38, 60, .agir, .orta, ilerle: [(16, 22, 1600)], ara: 28, zirh: true),
        .agir2: h("agir2", .uzun, 9, 6, 16, Kutu(-6, 2, 42, 50), 20, 32, .agir, .orta, ilerle: [(4, 14, 1500)], ara: 22, itme: 34),
        .kaldir: h("kaldir", .kisa, 6, 4, 18, Kutu(-8, 6, 38, 84), 12, 18, .ucuncu, .yukari, firlat: 1450, ara: 22, kendiY: (6, 1330)),
        .hava1: h("hava1", .hava, 3, 2, 9, Kutu(-4, 2, 38, 48), 6, 7, .hafif, .orta, firlat: 600, ara: 24),
        .hava2: h("hava2", .hava, 3, 2, 9, Kutu(-4, 2, 38, 52), 6, 7, .hafif, .yukari, firlat: 640, ara: 24),
        .hava3: h("hava3", .hava, 7, 3, 15, Kutu(-8, -14, 42, 56), 15, 20, .ucuncu, .asagi, firlat: -1800, ara: 24),
        .cakma: h("cakma", .kisa, 7, 4, 18, Kutu(-36, -6, 42, 36), 22, 30, .ucuncu, .asagi, firlat: 560, dalis: true),
        .kosuv: h("kosuv", .kisa, 5, 5, 15, Kutu(-6, 4, 42, 48), 13, 18, .ucuncu, .orta, ilerle: [(0, 9, 1400)], ara: 24),
        .infaz: h("infaz", .uzun, 12, 4, 20, Kutu(-20, 0, 70, 60), 60, 0, .sonVurus, .orta, ilerle: [(9, 13, 900)], ara: 28),
        .hasat: h("hasat", .uzun, 24, 6, 28, Kutu(-60, 0, 120, 84), 74, 100, .sonVurus, .orta, firlat: 700, ilerle: [(20, 30, 1500)], ara: 24, itme: 60, zirh: true),
        .gecis: h("gecis", .kisa, 5, 4, 14, Kutu(-6, 4, 46, 52), 14, 22, .ucuncu, .orta, ilerle: [(0, 8, 1500)], ara: 24),
        .yet1: h("yet1", .cok, 8, 48, 18, Kutu(-4, 6, 46, 56), 7, 9, .hafif, .orta, ilerle: [(2, 7, 2100), (8, 50, 200)], ara: 24, itme: 0, tekrar: 6, zirh: true, bedel: 100),
        .yet2: h("yet2", .uzun, 10, 4, 22, Kutu(-6, 0, 44, 56), 26, 40, .agir, .yukari, ilerle: [(2, 9, 1700)], ara: 22, itme: 80, bedel: 100),
    ]
    static let kaynak: [[HareketAd: Hareket]] = [HareketVeri.tirpan, hancer, tokmak, mizrak, zincir, yay, yumruk]
    /// [silah][hareket]: sözlük araması kare başına onlarca kez yapılmasın
    static let tablo: [[Hareket]] = kaynak.map { k in HareketAd.allCases.map { k[$0]! } }
}
