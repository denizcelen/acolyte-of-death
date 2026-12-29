// Silahların kuralı, yetenek işi ve silah ağacı (docs/DOVUS.md §6, docs/GELISIM.md). Davranış Dovus/Kurallar.swift'te, hareketler SilahVeri'de.
/// Her yeteneğin tek işi; menüde adının yanında yazar
enum Is: Int, CaseIterable { case boz, topla, kurtul, yaklas, alan
    var ad: String { ["BOZAR", "TOPLAR", "KURTARIR", "YAKLAŞIR", "ALAN KAPATIR"][rawValue] }
}
/// +3'te seçilen biçim: silahın oynanışını değiştirir. Sayılar yüzde; menzil piksel (kısa biçim menzili kısaltmaz, izle kutu ayrılmasın)
struct Bicim { var ad: String, acik: String, hiz = 100, hasar = 100, denge = 100, menzil = 0, zirh = false }
struct Gelistirme { var ad: String, acik: String }
struct SilahKural {
    var ad: String, acik: String         // oyuncunun öğreneceği tek kural
    var isler: [Is]                      // birinci ve ikinci yeteneğin işi
    var guclu: String                    // +1
    var bicim: [Bicim]                   // +3: A, B
    var gel: [Gelistirme]                // +4: birinci ya da ikinci yetenek büyür
    var usta: String                     // +5: Büyük Hasat değişir
}
enum KuralVeri {
    static let yetenekHasar = 300, yetenekDenge = 160      // yetenek, harcadığı Ruh'a değsin: hareketin hasarı ve denge hasarı (yüzde)
    static let basamak = ["KURAL GÜÇLENİR", "İKİNCİ YETENEK", "BİÇİM SEÇ", "YETENEĞİ GELİŞTİR", "USTALIK"]
    static let hepsi: [SilahKural] = [
        SilahKural(ad: "İZ", acik: "Parladığı an basılan üçüncü vuruş düşmanda iz bırakır. Ağır vuruş bütün izleri aynı anda biçer.", isler: [.alan, .topla], guclu: "Parlayan vuruş iki iz bırakır.",
                   bicim: [Bicim(ad: "UZUN SAP", acik: "Ağır ve uzun. Parlayan vuruş çevredeki herkese iz bırakır.", hiz: 88, hasar: 112, menzil: 12), Bicim(ad: "ÇİFT AĞIZ", acik: "Hızlı ve hafif. Zincirin ikinci vuruşu da iz bırakır.", hiz: 124, hasar: 82)],
                   gel: [.init(ad: "İKİZ HİLAL", acik: "Hilal iki yana birden uçar."), .init(ad: "AÇ ÇARK", acik: "Çarkın topladığı her iz yarım Ruh verir.")], usta: "Büyük Hasat ekrandaki herkese üç iz atar ve hepsini biçer."),
        SilahKural(ad: "DİKİŞ", acik: "Arkadan her vuruş bir dikiş atar. Silah değiştirince bütün dikişler birden sökülür.", isler: [.yaklas, .kurtul], guclu: "Dikişler daha derin: söküm %40 sert, sınır 12.",
                   bicim: [Bicim(ad: "İĞNE", acik: "Önden vuruş da dikiş atar, vuruşlar hafifler.", hasar: 84), Bicim(ad: "KASAP", acik: "Ağır vuruş da dikişleri söker. Yavaş ve sert.", hiz: 88, hasar: 116)],
                   gel: [.init(ad: "BİN BİR KESİK", acik: "Bin Kesik her değişte iki dikiş atar."), .init(ad: "ARKADAKİ GÖLGE", acik: "Gölge Adımı ayrıldığın yerde patlayan bir gölge bırakır.")], usta: "Büyük Hasat'ın her vuruşu dikiş atar, sonunda hepsi sökülür."),
        SilahKural(ad: "KURULUŞ", acik: "Basılı tutunca üç tık duyarsın. Tam tıkta bırakan bir vuruş yutar ve çok sert iner. Kaçıran sıradan vurur.", isler: [.boz, .yaklas], guclu: "Tık penceresi genişler.",
                   bicim: [Bicim(ad: "ÖRS", acik: "Ağır ve zırhlı: hafif vuruşlar seni bozamaz.", hiz: 86, hasar: 122, denge: 125, zirh: true), Bicim(ad: "ÇEKİÇ", acik: "İki kat hızlı, vuruşlar hafifler.", hiz: 190, hasar: 58, denge: 58)],
                   gel: [.init(ad: "UZUN YARIK", acik: "Deprem'in yarığı iki kat uzağa gider."), .init(ad: "ARDÇI", acik: "Meteor'un indiği yer az sonra bir kez daha patlar.")], usta: "Büyük Hasat önüne ve arkana patlayan üç mezar taşı diker."),
        SilahKural(ad: "UÇTA KAL", acik: "Ucuyla vurdukça hızlanırsın. Dibine girilince hız sıfırlanır. Düşmana doğru zıplayınca sırıkla üstünden atlarsın.", isler: [.kurtul, .alan], guclu: "Hız iki basamak daha artar.",
                   bicim: [Bicim(ad: "SIRIK", acik: "Daha uzun. Üstünden atlayınca inişin çevreyi sarsar.", hiz: 94, menzil: 14), Bicim(ad: "KISA MIZRAK", acik: "Çevik. Dibine girilince hızın yarısı kalır.", hiz: 118, hasar: 86)],
                   gel: [.init(ad: "ÇATAL YILDIRIM", acik: "Hamlenin yolunda iki patlama kalır."), .init(ad: "KEMİK ÇİT", acik: "Kazıklar iki yana birden yükselir.")], usta: "Büyük Hasat hızını doldurur, beş saniye düşmez."),
        SilahKural(ad: "BAĞ", acik: "Kanca takılı kalır. Yön ve saldır: yakaladığını ötekilere savurursun, ağırsa kendini ona çekersin.", isler: [.boz, .topla], guclu: "Savrulan %50 sert çarpar, bağ uzun sürer.",
                   bicim: [Bicim(ad: "KISA ZİNCİR", acik: "Çok hızlı döner, vuruşlar hafifler.", hiz: 126, hasar: 84), Bicim(ad: "GEMİ ÇAPASI", acik: "Yavaş ve sert. Bağladığın düşman yerinden kalkamaz.", hiz: 86, hasar: 118, denge: 120)],
                   gel: [.init(ad: "SAVURAN GİRDAP", acik: "Girdap bitince topladıklarını dışa savurur."), .init(ad: "ÇOK UÇLU KANCA", acik: "Kanca önündeki üç düşmanı birden bağlar.")], usta: "Büyük Hasat'ın çektiği herkes bağlanır, sonunda hepsi savrulur."),
        SilahKural(ad: "SAPLANAN OK", acik: "Oklar düşmanda kalır. Tam gerilen ağır atış değince ekrandaki bütün oklar patlar.", isler: [.alan, .alan], guclu: "Düşmanda 12 ok kalır, patlama büyür.",
                   bicim: [Bicim(ad: "KURMALI YAY", acik: "Her ok iki sayılır. Yavaş.", hiz: 82, hasar: 106), Bicim(ad: "AVCI YAYI", acik: "Hızlı. Hafif atışlarda yürüyebilirsin.", hiz: 128, hasar: 80)],
                   gel: [.init(ad: "BİTMEYEN YAĞMUR", acik: "Ok yağmuru iki kat uzun sürer."), .init(ad: "DİKENLİ OK", acik: "Delici ok her düşmana dört ok saplar.")], usta: "Büyük Hasat'ın okları saplanır ve yağmur bitince hepsi patlar."),
        SilahKural(ad: "NABIZ", acik: "Her karşılama yumruğunu ısıtır. Sıcakken zincirin bitmez. Soğuyunca vuruşların zayıflar.", isler: [.boz, .alan], guclu: "Nabız daha uzun sürer.",
                   bicim: [Bicim(ad: "DEMİR ELDİVEN", acik: "Nabız iki kat yavaş soğur, vuruşlar sertleşir.", hiz: 90, hasar: 110, denge: 115), Bicim(ad: "ÇIPLAK KEMİK", acik: "Hızlı. Son anda kaçmak da ısıtır.", hiz: 122, hasar: 86)],
                   gel: [.init(ad: "ISITAN YÜZ", acik: "Yüz Yumruk'un her değişi nabzı besler."), .init(ad: "PATLAYAN MERMİ", acik: "Fırlattığın düşman çarptığı yerde patlar.")], usta: "Büyük Hasat nabzı doldurur, sekiz saniye soğumaz."),
        SilahKural(ad: "RİTİM", acik: "Çanın bir temposu var: ses, titreşim ve ayağındaki çizgiler. Tempoda basılan vuruş dalga yayar ve zinciri uzatır. Tempo dışı zayıftır.", isler: [.boz, .alan], guclu: "Tempo penceresi genişler.",
                   bicim: [Bicim(ad: "KULE ÇANI", acik: "Tempo ağırlaşır, dalga iki kat sert ve geniş olur.", hiz: 88, hasar: 120, denge: 125), Bicim(ad: "EL ÇANI", acik: "Tempo hızlanır, dalga iki yana yayılır.", hiz: 126, hasar: 78)],
                   gel: [.init(ad: "YANKILI ÇINLAMA", acik: "Büyük Çınlama iki yana dalga yollar."), .init(ad: "UZUN AĞIT", acik: "Ağıt üç vuruş daha sürer.")], usta: "Büyük Hasat'tan sonra sekiz saniye her vuruşun tempoda sayılır."),
        SilahKural(ad: "SAKLAMA", acik: "Siperde yediğin hasar tabutta birikir, bırakınca geri çıkar. Taşarsa tabut kırılır.", isler: [.topla, .kurtul], guclu: "Tabut yarı yarıya daha çok alır.",
                   bicim: [Bicim(ad: "KURŞUN TABUT", acik: "Çok alır, çok sert iner. Yavaş, zırhlı.", hiz: 86, hasar: 114, denge: 120, zirh: true), Bicim(ad: "BOŞ TABUT", acik: "Az alır ama siperde yürürsün, salınan hasar artar.", hiz: 116, hasar: 86)],
                   gel: [.init(ad: "ÇİVİLİ KAPAK", acik: "Kapağın çektiği düşmanın dengesi çok bozulur."), .init(ad: "SON UYKU", acik: "Gömü 12 can verir.")], usta: "Büyük Hasat tabutu doldurur ve ruhları çevrene salar."),
        SilahKural(ad: "EMİR", acik: "Hayalet vurur, sen yerini ve hedefini seçersin. Saldır: yakınındakine. Ağır: arkasına geçer. Sen kaçarken o saldırır.", isler: [.kurtul, .boz], guclu: "Hayalet %20 sert vurur.",
                   bicim: [Bicim(ad: "İKİ RUH", acik: "İkinci bir hayalet her emri öbür yandan yineler.", hiz: 92, hasar: 82), Bicim(ad: "AÇ RUH", acik: "Hızlı. Hayaletin her üçüncü vuruşu can verir.", hiz: 122, hasar: 88)],
                   gel: [.init(ad: "BOŞ KALAN YER", acik: "Yer değiştirince ayrıldığın yer patlar."), .init(ad: "ÇİFT PARLAMA", acik: "Parla hayaletin olduğu yerde de çakar.")], usta: "Büyük Hasat dört hayalet birden çağırır."),
        SilahKural(ad: "ISINMA", acik: "Basılı tuttukça keser ve ısınır. Tam sıcakta bırakmak patlatır, geç kalmak testereyi kilitler.", isler: [.yaklas, .alan], guclu: "Tam sıcak penceresi genişler.",
                   bicim: [Bicim(ad: "KÖR DİŞ", acik: "Yavaş ısınır, her diş sert keser.", hasar: 124, denge: 120), Bicim(ad: "KIZGIN DİŞ", acik: "İki kat çabuk ısınır, küçük ve sık patlar.", hiz: 112, hasar: 84)],
                   gel: [.init(ad: "UZUN BİÇME", acik: "Biçme daha uzağa sürer ve ısıtır."), .init(ad: "KOR HALKASI", acik: "Soğutma'nın ateşi daha geniş ve uzun yanar.")], usta: "Büyük Hasat testereyi altı saniye tam sıcakta tutar, kilitlenmez."),
    ]
    // sayılar
    static let menzil = 330                                             // iz, dikiş ve ok sökümünün uzağı (ekran)
    static let izEnCok = 5, izHasar = 12, izDenge = 9, izSure = 720
    static let dikisEnCok = 8, dikisHasar = 7, dikisDenge = 6, dikisSure = 480
    static let kurTik = [30, 48, 66], kurPencere = 8, kurHasar = [100, 130, 160, 200]      // basılı tutulan kare; tık sırasına göre hasar yüzdesi
    static let ucEnCok = 5, ucHiz = 8, ucSure = 180, ucDip = 20, ucKoru = 45                // her basamak yüzde 8 hız
    static let bagSure = 260, bagHasar = 26, bagUzak = 300
    static let okEnCok = 8, okHasar = 7, okDenge = 5
    static let nabizVer = 240, nabizEnCok = 480, sicak = 118, soguk = 88
    static let tempo = [34, 44, 27], tempoPencere = 5, tempoda = 122, tempoDisi = 80, dalgaHasar = 8
    static let depo = 60, saliHasar = 12, saliYuzde = 170               // salınan = taban + biriken × yüzde
    static let hayaletUzak = 240, hayaletYakin = 130, hayaletHiz = 26   // piksel, piksel, kare başına piksel
    static let isiDolu = 1000, isiKilit = 1190, isiHiz = 15, isiSogu = 5, isiPatlama = 62, kilitKare = 34
    static let iade = 50                                                // doğru işarete kullanılan yetenek harcadığının yarısını geri verir
    static let yankiYuzde = 60                                          // +3 silahın elden çıkarken attığı son vuruş (yüzde)
    static let kacRuh = 10                                              // ◆ saldırıdan son anda kaçış (✖ ve ▼ tam Ruh verir)
}
/// Seviyeden ve seçimden çıkan hâl; dövüş yalnız bunu okur
struct SilahHal: Equatable {
    var sv = 2, bicim = -1, gel = -1                                    // bicim ve gel: -1 açılmadı ya da seçilmedi, 0 A, 1 B
    init(sv: Int = 2, bicim: Int = -1, gel: Int = -1) { self.sv = sv; self.bicim = sv >= 3 ? sinirla(bicim, -1, 1) : -1; self.gel = sv >= 4 ? sinirla(gel, -1, 1) : -1 }
    var guclu: Bool { sv >= 1 }
    var yanki: Bool { sv >= 3 }                                         // komboda elden çıkarken bir kez daha vurur
    var usta: Bool { sv >= 5 }
}
