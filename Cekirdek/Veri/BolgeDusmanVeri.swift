// Yalnız kendi bölümünde görülen on iki düşman (son ikisi isteğe bağlı alanların). Her biri tek bir soru sorar (docs/DUSMANLAR.md). Kuralları: Dovus/Bolgesel.swift, sayıları: ImzaVeri.swift.
enum BolgeDusman {
    private static func s(_ g: String, _ i: Isaret, _ haz: Int, _ etk: Int, _ top: Int, _ m: ClosedRange<Int>, _ k: Kutu, _ hasar: Int, ilerle: [(Int, Int, Int)] = [], agir: Bool = false, pay: Int = 100, bekleme: Int = 14, mermi: [MermiAt] = [], y: Int = 56, ozel: OzelEtki? = nil, boz: Int = 30, kosul: Kosul = .yok) -> DusmanSaldiri {
        YeniDusman.s(g, i, haz, etk, top, m, k, hasar, ilerle: ilerle, agir: agir, pay: pay, bekleme: bekleme, mermi: mermi, y: y, ozel: ozel, boz: boz, kosul: kosul)
    }
    private static let yok = Kutu(0, 0, 0, 0)
    static let tablo: [DusmanTur: DusmanSatir] = [
        // 2 · KONTUN MAHZENİ — önce kim?
        .usak: DusmanSatir(ad: "KAN UŞAĞI", gorsel: "usak", canHV: 9, sinif: .hafif, malzeme: .et, hiz: 270, govde: Kutu(-9, 0, 9, 42), mesafe: 70...120, tehdit: 2, saldirilar: [
            s("pence", .karsila, 28, 4, 34, 0...46, Kutu(0, 0, 42, 44), 13, ilerle: [(26, 31, 700)]),
            s("ic", .boz, 70, 4, 40, 0...270, yok, 0, pay: 300, bekleme: 40, y: 90, ozel: .kanIc, boz: 20, kosul: .imza),
        ]),
        // 3 · KEMİK OCAĞI — rüzgârı arkana al
        .korukcu: DusmanSatir(ad: "KÖRÜKÇÜ", gorsel: "korukcu", canHV: 11, sinif: .orta, malzeme: .et, hiz: 180, govde: Kutu(-12, 0, 12, 48), uzak: true, mesafe: 90...150, tehdit: 3, saldirilar: [
            s("kor", .kac, 42, 3, 38, 60...240, yok, 11, bekleme: 24, mermi: [MermiAt(kare: 42, tur: .alev, adet: 2, yayil: 260, dy: 30)]),
            s("ufle", .kac, 40, 46, 38, 0...200, yok, 0, pay: 130, bekleme: 40, ozel: .ufle),
            s("vur", .karsila, 30, 4, 36, 0...46, Kutu(0, 0, 46, 46), 12, ilerle: [(27, 32, 700)], pay: 80),
        ]),
        // 4 · KOR KUYUSU — yukarı bak
        .madenci: DusmanSatir(ad: "ASILI MADENCİ", gorsel: "madenci", canHV: 9, sinif: .orta, malzeme: .et, hiz: 240, govde: Kutu(-9, 0, 9, 46), mesafe: 50...90, tehdit: 3, saldirilar: [
            s("kazma", .karsila, 34, 4, 38, 0...54, Kutu(-2, 0, 56, 58), 16, ilerle: [(30, 36, 800)]),
            s("dus", .tut, 42, 8, 46, 0...40, Kutu(-15, -8, 15, 34), 11, y: 260, ozel: .dus, kosul: .kural),
            s("dus", .kac, 42, 8, 46, 0...40, Kutu(-15, -8, 15, 34), 17, y: 260, ozel: .dus, kosul: .kural),      // elinde tek silah varsa tutmaz, çarpar
        ]),
        // 5 · DONUK AVLU — yüzünü dönük tut
        .nobetci: DusmanSatir(ad: "DONMUŞ NÖBETÇİ", gorsel: "nobetci", canHV: 12, sinif: .orta, malzeme: .tas, hiz: 520, govde: Kutu(-11, 0, 11, 54), mesafe: 30...50, tehdit: 3, saldirilar: [
            s("mizrak", .karsila, 32, 5, 36, 0...70, Kutu(0, 8, 74, 44), 17, ilerle: [(29, 35, 900)], bekleme: 6),
            s("cak", .kac, 42, 5, 44, 0...56, Kutu(-6, 0, 58, 60), 24, ilerle: [(38, 43, 700)], agir: true, pay: 60, bekleme: 6),
        ]),
        // 6 · BATIK MANASTIR — çıktığı anı bekle
        .dipteki: DusmanSatir(ad: "DİPTEKİ", gorsel: "dipteki", canHV: 9, sinif: .orta, malzeme: .et, hiz: 300, govde: Kutu(-12, 0, 12, 36), mesafe: 20...70, tehdit: 3, saldirilar: [
            s("yakala", .tut, 42, 8, 60, 0...36, Kutu(-14, 0, 18, 46), 11, bekleme: 10),
            s("yakala", .kac, 42, 6, 60, 0...40, Kutu(-20, 0, 24, 46), 16, pay: 70, bekleme: 10),
        ]),
        // 7 · DARAĞACI UÇURUMU — ipi ötekilerin üstünde kes
        .ipteki: DusmanSatir(ad: "İPTEKİ", gorsel: "ipteki", canHV: 8, sinif: .hafif, malzeme: .et, hiz: 220, govde: Kutu(-9, 0, 9, 40), mesafe: 40...80, tehdit: 2, saldirilar: [
            s("salla", .karsila, 46, 32, 44, 0...130, Kutu(-12, -4, 16, 38), 14, bekleme: 20, y: 190, ozel: .salla, kosul: .imza),
            s("tekme", .karsila, 28, 4, 34, 0...42, Kutu(0, 0, 42, 40), 10, ilerle: [(26, 31, 700)], kosul: .imza),
        ]),
        // 8 · FIRTINA SIRTI — çubuğun yanına çek
        .yildirimci: DusmanSatir(ad: "YILDIRIMCI", gorsel: "yildirimci", canHV: 8, sinif: .hafif, malzeme: .et, hiz: 210, govde: Kutu(-9, 0, 9, 50), uzak: true, mesafe: 130...200, tehdit: 3, saldirilar: [
            s("dik", .kac, 38, 3, 34, 40...300, yok, 0, pay: 220, bekleme: 14, ozel: .cubuk, kosul: .imza),
            s("simsek", .kac, 54, 4, 44, 0...340, yok, 18, bekleme: 56, y: 130, ozel: .simsek),
            s("asa", .karsila, 28, 4, 34, 0...46, Kutu(0, 0, 48, 46), 10, ilerle: [(26, 31, 600)], pay: 80),
        ]),
        // 9 · SARAY KAPISI — sancağı devir
        .sancaktar: DusmanSatir(ad: "SANCAKTAR", gorsel: "sancaktar", canHV: 12, sinif: .orta, malzeme: .zirh, hiz: 210, govde: Kutu(-10, 0, 10, 54), mesafe: 90...150, tehdit: 3, saldirilar: [
            s("durt", .karsila, 34, 5, 38, 0...80, Kutu(2, 8, 80, 42), 16, ilerle: [(31, 37, 800)]),
            s("dik", .boz, 62, 3, 36, 0...320, yok, 0, pay: 320, bekleme: 24, y: 120, ozel: .sancak, boz: 32, kosul: .imza),
        ]),
        // 10 · AYNALI SALON — onu kendi hatana sür
        .yansima: DusmanSatir(ad: "YANSIMA", gorsel: "yansima", canHV: 10, sinif: .hafif, malzeme: .tas, hiz: 380, govde: Kutu(-9, 0, 9, 46), mesafe: 60...110, tehdit: 3, saldirilar: [
            s("vur", .karsila, 28, 4, 32, 0...72, Kutu(0, 0, 58, 54), 15, ilerle: [(25, 30, 900)], bekleme: 40),
        ]),
        // 11 · ÖLÜMSÜZ TAHT — bıçakları çal, geri at
        .soytari: DusmanSatir(ad: "SOYTARI", gorsel: "soytari", canHV: 10, sinif: .hafif, malzeme: .et, hiz: 330, govde: Kutu(-9, 0, 9, 46), uzak: true, mesafe: 90...160, tehdit: 3, saldirilar: [
            s("at", .karsila, 34, 3, 32, 50...280, yok, 12, bekleme: 22, mermi: [MermiAt(kare: 34, tur: .soyBicak, dy: 30)], ozel: .bicakAt, kosul: .imza),
            s("yaylim", .karsila, 44, 26, 56, 70...260, yok, 11, pay: 70, bekleme: 30, mermi: [MermiAt(kare: 44, tur: .soyBicak, dy: 34), MermiAt(kare: 56, tur: .soyBicak, dy: 26), MermiAt(kare: 68, tur: .soyBicak, dy: 30)], ozel: .bicakAt, kosul: .imza),
            s("tekme", .karsila, 26, 4, 32, 0...42, Kutu(0, 0, 44, 40), 10, ilerle: [(24, 29, 800)]),
        ]),
        // 22 · KEMİKLİK — sandığa inanma
        .yalan: DusmanSatir(ad: "YALAN SANDIK", gorsel: "yalan", canHV: 13, sinif: .orta, malzeme: .ahsap, hiz: 330, govde: Kutu(-13, 0, 13, 34), mesafe: 40...86, tehdit: 3, saldirilar: [
            s("isir", .kac, 34, 5, 42, 0...48, Kutu(-2, 0, 50, 38), 19, ilerle: [(31, 36, 1000)]),
            s("yut", .tut, 46, 8, 54, 44...106, Kutu(4, 6, 110, 32), 12, pay: 70, bekleme: 24),
            s("tukur", .karsila, 36, 3, 36, 70...230, yok, 12, pay: 70, bekleme: 30, mermi: [MermiAt(kare: 36, tur: .tas, adet: 2, yayil: 200, dy: 24)]),
        ], kul: 60),
        // 23 · SESSİZ KULE — halkasından çık ya da önce onu biç
        .suskun: DusmanSatir(ad: "SUSKUN", gorsel: "suskun", canHV: 13, sinif: .orta, malzeme: .zirh, hiz: 175, govde: Kutu(-11, 0, 11, 56), mesafe: 40...80, tehdit: 3, saldirilar: [
            s("avuc", .karsila, 32, 5, 38, 0...60, Kutu(0, 10, 62, 50), 16, ilerle: [(29, 35, 800)]),
            s("etek", .zipla, 36, 5, 40, 0...74, Kutu(-6, 0, 78, 18), 14, pay: 80),
            s("sus", .boz, 74, 4, 44, 0...ImzaVeri.susUzak, yok, 0, pay: 160, bekleme: 50, y: 80, ozel: .sus, boz: 26, kosul: .imza),
        ]),
    ]
}
