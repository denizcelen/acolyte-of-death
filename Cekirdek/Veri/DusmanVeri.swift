// Düşman tablosu (docs/DUSMANLAR.md). Can HV cinsinden, süreler kare. Öteki türler: YeniDusmanVeri.swift, bölgeye özgüler: BolgeDusmanVeri.swift, boss'lar: BossVeri.swift. İmza hareketlerin sayıları: ImzaVeri.swift.
enum DusmanTur: Int, CaseIterable { case kukla, ayaklanan, kalkanli, okcu
    case tazi, kazmaci, agitci                                    // mezarlık
    case korKafa, ors, zincirci, yigin, yigincik                  // ocak
    case rahip, buzSov, zipkinci, canTas                          // manastır
    case karga, cellat, avci                                      // uçurum
    case muhafiz, duellocu, buyucu, cirak                         // saray
    case usak, korukcu, madenci, nobetci, dipteki, ipteki, yildirimci, sancaktar, yansima, soytari      // yalnız kendi bölümünde (2…11)
    case yalan, suskun                                            // isteğe bağlı iki alanın yerlileri (22, 23)
    case bekci, kont, orsAbi, orsKardes, ana, zangoc, basrahip, golge, atli, eskiCirak, kral, ayna, tacsiz      // boss
}
enum Agirlik: Int { case hafif, orta, agir }
enum Malzeme: String { case kemik, et, zirh, tas, ahsap }
/// ◆ karşıla · ✖ kaç · ▼ zıpla · ◯ hazırlığını boz · ⛓ tutar, silah değiştirmek kurtarır
enum Isaret: String, CaseIterable { case karsila, kac, zipla, boz, tut }

struct MermiAt { var kare: Int, tur: Mermi.Tur, adet = 1, yayil = 0, dy = 30 }
struct DusmanSaldiri {
    var gorsel: String
    var hazirlik, etkin, toparlanma: Int
    var tut: [Int]
    var sira: [Int]? = nil                 // görsel sırası (yoksa 0,1,2…)
    var ek: [Int] = []                     // ek vuruşların ilk kareleri
    var isaret: Isaret
    var menzil: ClosedRange<Int>          // başlatma uzaklığı (piksel)
    var kutu: Kutu
    var hasar: Int
    var agir = false
    var ilerle: [(Int, Int, Int)] = []
    var mermi: Mermi.Tur? = nil
    var agirlik = 100                     // seçilme payı
    var bekleme = 14
    // ikinci prototip
    var mermiler: [MermiAt] = []
    var sicra: Int? = nil                 // bu karede oyuncunun üstüne sıçrar, hazırlık bitince iner
    var isinla: (Int, Int)? = nil         // (kaybolma, belirme): oyuncunun arkasında çıkar
    var dalis: (Int, Int, Int)? = nil     // uçan: (ilk, son, hız) oyuncuya doğru
    var yerDalgasi = false                // temasta iki yana ▼ dalga
    var sonIsaret: Isaret? = nil          // serinin son vuruşu başka işaret taşır
    var evre: ClosedRange<Int> = 1...9    // boss'un hangi evrelerinde
    var zincir: Int? = nil                // hemen ardından gelen saldırı
    var zirhli = false                    // hazırlıkta sendelemez
    var yMenzil = 56                      // dikey fark sınırı
    var ozel: OzelEtki? = nil
    var boz = 30                          // ◯: hazırlıkta bu kadar denge hasarı yiyince kırılır
    var tutSure = 46                      // ⛓: tuttuğu süre
    // boss kuralları (BossKuralVeri.swift)
    var kosul = Kosul.yok                 // ne zaman seçilebilir
    var ardil: String? = nil              // boşa gitse de hemen ardından gelen hareket (görsel adı)
    var on: String? = nil                 // görsel öneki satırınkinden başkaysa (Ayna'nın anıları, yaya atlı, Eski Çırak'ın elindeki silah)
    var silah: SilahAd? = nil, hareket = HareketAd.hafif1      // oyuncunun bu silahı ve hareketiyle vurur (Eski Çırak)
    var boy: Int { hazirlik + etkin + toparlanma }
    var temaslar: [Int] { [hazirlik] + ek }
    /// Yaşına göre görselin adı; satır: saldırının sahibi
    func kareAdi(_ v: DusmanSatir, _ k: Int) -> String { var t = 0, i = tut.count - 1; for (n, s) in tut.enumerated() { t += s; if k < t { i = n; break } }; return "\(on ?? v.gorsel)_\(gorsel)_\(sira?[i] ?? i)" }
    func kareler(_ v: DusmanSatir) -> [String] { Set(sira ?? Array(tut.indices)).sorted().map { "\(on ?? v.gorsel)_\(gorsel)_\($0)" } }
    var sonTemas: Int { ek.last ?? hazirlik }
    func etkinMi(_ k: Int) -> Bool { if k >= hazirlik && k < hazirlik + etkin { return true }; for f in ek where k >= f && k < f + etkin { return true }; return false }
    /// Bu karedeki vuruşun işareti
    func isaretAl(_ k: Int) -> Isaret { if let i = sonIsaret, k >= sonTemas - 18, !ek.isEmpty { return i }; return isaret }
}
/// Saldırının kural değiştiren yanı
enum OzelEtki { case cek, koru, cagir, bekle, yavaslat
    case ulu, cukur, dirilt, orsAt, sapla, zirhla                              // imzalar (Dovus/Imza.swift)
    case kanIc, ufle, dus, salla, cubuk, simsek, sancak, bicakAt, sus          // bölgeye özgü türler (Dovus/Bolgesel.swift)
}
struct DusmanSatir {
    var ad: String, gorsel: String
    var canHV: Int
    var sinif: Agirlik
    var malzeme: Malzeme
    var hiz: Int
    var govde: Kutu
    var uzak = false                      // uzak jetonu kullanır
    var onuKapali = false
    var mesafe: ClosedRange<Int>          // jetonsuzken dolandığı aralık
    var tehdit: Int
    var saldirilar: [DusmanSaldiri]
    // ikinci prototip
    var ucan = 0                          // zeminden yükseklik (piksel); 0 = yürür
    var kul = 0                           // bıraktığı kül (0: tehdit × 9)
    var kabuk = 0                         // dengesi kırılana dek hasarın yüzde kaçı kesilir
    var evreler: [Int] = []               // boss: canın yüzde kaçında evre değişir
    var dengeEnCok = 100
    var guc = 100                         // boss: sahnesindeki bütün vuruşların gücü (yüzde)
    var bolun: (DusmanTur, Int)? = nil    // ölünce bölünür
    var patlar = false                    // ölünce patlar
    var boss: Bool { !evreler.isEmpty }
}
enum DusmanVeri {
    static let sersemlik = 90, dengeBosalma = 120, infazMenzil = 46
    static let tutSersem = 46, tutDenge = 50, tutRuh = 50      // ⛓ silah değiştirilip koparılınca tutanın sendelemesi, yediği denge, kazanılan Ruh
    static let koruSay = 3, koruma = 4, koruCan = 25           // ◯ dolunca ağıtçının koruduğu dost sayısı, kalkanın gücü, verdiği can yüzdesi
    static let havadaKisalma = 12         // yüzde, her ek vuruşta
    static let kararli = 14               // hafif sınıf: hazırlığın son karelerinde hafif vuruş kesmez
    static let kalkanAcik = 56, uyumEsik = 4
    static let dizi: [DusmanSatir] = DusmanTur.allCases.map { tablo[$0] ?? YeniDusman.tablo[$0] ?? BolgeDusman.tablo[$0] ?? BossVeri.tablo[$0]! }
    static let bossDenge = 14             // karşılamanın boss dengesine katkısı (yüzde)
    static let bossSersem = 130           // dengesi kırılan boss kaç kare açık kalır
    static let tablo: [DusmanTur: DusmanSatir] = [
        .kukla: DusmanSatir(ad: "KUKLA", gorsel: "kukla", canHV: 9999, sinif: .orta, malzeme: .ahsap, hiz: 0, govde: Kutu(-9, 0, 9, 46), mesafe: 0...0, tehdit: 0, saldirilar: []),
        .ayaklanan: DusmanSatir(ad: "AYAKLANAN", gorsel: "ayaklanan", canHV: 8, sinif: .hafif, malzeme: .et, hiz: 250, govde: Kutu(-9, 0, 9, 40), mesafe: 58...96, tehdit: 1, saldirilar: [
            DusmanSaldiri(gorsel: "pence", hazirlik: 28, etkin: 4, toparlanma: 32, tut: [8, 14, 6, 4, 14, 18], isaret: .karsila, menzil: 0...40, kutu: Kutu(0, 0, 38, 42), hasar: 15, ilerle: [(26, 30, 520)]),
            DusmanSaldiri(gorsel: "atilma", hazirlik: 34, etkin: 12, toparlanma: 36, tut: [10, 16, 8, 12, 18, 18], isaret: .karsila, menzil: 56...104, kutu: Kutu(-4, 4, 32, 38), hasar: 15, ilerle: [(34, 45, 1450)], agirlik: 70),
            // çift pençe: ilkini kaçıran ikincisini yer
            DusmanSaldiri(gorsel: "pence", hazirlik: 30, etkin: 4, toparlanma: 56, tut: [10, 14, 6, 4, 6, 12, 4, 14, 20], sira: [0, 1, 2, 3, 4, 2, 3, 4, 5], ek: [52], isaret: .karsila, menzil: 0...44, kutu: Kutu(0, 0, 38, 42), hasar: 15, ilerle: [(28, 32, 620), (48, 54, 760)], agirlik: 60),
            // imza: yere serilince kalkmadan bacağına tutunur (Imza.swift başlatır)
            DusmanSaldiri(gorsel: "tutun", hazirlik: 36, etkin: 6, toparlanma: 40, tut: [12, 16, 8, 6, 20, 20], isaret: .tut, menzil: 0...104, kutu: Kutu(2, 0, 34, 14), hasar: 9, ilerle: [(10, 40, 640)], kosul: .kural),
        ]),
        .kalkanli: DusmanSatir(ad: "KALKANLI", gorsel: "kalkanli", canHV: 11, sinif: .orta, malzeme: .zirh, hiz: 190, govde: Kutu(-10, 0, 10, 46), onuKapali: true, mesafe: 50...84, tehdit: 2, saldirilar: [
            DusmanSaldiri(gorsel: "itme", hazirlik: 30, etkin: 5, toparlanma: 34, tut: [8, 16, 6, 5, 16, 18], isaret: .karsila, menzil: 0...44, kutu: Kutu(0, 0, 38, 44), hasar: 13, ilerle: [(28, 34, 900)]),
            DusmanSaldiri(gorsel: "kilic", hazirlik: 32, etkin: 4, toparlanma: 38, tut: [8, 18, 6, 4, 18, 20], isaret: .karsila, menzil: 0...52, kutu: Kutu(0, 0, 52, 52), hasar: 18, ilerle: [(29, 34, 700)]),
            // kalkan çakması: karşılanmaz, kaçılır
            DusmanSaldiri(gorsel: "cakma", hazirlik: 46, etkin: 5, toparlanma: 44, tut: [12, 26, 8, 5, 22, 22], isaret: .kac, menzil: 0...56, kutu: Kutu(-6, 0, 50, 56), hasar: 28, agir: true, ilerle: [(42, 47, 950)], agirlik: 55),
        ]),
        .okcu: DusmanSatir(ad: "KEMİK OKÇU", gorsel: "okcu", canHV: 5, sinif: .hafif, malzeme: .kemik, hiz: 230, govde: Kutu(-8, 0, 8, 50), uzak: true, mesafe: 120...190, tehdit: 2, saldirilar: [
            DusmanSaldiri(gorsel: "duz", hazirlik: 36, etkin: 2, toparlanma: 34, tut: [10, 18, 8, 6, 12, 18], isaret: .karsila, menzil: 70...260, kutu: Kutu(0, 0, 0, 0), hasar: 14, mermi: .ok, bekleme: 40),
            DusmanSaldiri(gorsel: "yay", hazirlik: 44, etkin: 2, toparlanma: 36, tut: [12, 22, 10, 6, 14, 18], isaret: .zipla, menzil: 90...260, kutu: Kutu(0, 0, 0, 0), hasar: 14, mermi: .yerOku, agirlik: 45, bekleme: 50),
            // imza: göğe atar, gölgeler yerde belirir; düşene düşman da yakalanır
            DusmanSaldiri(gorsel: "yay", hazirlik: 48, etkin: 2, toparlanma: 44, tut: [12, 24, 12, 6, 18, 22], isaret: .kac, menzil: 60...300, kutu: Kutu(0, 0, 0, 0), hasar: 12, agirlik: 70, bekleme: 60, mermiler: [MermiAt(kare: 48, tur: .gokOku, adet: ImzaVeri.yagmurSay, yayil: ImzaVeri.yagmurAra)], kosul: .imza),
        ]),
    ]
}
/// Uçan, süzülen, yerden çıkan her şey. Düşmanın ve oyuncunun mermileri aynı listede yaşar.
struct Mermi {
    enum Tur: Int, CaseIterable { case ok, yerOku
        case ruhTopu, alev, kor, kanMizragi, buz, dalga, halka, zipkin, tas, simsek, bicak, mum      // düşman
        case gokOku, ors, kapan, karaHilal, yildirim, soyBicak                                     // imzalar ve bölgeye özgü türler
        case okB, okAgir, delici, hilal, cark, yarik, kazik, yagmur, cinlama, geriBicak           // oyuncu
    }
    var tur: Tur
    var x, y, vx, vy: Int
    var yon: Int
    var hasar: Int
    var bizim = false          // oyuncunun ya da karşılanıp geri dönen
    var omur = 240
    var sahip: Int
    var kare = 0, bekle = 0, crit = false, no = 0, sarsinti = false      // sarsinti: ağır düşmanın yere vuruşundan koşan dalga
    var vurulan: [Int] = []
    var ad = HareketAd.hafif1, silah = SilahAd.tirpan, yuzde = 100, firlat = 0, dolu = true, karsilik = false, havadan = false, alan = false      // alan: silah kuralını yeniden işletmez
    var ozel: OzelEtki? = nil
    static let hiz = 1150, geriHiz = 1900, geriHasar = 45
    /// Yay atışı: nişan yere işaretlenir, ok yerden fışkıran dalga olur; zıplanır ya da kaçılır.
    static let yerGenis = 26, yerYuksek = 14, yerGecikme = 26, yerEtkin = 6
    var v: MermiSatir { MermiSatir.dizi[tur.rawValue] }
}
struct MermiSatir {
    var gorsel: String, kareSay = 1, kareSure = 5
    var kutu: Kutu
    var hiz = 0, cekim = 0, omur = 240
    var isaret = Isaret.karsila
    var gudum = 0              // oyuncuya doğru dönüş (hız birimi/kare)
    var bekle = 0              // belirip bekleme: önce iz, sonra vuruş
    var etkin = 0              // yerden çıkanlar: bekledikten sonra kaç kare vurur (0 = uçar)
    var yerde = false          // zemini izler
    var deler = false, donmez = false      // karşılanınca geri dönmez
    var iz = false             // yerde işaret çizer
    var herkese = false        // düşmana da değer: üstüne çekilebilir
    var sinif = VurusSinif.ucuncu, denge = 12
    static let dizi: [MermiSatir] = Mermi.Tur.allCases.map { tablo[$0]! }
    static let tablo: [Mermi.Tur: MermiSatir] = [
        .ok: .init(gorsel: "ok", kutu: Kutu(-9, -3, 11, 3), hiz: Mermi.hiz),
        .yerOku: .init(gorsel: "ok", kutu: Kutu(-26, 0, 26, 14), isaret: .zipla),
        .ruhTopu: .init(gorsel: "ruhtopu", kareSay: 4, kutu: Kutu(-7, -7, 7, 7), hiz: 520, omur: 260, gudum: 9),
        .alev: .init(gorsel: "alev", kareSay: 4, kutu: Kutu(-6, -6, 6, 6), hiz: 620, cekim: 34, omur: 300, isaret: .kac, donmez: true),
        .kor: .init(gorsel: "korsutun", kareSay: 4, kareSure: 3, kutu: Kutu(-12, 0, 12, 58), omur: 60, isaret: .kac, bekle: 40, etkin: 18, yerde: true, donmez: true, iz: true),
        .kanMizragi: .init(gorsel: "kanmizragi", kareSay: 4, kareSure: 3, kutu: Kutu(-12, 0, 12, 40), omur: 60, isaret: .zipla, bekle: 40, etkin: 10, yerde: true, donmez: true, iz: true),
        .buz: .init(gorsel: "buzdiken", kutu: Kutu(-6, -10, 6, 12), hiz: 0, cekim: 60, omur: 200, isaret: .kac, bekle: 34, donmez: true, iz: true),
        .dalga: .init(gorsel: "yerdalga", kareSay: 4, kareSure: 4, kutu: Kutu(-12, 0, 12, 17), hiz: 820, omur: 110, isaret: .zipla, yerde: true, deler: true, donmez: true),
        .halka: .init(gorsel: "canhalka", kareSay: 2, kareSure: 4, kutu: Kutu(-9, 0, 9, 20), hiz: 760, omur: 150, isaret: .zipla, yerde: true, deler: true, donmez: true),
        .zipkin: .init(gorsel: "zipkin", kutu: Kutu(-16, -3, 18, 3), hiz: 1900, omur: 160),
        .tas: .init(gorsel: "tasatis", kareSay: 4, kutu: Kutu(-6, -6, 6, 6), hiz: 560, cekim: 40, omur: 220),
        .simsek: .init(gorsel: "simsek", kareSay: 3, kareSure: 2, kutu: Kutu(-11, 0, 11, 200), omur: 60, isaret: .kac, bekle: 46, etkin: 8, yerde: true, donmez: true, iz: true),
        .bicak: .init(gorsel: "bicak", kutu: Kutu(-5, -12, 5, 12), hiz: 0, cekim: 90, omur: 200, isaret: .karsila, bekle: 40, iz: true),
        .mum: .init(gorsel: "mumalev", kareSay: 4, kutu: Kutu(-9, -9, 9, 9), hiz: 900, cekim: 30, omur: 240, isaret: .karsila),
        .gokOku: .init(gorsel: "okyagan", kutu: Kutu(-9, -12, 9, 12), hiz: 0, cekim: 110, omur: 170, isaret: .kac, bekle: 46, donmez: true, iz: true, herkese: true),
        .ors: .init(gorsel: "orsucan", kareSay: 4, kareSure: 4, kutu: Kutu(-11, -9, 11, 9), hiz: 640, cekim: 52, omur: 200, isaret: .kac, donmez: true, herkese: true),
        .kapan: .init(gorsel: "kapan", kareSay: 1, kutu: Kutu(0, 0, 0, 0), hiz: 560, cekim: 46, omur: 200, isaret: .kac, donmez: true),
        .karaHilal: .init(gorsel: "karahilal", kareSay: 3, kareSure: 3, kutu: Kutu(-10, -22, 14, 22), hiz: 900, omur: 70),
        .yildirim: .init(gorsel: "simsek", kareSay: 3, kareSure: 2, kutu: Kutu(-36, 0, 36, 190), omur: 70, isaret: .kac, bekle: 52, etkin: 8, yerde: true, donmez: true, iz: true, herkese: true),
        .soyBicak: .init(gorsel: "soybicak", kareSay: 4, kareSure: 3, kutu: Kutu(-8, -5, 8, 5), hiz: 900, omur: 160),
        .okB: .init(gorsel: "okb", kutu: Kutu(-10, -4, 11, 4), omur: 70, sinif: .hafif, denge: 7),
        .okAgir: .init(gorsel: "okagir", kutu: Kutu(-16, -5, 18, 5), omur: 80, deler: true, sinif: .agir, denge: 40),
        .delici: .init(gorsel: "delici", kareSay: 2, kareSure: 3, kutu: Kutu(-24, -9, 26, 9), omur: 90, deler: true, sinif: .agir, denge: 60),
        .hilal: .init(gorsel: "hilal", kareSay: 3, kareSure: 3, kutu: Kutu(-12, -26, 16, 26), omur: 34, deler: true, sinif: .ucuncu, denge: 24),
        .cark: .init(gorsel: "cark", kareSay: 4, kareSure: 2, kutu: Kutu(-22, -22, 22, 22), omur: 64, deler: true, sinif: .hafif, denge: 9),
        .yarik: .init(gorsel: "yarik", kareSay: 4, kareSure: 3, kutu: Kutu(-14, -4, 14, 34), omur: 26, yerde: true, deler: true, sinif: .ucuncu, denge: 26),
        .kazik: .init(gorsel: "kazik", kareSay: 4, kareSure: 4, kutu: Kutu(-14, 0, 14, 62), omur: 100, bekle: 4, etkin: 90, yerde: true, deler: true, sinif: .ucuncu, denge: 26),      // bir buçuk saniye durur
        .cinlama: .init(gorsel: "cinlama", kareSay: 3, kareSure: 3, kutu: Kutu(-10, -24, 14, 24), omur: 26, deler: true, sinif: .ucuncu, denge: 12),
        .geriBicak: .init(gorsel: "soybicak", kareSay: 4, kareSure: 2, kutu: Kutu(-10, -7, 12, 7), omur: 60, sinif: .ucuncu, denge: 30),
        .yagmur: .init(gorsel: "okyagan", kutu: Kutu(-7, -12, 7, 12), cekim: 0, omur: 60, sinif: .hafif, denge: 7),
    ]
}
/// Karşılaşma dizileri. Stage 1: his odası ve dövüş turları.
enum Sahneler {
    /// Tur -> dalgalar -> (tür, oda içindeki x)
    static let turlar: [[[(DusmanTur, Int)]]] = [
        [[(.ayaklanan, 430)], [(.ayaklanan, 480), (.ayaklanan, 90)]],
        [[(.kalkanli, 440)], [(.kalkanli, 480), (.ayaklanan, 90)]],
        [[(.okcu, 540), (.ayaklanan, 420)], [(.okcu, 560), (.ayaklanan, 430), (.ayaklanan, 90)]],
        [[(.kalkanli, 440), (.ayaklanan, 520)], [(.ayaklanan, 90), (.ayaklanan, 500), (.kalkanli, 560)], [(.kalkanli, 90), (.ayaklanan, 540), (.kalkanli, 500)]],
        [[(.kalkanli, 430), (.okcu, 560)], [(.okcu, 60), (.kalkanli, 480), (.ayaklanan, 540)], [(.okcu, 560), (.okcu, 60), (.kalkanli, 430), (.ayaklanan, 520)]],
        [[(.kalkanli, 420), (.okcu, 560), (.ayaklanan, 90)], [(.kalkanli, 90), (.kalkanli, 520), (.okcu, 570)], [(.okcu, 60), (.kalkanli, 520), (.ayaklanan, 90), (.ayaklanan, 480)]],
    ]
    static let kamKayma = 24
    /// Bölüm ve arena kenarında kameranın dışarı taşması: sağda düğmeler, solda çubuk; çentikli telefonda düğmeler içeri kaydığı kadar artar. Bölüm resminin payı (arac/bolum.py PAY) bundan geniş olmalı
    static var kamSol: Int { 34 + min(KENAR, 30) }
    static var kamSag: Int { 96 + min(KENAR, 40) }
    static let odaGenislik = 640, oyuncuX = 250, kuklaX = 340
}
