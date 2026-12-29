// Hareketin biçimi, tırpanın hareketleri ve oyuncunun sabitleri. Öteki silahlar: SilahVeri.swift.
enum HareketAd: Int, CaseIterable { case hafif1, hafif2, hafif3, agir, kaldir, hava1, hava2, hava3, cakma, kosuv, infaz, hasat, agir2, gecis, yet1, yet2
    var yetenek: Bool { self == .yet1 || self == .yet2 }
    var hafif: Bool { rawValue <= 2 }
    var hava: Bool { self == .hava1 || self == .hava2 || self == .hava3 }
}
enum VurusYon: Int { case yukari, orta, asagi }

struct Hareket {
    var gorsel: String
    var hazirlik, etkin, toparlanma: Int
    var tut: [Int]                       // her görselin kaç kare durduğu; toplam = hareketin boyu
    var kutu: Kutu                       // sağa bakan, ayak kökenli
    var hasar: Int, denge: Int
    var sinif: VurusSinif
    var yon: VurusYon
    var firlat = 0                       // düşmana yukarı hız (1/256 piksel)
    var ilerle: [(Int, Int, Int)] = []   // (ilk kare, son kare, hız 1/256)
    var havada = false
    var ara = 36                         // düşmana en az bu kadar uzaktan vurur (piksel): temas yeri açıkta kalsın
    // ikinci prototip
    var sira: [Int]? = nil               // görsel sırası (çok vuruşlu hareketlerde döner)
    var tekrar = 0                       // etkin sürede her bu kadar karede yeniden vurur
    var itme: Int? = nil                 // sınıfın itmesi yerine; eksi = kendine çeker
    var zirh = false                     // hazırlıkta ve etkinken vurulunca bozulmaz
    var gecer = false                    // düşmanın içinden geçer
    var kendiY: (Int, Int)? = nil        // (kare, oyuncunun yukarı hızı)
    var mermi: [OkAt] = []
    var dalis = false                    // yere çakan hareket (çakma, meteor)
    var seker = false                    // çakarken düşmana değince yukarı seker
    var cek = false                      // vurduğunu önüne çeker, ağırsa kendini ona çeker
    var iz: String? = nil                // silah izi (yoksa görselin adı)
    var bedel = 0                        // Ruh (100 = bir göz)
    var boy: Int { hazirlik + etkin + toparlanma }
    var emir = false                     // fener: kutusuz jest, hayalete emir
}
/// Oyuncunun attığı şey: kare, tür, hız
struct OkAt { var kare: Int, tur: Mermi.Tur, vx: Int, vy = 0, hasar: Int, dy = 28 }

enum HareketVeri {
    /// 1 HV = tırpanın 1. hafif vuruşu
    static let HV = 10
    static let tirpan: [HareketAd: Hareket] = [
        .hafif1: Hareket(gorsel: "hafif1", hazirlik: 5, etkin: 3, toparlanma: 11, tut: [2, 3, 3, 4, 3, 4], kutu: Kutu(-6, 2, 52, 62), hasar: 10, denge: 9, sinif: .hafif, yon: .orta, ilerle: [(3, 6, 420)]),
        .hafif2: Hareket(gorsel: "hafif2", hazirlik: 5, etkin: 3, toparlanma: 12, tut: [2, 3, 3, 5, 3, 4], kutu: Kutu(0, 2, 53, 64), hasar: 11, denge: 10, sinif: .hafif, yon: .yukari, ilerle: [(3, 6, 420)]),
        .hafif3: Hareket(gorsel: "hafif3", hazirlik: 8, etkin: 4, toparlanma: 20, tut: [2, 4, 2, 4, 5, 5, 5, 5], kutu: Kutu(-12, 0, 69, 66), hasar: 18, denge: 22, sinif: .ucuncu, yon: .asagi, ilerle: [(6, 10, 700)], ara: 48),
        .agir: Hareket(gorsel: "agir", hazirlik: 22, etkin: 4, toparlanma: 24, tut: [5, 12, 2, 3, 4, 7, 6, 5, 6], kutu: Kutu(-10, 0, 78, 78), hasar: 32, denge: 45, sinif: .agir, yon: .asagi, ilerle: [(19, 24, 900)], ara: 52),
        .kaldir: Hareket(gorsel: "kaldir", hazirlik: 8, etkin: 4, toparlanma: 18, tut: [3, 5, 4, 6, 6, 6], kutu: Kutu(-4, 0, 52, 82), hasar: 12, denge: 14, sinif: .ucuncu, yon: .yukari, firlat: 1330, ilerle: [(6, 9, 300)]),
        .hava1: Hareket(gorsel: "hava1", hazirlik: 4, etkin: 3, toparlanma: 11, tut: [4, 3, 6, 5], kutu: Kutu(-8, -4, 50, 64), hasar: 8, denge: 7, sinif: .hafif, yon: .orta, firlat: 620, havada: true),
        .hava2: Hareket(gorsel: "hava2", hazirlik: 4, etkin: 3, toparlanma: 11, tut: [4, 3, 6, 5], kutu: Kutu(-4, -4, 50, 66), hasar: 8, denge: 7, sinif: .hafif, yon: .yukari, firlat: 680, havada: true),
        .hava3: Hareket(gorsel: "hava3", hazirlik: 7, etkin: 4, toparlanma: 15, tut: [4, 3, 4, 8, 7], kutu: Kutu(-10, -14, 57, 66), hasar: 14, denge: 16, sinif: .ucuncu, yon: .asagi, firlat: -1500, havada: true),
        // çakma: etkin süre yere değince başlar (Oyuncu.cakmaDus)
        .cakma: Hareket(gorsel: "cakma", hazirlik: 7, etkin: 4, toparlanma: 20, tut: [3, 4, 4, 0, 4, 8, 8], kutu: Kutu(-34, -6, 50, 34), hasar: 20, denge: 26, sinif: .ucuncu, yon: .asagi, firlat: 520, dalis: true),
        .kosuv: Hareket(gorsel: "kosuv", hazirlik: 5, etkin: 5, toparlanma: 16, tut: [2, 3, 5, 5, 5, 6], kutu: Kutu(-8, 0, 58, 42), hasar: 13, denge: 14, sinif: .ucuncu, yon: .orta, ilerle: [(0, 5, 1000), (6, 12, 620)], ara: 44),
        .infaz: Hareket(gorsel: "infaz", hazirlik: 12, etkin: 4, toparlanma: 20, tut: [3, 6, 3, 4, 8, 6, 6], kutu: Kutu(-20, 0, 89, 56), hasar: 60, denge: 0, sinif: .sonVurus, yon: .orta, ilerle: [(9, 13, 1100)], ara: 54),
        .hasat: Hareket(gorsel: "hasat", hazirlik: 24, etkin: 5, toparlanma: 28, tut: [6, 6, 6, 6, 5, 9, 10, 9], kutu: Kutu(-100, 0, 112, 76), hasar: 55, denge: 60, sinif: .sonVurus, yon: .orta, firlat: 900, ilerle: [(22, 27, 700)]),
        // zincir ağırı: olduğu yerde tam dönüş, etrafını temizler
        .agir2: SilahVeri.h("agir2", .uzun, 11, 4, 20, Kutu(-58, 2, 64, 54), 23, 30, .ucuncu, .orta, ilerle: [(7, 13, 640)], ara: 46, itme: 20),
        .gecis: SilahVeri.h("gecis", .kisa, 6, 4, 17, Kutu(-12, 0, 68, 62), 16, 20, .ucuncu, .asagi, ilerle: [(0, 8, 1150)], ara: 46),
        // HİLAL: ruhtan bir ay biçimi uçar, önüne geleni deler
        .yet1: SilahVeri.h("yet1", .uzun, 14, 4, 22, Kutu(-6, 2, 60, 64), 18, 20, .ucuncu, .orta, ara: 40, mermi: [OkAt(kare: 14, tur: .hilal, vx: 1750, hasar: 26, dy: 30)], bedel: 100),
        // RUH ÇARKI: tırpan döne döne gider, gelir; giderken de dönerken de keser
        .yet2: SilahVeri.h("yet2", .uzun, 12, 4, 20, Kutu(-6, 2, 50, 60), 12, 14, .ucuncu, .orta, ara: 40, mermi: [OkAt(kare: 12, tur: .cark, vx: 1650, hasar: 11, dy: 26)], bedel: 200),
    ]
}

enum OyuncuVeri {
    static let can = 100
    static let kosu = 610, ivme = 130, fren = 170, havaIvme = 70       // 1/256 piksel/kare
    static let ziplama = 1560, cekim = 78, cekimBirak = 170, enHizliDusus = 1900
    static let koseHakki = 6, saklama = 9
    static let kacinKare = 24, kacinHiz = 1180, dokunulmazBas = 3, dokunulmazSon = 14, kacinHak = 2, kacinDolum = 50
    static let kilPayiSon = 9                      // kaçınma yaşı 3…9: son 7 karede kaçmış demektir (3 kare dokunma payı içinde)
    static let karsilaBosToparlanma = 9
    static let siperKesme = 70, siperDenge = 100, siperKirilma = 45
    static let critYuzde = 175, parlamaPenceresi = 8, parlamaBasla = 3
    static let agirEsik = 10, agirEnGec = 52       // 10 kare basılı = ağıra döner; dolunca parlar, bırakınca 4 kare sonra iner
    static let yarali = 20, dokunulmazYara = 42
    static let ruhEnCok = 500                      // 100 = bir Ruh
    static let iksir = 3, iksirCan = 45, iksirKare = 34, iksirAn = 20
    static let nisanMenzil = 78, nisanAdim = 14, geriAdim = 16
    static let govde = Kutu(-7, 0, 7, 44)
    static let havaAsili = 330                     // havada isabette oyuncuya verilen yukarı hız
    // ikinci prototip
    static let duvarKayma = 330, duvarZipla = 1500, duvarItis = 820        // duvarda kayma, duvardan sıçrama
    static let ciftZipla = 1420
    static let gecisBekle = 75                     // geçiş vuruşları arası (kare)
    static let karsilikSure = 45                   // karşılamadan sonra karşılık penceresi
    static let dikenHasar = 18, dususHasar = 16
}
