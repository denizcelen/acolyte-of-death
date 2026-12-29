// Boss'ların tek fikri: her dövüşün kuralı, ekrandaki öğretme satırı ve sayıları. Saldırılar: BossVeri.swift · davranış: Dovus/BossKural.swift · çizim: Arayuz/BossCiz.swift
/// Bir saldırı ne zaman seçilebilir
enum Kosul { case yok, miras, tac1, tac2      // boss
    case yeni                                 // boss: yalnız Yeni Yolculuk +'da bildiği hareket
    case imza, kural                          // düşman: koşulu tutunca seçilir (imzaUygun) · yalnız kuralın kendisi başlatır
}
struct BossOgreti {
    var fikir: String                    // boss'un tek fikri
    var evre: [String]                   // evre başında bir süre duran tek satır (en çok 236 piksel)
    var ipucu: String                    // üçüncü yenilgiden sonra
    var ilk: String                      // öğretme süresinin ilk saldırısı (görsel adı)
}
enum BossKuralVeri {
    // öğretme: dövüşün ilk 15 saniyesi, vuruşlar bu yüzdeyle acıtır; kural satırı bu kadar kare durur
    static let ogretme = 900, ogretmeHasar = 40, yaziSure = 280
    // yenilgi: kaçıncıda ipucu, kaçıncıda Sakin kip hatırlatması; yeniden dövüşe basınca ve kendiliğinden geçiş (kare)
    static let ipucuEsik = 3, sakinEsik = 5, donusBas = 36, donusKendi = 96

    static let ogreti: [DusmanTur: BossOgreti] = [
        .bekci: .init(fikir: "IŞIK", evre: ["YALNIZ FENERİNİN AYDINLATTIĞINI GÖRÜR", "KARANLIK: IŞIĞIN DIŞINDAN, ARKADAN VUR", "FENERİ KIRILDI: KOŞARSAN SENİ DUYAR"], ipucu: "Işığının dışında dur, arkasına geç. Seni görmeden yediği vuruş çok daha ağırdır.", ilk: "savur"),
        .kont: .init(fikir: "KAN BORCU", evre: ["SANA VURDUKÇA İYİLEŞİR: {i_karsila} KARŞILA", "ÜÇ VURUŞU DA KARŞILA: BORCUNU GERİ AL", "SİSTE KAYBOLUR: HANGİ YANDAN GELDİĞİNİ DİNLE"], ipucu: "Serisinin üç vuruşunu da karşılarsan çaldığı canı geri verir ve yere yığılır.", ilk: "uclu"),
        .orsAbi: .init(fikir: "KARDEŞLER", evre: ["SIRAYLA VURURLAR: ÖNCE BİRİ, SONRA ÖTEKİ", "ÖRSÜ KARDEŞİNİN ÜSTÜNE İNDİRT", "KALAN, ÖLENİN SİLAHINI ALDI"], ipucu: "Büyük olan örsünü kaldırınca küçüğün yanında dur, son anda kaç: örs kardeşine iner.", ilk: "savur"),
        .ana: .init(fikir: "TIRMANIŞ", evre: ["ELİNE BASIP ÜSTÜNE ÇIK, YUKARIDAN VUR", "BACANIN YANINDA DUR: ELİ BACAYI KAPATSIN", "YER YANIYOR: RAFLARDA VE KOLUNDA KAL"], ipucu: "Eli yere saplanınca önce ele, sonra koluna sıçra. Yerden vurduğun taşa gelir, yukarıdan vurduğun kalbine.", ilk: "el"),
        .zangoc: .init(fikir: "TEMPO", evre: ["HER VURUŞ TEMPODA: HALKANIN ÜSTÜNDEN ATLA", "ASILI ÇANLARA VUR: SESİ ONU SARSAR", "TEMPO HIZLANDI"], ipucu: "Asılı üç çana tempo atarken vur: ses dalgası dengesini kırar. Çan sönükse biraz bekle.", ilk: "can"),
        .basrahip: .init(fikir: "YÜKSELEN SU", evre: ["SU YÜKSELİNCE BASAMAĞA ÇIK", "BUZ DÜŞEN SU DONAR: ÜSTÜNDE DÖVÜŞ", "NEFESİN AZ: KABARCIKTAN HAVA AL"], ipucu: "Duasını bozarsan bütün su donar ve içinde kalır. Düşen buzlar da sana basacak yer açar.", ilk: "asa"),
        .golge: .init(fikir: "GÖLGEYE BAK", evre: ["ACELE ETME: VURUŞUNU BEKLETİR", "GÖVDESİ YALAN SÖYLER, GÖLGESİ SÖYLEMEZ", "IŞIKLAR SÖNDÜ: SESİ DİNLE"], ipucu: "Gövdesine değil arkasındaki gölgeye bak: doğru işaret orada. Karanlıkta işaret geldiği yanda belirir.", ilk: "sahte"),
        .atli: .init(fikir: "KOVALAMACA", evre: ["ÜSTÜNE SÜRÜYOR: MIZRAK DEĞERKEN {i_karsila}", "ÜÇ KEZ KARŞILA: ATINDAN DÜŞÜR", "ARTIK YERDE: BİRE BİR"], ipucu: "Ona koşma, bekle. Mızrağı sana değmeden hemen önce karşıla; üçüncüsünde atından düşer.", ilk: "hucum"),
        .eskiCirak: .init(fikir: "SEN", evre: ["SENİN SİLAHLARINLA GELDİ", "EN ÇOK YAPTIĞINI OKUR VE KARŞILIK VERİR", "OYUNUNU DEĞİŞTİR: ŞAŞIRSIN"], ipucu: "Üstünde yazan hareketi okudu. Bir süre başka türlü vur: şaşırır ve açılır.", ilk: "uclu"),
        .ayna: .init(fikir: "ANILAR", evre: ["CAN DEĞİL CEVAP: İŞARETİN DEDİĞİNİ YAP", "HER ANIYA TEK DOĞRU CEVAP", "SON İKİ ANI"], ipucu: "Vurmak işe yaramaz. Her anı bir soru sorar: işarete doğru karşılık verince ayna bir parça kırılır.", ilk: "savur"),
        .kral: .init(fikir: "ÜÇ TAÇ", evre: ["ÖLMEZ: İLK TACI {i_karsila} KARŞILAYARAK KOPAR", "İKİNCİ TACI {i_boz} HAZIRLIĞINI BOZARAK KOPAR", "SON TAÇ BÜYÜK HASAT İLE KOPAR"], ipucu: "Canı durunca taç hareketi gelir: birincide karşıla, ikincide hazırlığını boz, üçüncüde Ruhunu doldurup Büyük Hasat yap.", ilk: "uclu"),
        .tacsiz: .init(fikir: "DÖRT MÜHÜR", evre: ["ÇANIN MÜHRÜ: HER VURUŞ TEMPODA", "SUYUN MÜHRÜ: BASAMAĞA YA DA BUZA ÇIK", "GÖLGENİN MÜHRÜ: SESİ DİNLE", "FIRTINANIN MÜHRÜ: ATILIŞINI {i_karsila} KARŞILA"], ipucu: "Kırılan her mühür eski bir boss'un kuralını geri getirir. Kuralı tanı: cevabını zaten biliyorsun.", ilk: "uclu"),
    ]
    static func ogret(_ t: DusmanTur) -> BossOgreti { ogreti[t == .orsKardes ? .orsAbi : t]! }

    // 1 · Mezar Bekçisi: ışığın boyu (piksel, evreye göre), bakmadığı yerden yediği vuruş, duyunca dönme süresi
    static let isikBoy = [190, 150, 0], isikYuksek = 100, gormediHasar = 140, gormediDenge = 160, donme = 26, arama = 64, duyma = 160, bekciKaranlik = 34
    // 2 · Ölmeyen Kont: her isabette çaldığı can (yüzde), seri tam karşılanınca borcun üstüne düşen, sesin çıkıştan kaç kare önce geldiği
    static let borcCan = 5, borcEk = 5, sisSes = 24, sisUzak = 64
    // 3 · Örs Kardeşler: birbirine değince giden can ve denge (yüzde), sıranın en çok beklediği (kare)
    static let birbirineCan = 9, zincirDenge = 60, siraBekle = 150
    // 4 · Ocak Anası: bu yükseklikten vurulan kalbe gelir; hasar yüzdeleri (yerden taş, yukarıdan, kalp açıkken)
    static let kalpYuksek = 34, tasHasar = 35, tasDenge = 50, kalpHasar = 130, kalpAcik = 190, kalpSure = 300
    static let el = [(84, 122, 21), (54, 98, 64), (-36, 30, 74)], elSure = 118            // saplanan el, dirsek, sırt: (x0, x1, y) sağa bakarken
    static let baca = [-100, 100, 232], bacaPay = 36, bacaSure = 260, bacaUyari = 46, bacaAlev = 46, bacaKapali = 1200, bacaCan = 6, bacaHasar = 16      // ilk ikisi elinin düştüğü yerde
    static let raf = [(150, 46), (240, 46), (330, 46)], rafGenis = 26, yanginSure = 230, yanginUyari = 64, yanginAlev = 9, yanginHasar = 14
    // 5 · Zangoç: temponun boyu (kare, evreye göre), asılı çanın bekleme süresi, dengeye etkisi, tempo payı
    static let tempo = [48, 41, 34], canBekle = 620, canDenge = 30, canTempoDenge = 70, canPay = 7, canYol = 16, canYer = [20, 50, 80], canYuksek = 52
    // 6 · Boğulmuş Başrahip: su düzeyi, su dalgalanma dönemi, soğuğun acıttığı aralık, buzun ömrü, nefes
    static let su = 38, suTam = 150, suDonem = 900, suBas = 330, suSon = 760, suAra = 50, suHasar = 3, buzYar = 32, buzSure = 620, donSure = 520
    static let basamak = [18, 50, 82], basamakGenis = 28, basamakY = 48, nefes = 720, kabarcikAra = 190, kabarcikHava = 420, bogulAra = 40, bogulHasar = 5, suCekim = 52, suDusus = 720
    // 7 · Celladın Gölgesi: karanlıkta görünürlüğü (yüzde)
    static let golgeGor = 16
    // 8 · Fırtına Atlısı: akan ekranın hızı (1/256 piksel), karşılanan sürüşün götürdüğü can ve denge (yüzde), kaç karşılamada düşer, düşünce en çok kalan can, yerdeki gövdesi
    static let akis = [1500, 2100, 0], surusCan = 8, surusDenge = 34, dusur = 3, dususCan = 55, duvarPay = 46, kosu = 1500, yakinDur = 200, yayaGovde = Kutu(-13, 0, 13, 66)
    // 9 · Eski Çırak: silah değiştirme arası, okuma penceresi (hareket sayısı), okuduğunu bırakma, şaşırma oranı (yüzde)
    static let silahAra = 420, okuSay = 10, okuEnAz = 4, okuKal = 420, sasirOran = 20, sasirSay = 6, karsilikAra = 90
    static let okuAd = ["HAFİF VURUŞ", "AĞIR VURUŞ", "HAVA", "KARŞILAMA", "KAÇINMA"]
    // 10 · Ayna: iki soru arası ve belirip bekleme (kare), belirme uzaklığı, bir anının istediği doğru cevap
    static let aniAra = 40, aniBak = 40, aniUzak = 96, aniCevap = 2
    // 11 · Ölümsüz Kral: son taçta her isabetin verdiği Ruh
    static let sonTacRuh = 45
    // 24 · Taçsız: birinci mührün temposu, karşılanan atılışın götürdüğü can ve denge (yüzde)
    static let muhurTempo = 44, atilisCan = 5, atilisDenge = 30
    // Yeni Yolculuk +: kuyuda bu dalgadan sonra da açılır; Eski Çırak'ın kısalan silah arası
    static let ileriKuyu = 25, ileriSilahAra = 260
}
/// Bir boss'a özgü sayılan hareketler: ikisi aynı imzayı taşıyamaz (Kral ödünç alır, Ayna hatırlar, Taçsız mühürlerin kuralıyla dövüşür). test/bossbak.swift denetler
extension DusmanSatir {
    var imzalar: Set<String> {
        var s = Set<String>()
        for a in saldirilar {
            if a.isinla != nil { s.insert("kaybolma") }
            if a.yerDalgasi || a.mermiler.contains(where: { $0.tur == .dalga }) { s.insert("yer dalgası") }
            if a.gorsel == "sahte" { s.insert("sahte hazırlık") }
            if a.temaslar.count >= 3, a.isaret == .karsila { s.insert("üçlü zincir") }
            for m in a.mermiler { switch m.tur { case .halka: s.insert("çan halkası"); case .buz: s.insert("buz"); case .mum: s.insert("mum"); case .alev: s.insert("kor yağmuru"); case .kanMizragi: s.insert("kan mızrağı"); case .simsek: s.insert("şimşek"); case .bicak: s.insert("bıçak yağmuru"); default: break } }
            if a.gorsel == "hucum" { s.insert("sürüş") }; if a.silah != nil { s.insert("senin silahın") }; if a.ozel == .cek, a.kosul != .miras { s.insert("çengel") }; if a.gorsel == "nefes" { s.insert("nefes") }; if a.gorsel == "hasat" { s.insert("biçiş") }
        }
        return s
    }
}
