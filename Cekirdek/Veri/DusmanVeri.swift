// Düşman tablosu (docs/DUSMANLAR.md). Can HV cinsinden, süreler kare.
enum DusmanTur: Int, CaseIterable { case kukla, ayaklanan, kalkanli, okcu }
enum Agirlik: Int { case hafif, orta, agir }
enum Malzeme: String { case kemik, et, zirh, tas, ahsap }
enum Isaret: String { case karsila, kac, zipla }

struct DusmanSaldiri {
    var gorsel: String
    var hazirlik, etkin, toparlanma: Int
    var tut: [Int]
    var sira: [Int]? = nil                 // görsel sırası (yoksa 0,1,2…)
    var ikinci: Int? = nil                 // ikinci vuruşun ilk karesi
    var isaret: Isaret
    var menzil: ClosedRange<Int>          // başlatma uzaklığı (piksel)
    var kutu: Kutu
    var hasar: Int
    var agir = false
    var ilerle: [(Int, Int, Int)] = []
    var mermi: Mermi.Tur? = nil
    var agirlik = 100                     // seçilme payı
    var bekleme = 14
    var boy: Int { hazirlik + etkin + toparlanma }
    func etkinMi(_ k: Int) -> Bool { k >= hazirlik && k < hazirlik + etkin || (ikinci.map { k >= $0 && k < $0 + etkin } ?? false) }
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
}
enum DusmanVeri {
    static let sersemlik = 90, dengeBosalma = 120, infazMenzil = 46
    static let havadaKisalma = 12         // yüzde, her ek vuruşta
    static let kararli = 14               // hafif sınıf: hazırlığın son karelerinde hafif vuruş kesmez
    static let kalkanAcik = 56, uyumEsik = 4
    static let tablo: [DusmanTur: DusmanSatir] = [
        .kukla: DusmanSatir(ad: "KUKLA", gorsel: "kukla", canHV: 9999, sinif: .orta, malzeme: .ahsap, hiz: 0, govde: Kutu(-9, 0, 9, 46), mesafe: 0...0, tehdit: 0, saldirilar: []),
        .ayaklanan: DusmanSatir(ad: "AYAKLANAN", gorsel: "ayaklanan", canHV: 8, sinif: .hafif, malzeme: .et, hiz: 250, govde: Kutu(-9, 0, 9, 40), mesafe: 58...96, tehdit: 1, saldirilar: [
            DusmanSaldiri(gorsel: "pence", hazirlik: 28, etkin: 4, toparlanma: 32, tut: [8, 14, 6, 4, 14, 18], isaret: .karsila, menzil: 0...40, kutu: Kutu(0, 0, 38, 42), hasar: 15, ilerle: [(26, 30, 520)]),
            DusmanSaldiri(gorsel: "atilma", hazirlik: 34, etkin: 12, toparlanma: 36, tut: [10, 16, 8, 12, 18, 18], isaret: .karsila, menzil: 56...104, kutu: Kutu(-4, 4, 32, 38), hasar: 15, ilerle: [(34, 45, 1450)], agirlik: 70),
            // çift pençe: ilkini kaçıran ikincisini yer
            DusmanSaldiri(gorsel: "pence", hazirlik: 30, etkin: 4, toparlanma: 56, tut: [10, 14, 6, 4, 6, 12, 4, 14, 20], sira: [0, 1, 2, 3, 4, 2, 3, 4, 5], ikinci: 52, isaret: .karsila, menzil: 0...44, kutu: Kutu(0, 0, 38, 42), hasar: 15, ilerle: [(28, 32, 620), (48, 54, 760)], agirlik: 60),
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
        ]),
    ]
}
struct Mermi {
    enum Tur { case ok, yerOku }
    var tur: Tur
    var x, y, vx, vy: Int
    var yon: Int
    var hasar: Int
    var bizim = false          // karşılandı, geri dönüyor
    var omur = 240
    var sahip: Int
    static let hiz = 1150, geriHiz = 1900, geriHasar = 45
    /// Yay atışı: nişan yere işaretlenir, ok yerden fışkıran dalga olur; zıplanır ya da kaçılır.
    static let yerGenis = 26, yerYuksek = 14, yerGecikme = 26, yerEtkin = 6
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
    static let kamKayma = 24, kamSol = 34, kamSag = 96
    static let odaGenislik = 640, oyuncuX = 250, kuklaX = 340
}
