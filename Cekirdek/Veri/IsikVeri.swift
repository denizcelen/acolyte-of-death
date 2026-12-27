// Işık ve hava ayarı: bölge başına ne kadar huzme, kenar ışığı, yansıma, parçacık. Çizimi Cekirdek/Arayuz/IsikCiz.swift.
/// Havada süzülen: yağmur ve kar eğik düşer, kor yükselir, toz ışığın yakınında görünür
enum HavaTur { case toz, kul, kor, kar, damla, yagmur, yaprak }
struct IsikHavasi {
    var huzme: UInt32, huzmeGuc: Int      // tavandan ya da gökten inen ışık demeti
    var gok: UInt32, gokGuc: Int          // ayın ya da ufkun arkasından siluetleri açan hale
    var kenar: UInt32, kenarGuc: Int      // üstü açık zeminin gökten aldığı kenar ışığı
    var golge: UInt32, golgeGuc: Int      // vinyetin rengi: gölgeler bölgenin soğuk tonuna çekilir
    var yansi: Int                        // zeminin parlaklığı: ışıkların aşağı uzayan yansıması
    var hava: HavaTur, adet: Int, havaRenk: UInt32
    static let hepsi: [String: IsikHavasi] = [
        "mezarlik": IsikHavasi(huzme: 0xa8a8ff, huzmeGuc: 34, gok: 0xa098f0, gokGuc: 24, kenar: 0xb0b0ff, kenarGuc: 44, golge: 0x05040f, golgeGuc: 82, yansi: 26, hava: .kul, adet: 34, havaRenk: 0xb8b0e8),
        "mahzen": IsikHavasi(huzme: 0xff9c78, huzmeGuc: 30, gok: 0xff8060, gokGuc: 0, kenar: 0, kenarGuc: 0, golge: 0x0a0410, golgeGuc: 88, yansi: 30, hava: .toz, adet: 40, havaRenk: 0xffd0a0),
        "ocak": IsikHavasi(huzme: 0xff8840, huzmeGuc: 28, gok: 0xff7030, gokGuc: 34, kenar: 0xff9048, kenarGuc: 0, golge: 0x0c0508, golgeGuc: 88, yansi: 16, hava: .kor, adet: 34, havaRenk: 0xffa050),
        "avlu": IsikHavasi(huzme: 0xb8d8ff, huzmeGuc: 30, gok: 0xa8ccff, gokGuc: 22, kenar: 0xd0e8ff, kenarGuc: 46, golge: 0x030816, golgeGuc: 80, yansi: 48, hava: .kar, adet: 130, havaRenk: 0xe4f0ff),
        "manastir": IsikHavasi(huzme: 0x90ffe0, huzmeGuc: 34, gok: 0x60e0c0, gokGuc: 0, kenar: 0, kenarGuc: 0, golge: 0x020c10, golgeGuc: 86, yansi: 62, hava: .damla, adet: 26, havaRenk: 0xa0f0dc),
        "ucurum": IsikHavasi(huzme: 0xffb088, huzmeGuc: 28, gok: 0xff9c60, gokGuc: 36, kenar: 0xffc890, kenarGuc: 46, golge: 0x0a0516, golgeGuc: 80, yansi: 20, hava: .yaprak, adet: 26, havaRenk: 0xffc080),
        "firtina": IsikHavasi(huzme: 0xffa890, huzmeGuc: 20, gok: 0xff9070, gokGuc: 30, kenar: 0xd8c8f0, kenarGuc: 54, golge: 0x060516, golgeGuc: 88, yansi: 58, hava: .yagmur, adet: 72, havaRenk: 0xc8d0f0),
        "saray": IsikHavasi(huzme: 0xffd0a8, huzmeGuc: 30, gok: 0xffa080, gokGuc: 0, kenar: 0, kenarGuc: 0, golge: 0x0a0412, golgeGuc: 86, yansi: 54, hava: .toz, adet: 40, havaRenk: 0xffe0b0),
    ]
    /// Işık demetleri arası karo ve demetin sığacağı en az tavan yüksekliği
    static let huzmeAra = 15, huzmeBoy = 7
    /// Bu karodan alçak tavanın altı kapalı yer sayılır: gökten ışık almaz, yağmur ve kar girmez
    static let gokKaro = 14
    /// Kaynağın karanlığın üstünde kalan parlaması (yüzde) ve çevresindeki geniş yumuşak hale
    static let parlama = 70, hale = 46
    /// Silah izinin kendi ışığı
    static let izParlama = 16, izHale = 15
}
