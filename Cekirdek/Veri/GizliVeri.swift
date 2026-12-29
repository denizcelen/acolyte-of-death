// Silah kapıları: hangi engeli hangi silah açar, kaç vuruş ister, yaklaşınca ne yazar. Yerleri Haritalar.swift'te (engel, halka, yuva satırları).
struct SilahKapi { var ad: String, soz: String, gerek: Int, parca: ParcaTur, ses: String }
enum GizliVeri {
    // isteğe bağlı alanların tılsımları: YALAN DİŞİ'nin geri verdiği (yüzde) · SESSİZLİK YEMİNİ'nin en çoğu (yüzde) ve dolma süresi
    static let disYuzde = 150, yeminEn = 30, yeminSure = 720
    /// Tırpan yok: ilk silah hiçbir kapı istemez. Zincir halkaya, mızrak yuvaya bakar
    static let kapi: [SilahAd: SilahKapi] = [
        .hancer: SilahKapi(ad: "DİKİŞLİ PERDE", soz: "DİKİŞLİ PERDE: HANÇER SÖKER", gerek: 4, parca: .ruh, ses: "dikis"),
        .tokmak: SilahKapi(ad: "ÇATLAK ZEMİN", soz: "ÇATLAK ZEMİN: TOKMAĞIN AĞIRI KIRAR", gerek: 3, parca: .tas, ses: "tas_kir"),
        .yumruk: SilahKapi(ad: "KEMİK DUVAR", soz: "KEMİK DUVAR: YUMRUK DAĞITIR", gerek: 5, parca: .kemik, ses: "vur_kemik"),
        .yay: SilahKapi(ad: "GÖZLÜ KAPI", soz: "GÖZLÜ KAPI: KARŞIDAKİ NİŞANI OKLA VUR", gerek: 1, parca: .tas, ses: "ok_saplan"),
        .can: SilahKapi(ad: "TİTREŞEN KAPI", soz: "TİTREŞEN KAPI: CENAZE ÇANINI ÇAL", gerek: 4, parca: .tas, ses: "can_vur"),
        .tabut: SilahKapi(ad: "BOŞ MEZAR", soz: "BOŞ MEZAR: TABUTLA {karsila} BASILI TUT", gerek: 45, parca: .tas, ses: "tabut_al"),
        .fener: SilahKapi(ad: "GÖLGE DUVARI", soz: "GÖLGE DUVARI: HAYALETİ ÜSTÜNE SAL", gerek: 2, parca: .ruh, ses: "iz_bic"),
        .testere: SilahKapi(ad: "KEMİK PARMAKLIK", soz: "KEMİK PARMAKLIK: TESTEREYLE KES", gerek: 6, parca: .kemik, ses: "vur_kemik"),
    ]
    static let halkaSoz = "RUH HALKASI: ZİNCİRLE YUKARI VE {vur}", yuvaSoz = "DERİN YUVA: MIZRAĞI SAPLA, {zipla}"
    static let ara = 8                                                  // iki ilerleme arasında en az bu kadar kare
    static let halkaYan = 110, halkaAlt = 30, halkaUst = 250             // halkaya uzanma: yana, en az ve en çok yukarı (piksel)
    static let halkaHiz = 3300, halkaKare = 34, halkaBirak = px(16), halkaSicra = 1420, elYeri = 24
    static let yuvaSicra = 2750, yuvaYan = 14                            // mızrakla fırlama: ~11 karo
}
