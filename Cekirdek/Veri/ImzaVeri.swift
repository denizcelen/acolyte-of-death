// İmza hareketler: her düşmanın tek numarası, cevabı ve sayıları. Saldırıları: DusmanVeri, YeniDusmanVeri, BolgeDusmanVeri · davranış: Dovus/Imza.swift, Dovus/Bolgesel.swift · çizim: Arayuz/ImzaCiz.swift
struct ImzaBilgi { var imza: String, cevap: String }      // ilk karşılaşmada bir kez, test odasında hep görünür
enum ImzaVeri {
    static let bilgi: [DusmanTur: ImzaBilgi] = [
        .ayaklanan: .init(imza: "YERDEN BACAĞINA TUTUNUR", cevap: "Silah değiştir ya da üstünden atla."),
        .kalkanli: .init(imza: "İKİSİ YAN YANA DUVAR ÖRER", cevap: "Üstünden atla, arkadan ayır."),
        .okcu: .init(imza: "GÖĞE OK YAĞDIRIR", cevap: "Gölgelerin üstüne düşmanı çek."),
        .tazi: .init(imza: "SÜRÜ BAŞI ULUR", cevap: "Önce onu sustur."),
        .kazmaci: .init(imza: "ÇUKUR AÇAR", cevap: "Onu kendi çukuruna it."),
        .agitci: .init(imza: "ÖLENİ DİRİLTİR", cevap: "Yetiş, ağıtını boz."),
        .korKafa: .init(imza: "PATLAMASI HERKESE İŞLER", cevap: "Kalabalığa doğru savur."),
        .ors: .init(imza: "ÖRSÜNÜ FIRLATIR", cevap: "Eli boşken yüklen."),
        .zincirci: .init(imza: "SENİ TUTAR, BAŞKASI VURUR", cevap: "Silah değiştir, zincir kopar."),
        .yigin: .init(imza: "KEMİKLERİ YENİDEN KURULUR", cevap: "Kemikçikleri hızla temizle."),
        .yigincik: .init(imza: "İKİSİ BİRLEŞİP YIĞIN OLUR", cevap: "Buluşmadan birini biç."),
        .rahip: .init(imza: "SUYU YAVAŞLATIR", cevap: "Buz değen su donar, düşmanı tutar."),
        .buzSov: .init(imza: "KALKANI MERMİYİ GERİ YOLLAR", cevap: "Arkadan ya da ağır vur."),
        .zipkinci: .init(imza: "ZIPKINI DUVARDA KALIR", cevap: "Üstüne bas, basamak yap."),
        .canTas: .init(imza: "ÇANI ÖTEKİLERİ ZIRHLAR", cevap: "Çalmadan hazırlığını kır."),
        .karga: .init(imza: "KÜLÜNÜ KAPIP KAÇAR", cevap: "Kovala: biçersen iki katı döner."),
        .cellat: .init(imza: "YARI CANDA İKİYE AYRILIR", cevap: "Birini bitir, öteki şaşırır."),
        .avci: .init(imza: "KAPAN KURAR", cevap: "Kapanı düşmana bastır."),
        .muhafiz: .init(imza: "İLK VURUŞUNU KARŞILAR", cevap: "Ağırı başlat, kaçarak iptal et."),
        .duellocu: .init(imza: "SELAM VERİR", cevap: "Beklersen teke tek. Vurursan hile."),
        .buyucu: .init(imza: "İKİ KOPYASI ÇIKAR", cevap: "Gölgesi olan gerçeğidir."),
        .cirak: .init(imza: "SON YETENEĞİNİ KULLANIR", cevap: "Önce zayıf yeteneğini harca."),
        .usak: .init(imza: "DOSTUNUN KANINI İÇER", cevap: "Yaralıyı bitir ya da içişini boz."),
        .korukcu: .init(imza: "HAVAYLA İTER, ALEVİ UZATIR", cevap: "Rüzgarı arkana al."),
        .madenci: .init(imza: "TAVANDAN ÜSTÜNE İNER", cevap: "Yukarı bak, toz dökülünce çekil."),
        .nobetci: .init(imza: "SIRTINI DÖNÜNCE YÜRÜR", cevap: "Yüzünü ona dönük tut."),
        .dipteki: .init(imza: "SUYUN ALTINDAN YAKALAR", cevap: "Çıktığı anı bekle."),
        .ipteki: .init(imza: "İPTE SALLANIP VURUR", cevap: "İpini ötekilerin üstünde kes."),
        .yildirimci: .init(imza: "ŞİMŞEĞİ ÇUBUĞA İNDİRİR", cevap: "Düşmanı çubuğun yanına çek."),
        .sancaktar: .init(imza: "SANCAĞI HERKESİ ATILTIR", cevap: "Sancağı devir."),
        .yansima: .init(imza: "HAREKETİNİ TERS YAPAR", cevap: "Duvara, çukura, kapana sür."),
        .soytari: .init(imza: "ÜÇ BIÇAK ÇEVİRİR", cevap: "Karşıladığın senin olur, geri at."),
        .yalan: .init(imza: "SANDIK GİBİ BEKLER", cevap: "Kapağı nefes alana önce sen vur."),
        .suskun: .init(imza: "ÇEVRESİNDE YETENEK SUSAR", cevap: "Halkasından çık ya da dengesini kır."),
    ]
    /// Bir bölümün ya da bölgesinin yerlisi: bir tür en çok iki bölümde. Bölüm 10 karışıktır, yerlisi yalnız Yansıma. Denetim: test "imza"
    static let yerli: [DusmanTur: [Int]] = [
        .ayaklanan: [1, 2], .kalkanli: [1, 2], .okcu: [1, 2], .tazi: [1, 2], .kazmaci: [1, 2], .agitci: [2, 6], .usak: [2],
        .korKafa: [3, 4], .ors: [3, 4], .zincirci: [3, 4], .yigin: [3, 4], .korukcu: [3], .madenci: [4],
        .rahip: [5, 6], .buzSov: [5, 6], .zipkinci: [5, 6], .canTas: [5, 6], .nobetci: [5], .dipteki: [6],
        .karga: [7, 8], .cellat: [7, 8], .avci: [7, 8], .ipteki: [7], .yildirimci: [8],
        .muhafiz: [9, 11], .duellocu: [9, 11], .buyucu: [9, 11], .cirak: [9, 11], .sancaktar: [9], .yansima: [10], .soytari: [11], .yalan: [22], .suskun: [23],
    ]
    static let ogretAra = 900                     // alan dışında yeni bir imza tanıtıldıktan sonra ikincisi bu kadar bekler
    // Ayaklanan: yerde yatarken kare başına tutunma yüzdesi, sonra bekleme · Kalkanlı: duvarın kurulduğu ve bozulduğu uzaklık, dağılınca bekleme, dönmesi, hızı
    static let tutunma = 14, tutunKare = 18...25, tutunBekle = 260, tutunUzak = 104, tutunDur = 26      // sürünerek yetişir, bacağına gelince durur
    static let duvarKur = 30, duvarBoz = 46, duvarAra = 27, duvarBekle = 260, duvarDonus = 46, duvarHiz = 55
    // Okçu: gölge sayısı ve arası; düşene değince düşmanın kaybettiği can (yüzde) ve denge (bütün ortak tehlikeler)
    static let yagmurSay = 5, yagmurAra = 40, ortakCan = 22, ortakDenge = 45
    // Tazı: ulumanın erişimi, süresi, hızı (yüzde)
    static let uluUzak = 320, uluSure = 420, uluHiz = 145
    // Kazmacı: çukurun yarısı, ömrü, düşene denge ve can (yüzde), kenardakini ağır vuruşun ittiği (piksel)
    static let cukurYar = 18, cukurSure = 1100, cukurCan = 14, cukurHasar = 9, cukurIt = 11
    // Ağıtçı: ölünün beklediği süre, dirilenin canı (yüzde), erişim · Kor Kafa: savruluş, fitil, patlama
    static let oluSure = 900, dirilCan = 50, dirilUzak = 320
    static let korSavur = 1500, korFitil = 34, korYar = 50, korHasar = 34, korDenge = 60
    // Örs: eli boş kaldığı en az süre · Zincirci: başkası varken tutuş ve çağırdığı uzaklık · Yığın: birleşme süresi, son birleşme, yeniden kurulanın canı
    static let orsBekle = 230, orsKal = 1500, tutUzun = 96, firsatUzak = 210
    static let birlesBas = 120, birlesSon = 46, birlesUzak = 280, birlesCan = 60
    // Rahip: birikintinin yarısı, ömrü, donuk kaldığı süre · Zıpkın: basamağın boyu, ömrü, sayısı · Çan zırhı: süre, kesilen hasar
    static let suYar = 30, suSure = 560, buzSure = 420, buzDenge = 30
    static let zipkinBoy = 34, zipkinSure = 900, zipkinSay = 4, zirhSure = 420, zirhKes = 40
    // Karga: kaptığı kül (sekizde bir, en az, bölüm başına en çok), kaçış süresi · Cellat: ayrılınca kalan canın payı
    static let kargaEnAz = 6, kargaEnCok = 14, kargaKacis = 620, cellatPay = 62
    // Avcı: aynı anda kapan, kurulma, ömür · Muhafız: karşılama duruşu, yanında durma payı, sonra bekleme, boşa çıkınca açık
    static let kapanSay = 2, kapanKur = 34, kapanSure = 1500, kapanHasar = 13
    static let durusSure = 40, durusPay = 34, durusBekle = 260, durusAcik = 48
    // Düellocu: selam süresi ve uzaklığı, düello en çok, ötekilerin durduğu aralık · Büyücü: ayna arası, kaybolma, kopyanın ömrü, yer payı
    static let selam = 84, selamUzak = 170, duelloSure = 1500, duelloAra = 130...200, hileDenge = 60
    static let aynaAra = 230, aynaKayip = 26, aynaOmur = 620, aynaYer = [-130, 130, -215, 215, -70, 70]
    // Yarasız sayılmayan dost: Uşak bu yüzdenin altındakinden içer; dostun yitirdiği, uşağın kazandığı (yüzde)
    static let icEsik = 80, icAlir = 24, icVerir = 45, icUzak = 250
    // Körükçü: üfleme erişimi, itişi (oyuncu, düşman), alevin uzadığı en çok yarı, uzayan tuzak alevi
    static let ufleUzak = 210, ufleIt = 440, ufleDusman = 300, alevYar = 40, alevEk = 30
    // Asılı Madenci: tavan aralığı, tavanda hızı, yerde kalışı · Donmuş Nöbetçi: görüş, heykelken kesilen hasar, artan denge, kırılınca hızı
    static let tavanEn = 96, tavanCok = 190, tavanHiz = 210, yerdeKal = 260, dusHiz = 2200
    static let bakUzak = 320, heykelHasar = 45, heykelDenge = 170, kirikHiz = 210
    // Dipteki: dışarıda kalışı, dalışı · İpteki: ipin boyu, salınım (dururken, vururken), dönem, kesilip düşünce verdiği
    static let dipYol = 14, dipHiz = 430          // Dipteki: vuruştan kaç kare önce yerinde kalır, suyun altındaki hızı
    static let disarida = 130, dalis = 22, ipBoy = 118, ipYuksek = 20, ipSalla = 14, ipSavur = 78, ipDonem = 150, ipHasar = 30, ipDenge = 70, ipYar = 36
    // Yıldırımcı: çubuk sayısı, ömrü, attığı en uzak · Sancaktar: sancağın erişimi, ömrü, devrilme vuruşu, atılış aralığı ve arası
    static let cubukSay = 2, cubukSure = 900, cubukUzak = 170, sancakUzak = 230, sancakSure = 1500, sancakCan = 2, atilYer = 76...175, atilBekle = 210
    // Yansıma: kaç kare koşunca duvarda çatlar, sonra bekleme, vuruşuna uzaklık · Soytarı: bıçak, yenileme, geri atılan bıçağın hasarı
    static let catlaKosu = 12, catlaBekle = 220, yansiUzak = 104, bicakSay = 3, bicakYenile = 280, bicakHasar = 24
    // Yalan Sandık: ağzını açtığı uzaklık, nefes arası, uyurken yediği vuruş (yüzde) · Suskun: susturan halkanın yarısı, ağzını kapatırsa süresi ve götürdüğü Ruh
    static let yalanUzak = 32, yalanNefes = 190, yalanPusu = 170, susUzak = 110, susSure = 300, susRuh = 100
    /// Çürümüş Çırak'ın taklidi: yeteneğin sınıfı → saldırı sırası (taklitBas + 0 atılan, 1 yerden çıkan, 2 çevresine, 3 atılma)
    static let taklitBas = 3
    static let taklit: [SilahAd: [Int]] = [.tirpan: [0, 0], .hancer: [3, 3], .tokmak: [1, 2], .mizrak: [3, 1], .zincir: [2, 0], .yumruk: [3, 2], .yay: [1, 0], .can: [2, 0], .tabut: [2, 1], .fener: [3, 2], .testere: [3, 2]]
    static let seckinCan = 130                    // yolculuğun adlı seçkinleri: huyunun can yüzdesinin üstüne
}
