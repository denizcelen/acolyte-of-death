// On iki boss (Örs Kardeşler iki kişi). Her boss tek fikrin çevresinde döner: kuralı ve sayıları BossKuralVeri.swift, davranışı Dovus/BossKural.swift.
// İmza hareketler bölüşülmez: kaybolma yalnız Kont'un, yer dalgası yalnız Örs Kardeşler'in, sahte hazırlık yalnız Gölge'nin; Kral hepsini ödünç alır, Ayna hatırlar, Taçsız dört mührün kuralını geri getirir.
// Her boss'un `.kos(.yeni)` satırı yalnız Yeni Yolculuk +'da gelir: sayı değil, yeni bir soru.
enum BossVeri {
    typealias S = YeniDusman
    private static let yok = Kutu(0, 0, 0, 0)
    static let tablo: [DusmanTur: DusmanSatir] = [
        // 1 · IŞIK: yalnız fenerinin aydınlattığını görür
        .bekci: DusmanSatir(ad: "MEZAR BEKÇİSİ", gorsel: "bekci", canHV: 285, sinif: .agir, malzeme: .et, hiz: 210, govde: Kutu(-16, 0, 16, 74), mesafe: 56...110, tehdit: 0, saldirilar: [
            S.s("savur", .karsila, 36, 5, 36, 0...84, Kutu(-10, 0, 84, 62), 17, ilerle: [(32, 38, 900)], zirhli: true),
            S.s("cak", .zipla, 46, 5, 44, 0...80, Kutu(-10, 0, 78, 30), 20, zirhli: true),
            S.s("uclu", .karsila, 34, 4, 46, 0...90, Kutu(-10, 0, 82, 62), 14, ilerle: [(31, 36, 900), (56, 62, 900)], ek: [60], pay: 90, son: .kac, evre: 1...2, zirhli: true),
            S.s("uclu", .kac, 40, 6, 44, 0...110, Kutu(-88, 0, 88, 62), 18, agir: true, evre: 3...9, zirhli: true),      // karanlıkta iki yanına birden savurur
            S.s("firlat", .karsila, 40, 4, 40, 90...320, yok, 16, pay: 90, mermi: [MermiAt(kare: 40, tur: .mum)], evre: 2...9, zirhli: true),
            S.s("atil", .karsila, 34, 9, 34, 70...240, Kutu(-6, 0, 52, 60), 18, ilerle: [(33, 44, 2100)], evre: 2...9, zirhli: true),
            S.s("cak", .zipla, 46, 5, 10, 0...80, Kutu(-10, 0, 78, 30), 18, pay: 120, zirhli: true).kos(.yeni).sur("savur"),      // fenerini yere vurur, kalkarken savurur
        ], kul: 260, evreler: [64, 30], dengeEnCok: 1300, guc: 128),
        // 2 · KAN BORCU: sana vurdukça iyileşir
        .kont: DusmanSatir(ad: "ÖLMEYEN KONT", gorsel: "kont", canHV: 442, sinif: .agir, malzeme: .et, hiz: 260, govde: Kutu(-12, 0, 12, 66), mesafe: 64...120, tehdit: 0, saldirilar: [
            S.s("uclu", .karsila, 34, 4, 40, 0...84, Kutu(-4, 0, 74, 62), 16, ilerle: [(30, 36, 900)], evre: 1...1, zirhli: true),
            S.s("uclu", .karsila, 30, 4, 40, 0...84, Kutu(-4, 0, 74, 62), 15, ilerle: [(27, 32, 900), (48, 54, 900), (74, 80, 1000)], ek: [52, 78], pay: 130, evre: 2...9, zirhli: true),
            S.s("geri", .karsila, 32, 5, 34, 0...90, Kutu(-4, 0, 78, 56), 18, ilerle: [(2, 14, -900), (30, 38, 1900)], pay: 80, zirhli: true),
            S.s("atilma", .kac, 40, 9, 42, 70...230, Kutu(0, 6, 70, 46), 24, ilerle: [(39, 50, 2700)], agir: true, pay: 80, zirhli: true),
            S.s("mizrak", .zipla, 44, 4, 40, 40...320, yok, 19, pay: 60, mermi: [MermiAt(kare: 26, tur: .kanMizragi, adet: 3, yayil: 52, dy: 0)], evre: 2...9, zirhli: true),
            S.s("kaybol", .karsila, 72, 5, 40, 0...400, Kutu(-4, 0, 76, 60), 20, ilerle: [(68, 76, 900)], pay: 170, isinla: (12, 54), evre: 3...9, zirhli: true, y: 200),
            S.s("kaybol", .karsila, 72, 5, 8, 0...400, Kutu(-4, 0, 76, 60), 17, ilerle: [(68, 76, 900)], pay: 110, isinla: (12, 54), evre: 2...9, zirhli: true, y: 200).kos(.yeni).sur("atilma"),      // sisten çıkar, durmadan atılır
        ], kul: 480, evreler: [65, 32], dengeEnCok: 1500, guc: 136),
        // 3 · KARDEŞLER: birini ötekine vurdur; kalan, ölenin silahını alır
        .orsAbi: DusmanSatir(ad: "ÖRS ABİ", gorsel: "orsabi", canHV: 295, sinif: .agir, malzeme: .zirh, hiz: 180, govde: Kutu(-17, 0, 17, 78), mesafe: 60...110, tehdit: 0, saldirilar: [
            S.s("indir", .kac, 50, 5, 50, 0...80, Kutu(-10, 0, 78, 80), 22, ilerle: [(45, 51, 800)], agir: true, dalga: true, zirhli: true),
            S.s("savur", .karsila, 38, 5, 38, 0...84, Kutu(-10, 0, 80, 66), 17, ilerle: [(34, 40, 1000)], zirhli: true),
            S.s("atla", .kac, 62, 6, 48, 80...320, Kutu(-46, 0, 46, 60), 22, agir: true, pay: 110, sicra: 28, dalga: true, zirhli: true, y: 200),
            S.s("savur", .karsila, 44, 7, 38, 60...200, Kutu(10, 10, 200, 46), 10, zincir: 0, zirhli: true, ozel: .cek).kos(.miras),      // kardeşinin zinciri
            S.s("indir", .kac, 50, 5, 50, 0...80, Kutu(-10, 0, 78, 80), 20, ilerle: [(45, 51, 800), (113, 119, 800)], ek: [118], agir: true, pay: 110, mermi: [MermiAt(kare: 118, tur: .dalga, adet: -2, dy: 0)], dalga: true, zirhli: true).kos(.yeni),      // iki kez döver, iki dalga
        ], kul: 330, kabuk: 30, evreler: [50], dengeEnCok: 1200, guc: 148),
        .orsKardes: DusmanSatir(ad: "ÖRS KARDEŞ", gorsel: "orskardes", canHV: 218, sinif: .agir, malzeme: .zirh, hiz: 290, govde: Kutu(-12, 0, 12, 60), mesafe: 90...160, tehdit: 0, saldirilar: [
            S.s("cek", .karsila, 38, 7, 38, 60...190, Kutu(10, 10, 190, 44), 9, zincir: 1, zirhli: true, ozel: .cek),
            S.s("kes", .karsila, 28, 4, 34, 0...66, Kutu(-4, 0, 62, 56), 14, ilerle: [(25, 30, 900)], zirhli: true),
            S.s("kor", .kac, 42, 4, 40, 60...320, yok, 14, pay: 70, mermi: [MermiAt(kare: 24, tur: .kor, adet: 3, yayil: 94, dy: 0)], evre: 2...9, zirhli: true),
            S.s("kor", .kac, 54, 5, 50, 0...90, Kutu(-10, 0, 76, 70), 22, ilerle: [(49, 55, 900)], agir: true, pay: 130, dalga: true, zirhli: true).kos(.miras),      // abisinin örsü
            S.s("cek", .tut, 44, 7, 38, 60...190, Kutu(10, 10, 190, 44), 14, pay: 90, zirhli: true).kos(.yeni),      // zinciri artık bırakmaz
        ], kul: 330, evreler: [50], dengeEnCok: 1000, guc: 148),
        // 4 · TIRMANIŞ: gövdesi arenanın kendisi, yerinden kalkmaz
        .ana: DusmanSatir(ad: "OCAK ANASI", gorsel: "ana", canHV: 262, sinif: .agir, malzeme: .tas, hiz: 0, govde: Kutu(-30, 0, 30, 104), mesafe: 0...900, tehdit: 0, saldirilar: [
            S.s("el", .kac, 48, 6, 146, 0...140, Kutu(40, 0, 126, 70), 25, agir: true, pay: 130, zirhli: true, y: 120).bekle(BossKuralVeri.elSure),
            S.s("supur", .zipla, 42, 6, 40, 0...120, Kutu(-40, 0, 112, 22), 19, zirhli: true),
            S.s("kus", .kac, 44, 4, 44, 60...900, yok, 15, pay: 90, mermi: [MermiAt(kare: 44, tur: .alev, adet: 5, yayil: 190, dy: 84)], zirhli: true, y: 200),
            S.s("nefes", .kac, 50, 30, 44, 0...190, Kutu(20, 0, 190, 58), 19, agir: true, pay: 70, evre: 2...9, zirhli: true, y: 160),
            S.s("cagir", .boz, 84, 4, 50, 0...500, yok, 0, pay: 50, bekleme: 40, evre: 2...9, zirhli: true, y: 300, ozel: .cagir, boz: 60),
            S.s("kor", .kac, 48, 6, 54, 0...120, Kutu(10, 0, 98, 66), 24, agir: true, pay: 60, evre: 3...9, zirhli: true, y: 120),      // iki yumruk
            S.s("supur", .zipla, 42, 6, 36, 0...130, Kutu(-40, 0, 112, 22), 17, ek: [80], pay: 110, zirhli: true).kos(.yeni),      // gider ve döner
        ], kul: 900, evreler: [66, 33], dengeEnCok: 620, guc: 200),
        // 5 · TEMPO: bütün vuruşlar aynı vuruşa düşer, son evrede hızlanır
        .zangoc: DusmanSatir(ad: "ZANGOÇ", gorsel: "zangoc", canHV: 405, sinif: .agir, malzeme: .et, hiz: 240, govde: Kutu(-16, 0, 16, 78), mesafe: 60...130, tehdit: 0, saldirilar: tempolu, kul: 1000, evreler: [62, 30], dengeEnCok: 1500, guc: 205),
        // 6 · YÜKSELEN SU
        .basrahip: DusmanSatir(ad: "BOĞULMUŞ BAŞRAHİP", gorsel: "basrahip", canHV: 315, sinif: .agir, malzeme: .et, hiz: 220, govde: Kutu(-14, 0, 14, 78), mesafe: 70...150, tehdit: 0, saldirilar: [
            S.s("asa", .karsila, 34, 5, 36, 0...96, Kutu(-6, 0, 90, 74), 18, ilerle: [(31, 37, 1000)], zirhli: true, y: 80),
            S.s("asaikili", .karsila, 32, 4, 38, 0...100, Kutu(-6, 0, 90, 74), 15, ilerle: [(29, 34, 1100), (54, 60, 1100)], ek: [58], evre: 2...9, zirhli: true, y: 80),
            S.s("buz", .kac, 44, 4, 40, 40...420, yok, 16, mermi: [MermiAt(kare: 24, tur: .buz, adet: 5, yayil: 48)], evre: 1...2, zirhli: true, y: 200),
            S.s("dalga", .boz, 88, 4, 54, 0...420, yok, 20, pay: 110, bekleme: 30, mermi: [MermiAt(kare: 88, tur: .buz, adet: 9, yayil: 40)], evre: 2...2, zirhli: true, y: 300, boz: 64),      // dua: bozulunca bütün su donar
            S.s("top", .karsila, 40, 3, 38, 80...420, yok, 14, pay: 90, mermi: [MermiAt(kare: 40, tur: .ruhTopu, adet: 3, yayil: 330, dy: 60)], evre: 2...9, zirhli: true, y: 240),
            S.s("top", .karsila, 40, 3, 38, 80...420, yok, 14, ek: [80], pay: 100, mermi: [MermiAt(kare: 40, tur: .ruhTopu, adet: 3, yayil: 330, dy: 60), MermiAt(kare: 80, tur: .buz, adet: 3, yayil: 60)], son: .kac, evre: 1...9, zirhli: true, y: 240).kos(.yeni),      // karşıla, sonra başının üstüne bak
        ], kul: 1500, evreler: [66, 33], dengeEnCok: 1500, guc: 155),
        // 7 · GÖLGEYE BAK: önce bekletir, sonra gövdesi yalan söyler, sonra ışıklar söner
        .golge: DusmanSatir(ad: "CELLADIN GÖLGESİ", gorsel: "golge", canHV: 548, sinif: .agir, malzeme: .et, hiz: 270, govde: Kutu(-14, 0, 14, 72), mesafe: 60...120, tehdit: 0, saldirilar: [
            S.s("sahte", .karsila, 62, 5, 38, 0...88, Kutu(-8, 0, 84, 70), 26, ilerle: [(58, 64, 1500)], pay: 120, zirhli: true),
            S.s("balta", .karsila, 36, 5, 34, 0...88, Kutu(-8, 0, 84, 70), 23, ilerle: [(32, 38, 1100)], zirhli: true),
            S.s("ikili", .karsila, 34, 4, 38, 0...90, Kutu(-8, 0, 82, 66), 19, ilerle: [(31, 36, 1000), (70, 76, 1200)], ek: [74], zirhli: true),
            S.s("indir", .kac, 48, 5, 46, 0...84, Kutu(-10, 0, 80, 84), 32, ilerle: [(43, 49, 1100)], agir: true, pay: 110, zirhli: true),
            S.s("indir", .kac, 84, 5, 10, 0...92, Kutu(-10, 0, 80, 84), 28, ilerle: [(79, 85, 1300)], agir: true, pay: 110, zirhli: true).kos(.yeni).sur("balta"),      // en uzun bekletme, ardından hızlı balta
        ], kul: 2000, evreler: [66, 33], dengeEnCok: 1500, guc: 220),
        // 8 · KOVALAMACA: ekran akar, mızraklı karşılaşma; üç karşılamada attan düşer
        .atli: DusmanSatir(ad: "FIRTINA ATLISI", gorsel: "atli", canHV: 525, sinif: .agir, malzeme: .zirh, hiz: 300, govde: Kutu(-20, 0, 20, 82), mesafe: 70...130, tehdit: 0, saldirilar: [
            S.s("hucum", .karsila, 46, 64, 34, 0...900, Kutu(-10, 0, 76, 62), 21, ilerle: [(46, 109, 2500)], agir: true, pay: 170, evre: 1...2, zirhli: true, y: 300),
            S.s("hucum", .karsila, 46, 64, 12, 0...900, Kutu(-10, 0, 76, 62), 19, ilerle: [(46, 109, 2500)], agir: true, pay: 100, evre: 1...2, zirhli: true, y: 300).kos(.yeni).sur("hucum"),      // duvardan döner, bir daha sürer
            S.s("mizrak", .karsila, 34, 5, 34, 0...116, Kutu(0, 14, 112, 52), 19, pay: 60, evre: 1...2, zirhli: true),
            S.s("simsek", .kac, 46, 4, 38, 40...900, yok, 18, pay: 50, mermi: [MermiAt(kare: 20, tur: .simsek, adet: 3, yayil: 96, dy: 0)], evre: 1...2, zirhli: true, y: 300),
            S.s("atla", .kac, 64, 6, 42, 80...900, Kutu(-48, 0, 60, 46), 24, agir: true, pay: 60, sicra: 24, evre: 2...2, zirhli: true, y: 300),
            S.s("durt", .karsila, 32, 5, 36, 0...104, Kutu(0, 10, 100, 54), 18, ilerle: [(28, 34, 1200)], evre: 3...9, zirhli: true).gibi("atliyaya"),
            S.s("savur", .karsila, 34, 5, 40, 0...96, Kutu(-10, 0, 92, 62), 16, ilerle: [(30, 36, 900), (60, 66, 1100)], ek: [64], son: .zipla, evre: 3...9, zirhli: true).gibi("atliyaya"),
            S.s("atil", .kac, 46, 9, 44, 80...280, Kutu(0, 0, 70, 54), 25, ilerle: [(45, 56, 2700)], agir: true, evre: 3...9, zirhli: true).gibi("atliyaya"),
            S.s("cagri", .kac, 48, 4, 40, 60...420, yok, 18, pay: 60, mermi: [MermiAt(kare: 22, tur: .simsek, adet: 3, yayil: 84, dy: 0)], evre: 3...9, zirhli: true, y: 300).gibi("atliyaya"),
        ], kul: 2600, evreler: [72, 40], dengeEnCok: 1600, guc: 230),
        // 9 · SEN: taktığın iki silahla gelir. Tırpanda kendi görselleri, ötekilerde oyuncununkiler
        .eskiCirak: DusmanSatir(ad: "ESKİ ÇIRAK", gorsel: "eskicirak", canHV: 495, sinif: .agir, malzeme: .et, hiz: 380, govde: Kutu(-10, 0, 10, 56), mesafe: 60...120, tehdit: 0, saldirilar: [
            S.s("uclu", .karsila, 28, 4, 36, 0...76, Kutu(-6, 0, 70, 70), 16, ilerle: [(25, 30, 1000), (44, 50, 1000)], ek: [48], zirhli: true).elinde(.tirpan),
            S.s("kosu", .karsila, 30, 7, 32, 80...260, Kutu(-6, 0, 72, 52), 18, ilerle: [(28, 39, 2700)], zirhli: true).elinde(.tirpan, .kosuv),
            S.s("agir", .kac, 46, 5, 42, 0...88, Kutu(-12, 0, 92, 90), 28, ilerle: [(42, 48, 1300)], agir: true, pay: 70, zirhli: true).elinde(.tirpan, .agir),
            S.s("hilal", .karsila, 36, 4, 34, 80...400, yok, 17, mermi: [MermiAt(kare: 36, tur: .ruhTopu, adet: 1, dy: 34)], zirhli: true).elinde(.tirpan, .yet1),
            S.s("cakma", .zipla, 54, 5, 38, 40...260, Kutu(-46, 0, 56, 30), 20, pay: 80, sicra: 22, evre: 2...9, zirhli: true, y: 260).elinde(.tirpan, .cakma),
            S.s("hasat", .kac, 56, 6, 50, 0...130, Kutu(-120, 0, 130, 84), 30, agir: true, pay: 60, evre: 3...9, zirhli: true, y: 100).elinde(.tirpan, .hasat),
        ] + silahli, kul: 3400, evreler: [66, 33], dengeEnCok: 1500, guc: 200),
        // 11 · ÜÇ TAÇ: ölmez, her taç ayrı hareketle koparılır; öğrenilen her şeyi ödünç alır
        .kral: DusmanSatir(ad: "ÖLÜMSÜZ KRAL", gorsel: "kral", canHV: 815, sinif: .agir, malzeme: .zirh, hiz: 260, govde: Kutu(-18, 0, 18, 92), mesafe: 70...140, tehdit: 0, saldirilar: [
            S.s("uclu", .karsila, 32, 5, 38, 0...112, Kutu(-10, 0, 106, 80), 18, ilerle: [(29, 34, 1100), (54, 60, 1100), (84, 91, 1300)], ek: [58, 89], zirhli: true),
            S.s("indir", .kac, 48, 6, 46, 0...110, Kutu(-12, 0, 104, 96), 30, ilerle: [(43, 49, 1100)], agir: true, pay: 80, dalga: true, zirhli: true),
            S.s("supur", .zipla, 40, 5, 36, 0...110, Kutu(-50, 0, 108, 22), 20, zirhli: true),
            S.s("mizraklar", .zipla, 42, 4, 40, 40...420, yok, 19, pay: 80, mermi: [MermiAt(kare: 22, tur: .kanMizragi, adet: 5, yayil: 54, dy: 0)], evre: 2...9, zirhli: true, y: 300),
            S.s("kaybol", .karsila, 60, 6, 36, 0...420, Kutu(-10, 0, 104, 80), 21, isinla: (10, 34), evre: 2...9, zirhli: true, y: 300),
            S.s("yagmur", .karsila, 46, 4, 44, 60...420, yok, 16, pay: 70, mermi: [MermiAt(kare: 20, tur: .bicak, adet: 5, yayil: 50)], evre: 3...9, zirhli: true, y: 300),
            S.s("sahte", .karsila, 64, 6, 38, 0...112, Kutu(-10, 0, 106, 80), 24, ilerle: [(60, 66, 1700)], evre: 3...9, zirhli: true),
            S.s("hukum", .kac, 60, 6, 44, 80...420, Kutu(-60, 0, 60, 60), 30, agir: true, sicra: 24, dalga: true, evre: 3...9, zirhli: true, y: 300),
            S.s("sahte", .karsila, 56, 6, 60, 0...124, Kutu(-10, 0, 112, 84), 26, ilerle: [(50, 58, 1700)], bekleme: 26, zirhli: true).kos(.tac1),
            S.s("yagmur", .boz, 96, 4, 60, 0...500, yok, 17, bekleme: 26, mermi: [MermiAt(kare: 96, tur: .bicak, adet: 7, yayil: 44)], zirhli: true, y: 300, boz: 84).kos(.tac2),
            S.s("kaybol", .tut, 64, 6, 40, 0...420, Kutu(-10, 0, 96, 80), 18, pay: 80, isinla: (10, 36), evre: 2...9, zirhli: true, y: 300).kos(.yeni),      // arkanda çıkar ve tutar
        ], kul: 6000, evreler: [68, 34], dengeEnCok: 1800, guc: 165),
        // 24 · DÖRT MÜHÜR: her çeyreğinde bir mühür kırılır, onu taşıyan boss'un kuralı geri gelir
        .tacsiz: DusmanSatir(ad: "TAÇSIZ", gorsel: "tacsiz", canHV: 645, sinif: .agir, malzeme: .et, hiz: 280, govde: Kutu(-17, 0, 17, 84), mesafe: 64...130, tehdit: 0, saldirilar: muhurlu, kul: 8000, evreler: [75, 50, 25], dengeEnCok: 1800, guc: 122),
        // 10 · ANILAR: eski boss'lardan birer an. Hangi anı hangi soruları sorar: BossVeri.anilar
        .ayna: DusmanSatir(ad: "AYNA", gorsel: "bekci", canHV: 140, sinif: .agir, malzeme: .tas, hiz: 0, govde: Kutu(-16, 0, 16, 74), mesafe: 0...900, tehdit: 0, saldirilar: [
            S.s("savur", .karsila, 38, 5, 34, 0...900, Kutu(-10, 0, 90, 62), 15, ilerle: [(32, 40, 1300)], zirhli: true, y: 400).gibi("bekci"),
            S.s("uclu", .karsila, 34, 4, 34, 0...900, Kutu(-10, 0, 88, 62), 14, ilerle: [(29, 36, 1300), (56, 62, 1000)], ek: [60], zirhli: true, y: 400).gibi("bekci"),
            S.s("uclu", .karsila, 32, 4, 34, 0...900, Kutu(-4, 0, 84, 62), 14, ilerle: [(26, 34, 1500), (50, 56, 1000), (76, 82, 1000)], ek: [54, 80], zirhli: true, y: 400).gibi("kont"),
            S.s("atilma", .kac, 42, 9, 36, 0...900, Kutu(0, 6, 70, 46), 20, ilerle: [(41, 52, 2700)], agir: true, zirhli: true, y: 400).gibi("kont"),
            S.s("indir", .kac, 50, 5, 40, 0...900, Kutu(-10, 0, 84, 80), 20, ilerle: [(42, 51, 1500)], agir: true, zirhli: true, y: 400).gibi("orsabi"),
            S.s("cek", .tut, 42, 7, 60, 0...900, Kutu(10, 10, 200, 46), 16, zirhli: true, y: 400).gibi("orskardes"),
            S.s("cek", .karsila, 40, 7, 34, 0...900, Kutu(10, 10, 200, 46), 14, zirhli: true, y: 400).gibi("orskardes"),      // tek silahı olana: zinciri karşıla
            S.s("can", .zipla, 46, 4, 66, 0...900, Kutu(-30, 0, 30, 20), 15, ek: [92], zirhli: true, y: 400).gibi("zangoc").ile3(.halka),
            S.s("savur", .karsila, 38, 5, 34, 0...900, Kutu(-10, 0, 92, 64), 16, ilerle: [(32, 40, 1400)], zirhli: true, y: 400).gibi("zangoc"),
            S.s("dalga", .boz, 96, 4, 40, 0...900, yok, 17, mermi: [MermiAt(kare: 96, tur: .buz, adet: 5, yayil: 44)], zirhli: true, y: 400, boz: 54).gibi("basrahip"),
            S.s("sahte", .karsila, 62, 5, 34, 0...900, Kutu(-8, 0, 92, 70), 18, ilerle: [(54, 64, 1700)], zirhli: true, y: 400).gibi("golge"),
            S.s("balta", .karsila, 36, 5, 34, 0...900, Kutu(-8, 0, 90, 70), 17, ilerle: [(30, 38, 1500)], zirhli: true, y: 400).gibi("golge"),
            S.s("hucum", .karsila, 46, 64, 30, 0...900, Kutu(-10, 0, 76, 62), 18, ilerle: [(46, 109, 2500)], zirhli: true, y: 400).gibi("atli"),
            S.s("uclu", .karsila, 30, 4, 34, 0...900, Kutu(-6, 0, 84, 70), 14, ilerle: [(23, 32, 1500), (46, 52, 1000)], ek: [50], zirhli: true, y: 400).gibi("eskicirak"),
            S.s("agir", .kac, 48, 5, 38, 0...900, Kutu(-12, 0, 96, 90), 20, ilerle: [(40, 50, 1600)], agir: true, zirhli: true, y: 400).gibi("eskicirak"),
        ], kul: 4200, evreler: [72, 29], dengeEnCok: 9999, guc: 265),
    ]
    /// Ayna'nın yedi anısı: (kimin, soruları; saldırı sırası). Sonuncusu yalnız Yeni Yolculuk +'da sorulur (Dunya.aniSay)
    static let anilar: [(ad: String, soru: [Int])] = [("MEZAR BEKÇİSİ", [0, 1]), ("ÖLMEYEN KONT", [2, 3]), ("ÖRS KARDEŞLER", [4, 5]), ("ZANGOÇ", [7, 8]), ("BOĞULMUŞ BAŞRAHİP", [9, 9]), ("CELLADIN GÖLGESİ", [10, 11]), ("FIRTINA ATLISI", [12, 12]), ("ESKİ ÇIRAK", [13, 14])]
    static let tutYerine = [5: 6]         // tek silahta ⛓ sorusunun yerine

    /// Zangoç'un hareketleri evresinin temposundan üretilir: hazırlık ve seri aralığı hep tam vuruş
    private static var tempolu: [DusmanSaldiri] {
        BossKuralVeri.tempo.enumerated().flatMap { (n, t) -> [DusmanSaldiri] in
            let e = n == 2 ? 3...9 : n + 1...n + 1
            var l = [
                S.s("can", .zipla, t, 4, 40, 0...320, Kutu(-30, 0, 30, 20), 16, ek: n == 0 ? [t * 2] : [t * 2, t * 3], evre: e, zirhli: true, y: 120).ile3(.halka),
                S.s("savur", .karsila, t, 5, 34, 0...90, Kutu(-10, 0, 88, 64), 17, ilerle: [(t - 4, t + 2, 1100)], evre: e, zirhli: true),
                S.s("ikili", .karsila, t, 5, 38, 0...96, Kutu(-10, 0, 86, 64), 15, ilerle: [(t - 3, t + 2, 1000), (t * 2 - 4, t * 2 + 2, 1200)], ek: [t * 2], pay: 90, son: .zipla, evre: e, zirhli: true),
                S.s("can", .zipla, t, 4, 40, 0...320, Kutu(-30, 0, 30, 20), 15, ek: [t * 2, t * 7 / 2], pay: 90, evre: e, zirhli: true, y: 120).ile3(.halka).kos(.yeni),      // son vuruş yarım tempo gecikir
            ]
            if n > 0 { l.append(S.s("atla", .kac, t * 2, 6, 42, 80...330, Kutu(-46, 0, 46, 44), 22, agir: true, pay: 90, sicra: t * 2 - 36, evre: e, zirhli: true, y: 240)) }
            return l
        }
    }
    /// Taçsız: evre başına bir mühür. Birincide hazırlık ve seri aralığı tam vuruştur (BossKuralVeri.muhurTempo)
    private static var muhurlu: [DusmanSaldiri] {
        let t = BossKuralVeri.muhurTempo, kilic = Kutu(-10, 0, 106, 80), yer = Kutu(-50, 0, 108, 22), tepe = Kutu(-12, 0, 104, 96)
        return [
            // çan
            S.s("uclu", .karsila, t, 5, 38, 0...116, kilic, 17, ilerle: [(t - 4, t + 2, 1100), (t * 2 - 4, t * 2 + 2, 1100), (t * 3 - 4, t * 3 + 3, 1300)], ek: [t * 2, t * 3], evre: 1...1, zirhli: true),
            S.s("supur", .zipla, t, 5, 40, 0...340, Kutu(-50, 0, 60, 22), 17, ek: [t * 2], pay: 90, evre: 1...1, zirhli: true, y: 160).ile3(.halka),
            S.s("indir", .kac, t * 2, 6, 44, 0...120, tepe, 28, ilerle: [(t * 2 - 5, t * 2 + 1, 1100)], agir: true, pay: 80, evre: 1...1, zirhli: true),
            // su
            S.s("uclu", .karsila, 34, 5, 38, 0...112, kilic, 17, ilerle: [(31, 36, 1100), (58, 64, 1100)], ek: [62], evre: 2...2, zirhli: true, y: 90),
            S.s("yagmur", .kac, 46, 4, 42, 40...420, yok, 16, pay: 110, mermi: [MermiAt(kare: 22, tur: .buz, adet: 6, yayil: 52)], evre: 2...2, zirhli: true, y: 300),
            S.s("mizraklar", .zipla, 42, 4, 40, 40...420, yok, 18, pay: 80, mermi: [MermiAt(kare: 22, tur: .kanMizragi, adet: 5, yayil: 54, dy: 0)], evre: 2...2, zirhli: true, y: 300),
            S.s("indir", .kac, 48, 6, 46, 0...110, tepe, 27, ilerle: [(43, 49, 1100)], agir: true, pay: 70, evre: 2...2, zirhli: true, y: 90),
            // gölge: karanlıkta işaret geldiği yanda belirir
            S.s("kaybol", .karsila, 64, 6, 36, 0...420, kilic, 20, isinla: (10, 34), evre: 3...3, zirhli: true, y: 300),
            S.s("sahte", .karsila, 64, 6, 38, 0...116, kilic, 23, ilerle: [(60, 66, 1700)], pay: 110, evre: 3...3, zirhli: true),
            S.s("indir", .kac, 50, 6, 46, 0...112, tepe, 28, ilerle: [(45, 51, 1100)], agir: true, pay: 90, evre: 3...3, zirhli: true),
            S.s("supur", .zipla, 44, 5, 36, 0...112, yer, 20, pay: 80, evre: 3...3, zirhli: true),
            // fırtına
            S.s("sahte", .karsila, 46, 34, 40, 90...420, Kutu(-6, 0, 78, 74), 21, ilerle: [(46, 79, 2400)], pay: 130, evre: 4...9, zirhli: true, y: 200),
            S.s("uclu", .karsila, 32, 5, 38, 0...112, kilic, 17, ilerle: [(29, 34, 1100), (54, 60, 1100), (84, 91, 1300)], ek: [58, 89], son: .zipla, evre: 4...9, zirhli: true),
            S.s("hukum", .kac, 60, 6, 44, 80...420, Kutu(-60, 0, 60, 60), 28, agir: true, sicra: 24, evre: 4...9, zirhli: true, y: 300),
            S.s("mizraklar", .kac, 44, 4, 40, 40...420, yok, 18, pay: 80, mermi: [MermiAt(kare: 20, tur: .simsek, adet: 4, yayil: 84, dy: 0)], evre: 4...9, zirhli: true, y: 300),
            S.s("yagmur", .boz, 96, 4, 54, 0...500, yok, 19, pay: 70, bekleme: 30, mermi: [MermiAt(kare: 96, tur: .simsek, adet: 9, yayil: 48, dy: 0)], evre: 4...9, zirhli: true, y: 300, boz: 84),
            // Yeni Yolculuk +: iki hüküm art arda; son mühürde su da geri gelir (suAdim)
            S.s("hukum", .kac, 60, 6, 10, 60...420, Kutu(-60, 0, 60, 60), 26, agir: true, pay: 90, sicra: 24, evre: 4...9, zirhli: true, y: 300).kos(.yeni).sur("hukum"),
            S.s("sahte", .karsila, 64, 6, 10, 0...116, kilic, 20, ilerle: [(60, 66, 1700)], pay: 90, evre: 3...3, zirhli: true).kos(.yeni).sur("kaybol"),
        ]
    }
    /// Eski Çırak'ın öteki on silahı: (silah, hafif hazırlık, ağır hazırlık, hafif hasar, ağır hasar, hafifi ikili mi)
    private static let ciraklik: [(SilahAd, Int, Int, Int, Int, Bool)] = [(.hancer, 28, 42, 13, 24, true), (.tokmak, 40, 56, 21, 32, false), (.mizrak, 32, 46, 17, 27, false), (.zincir, 34, 46, 17, 26, false), (.yumruk, 28, 42, 13, 25, true), (.can, 36, 48, 17, 27, false), (.tabut, 38, 50, 17, 27, false), (.fener, 34, 46, 16, 25, false), (.testere, 32, 48, 15, 28, true)]
    private static var silahli: [DusmanSaldiri] {
        ciraklik.flatMap { s, ha, ag, hh, hg, iki in [
            alinti(s, .hafif1, .karsila, ha, 36, 0...92, hh, ilerle: [(ha - 4, ha + 2, 1000)] + (iki ? [(ha + 14, ha + 20, 1000)] : []), ek: iki ? [ha + 18] : []),
            alinti(s, .kosuv, .karsila, 30, 34, 80...260, hh + 2, ilerle: [(28, 39, 2500)]),
            alinti(s, .agir, .kac, ag, 44, 0...104, hg, ilerle: [(ag - 4, ag + 2, 1200)], agir: true, pay: 80),
        ] } + [
            alinti(.yay, .hafif1, .karsila, 34, 34, 70...420, 14, mermi: .ok),
            alinti(.yay, .agir, .zipla, 42, 40, 70...420, 17, mermi: .yerOku, pay: 80),
            alinti(.yay, .kosuv, .karsila, 30, 34, 0...200, 15, ilerle: [(28, 38, 2100)]),
        ]
    }
    /// Oyuncunun hareketinden boss saldırısı: aynı görseller, okunacak kadar uzun hazırlık
    private static func alinti(_ s: SilahAd, _ ad: HareketAd, _ i: Isaret, _ haz: Int, _ top: Int, _ m: ClosedRange<Int>, _ hasar: Int, ilerle: [(Int, Int, Int)] = [], ek: [Int] = [], mermi: Mermi.Tur? = nil, agir: Bool = false, pay: Int = 100) -> DusmanSaldiri {
        let h = SilahVeri.tablo[s.rawValue][ad.rawValue], etk = mermi != nil ? 3 : 5
        var n = 0, t = 0; while n < h.tut.count - 1, t < h.hazirlik { t += h.tut[n]; n += 1 }
        let on = Array(h.tut[0..<n]), top0 = max(1, on.reduce(0, +)); n = max(1, n)
        var tut = on.map { $0 * haz / top0 }; if tut.isEmpty { tut = [0] }; tut[tut.count - 1] += haz - tut.reduce(0, +)
        func g(_ k: Int) -> Int { h.sira?[k] ?? k }
        var sira = tut.indices.map(g), son = haz + etk; tut.append(etk); sira.append(g(n))
        for f in ek { let d = f - son; tut += [d / 2, d - d / 2, etk]; sira += [g(min(n + 1, h.tut.count - 1)), g(n - 1), g(n)]; son = f + etk }
        let kalan = n + 1 < h.tut.count ? Array((n + 1)..<h.tut.count) : [n]
        for (j, k) in kalan.enumerated() { tut.append(top * (j + 1) / kalan.count - top * j / kalan.count); sira.append(g(k)) }
        let k = mermi != nil ? Kutu(0, 0, 0, 0) : Kutu(-8, 0, sinirla(h.kutu.x1 + 14, 64, 112), max(56, h.kutu.y1))
        var r = DusmanSaldiri(gorsel: h.gorsel, hazirlik: haz, etkin: etk, toparlanma: son + top - haz - etk, tut: tut, sira: sira, ek: ek, isaret: i, menzil: m, kutu: k, hasar: hasar, agir: agir, ilerle: ilerle, mermi: mermi, agirlik: pay)
        r.zirhli = true; r.on = s.on; r.silah = s; r.hareket = ad; return r
    }
}
extension DusmanSaldiri {
    /// Serinin her vuruşunda iki yana halka
    func ile3(_ t: Mermi.Tur) -> DusmanSaldiri { var r = self; r.mermiler = temaslar.map { MermiAt(kare: $0, tur: t, adet: -2, dy: 0) }; return r }
    func kos(_ k: Kosul) -> DusmanSaldiri { var r = self; r.kosul = k; return r }
    /// Hareket bitince (boşa gitse de) adı verilen hareket başlar
    func sur(_ ad: String) -> DusmanSaldiri { var r = self; r.ardil = ad; return r }
    func gibi(_ on: String) -> DusmanSaldiri { var r = self; r.on = on; return r }
    func elinde(_ s: SilahAd, _ h: HareketAd = .hafif1) -> DusmanSaldiri { var r = self; r.silah = s; r.hareket = h; return r }
    /// Vuruştan sonraki poz bu kadar kare durur
    func bekle(_ n: Int) -> DusmanSaldiri { var r = self; let k = r.tut.count; r.tut[k - 1] += r.tut[k - 2] - n; r.tut[k - 2] = n; return r }
}
