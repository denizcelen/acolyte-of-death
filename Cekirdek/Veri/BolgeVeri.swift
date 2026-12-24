// Bölge taslağı: oda sırası, zemin ve dalgalar (docs/BOLUMLER.md). Oyuna aşama 2'de bağlanır; kurallarını test/main.swift denetler.
enum OdaTuru: String { case hareket, dovus, odul, nefes, kamp, araBoss, boss }
enum Tehdit: String, CaseIterable { case ayaklanan, kalkanli, okcu, tazi, kazmaci, agitci
    case duvarEli, orsTasiyan, kemikYigini, zincirci, korKafa, tasiyici
    case rahip, buzSovalyesi, canTasiyan, yansi, zipkinci, sis
    case karga, ipCambazi, ruzgarCadisi, ikizCellat, kanatliKalkan, avci
    case muhafiz, duellocu, ruhDokuyan, devZirh, aynaliBuyucu, curumusCirak
    /// Oda bütçesindeki tehdit puanı (docs/DUSMANLAR.md)
    var puan: Int { switch self { case .ayaklanan, .tazi: return 1; case .kalkanli, .okcu: return 2; case .agitci: return 3; case .kazmaci: return 4
        // 2–5. bölge puanları öneridir, tür yapılınca botla ayarlanır
        case .korKafa, .karga: return 1
        case .duvarEli, .kemikYigini, .zincirci, .rahip, .zipkinci, .sis, .ipCambazi, .kanatliKalkan, .avci: return 2
        case .tasiyici, .buzSovalyesi, .yansi, .ruzgarCadisi, .ikizCellat, .muhafiz, .duellocu, .ruhDokuyan, .aynaliBuyucu: return 3
        case .orsTasiyan, .canTasiyan, .curumusCirak: return 4
        case .devZirh: return 5 } }
}
/// Zemin parçası, piksel. Yükseklik zeminden ölçülür: zıplama en çok ~70, kaldırma için üstünde ≥90 boşluk gerekir.
enum ZeminParca { case sahanlik(x: Int, en: Int, y: Int), ucurum(x: Int, en: Int), sutun(x: Int), fener(x: Int), hac(x: Int)
    case duvar(x: Int), kor(x: Int, en: Int), zincir(x: Int), buz(x: Int, en: Int), su(y: Int), ip(x: Int, y: Int), ruzgar(yon: Int), ayna(x: Int) }
struct OdaTaslak {
    struct Yer { let tur: Tehdit, x: Int, y: Int; init(_ t: Tehdit, _ x: Int, _ y: Int = 0) { tur = t; self.x = x; self.y = y } }
    let no: Int, tur: OdaTuru, ad: String, en: Int, zemin: [ZeminParca], dalgalar: [[Yer]], butce: Int, not: String
    var puan: Int { dalgalar.joined().reduce(0) { $0 + $1.tur.puan } }
}
enum BolgeVeri {
    static let zipla = 70
    static let mezarlik: [OdaTaslak] = [
        .init(no: 1, tur: .hareket, ad: "AÇIK MEZAR", en: 900, zemin: [.hac(x: 180), .hac(x: 230), .sahanlik(x: 380, en: 90, y: 40), .ucurum(x: 520, en: 60), .hac(x: 660), .hac(x: 700), .hac(x: 740)], dalgalar: [], butce: 0, not: "Kırılan haçlar vuruşu ilk 10 saniyede tattırır; çukur zıplamayı, alçak kemer kaçınmayı öğretir."),
        .init(no: 2, tur: .dovus, ad: "İLK HASAT", en: 640, zemin: [.hac(x: 120)], dalgalar: [[.init(.ayaklanan, 430)], [.init(.ayaklanan, 500), .init(.ayaklanan, 90)]], butce: 3, not: "Kombo serbest; arkadan gelen görünerek doğar."),
        .init(no: 3, tur: .dovus, ad: "KAPALI TABUT", en: 560, zemin: [], dalgalar: [[.init(.kalkanli, 400)]], butce: 2, not: "Karşılama dersi: yavaş, tekrar eden itme."),
        .init(no: 4, tur: .kamp, ad: "KAMP", en: 700, zemin: [], dalgalar: [], butce: 0, not: "His odası, yeniden dağıtma; demirci kapalı."),
        .init(no: 5, tur: .dovus, ad: "İKİ YANLI", en: 660, zemin: [.fener(x: 330)], dalgalar: [[.init(.kalkanli, 440), .init(.ayaklanan, 90)], [.init(.ayaklanan, 560)]], butce: 4, not: "Kalkanlının arkası, Ayaklanan'ın hattı."),
        .init(no: 6, tur: .dovus, ad: "KULE DİBİ", en: 640, zemin: [.sahanlik(x: 480, en: 90, y: 52), .sutun(x: 470)], dalgalar: [[.init(.okcu, 530, 52)], [.init(.okcu, 70)]], butce: 4, not: "Sütun ağır vuruşla yıkılır, sahanlık çöker, okçu yere iner."),
        .init(no: 7, tur: .odul, ad: "GİZLİ MAHZEN", en: 460, zemin: [.hac(x: 200)], dalgalar: [], butce: 0, not: "Çift Hançer; silah değiştirme denemesi kukla üzerinde."),
        .init(no: 8, tur: .dovus, ad: "TAZI YOLU", en: 720, zemin: [], dalgalar: [[.init(.tazi, 520), .init(.tazi, 570)], [.init(.tazi, 80), .init(.tazi, 620)]], butce: 4, not: "Hız sınavı; ikinci çift iki yandan."),
        .init(no: 9, tur: .dovus, ad: "TÖREN ALANI", en: 700, zemin: [.fener(x: 350)], dalgalar: [[.init(.kalkanli, 440), .init(.okcu, 620)], [.init(.ayaklanan, 90)]], butce: 5, not: "İki soru birden: önce kim, nereden."),
        .init(no: 10, tur: .araBoss, ad: "MEZAR BEKÇİSİ", en: 620, zemin: [], dalgalar: [], butce: 0, not: "Demirci açılır, kampa kestirme: nefes yerine geçer."),
        .init(no: 11, tur: .dovus, ad: "AÇIK ÇUKUR", en: 640, zemin: [.ucurum(x: 0, en: 40), .ucurum(x: 600, en: 40)], dalgalar: [[.init(.kazmaci, 430)]], butce: 4, not: "İtince düşer; sen de düşersin."),
        .init(no: 12, tur: .dovus, ad: "AĞIT", en: 760, zemin: [.sahanlik(x: 590, en: 90, y: 52)], dalgalar: [[.init(.agitci, 560, 60), .init(.ayaklanan, 420), .init(.ayaklanan, 480)], [.init(.okcu, 640, 52), .init(.ayaklanan, 90)]], butce: 8, not: "Kalabalığın arkasındaki hedefe ulaş."),
        .init(no: 13, tur: .nefes, ad: "KAPI ÖNÜ", en: 480, zemin: [], dalgalar: [], butce: 0, not: "Mızrak, iksir dolumu, kayıt."),
        .init(no: 14, tur: .boss, ad: "ÖLMEYEN KONT", en: 620, zemin: [], dalgalar: [], butce: 0, not: "3 evre."),
    ]

    // Kemik Ocağı: itme ve duvara çarpma öne çıkar
    static let ocak: [OdaTaslak] = [
        .init(no: 1, tur: .hareket, ad: "AÇIK DAMAR", en: 860, zemin: [.kor(x: 300, en: 60), .zincir(x: 460), .duvar(x: 700)], dalgalar: [], butce: 0, not: "Sallanan zincirden geç; kor ızgaranın soluk aldığı anı bekle."),
        .init(no: 2, tur: .dovus, ad: "YERDEN GELEN", en: 560, zemin: [.duvar(x: 0), .duvar(x: 560)], dalgalar: [[.init(.duvarEli, 400)], [.init(.duvarEli, 250), .init(.ayaklanan, 480)]], butce: 5, not: "Yere bak: ilk pençe tek başına."),
        .init(no: 3, tur: .dovus, ad: "YANAN BAŞ", en: 560, zemin: [.duvar(x: 560)], dalgalar: [[.init(.korKafa, 420)], [.init(.korKafa, 440), .init(.korKafa, 120)], [.init(.kalkanli, 420), .init(.korKafa, 300)]], butce: 6, not: "İt, uzakta patlasın; Kalkanlı patlamayla açılır."),
        .init(no: 4, tur: .kamp, ad: "OCAK KAMPI", en: 600, zemin: [], dalgalar: [], butce: 0, not: "Demirci açık; Topuz burada."),
        .init(no: 5, tur: .dovus, ad: "DAR GEÇİT", en: 540, zemin: [.duvar(x: 0), .duvar(x: 540), .kor(x: 240, en: 50)], dalgalar: [[.init(.duvarEli, 270), .init(.korKafa, 430)], [.init(.korKafa, 110), .init(.kalkanli, 440)], [.init(.korKafa, 430)]], butce: 7, not: "Duvara çarptırınca iki kat denge."),
        .init(no: 6, tur: .dovus, ad: "KEMİK HARMANI", en: 640, zemin: [], dalgalar: [[.init(.kemikYigini, 430)], [.init(.kemikYigini, 480), .init(.kemikYigini, 120)], [.init(.kemikYigini, 430)]], butce: 8, not: "Bölünen kalabalığa geniş vuruş."),
        .init(no: 7, tur: .odul, ad: "SOĞUK FIRIN", en: 440, zemin: [.zincir(x: 220)], dalgalar: [], butce: 0, not: "Yetenek; kırılan duvarın ardında."),
        .init(no: 8, tur: .dovus, ad: "ZİNCİR ODASI", en: 640, zemin: [.zincir(x: 200), .zincir(x: 440)], dalgalar: [[.init(.zincirci, 480)], [.init(.zincirci, 520), .init(.korKafa, 300)], [.init(.zincirci, 100), .init(.kemikYigini, 440), .init(.korKafa, 520)]], butce: 10, not: "Çekilirken karşıla."),
        .init(no: 9, tur: .dovus, ad: "ÖRS", en: 600, zemin: [.duvar(x: 600)], dalgalar: [[.init(.orsTasiyan, 430)], [.init(.orsTasiyan, 440), .init(.korKafa, 110), .init(.korKafa, 200)]], butce: 10, not: "Denge kır, duvara yolla."),
        .init(no: 10, tur: .araBoss, ad: "ÖRS KARDEŞLER", en: 620, zemin: [.duvar(x: 0), .duvar(x: 620)], dalgalar: [], butce: 0, not: "İki kişilik sıra."),
        .init(no: 11, tur: .dovus, ad: "DÖNEN ÖLÜLER", en: 660, zemin: [], dalgalar: [[.init(.tasiyici, 520)], [.init(.tasiyici, 580), .init(.ayaklanan, 400), .init(.ayaklanan, 440)], [.init(.kemikYigini, 420)]], butce: 10, not: "Önce Taşıyıcı."),
        .init(no: 12, tur: .dovus, ad: "KOR KÖPRÜ", en: 660, zemin: [.kor(x: 200, en: 50), .kor(x: 420, en: 50)], dalgalar: [[.init(.duvarEli, 320), .init(.zincirci, 560)], [.init(.kemikYigini, 440), .init(.korKafa, 120)], [.init(.zincirci, 90), .init(.kemikYigini, 520)]], butce: 11, not: "Zemin de vurur."),
        .init(no: 13, tur: .nefes, ad: "SU BAŞI", en: 420, zemin: [], dalgalar: [], butce: 0, not: "İksir, kestirme."),
        .init(no: 14, tur: .dovus, ad: "OCAĞIN AĞZI", en: 700, zemin: [.duvar(x: 700), .kor(x: 340, en: 60)], dalgalar: [[.init(.tasiyici, 600), .init(.kemikYigini, 430)], [.init(.orsTasiyan, 440), .init(.korKafa, 110), .init(.korKafa, 560)]], butce: 11, not: "Öncelik ve denge birlikte."),
        .init(no: 15, tur: .boss, ad: "OCAK ANASI", en: 640, zemin: [.kor(x: 0, en: 60), .kor(x: 580, en: 60)], dalgalar: [], butce: 0, not: "Arenayı daraltan kor."),
    ]
    // Batık Manastır: kayarken vurmak, zıplama zamanı
    static let manastir: [OdaTaslak] = [
        .init(no: 1, tur: .hareket, ad: "DONUK AVLU", en: 860, zemin: [.buz(x: 200, en: 260), .ucurum(x: 520, en: 60)], dalgalar: [], butce: 0, not: "Kayarken zıpla; hız mesafeyi uzatır."),
        .init(no: 2, tur: .dovus, ad: "DUA", en: 600, zemin: [], dalgalar: [[.init(.rahip, 440)], [.init(.rahip, 500), .init(.ayaklanan, 380), .init(.ayaklanan, 110)], [.init(.kalkanli, 420)]], butce: 8, not: "Dalga yavaşlatır: kaçınma hakkını sakla."),
        .init(no: 3, tur: .dovus, ad: "UZUN KORİDOR", en: 760, zemin: [.buz(x: 200, en: 360)], dalgalar: [[.init(.zipkinci, 650)], [.init(.zipkinci, 680), .init(.rahip, 420)], [.init(.zipkinci, 80), .init(.ayaklanan, 400)]], butce: 9, not: "Hat değiştir."),
        .init(no: 4, tur: .kamp, ad: "ÇAN KULESİ ALTI", en: 600, zemin: [], dalgalar: [], butce: 0, not: "Kestirme, dağıtma."),
        .init(no: 5, tur: .dovus, ad: "BUZ KALKAN", en: 620, zemin: [.buz(x: 180, en: 260)], dalgalar: [[.init(.buzSovalyesi, 430)], [.init(.buzSovalyesi, 470), .init(.zipkinci, 580)], [.init(.rahip, 110)]], butce: 10, not: "Kalkanı ağır vuruş kırar."),
        .init(no: 6, tur: .dovus, ad: "SİSLİ NEF", en: 640, zemin: [], dalgalar: [[.init(.sis, 420)], [.init(.sis, 480), .init(.sis, 140)], [.init(.sis, 300), .init(.buzSovalyesi, 460)]], butce: 11, not: "Sesi dinle."),
        .init(no: 7, tur: .odul, ad: "SU ALTI MAHZENİ", en: 480, zemin: [.su(y: 30)], dalgalar: [], butce: 0, not: "Tılsım; su çekilince açılır."),
        .init(no: 8, tur: .dovus, ad: "YÜKSELEN SU", en: 660, zemin: [.su(y: 24), .sahanlik(x: 260, en: 120, y: 50)], dalgalar: [[.init(.rahip, 460), .init(.sis, 320)], [.init(.zipkinci, 590), .init(.sis, 120)], [.init(.buzSovalyesi, 440)]], butce: 11, not: "Su yükselince sahanlığa."),
        .init(no: 9, tur: .dovus, ad: "ÇAN", en: 640, zemin: [], dalgalar: [[.init(.canTasiyan, 430)], [.init(.canTasiyan, 460), .init(.rahip, 560)], [.init(.sis, 120)]], butce: 12, not: "Halkanın üstünden zıpla."),
        .init(no: 10, tur: .araBoss, ad: "ZANGOÇ", en: 640, zemin: [], dalgalar: [], butce: 0, not: "Halka ritmi."),
        .init(no: 11, tur: .dovus, ad: "YANSI", en: 620, zemin: [.buz(x: 160, en: 300), .ayna(x: 310)], dalgalar: [[.init(.yansi, 430)], [.init(.yansi, 460), .init(.rahip, 120)], [.init(.zipkinci, 560), .init(.rahip, 420)]], butce: 12, not: "Son hareketin sana döner."),
        .init(no: 12, tur: .dovus, ad: "KORO", en: 700, zemin: [], dalgalar: [[.init(.canTasiyan, 480), .init(.sis, 380)], [.init(.buzSovalyesi, 440), .init(.rahip, 600)], [.init(.sis, 120)]], butce: 13, not: "Ritim içinde öncelik."),
        .init(no: 13, tur: .nefes, ad: "KURU HÜCRE", en: 420, zemin: [], dalgalar: [], butce: 0, not: "İksir, kayıt."),
        .init(no: 14, tur: .dovus, ad: "BATIK SUNAK", en: 740, zemin: [.buz(x: 240, en: 260), .su(y: 20)], dalgalar: [[.init(.yansi, 440), .init(.zipkinci, 660)], [.init(.canTasiyan, 460), .init(.sis, 120)], [.init(.rahip, 600)]], butce: 13, not: "Kayan zeminde dört soru."),
        .init(no: 15, tur: .boss, ad: "BOĞULMUŞ BAŞRAHİP", en: 680, zemin: [.su(y: 16), .sahanlik(x: 120, en: 100, y: 50), .sahanlik(x: 460, en: 100, y: 50)], dalgalar: [], butce: 0, not: "Su yükselir, zemin değişir."),
    ]
    // Darağacı Uçurumu: hava dövüşü
    static let ucurum: [OdaTaslak] = [
        .init(no: 1, tur: .hareket, ad: "İLK İP", en: 760, zemin: [.ip(x: 240, y: 60), .ip(x: 420, y: 65), .ucurum(x: 180, en: 340)], dalgalar: [], butce: 0, not: "İpten ipe; düşen odanın başına döner."),
        .init(no: 2, tur: .dovus, ad: "SÜRÜ", en: 620, zemin: [], dalgalar: [[.init(.karga, 420)], [.init(.karga, 380), .init(.karga, 440), .init(.karga, 500)], [.init(.kalkanli, 420), .init(.okcu, 560), .init(.karga, 120)]], butce: 9, not: "Havada zincir kur."),
        .init(no: 3, tur: .dovus, ad: "TEPEDEKİ", en: 620, zemin: [.ip(x: 200, y: 65), .ip(x: 440, y: 65)], dalgalar: [[.init(.ipCambazi, 430)], [.init(.ipCambazi, 200), .init(.ipCambazi, 440)], [.init(.karga, 400), .init(.ayaklanan, 110), .init(.ayaklanan, 520)]], butce: 9, not: "Gölge yere düşünce kaç."),
        .init(no: 4, tur: .kamp, ad: "RÜZGÂR SIĞINAĞI", en: 560, zemin: [], dalgalar: [], butce: 0, not: "Kestirme."),
        .init(no: 5, tur: .dovus, ad: "KANAT ALTI", en: 640, zemin: [.sahanlik(x: 420, en: 120, y: 50)], dalgalar: [[.init(.kanatliKalkan, 440)], [.init(.kanatliKalkan, 480), .init(.karga, 380), .init(.karga, 420)], [.init(.ipCambazi, 200), .init(.kanatliKalkan, 440)]], butce: 10, not: "Alttan kaldır."),
        .init(no: 6, tur: .dovus, ad: "YAN RÜZGÂR", en: 640, zemin: [.ruzgar(yon: 1), .ucurum(x: 600, en: 40)], dalgalar: [[.init(.ruzgarCadisi, 460)], [.init(.ruzgarCadisi, 500), .init(.kanatliKalkan, 380)], [.init(.karga, 400), .init(.ipCambazi, 200)]], butce: 11, not: "Kenarı arkana alma."),
        .init(no: 7, tur: .odul, ad: "YUVA", en: 460, zemin: [.sahanlik(x: 180, en: 100, y: 60)], dalgalar: [], butce: 0, not: "Yetenek; havada iki hedefle açılır."),
        .init(no: 8, tur: .dovus, ad: "İKİZ RİTİM", en: 640, zemin: [], dalgalar: [[.init(.ikizCellat, 440)], [.init(.ikizCellat, 460), .init(.karga, 120), .init(.karga, 380)], [.init(.kanatliKalkan, 440), .init(.ipCambazi, 200)]], butce: 12, not: "İki ritmi ayır."),
        .init(no: 9, tur: .dovus, ad: "NİŞAN HATTI", en: 760, zemin: [.sahanlik(x: 600, en: 110, y: 52)], dalgalar: [[.init(.avci, 650)], [.init(.avci, 660), .init(.ikizCellat, 400)], [.init(.karga, 380), .init(.karga, 420), .init(.avci, 90)]], butce: 11, not: "Dururken vurulursun."),
        .init(no: 10, tur: .araBoss, ad: "CELLADIN GÖLGESİ", en: 640, zemin: [], dalgalar: [], butce: 0, not: "Sahte hazırlık."),
        .init(no: 11, tur: .dovus, ad: "ASILI KÖPRÜ", en: 700, zemin: [.ucurum(x: 0, en: 40), .ucurum(x: 660, en: 40), .ruzgar(yon: -1)], dalgalar: [[.init(.ruzgarCadisi, 540), .init(.karga, 400)], [.init(.ikizCellat, 440), .init(.avci, 600)], [.init(.kanatliKalkan, 400), .init(.karga, 200)]], butce: 12, not: "İt ve düşür."),
        .init(no: 12, tur: .dovus, ad: "İP ORMANI", en: 720, zemin: [.ip(x: 180, y: 65), .ip(x: 360, y: 65), .ip(x: 540, y: 65)], dalgalar: [[.init(.ipCambazi, 360), .init(.ipCambazi, 540), .init(.karga, 440)], [.init(.ruzgarCadisi, 600), .init(.kanatliKalkan, 420)], [.init(.avci, 90), .init(.karga, 400)]], butce: 13, not: "Yere değmeden bitirilebilir."),
        .init(no: 13, tur: .nefes, ad: "DARAĞACI DİBİ", en: 420, zemin: [], dalgalar: [], butce: 0, not: "İksir, kayıt."),
        .init(no: 14, tur: .dovus, ad: "SON İP", en: 760, zemin: [.ruzgar(yon: 1), .sahanlik(x: 560, en: 120, y: 52)], dalgalar: [[.init(.ikizCellat, 440), .init(.avci, 620)], [.init(.ruzgarCadisi, 600), .init(.kanatliKalkan, 440), .init(.karga, 380)], [.init(.ipCambazi, 360), .init(.avci, 90)]], butce: 15, not: "Hava, kenar, ritim birlikte."),
        .init(no: 15, tur: .boss, ad: "FIRTINA ATLISI", en: 760, zemin: [.ruzgar(yon: 1)], dalgalar: [], butce: 0, not: "Yarısı havada."),
    ]
    // Ölümsüzler Sarayı: düzen ve silah çiftinin sınavı
    static let saray: [OdaTaslak] = [
        .init(no: 1, tur: .hareket, ad: "AYNALI GİRİŞ", en: 860, zemin: [.ayna(x: 200), .buz(x: 300, en: 120), .kor(x: 500, en: 50), .ip(x: 640, y: 60)], dalgalar: [], butce: 0, not: "Dört bölgenin zemini kısa kısa."),
        .init(no: 2, tur: .dovus, ad: "NÖBET", en: 640, zemin: [], dalgalar: [[.init(.muhafiz, 430)], [.init(.muhafiz, 460), .init(.kalkanli, 380)], [.init(.muhafiz, 460), .init(.kalkanli, 110), .init(.ayaklanan, 540)]], butce: 14, not: "Erken vurma, aldat."),
        .init(no: 3, tur: .dovus, ad: "DÜELLO", en: 620, zemin: [], dalgalar: [[.init(.duellocu, 420)], [.init(.duellocu, 440), .init(.ayaklanan, 110), .init(.ayaklanan, 520)], [.init(.muhafiz, 440), .init(.okcu, 560)]], butce: 13, not: "Kaçma, karşıla."),
        .init(no: 4, tur: .kamp, ad: "TAHT ALTI", en: 600, zemin: [], dalgalar: [], butce: 0, not: "Son kamp."),
        .init(no: 5, tur: .dovus, ad: "DOKUMA", en: 680, zemin: [], dalgalar: [[.init(.ruhDokuyan, 560)], [.init(.ruhDokuyan, 600), .init(.muhafiz, 420)], [.init(.duellocu, 440), .init(.tazi, 110)]], butce: 13, not: "Bağı kes ya da kullan."),
        .init(no: 6, tur: .dovus, ad: "BOŞ ZIRH", en: 660, zemin: [.sutun(x: 330)], dalgalar: [[.init(.devZirh, 440)], [.init(.devZirh, 460), .init(.ruhDokuyan, 600)]], butce: 13, not: "Önce parça kır."),
        .init(no: 7, tur: .odul, ad: "KRALIN HAZİNESİ", en: 480, zemin: [], dalgalar: [], butce: 0, not: "Son yetenek ve donanım."),
        .init(no: 8, tur: .dovus, ad: "AYNALI SALON", en: 700, zemin: [.ayna(x: 120), .ayna(x: 580)], dalgalar: [[.init(.aynaliBuyucu, 520)], [.init(.aynaliBuyucu, 580), .init(.duellocu, 420)], [.init(.muhafiz, 440), .init(.okcu, 620)]], butce: 14, not: "Mermi geri döner: yakına gir."),
        .init(no: 9, tur: .dovus, ad: "BUZ VE KOR", en: 700, zemin: [.buz(x: 140, en: 180), .kor(x: 420, en: 60)], dalgalar: [[.init(.devZirh, 460), .init(.aynaliBuyucu, 600)], [.init(.duellocu, 420), .init(.ruhDokuyan, 620)]], butce: 14, not: "Eski zeminler, yeni kalabalık."),
        .init(no: 10, tur: .araBoss, ad: "ESKİ ÇIRAK", en: 640, zemin: [], dalgalar: [], butce: 0, not: "Aynı silahlarla düello."),
        .init(no: 11, tur: .dovus, ad: "ÇÜRÜMÜŞ DERS", en: 660, zemin: [], dalgalar: [[.init(.curumusCirak, 430)], [.init(.curumusCirak, 460), .init(.muhafiz, 120)], [.init(.duellocu, 440), .init(.kalkanli, 120)]], butce: 16, not: "Kendi hareketlerini tanı."),
        .init(no: 12, tur: .dovus, ad: "KRALIN SOFRASI", en: 760, zemin: [.fener(x: 250), .fener(x: 510)], dalgalar: [[.init(.ruhDokuyan, 640), .init(.muhafiz, 440)], [.init(.curumusCirak, 460), .init(.aynaliBuyucu, 620)], [.init(.karga, 400), .init(.karga, 440)]], butce: 15, not: "Fenerleri düşür."),
        .init(no: 13, tur: .nefes, ad: "SON KAPI", en: 420, zemin: [], dalgalar: [], butce: 0, not: "İksir, kayıt."),
        .init(no: 14, tur: .dovus, ad: "TAHT YOLU", en: 780, zemin: [.ayna(x: 390)], dalgalar: [[.init(.devZirh, 460), .init(.kalkanli, 120)], [.init(.curumusCirak, 460), .init(.ruhDokuyan, 660)], [.init(.duellocu, 440)]], butce: 17, not: "Öğrenilen her şey."),
        .init(no: 15, tur: .boss, ad: "ÖLÜMSÜZ KRAL", en: 700, zemin: [], dalgalar: [], butce: 0, not: "3 evre."),
    ]
    static let bolgeler = [mezarlik, ocak, manastir, ucurum, saray]
}
