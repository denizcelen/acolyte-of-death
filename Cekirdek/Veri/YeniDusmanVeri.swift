// İkinci prototipin 18 yeni düşmanı. Her tür tek bir soru sorar (docs/DUSMANLAR.md).
enum YeniDusman {
    /// Altı görselli saldırı: 0–2 hazırlık · 3 temas · 4 takip · 5 toparlanma. ek: serinin öteki vuruşları (2-3-4 yeniden oynar).
    static func s(_ g: String, _ i: Isaret, _ haz: Int, _ etk: Int, _ top: Int, _ m: ClosedRange<Int>, _ k: Kutu, _ hasar: Int, ilerle: [(Int, Int, Int)] = [], ek: [Int] = [], agir: Bool = false, pay: Int = 100, bekleme: Int = 14, mermi: [MermiAt] = [], sicra: Int? = nil, isinla: (Int, Int)? = nil, dalis: (Int, Int, Int)? = nil, dalga: Bool = false, son: Isaret? = nil, evre: ClosedRange<Int> = 1...9, zincir: Int? = nil, zirhli: Bool = false, y: Int = 56, ozel: OzelEtki? = nil, boz: Int = 30, kosul: Kosul = .yok) -> DusmanSaldiri {
        var tut = [haz * 35 / 100, haz * 45 / 100], sira = [0, 1, 2, 3], t = haz + etk
        tut.append(haz - tut[0] - tut[1]); tut.append(etk)
        for f in ek { let d = f - t; tut += [d / 2, d - d / 2, etk]; sira += [4, 2, 3]; t = f + etk }
        tut += [top * 45 / 100, top - top * 45 / 100]; sira += [4, 5]
        var r = DusmanSaldiri(gorsel: g, hazirlik: haz, etkin: etk, toparlanma: t + top - haz - etk, tut: tut, isaret: i, menzil: m, kutu: k, hasar: hasar)
        r.sira = sira; r.ek = ek; r.ilerle = ilerle; r.agir = agir; r.agirlik = pay; r.bekleme = bekleme; r.mermiler = mermi; r.sicra = sicra; r.isinla = isinla; r.dalis = dalis; r.yerDalgasi = dalga; r.sonIsaret = son; r.evre = evre; r.zincir = zincir; r.zirhli = zirhli; r.yMenzil = y; r.ozel = ozel; r.boz = boz; r.kosul = kosul
        return r
    }
    static let yok = Kutu(0, 0, 0, 0)
    static let tablo: [DusmanTur: DusmanSatir] = [
        // MEZARLIK
        .tazi: DusmanSatir(ad: "MEZAR TAZISI", gorsel: "tazi", canHV: 4, sinif: .hafif, malzeme: .kemik, hiz: 560, govde: Kutu(-14, 0, 14, 26), mesafe: 74...140, tehdit: 1, saldirilar: [
            s("atilma", .karsila, 26, 12, 34, 50...135, Kutu(-6, 2, 30, 28), 12, ilerle: [(26, 37, 1950)], bekleme: 26),
            s("isirma", .karsila, 26, 4, 32, 0...42, Kutu(0, 2, 36, 32), 11, ilerle: [(24, 29, 700)], bekleme: 20),
            s("ulu", .boz, 62, 3, 30, 0...260, yok, 0, pay: 170, bekleme: 50, y: 120, ozel: .ulu, boz: 10, kosul: .imza),
        ]),
        .kazmaci: DusmanSatir(ad: "KAZMACI", gorsel: "kazmaci", canHV: 15, sinif: .agir, malzeme: .et, hiz: 170, govde: Kutu(-13, 0, 13, 54), mesafe: 46...80, tehdit: 4, saldirilar: [
            s("indir", .kac, 48, 5, 48, 0...62, Kutu(-6, 0, 62, 66), 28, ilerle: [(43, 49, 620)], agir: true, dalga: true, zirhli: true),
            s("savur", .karsila, 42, 5, 40, 0...62, Kutu(-10, 0, 66, 56), 20, ilerle: [(38, 44, 800)], zirhli: true),
            s("kaz", .kac, 50, 5, 46, 0...120, Kutu(14, 0, 58, 26), 12, pay: 90, zirhli: true, ozel: .cukur, kosul: .imza),
        ]),
        .agitci: DusmanSatir(ad: "AĞITÇI", gorsel: "agitci", canHV: 6, sinif: .hafif, malzeme: .et, hiz: 210, govde: Kutu(-9, -4, 9, 38), uzak: true, mesafe: 100...170, tehdit: 3, saldirilar: [
            s("top", .karsila, 40, 3, 36, 60...280, yok, 12, bekleme: 50, mermi: [MermiAt(kare: 40, tur: .ruhTopu)], y: 160),
            s("koru", .boz, 72, 3, 40, 40...320, yok, 0, pay: 80, bekleme: 90, y: 200, ozel: .koru, boz: 24),
            s("koru", .boz, 84, 3, 44, 0...340, yok, 0, pay: 170, bekleme: 90, y: 240, ozel: .dirilt, boz: 24, kosul: .imza),
        ], ucan: 58),
        // OCAK
        .korKafa: DusmanSatir(ad: "KOR KAFA", gorsel: "korkafa", canHV: 3, sinif: .hafif, malzeme: .kemik, hiz: 300, govde: Kutu(-9, -8, 9, 14), mesafe: 60...120, tehdit: 1, saldirilar: [
            s("dalis", .karsila, 30, 22, 30, 20...190, Kutu(-10, -10, 12, 14), 12, bekleme: 20, dalis: (30, 51, 1250), y: 150),
        ], ucan: 40, patlar: true),
        .ors: DusmanSatir(ad: "ÖRS TAŞIYAN", gorsel: "ors", canHV: 15, sinif: .agir, malzeme: .zirh, hiz: 160, govde: Kutu(-14, 0, 14, 58), mesafe: 46...82, tehdit: 4, saldirilar: [
            s("indir", .kac, 46, 5, 50, 0...62, Kutu(-6, 0, 60, 66), 28, ilerle: [(41, 47, 680)], agir: true, dalga: true, zirhli: true),
            s("savur", .karsila, 40, 5, 40, 0...62, Kutu(-8, 0, 64, 58), 20, ilerle: [(36, 42, 900)], zirhli: true),
            s("tepme", .karsila, 30, 4, 34, 0...38, Kutu(0, 0, 40, 40), 12, ilerle: [(28, 33, 700)], pay: 60),
            s("at", .kac, 48, 4, 40, 70...240, yok, 22, pay: 100, bekleme: 12, mermi: [MermiAt(kare: 48, tur: .ors, dy: 56)], ozel: .orsAt, kosul: .imza),
        ], kabuk: 60),
        .zincirci: DusmanSatir(ad: "ZİNCİRCİ", gorsel: "zincirci", canHV: 9, sinif: .orta, malzeme: .et, hiz: 230, govde: Kutu(-10, 0, 10, 48), mesafe: 90...150, tehdit: 2, saldirilar: [
            s("cek", .tut, 40, 7, 40, 56...165, Kutu(10, 10, 168, 40), 9, bekleme: 24, zincir: 1, ozel: .cek),
            s("kes", .karsila, 28, 4, 34, 0...52, Kutu(-2, 0, 54, 50), 16, ilerle: [(25, 30, 700)]),
        ]),
        .yigin: DusmanSatir(ad: "KEMİK YIĞINI", gorsel: "yigin", canHV: 9, sinif: .orta, malzeme: .kemik, hiz: 180, govde: Kutu(-15, 0, 15, 40), mesafe: 50...110, tehdit: 2, saldirilar: [
            s("yuvar", .karsila, 32, 24, 36, 40...170, Kutu(-16, 0, 20, 36), 15, ilerle: [(32, 55, 1150)]),
            s("kus", .karsila, 38, 4, 36, 60...200, yok, 10, pay: 70, mermi: [MermiAt(kare: 38, tur: .tas, adet: 3, yayil: 260, dy: 30)]),
        ], bolun: (.yigincik, 2)),
        .yigincik: DusmanSatir(ad: "KEMİKÇİK", gorsel: "yigincik", canHV: 2, sinif: .hafif, malzeme: .kemik, hiz: 360, govde: Kutu(-8, 0, 8, 20), mesafe: 44...90, tehdit: 0, saldirilar: [
            s("sicra", .karsila, 30, 6, 30, 20...110, Kutu(-6, 0, 16, 24), 8, sicra: 14),
        ], kul: 3),
        // MANASTIR
        .rahip: DusmanSatir(ad: "BOĞULMUŞ RAHİP", gorsel: "rahip", canHV: 8, sinif: .hafif, malzeme: .et, hiz: 170, govde: Kutu(-10, 0, 10, 50), uzak: true, mesafe: 110...180, tehdit: 2, saldirilar: [
            s("dalga", .zipla, 42, 4, 40, 50...240, yok, 12, bekleme: 44, mermi: [MermiAt(kare: 42, tur: .dalga)], ozel: .yavaslat),
            s("dua", .kac, 44, 4, 44, 60...260, yok, 14, pay: 70, bekleme: 60, mermi: [MermiAt(kare: 30, tur: .buz, adet: 3, yayil: 46)]),
        ]),
        .buzSov: DusmanSatir(ad: "BUZ ŞÖVALYESİ", gorsel: "buzsov", canHV: 13, sinif: .orta, malzeme: .zirh, hiz: 210, govde: Kutu(-11, 0, 11, 52), onuKapali: true, mesafe: 54...92, tehdit: 3, saldirilar: [
            s("kilic", .karsila, 32, 4, 36, 0...58, Kutu(-2, 0, 58, 56), 19, ilerle: [(29, 34, 800)]),
            s("sapla", .karsila, 36, 5, 38, 40...100, Kutu(4, 12, 72, 34), 18, ilerle: [(34, 41, 1400)], pay: 80),
            s("cakma", .kac, 46, 5, 46, 0...56, Kutu(-8, 0, 56, 58), 27, ilerle: [(42, 47, 900)], agir: true, pay: 60, dalga: true),
        ]),
        .zipkinci: DusmanSatir(ad: "ZIPKINCI", gorsel: "zipkinci", canHV: 7, sinif: .hafif, malzeme: .et, hiz: 230, govde: Kutu(-9, 0, 9, 48), uzak: true, mesafe: 140...220, tehdit: 2, saldirilar: [
            s("firlat", .karsila, 40, 3, 40, 70...300, yok, 16, bekleme: 44, mermi: [MermiAt(kare: 40, tur: .zipkin)], ozel: .sapla),
            s("durt", .karsila, 28, 4, 34, 0...66, Kutu(6, 12, 70, 34), 12, ilerle: [(26, 30, 600)]),
        ]),
        .canTas: DusmanSatir(ad: "ÇAN TAŞIYAN", gorsel: "cantas", canHV: 16, sinif: .agir, malzeme: .zirh, hiz: 150, govde: Kutu(-14, 0, 14, 58), mesafe: 50...100, tehdit: 4, saldirilar: [
            s("can", .zipla, 50, 4, 46, 0...150, Kutu(-26, 0, 26, 18), 18, zirhli: true, y: 80, ozel: .cagir).ile(.halka),
            s("can", .boz, 66, 4, 44, 0...320, yok, 0, pay: 130, bekleme: 50, y: 160, ozel: .zirhla, boz: 40, kosul: .imza),
            s("savur", .karsila, 42, 5, 40, 0...62, Kutu(-8, 0, 64, 58), 21, ilerle: [(38, 44, 800)], zirhli: true),
        ]),
        // UÇURUM
        .karga: DusmanSatir(ad: "KARGA", gorsel: "karga", canHV: 2, sinif: .hafif, malzeme: .et, hiz: 420, govde: Kutu(-9, -6, 9, 10), mesafe: 70...140, tehdit: 1, saldirilar: [
            s("dalis", .karsila, 28, 26, 26, 30...210, Kutu(-8, -8, 14, 10), 9, bekleme: 34, dalis: (28, 53, 1500), y: 170),
        ], ucan: 74, kul: 6),
        .cellat: DusmanSatir(ad: "İKİZ CELLAT", gorsel: "cellat", canHV: 13, sinif: .orta, malzeme: .et, hiz: 220, govde: Kutu(-12, 0, 12, 56), mesafe: 54...96, tehdit: 3, saldirilar: [
            s("balta", .karsila, 38, 4, 38, 0...62, Kutu(-6, 0, 64, 62), 21, ilerle: [(34, 40, 900)]),
            s("ikili", .karsila, 34, 4, 40, 0...62, Kutu(-6, 0, 62, 60), 16, ilerle: [(31, 36, 800), (62, 68, 800)], ek: [66], pay: 80),
            s("indir", .kac, 48, 5, 48, 0...62, Kutu(-6, 0, 62, 70), 29, ilerle: [(43, 49, 800)], agir: true, pay: 60),
        ]),
        .avci: DusmanSatir(ad: "AVCI", gorsel: "avci", canHV: 7, sinif: .hafif, malzeme: .et, hiz: 250, govde: Kutu(-9, 0, 9, 50), uzak: true, mesafe: 150...240, tehdit: 2, saldirilar: [
            s("nisan", .karsila, 52, 3, 40, 60...340, yok, 20, bekleme: 60, mermi: [MermiAt(kare: 52, tur: .zipkin)], y: 90, ozel: .bekle),
            s("tepme", .karsila, 28, 4, 32, 0...42, Kutu(0, 0, 42, 42), 10, ilerle: [(26, 31, 700)]),
            s("tuzak", .kac, 34, 3, 32, 60...300, yok, 0, pay: 130, bekleme: 26, mermi: [MermiAt(kare: 34, tur: .kapan, dy: 30)], kosul: .imza),
        ]),
        // SARAY
        .muhafiz: DusmanSatir(ad: "SARAY MUHAFIZI", gorsel: "muhafiz", canHV: 15, sinif: .orta, malzeme: .zirh, hiz: 210, govde: Kutu(-11, 0, 11, 56), mesafe: 64...110, tehdit: 3, saldirilar: [
            s("sapla", .karsila, 34, 5, 36, 30...110, Kutu(4, 12, 84, 38), 20, ilerle: [(32, 39, 1200)]),
            s("supur", .zipla, 40, 5, 40, 0...76, Kutu(-20, 0, 78, 20), 20, ilerle: [(37, 42, 600)]),
            s("ikili", .karsila, 34, 4, 38, 0...80, Kutu(-4, 0, 74, 56), 17, ilerle: [(31, 36, 700), (56, 62, 900)], ek: [60], pay: 80, son: .zipla),
            s("karsi", .karsila, 26, 5, 40, 0...90, Kutu(4, 10, 82, 40), 17, ilerle: [(23, 30, 1300)], kosul: .kural),
        ]),
        .duellocu: DusmanSatir(ad: "DÜELLOCU", gorsel: "duellocu", canHV: 11, sinif: .orta, malzeme: .et, hiz: 330, govde: Kutu(-9, 0, 9, 52), mesafe: 60...110, tehdit: 3, saldirilar: [
            s("uclu", .karsila, 28, 3, 38, 0...78, Kutu(4, 14, 72, 40), 12, ilerle: [(26, 31, 900), (44, 50, 900), (64, 70, 1100)], ek: [48, 68]),
            s("hamle", .karsila, 36, 6, 38, 70...170, Kutu(4, 12, 74, 40), 18, ilerle: [(2, 14, -700), (35, 43, 2600)], pay: 80),
        ]),
        .buyucu: DusmanSatir(ad: "AYNALI BÜYÜCÜ", gorsel: "buyucu", canHV: 8, sinif: .hafif, malzeme: .et, hiz: 200, govde: Kutu(-9, 0, 9, 52), uzak: true, mesafe: 120...200, tehdit: 3, saldirilar: [
            s("top", .karsila, 38, 3, 38, 60...300, yok, 12, bekleme: 40, mermi: [MermiAt(kare: 38, tur: .ruhTopu, adet: 3, yayil: 300)], y: 120),
            s("kaybol", .karsila, 54, 4, 40, 0...260, Kutu(-2, 0, 44, 50), 15, bekleme: 40, isinla: (10, 34), y: 200),
        ]),
        .cirak: DusmanSatir(ad: "ÇÜRÜMÜŞ ÇIRAK", gorsel: "cirak", canHV: 14, sinif: .orta, malzeme: .et, hiz: 330, govde: Kutu(-9, 0, 9, 46), mesafe: 54...100, tehdit: 4, saldirilar: [
            s("uclu", .karsila, 28, 4, 40, 0...60, Kutu(-4, 0, 56, 62), 14, ilerle: [(25, 30, 800), (46, 52, 800), (72, 78, 1000)], ek: [50, 76]),
            s("kosu", .karsila, 30, 6, 36, 60...150, Kutu(-6, 0, 58, 44), 16, ilerle: [(28, 38, 1900)]),
            s("agir", .kac, 46, 5, 46, 0...70, Kutu(-10, 0, 76, 76), 28, ilerle: [(42, 48, 1000)], agir: true, pay: 60),
            // imza: son kullandığın yetenek hangi sınıftansa o (ImzaVeri.taklit)
            s("taklit", .karsila, 40, 4, 42, 50...280, yok, 14, pay: 260, mermi: [MermiAt(kare: 40, tur: .karaHilal, dy: 26)], kosul: .imza),
            s("taklit", .zipla, 44, 4, 44, 30...240, yok, 15, pay: 260, mermi: [MermiAt(kare: 20, tur: .kanMizragi, adet: 3, yayil: 40)], kosul: .imza),
            s("taklit", .kac, 48, 6, 46, 0...84, Kutu(-72, 0, 72, 70), 22, agir: true, pay: 260, kosul: .imza),
            s("taklit", .karsila, 36, 9, 42, 50...190, Kutu(-6, 0, 56, 44), 16, ilerle: [(35, 45, 2300)], pay: 260, kosul: .imza),
        ]),
    ]
}
extension DusmanSaldiri {
    /// Temasta iki yana yayılan mermi (çan halkası)
    func ile(_ t: Mermi.Tur, gec: Int = 0) -> DusmanSaldiri { var r = self; r.ozel = nil; r.mermiler = [MermiAt(kare: hazirlik + gec, tur: t, adet: -2, dy: 0)]; return r }
}
