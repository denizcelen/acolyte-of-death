// On boss (Örs Kardeşler iki kişi). Evre: canın yüzdesi. Her hareketin sorusu docs/DUSMANLAR.md'de.
enum BossVeri {
    typealias S = YeniDusman
    private static let yok = Kutu(0, 0, 0, 0)
    static let tablo: [DusmanTur: DusmanSatir] = [
        // 1 · fener: ritim
        .bekci: DusmanSatir(ad: "MEZAR BEKÇİSİ", gorsel: "bekci", canHV: 95, sinif: .agir, malzeme: .et, hiz: 210, govde: Kutu(-16, 0, 16, 74), mesafe: 56...110, tehdit: 0, saldirilar: [
            S.s("savur", .karsila, 34, 5, 34, 0...84, Kutu(-10, 0, 84, 62), 17, ilerle: [(30, 36, 900)], zirhli: true),
            S.s("cak", .zipla, 46, 5, 44, 0...170, Kutu(-10, 0, 70, 30), 20, dalga: true, zirhli: true),
            S.s("uclu", .karsila, 34, 4, 46, 0...90, Kutu(-10, 0, 82, 62), 14, ilerle: [(31, 36, 900), (56, 62, 900), (92, 99, 1100)], ek: [60, 98], pay: 90, son: .kac, zirhli: true),
            S.s("firlat", .karsila, 40, 4, 40, 90...320, yok, 16, pay: 90, mermi: [MermiAt(kare: 40, tur: .mum)], evre: 2...9, zirhli: true),
            S.s("atil", .karsila, 34, 9, 34, 70...240, Kutu(-6, 0, 52, 60), 18, ilerle: [(33, 44, 2100)], evre: 2...9, zirhli: true),
        ], kul: 260, evreler: [55], dengeEnCok: 1300),
        // 2 · karşılama zinciri, dinleme, sabır
        .kont: DusmanSatir(ad: "ÖLMEYEN KONT", gorsel: "kont", canHV: 155, sinif: .agir, malzeme: .et, hiz: 260, govde: Kutu(-12, 0, 12, 66), mesafe: 64...120, tehdit: 0, saldirilar: [
            S.s("uclu", .karsila, 30, 4, 40, 0...84, Kutu(-4, 0, 74, 62), 16, ilerle: [(27, 32, 900), (48, 54, 900), (74, 80, 1000)], ek: [52, 78], zirhli: true),
            S.s("atilma", .kac, 40, 9, 42, 70...230, Kutu(0, 6, 70, 46), 27, ilerle: [(39, 50, 2700)], agir: true, pay: 80, zirhli: true),
            S.s("geri", .karsila, 32, 5, 34, 0...90, Kutu(-4, 0, 78, 56), 18, ilerle: [(2, 14, -900), (30, 38, 1900)], pay: 80, zirhli: true),
            S.s("kaybol", .karsila, 60, 5, 40, 0...300, Kutu(-4, 0, 72, 60), 20, ilerle: [(58, 64, 700)], pay: 90, isinla: (12, 36), evre: 2...9, zirhli: true, y: 200),
            S.s("mizrak", .zipla, 44, 4, 40, 40...320, yok, 20, pay: 80, mermi: [MermiAt(kare: 26, tur: .kanMizragi, adet: 3, yayil: 52, dy: 0)], evre: 2...9, zirhli: true),
            S.s("sahte", .karsila, 58, 4, 36, 0...84, Kutu(-4, 0, 74, 62), 21, ilerle: [(54, 60, 1200)], evre: 3...9, zirhli: true),
        ], kul: 480, evreler: [65, 32], dengeEnCok: 1500),
        // 3 · iki kişilik sıra
        .orsAbi: DusmanSatir(ad: "ÖRS ABİ", gorsel: "orsabi", canHV: 88, sinif: .agir, malzeme: .zirh, hiz: 180, govde: Kutu(-17, 0, 17, 78), mesafe: 60...110, tehdit: 0, saldirilar: [
            S.s("indir", .kac, 48, 5, 48, 0...80, Kutu(-10, 0, 78, 80), 24, ilerle: [(43, 49, 800)], agir: true, dalga: true, zirhli: true),
            S.s("savur", .karsila, 38, 5, 38, 0...84, Kutu(-10, 0, 80, 66), 17, ilerle: [(34, 40, 1000)], zirhli: true),
            S.s("atla", .kac, 60, 6, 46, 90...300, Kutu(-44, 0, 44, 40), 22, agir: true, pay: 80, sicra: 26, dalga: true, evre: 2...9, zirhli: true, y: 200),
        ], kul: 330, kabuk: 30, evreler: [50], dengeEnCok: 1200),
        .orsKardes: DusmanSatir(ad: "ÖRS KARDEŞ", gorsel: "orskardes", canHV: 62, sinif: .agir, malzeme: .zirh, hiz: 290, govde: Kutu(-12, 0, 12, 60), mesafe: 90...160, tehdit: 0, saldirilar: [
            S.s("cek", .karsila, 38, 7, 38, 60...190, Kutu(10, 10, 190, 44), 9, zincir: 1, zirhli: true, ozel: .cek),
            S.s("kes", .karsila, 28, 4, 34, 0...66, Kutu(-4, 0, 62, 56), 14, ilerle: [(25, 30, 900)], zirhli: true),
            S.s("kor", .kac, 42, 4, 40, 60...320, yok, 14, pay: 80, mermi: [MermiAt(kare: 24, tur: .kor, adet: 3, yayil: 94, dy: 0)], evre: 2...9, zirhli: true),
        ], kul: 330, evreler: [50], dengeEnCok: 1000),
        // 4 · daralan arena
        .ana: DusmanSatir(ad: "OCAK ANASI", gorsel: "ana", canHV: 150, sinif: .agir, malzeme: .tas, hiz: 120, govde: Kutu(-30, 0, 30, 104), mesafe: 60...130, tehdit: 0, saldirilar: [
            S.s("el", .kac, 46, 6, 44, 0...130, Kutu(0, 0, 118, 70), 27, ilerle: [(42, 48, 700)], agir: true, dalga: true, zirhli: true, y: 120),
            S.s("supur", .zipla, 42, 6, 40, 0...120, Kutu(-40, 0, 112, 22), 20, zirhli: true),
            S.s("kus", .kac, 44, 4, 44, 50...360, yok, 16, pay: 90, mermi: [MermiAt(kare: 44, tur: .alev, adet: 5, yayil: 190, dy: 84)], zirhli: true, y: 200),
            S.s("nefes", .kac, 50, 30, 44, 0...190, Kutu(20, 0, 190, 58), 20, agir: true, pay: 80, evre: 2...9, zirhli: true, y: 160),
            S.s("cagir", .boz, 80, 4, 50, 0...400, yok, 0, pay: 60, bekleme: 40, evre: 2...9, zirhli: true, y: 300, ozel: .cagir, boz: 70),
            S.s("kor", .kac, 44, 4, 40, 0...400, yok, 18, pay: 90, mermi: [MermiAt(kare: 26, tur: .kor, adet: 5, yayil: 92, dy: 0)], evre: 3...9, zirhli: true, y: 300),
        ], kul: 900, evreler: [66, 33], dengeEnCok: 520),
        // 5 · halka ritmi
        .zangoc: DusmanSatir(ad: "ZANGOÇ", gorsel: "zangoc", canHV: 215, sinif: .agir, malzeme: .et, hiz: 230, govde: Kutu(-16, 0, 16, 78), mesafe: 60...130, tehdit: 0, saldirilar: [
            S.s("can", .zipla, 44, 4, 40, 0...260, Kutu(-30, 0, 30, 20), 17, ek: [92, 140], zirhli: true, y: 120).ile3(.halka),
            S.s("savur", .karsila, 36, 5, 34, 0...90, Kutu(-10, 0, 88, 64), 18, ilerle: [(32, 38, 1100)], zirhli: true),
            S.s("ikili", .karsila, 34, 5, 38, 0...96, Kutu(-10, 0, 86, 64), 16, ilerle: [(31, 36, 1000), (60, 66, 1200)], ek: [64], pay: 90, son: .zipla, zirhli: true),
            S.s("atla", .kac, 58, 6, 42, 80...330, Kutu(-46, 0, 46, 44), 23, agir: true, pay: 90, sicra: 24, evre: 2...9, zirhli: true, y: 240).ile(.halka, gec: 14),
        ], kul: 1000, evreler: [55], dengeEnCok: 1500),
        // 6 · su ve buz
        .basrahip: DusmanSatir(ad: "BOĞULMUŞ BAŞRAHİP", gorsel: "basrahip", canHV: 235, sinif: .agir, malzeme: .et, hiz: 230, govde: Kutu(-14, 0, 14, 78), mesafe: 90...170, tehdit: 0, saldirilar: [
            S.s("asa", .karsila, 34, 5, 36, 0...96, Kutu(-6, 0, 90, 62), 19, ilerle: [(31, 37, 1000)], zirhli: true),
            S.s("dalga", .zipla, 42, 4, 64, 60...360, yok, 16, mermi: [MermiAt(kare: 42, tur: .dalga), MermiAt(kare: 90, tur: .dalga)], zirhli: true, ozel: .yavaslat),
            S.s("buz", .kac, 44, 4, 40, 40...400, yok, 17, mermi: [MermiAt(kare: 24, tur: .buz, adet: 5, yayil: 48)], zirhli: true, y: 200),
            S.s("kaybol", .karsila, 58, 5, 36, 0...400, Kutu(-6, 0, 86, 62), 18, pay: 90, isinla: (10, 34), evre: 2...9, zirhli: true, y: 300),
            S.s("top", .karsila, 40, 3, 38, 80...400, yok, 14, pay: 80, mermi: [MermiAt(kare: 40, tur: .ruhTopu, adet: 3, yayil: 330, dy: 60)], evre: 2...9, zirhli: true, y: 240),
            S.s("asaikili", .karsila, 32, 4, 38, 0...100, Kutu(-6, 0, 90, 62), 16, ilerle: [(29, 34, 1100), (54, 60, 1100), (90, 96, 1200)], ek: [58, 94], evre: 3...9, zirhli: true),
        ], kul: 1500, evreler: [66, 33], dengeEnCok: 1600),
        // 7 · sahte hazırlık
        .golge: DusmanSatir(ad: "CELLADIN GÖLGESİ", gorsel: "golge", canHV: 300, sinif: .agir, malzeme: .et, hiz: 270, govde: Kutu(-14, 0, 14, 72), mesafe: 60...120, tehdit: 0, saldirilar: [
            S.s("balta", .karsila, 36, 5, 34, 0...88, Kutu(-8, 0, 84, 70), 25, ilerle: [(32, 38, 1100)], zirhli: true),
            S.s("sahte", .karsila, 62, 5, 36, 0...88, Kutu(-8, 0, 84, 70), 29, ilerle: [(58, 64, 1500)], pay: 80, zirhli: true),
            S.s("ikili", .karsila, 34, 4, 38, 0...90, Kutu(-8, 0, 82, 66), 20, ilerle: [(31, 36, 1000), (70, 76, 1200)], ek: [74], zirhli: true),
            S.s("indir", .kac, 48, 5, 46, 0...80, Kutu(-10, 0, 80, 84), 36, ilerle: [(43, 49, 1100)], agir: true, pay: 70, dalga: true, zirhli: true),
            S.s("kaybol", .kac, 62, 6, 40, 0...400, Kutu(-10, 0, 80, 84), 34, agir: true, pay: 90, isinla: (10, 34), evre: 2...9, zirhli: true, y: 300),
        ], kul: 2000, evreler: [55], dengeEnCok: 1500),
        // 8 · yarısı havada
        .atli: DusmanSatir(ad: "FIRTINA ATLISI", gorsel: "atli", canHV: 265, sinif: .agir, malzeme: .zirh, hiz: 300, govde: Kutu(-20, 0, 20, 82), mesafe: 90...180, tehdit: 0, saldirilar: [
            S.s("mizrak", .karsila, 34, 5, 34, 0...116, Kutu(0, 14, 112, 52), 20, ilerle: [(31, 38, 1300)], zirhli: true),
            S.s("hucum", .karsila, 44, 26, 44, 110...420, Kutu(-10, 0, 76, 62), 24, ilerle: [(44, 69, 2500)], agir: true, zirhli: true),
            S.s("simsek", .kac, 46, 4, 38, 40...420, yok, 20, mermi: [MermiAt(kare: 20, tur: .simsek, adet: 3, yayil: 96, dy: 0)], zirhli: true, y: 300),
            S.s("atla", .kac, 64, 6, 42, 80...420, Kutu(-48, 0, 60, 46), 27, agir: true, sicra: 24, dalga: true, evre: 2...9, zirhli: true, y: 300),
            S.s("firtina", .kac, 46, 4, 44, 0...420, yok, 20, pay: 80, mermi: [MermiAt(kare: 16, tur: .simsek, adet: 3, yayil: 84, dy: 0), MermiAt(kare: 44, tur: .simsek, adet: 4, yayil: 84, dy: 0)], evre: 2...9, zirhli: true, y: 300),
        ], kul: 2600, evreler: [55], dengeEnCok: 1600),
        // 9 · aynı silahlarla düello
        .eskiCirak: DusmanSatir(ad: "ESKİ ÇIRAK", gorsel: "eskicirak", canHV: 370, sinif: .agir, malzeme: .et, hiz: 380, govde: Kutu(-10, 0, 10, 56), mesafe: 60...120, tehdit: 0, saldirilar: [
            S.s("uclu", .karsila, 28, 4, 36, 0...76, Kutu(-6, 0, 70, 70), 16, ilerle: [(25, 30, 1000), (44, 50, 1000), (68, 75, 1300)], ek: [48, 73], zirhli: true),
            S.s("kosu", .karsila, 30, 7, 32, 80...260, Kutu(-6, 0, 72, 52), 18, ilerle: [(28, 39, 2700)], zirhli: true),
            S.s("agir", .kac, 46, 5, 42, 0...88, Kutu(-12, 0, 92, 90), 30, ilerle: [(42, 48, 1300)], agir: true, pay: 70, zirhli: true),
            S.s("hilal", .karsila, 36, 4, 34, 80...400, yok, 18, mermi: [MermiAt(kare: 36, tur: .ruhTopu, adet: 1, dy: 34)], zirhli: true),
            S.s("cakma", .zipla, 54, 5, 38, 40...260, Kutu(-46, 0, 56, 30), 22, pay: 90, sicra: 22, dalga: true, evre: 2...9, zirhli: true, y: 260),
            S.s("golge", .karsila, 50, 5, 34, 0...400, Kutu(-6, 0, 70, 62), 20, isinla: (8, 28), evre: 2...9, zirhli: true, y: 300),
            S.s("hasat", .kac, 56, 6, 50, 0...130, Kutu(-120, 0, 130, 84), 32, agir: true, pay: 60, evre: 3...9, zirhli: true, y: 100),
        ], kul: 3400, evreler: [66, 33], dengeEnCok: 1500),
        // 10 · öğrenilen her şeyin sınavı
        .kral: DusmanSatir(ad: "ÖLÜMSÜZ KRAL", gorsel: "kral", canHV: 690, sinif: .agir, malzeme: .zirh, hiz: 260, govde: Kutu(-18, 0, 18, 92), mesafe: 70...140, tehdit: 0, saldirilar: [
            S.s("uclu", .karsila, 32, 5, 38, 0...112, Kutu(-10, 0, 106, 80), 19, ilerle: [(29, 34, 1100), (54, 60, 1100), (84, 91, 1300)], ek: [58, 89], zirhli: true),
            S.s("indir", .kac, 48, 6, 46, 0...110, Kutu(-12, 0, 104, 96), 32, ilerle: [(43, 49, 1100)], agir: true, pay: 80, dalga: true, zirhli: true),
            S.s("supur", .zipla, 40, 5, 36, 0...110, Kutu(-50, 0, 108, 22), 22, zirhli: true),
            S.s("mizraklar", .zipla, 42, 4, 40, 40...420, yok, 20, mermi: [MermiAt(kare: 22, tur: .kanMizragi, adet: 5, yayil: 54, dy: 0)], evre: 2...9, zirhli: true, y: 300),
            S.s("kaybol", .karsila, 60, 6, 36, 0...420, Kutu(-10, 0, 104, 80), 22, isinla: (10, 34), evre: 2...9, zirhli: true, y: 300),
            S.s("yagmur", .karsila, 46, 4, 44, 60...420, yok, 17, pay: 90, mermi: [MermiAt(kare: 20, tur: .bicak, adet: 5, yayil: 50)], evre: 2...9, zirhli: true, y: 300),
            S.s("sahte", .karsila, 64, 6, 38, 0...112, Kutu(-10, 0, 106, 80), 26, ilerle: [(60, 66, 1700)], evre: 3...9, zirhli: true),
            S.s("hukum", .kac, 60, 6, 44, 80...420, Kutu(-60, 0, 60, 60), 32, agir: true, sicra: 24, dalga: true, evre: 3...9, zirhli: true, y: 300),
        ], kul: 6000, evreler: [68, 34], dengeEnCok: 1800),
    ]
}
extension DusmanSaldiri {
    /// Serinin her vuruşunda iki yana halka
    func ile3(_ t: Mermi.Tur) -> DusmanSaldiri { var r = self; r.mermiler = temaslar.map { MermiAt(kare: $0, tur: t, adet: -2, dy: 0) }; return r }
}
