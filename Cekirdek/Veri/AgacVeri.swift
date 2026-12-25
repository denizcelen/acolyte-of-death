// Yol ağaçları: 3 yol × 18 düğüm (docs/GELISIM.md). Etkiler Nitelikler'den geçer, davranışlar Dovus/ içinde aranır.
// Yerleşim: üç sütun, beş sıra + tepede 3 büyük düğüm (yolda yalnız biri açık olur). Sayı düğümü hep bir davranışa götürür.
enum Yol: Int, Codable, CaseIterable { case kemik, golge, ruh; static let adlar = ["KEMİK", "GÖLGE", "RUH"] }
enum SayiEtki: String, Codable { case hasar, denge, can, ruhKazanci, karsilamaHasari, havaHasari, arkaHasari, kacinDolum, durumSuresi, agirHasar }
enum DavranisEtki: String, Codable, CaseIterable {
    // Kemik
    case dalgaliKarsilama, okuGeriYolla, sabitDur, zirhliAgir, sonVurusSarsar, siperdenItme, borcuOde, yereMihla, kemikKalkan, karsilamaIptal, cenazeCani, olumsuzDurus, mezarTasi
    // Gölge
    case patlayanGolge, kusursuzKacin, havadaKacin, arkayaGecis, golgeVurus, dususCiz, duvardanSek, cifteCakma, izBirakma, sessizAdim, ikizGolge, geceYarisi, ucurumDansi
    // Ruh
    case iptalTekrar, durumTasi, ruhPatlamasi, hasatIyilestirir, silahYankisi, borcluIksir, ruhBagi, cagrilanTirpan, soguyanKan, sonNefes, ruhFirtinasi, olulerSafi, cifteHasat
}
struct Dugum {
    enum Etki: Equatable { case sayi(SayiEtki, Int); case davranis(DavranisEtki); case buyuk(DavranisEtki) }      // sayi: yüzde
    let ad: String, acik: String, sira: Int, sutun: Int, etki: Etki
    /// Üstündeki düğüm açılmadan açılmaz: aynı sütunda bir alt sıra (büyükler için aynı sütunun 5. sırası)
    var kod: String { "\(sira)\(sutun)" }
}
enum AgacVeri {
    static let siraSayisi = 6, enCokSayi = 8
    private static func s(_ ad: String, _ acik: String, _ r: Int, _ k: Int, _ e: SayiEtki, _ y: Int) -> Dugum { Dugum(ad: ad, acik: acik, sira: r, sutun: k, etki: .sayi(e, y)) }
    private static func d(_ ad: String, _ acik: String, _ r: Int, _ k: Int, _ e: DavranisEtki) -> Dugum { Dugum(ad: ad, acik: acik, sira: r, sutun: k, etki: r == 5 ? .buyuk(e) : .davranis(e)) }
    static let agac: [Yol: [Dugum]] = [
        .kemik: [
            // sütun 0: karşılama · 1: siper ve denge · 2: ağır vuruş
            d("ÇAN DALGASI", "Karşılama çevreye dalga yayar, yakındakiler sendeler.", 0, 0, .dalgaliKarsilama),
            s("SERT KEMİK", "Can +%6.", 0, 1, .can, 6),
            d("ZIRHLI KOL", "Ağır vuruş kurulurken bir hafif vuruş seni bozmaz.", 0, 2, .zirhliAgir),
            s("KESKİN KARŞILIK", "Karşılamadan sonraki vuruş +%8.", 1, 0, .karsilamaHasari, 8),
            d("SABİT DUR", "Siperde itilmezsin, köşeye sıkışmazsın.", 1, 1, .sabitDur),
            s("AĞIR EL", "Ağır vuruş hasarı +%6.", 1, 2, .agirHasar, 6),
            d("GERİ GÖNDER", "Geri dönen mermi iki kat vurur, önündekileri deler.", 2, 0, .okuGeriYolla),
            d("OMUZ", "Siperdeyken saldır: önündekini iter, duvara çarptırır.", 2, 1, .siperdenItme),
            d("YERE MIHLA", "Yerdeki düşmana ağır vuruş onu bir süre kalkamaz yapar.", 2, 2, .yereMihla),
            d("KESİNTİSİZ", "Karşılama, kendi vuruşunun bitişini de iptal eder.", 3, 0, .karsilamaIptal),
            s("DENGE BOZAN", "Denge hasarı +%8.", 3, 1, .denge, 8),
            d("SARSINTI", "Son Vuruş çevredeki düşmanları savurur.", 3, 2, .sonVurusSarsar),
            d("BORCUNU ÖDE", "Aldığın son vuruşun yarısı, 3 sn içinde karşılarsan geri gelir.", 4, 0, .borcuOde),
            d("KEMİK KALKAN", "Dengesi kırılan düşman sana tek vuruşluk kalkan bırakır.", 4, 1, .kemikKalkan),
            s("GÖMÜCÜ", "Hasar +%5.", 4, 2, .hasar, 5),
            d("CENAZE ÇANI", "Art arda üçüncü karşılama ekrandaki herkesi sersemletir.", 5, 0, .cenazeCani),
            d("ÖLÜMSÜZ DURUŞ", "Oda başına bir kez ölümcül vuruş 1 canla durur ve karşılanmış sayılır.", 5, 1, .olumsuzDurus),
            d("MEZAR TAŞI", "Tam basılı ağır vuruş önüne mezar taşı diker, taş az sonra patlar.", 5, 2, .mezarTasi),
        ],
        .golge: [
            // sütun 0: kaçınma · 1: hava · 2: arkadan
            d("GERİDE KALAN", "Son anda kaçınınca gölgen kalır, vurulunca patlar.", 0, 0, .patlayanGolge),
            s("TÜY GİBİ", "Havadaki hasarın +%6.", 0, 1, .havaHasari, 6),
            d("OMUZDAN GEÇ", "Kaçınma düşmanın içinden geçince yüzü bir an ters kalır.", 0, 2, .arkayaGecis),
            s("HAFİF ADIM", "Kaçınma hakkı %8 daha çabuk dolar.", 1, 0, .kacinDolum, 8),
            d("HAVADA KAÇIN", "Havadaki ilk kaçınma hak harcamaz.", 1, 1, .havadaKacin),
            s("SIRTTAN", "Arkadan hasar +%8.", 1, 2, .arkaHasari, 8),
            d("ZAMAN KIRIĞI", "Kıl payı düşmanları iki kat uzun yavaşlatır.", 2, 0, .kusursuzKacin),
            d("DUVARDAN SEK", "Duvardan sıçrayınca ilk vuruşun crit olur.", 2, 1, .duvardanSek),
            d("GÖLGE VURUŞU", "Kaçınmadan çıkan vuruşu gölgen bir kez tekrarlar.", 2, 2, .golgeVurus),
            d("KARANLIK İZ", "Kaçınma yolu yanar, üstünden geçen düşman yavaşlar.", 3, 0, .izBirakma),
            d("ÇİFTE ÇAKMA", "Çakma yere değince sıçratır, ikinci çakma daha geniştir.", 3, 1, .cifteCakma),
            s("KESKİN GECE", "Hasar +%5.", 3, 2, .hasar, 5),
            d("DÜŞÜŞ ÇİZGİSİ", "Saldırıya hazırlanan düşmanı havadan vurmak dengesini yarı yarıya doldurur.", 4, 0, .dususCiz),
            s("YÜKSEKTEN", "Havadaki hasarın +%8.", 4, 1, .havaHasari, 8),
            d("SESSİZ ADIM", "Seni fark etmemiş düşmana ilk vuruş üç kat vurur.", 4, 2, .sessizAdim),
            d("İKİZ", "Kaçınma hakkın doluyken gölgen seninle birlikte vurur.", 5, 0, .ikizGolge),
            d("UÇURUM DANSI", "Havada öldürdüğün her düşman zıplamanı ve kaçınmanı yeniler.", 5, 1, .ucurumDansi),
            d("GECE YARISI", "Arkadan Son Vuruş seni sıradaki düşmanın arkasına taşır.", 5, 2, .geceYarisi),
        ],
        .ruh: [
            // sütun 0: Ruh harcama · 1: durum · 2: silah değiştirme
            d("YANKILI İPTAL", "Ruh İptali bir önceki vuruşu hayalet olarak tekrarlar.", 0, 0, .iptalTekrar),
            s("AÇ RUH", "Ruh kazancı +%6.", 0, 1, .ruhKazanci, 6),
            d("SİLAH YANKISI", "Silah değiştirince eski silah bir vuruş daha yapar.", 0, 2, .silahYankisi),
            s("DERİN KUYU", "Ruh kazancı +%8.", 1, 0, .ruhKazanci, 8),
            d("BULAŞICI", "Geçiş vuruşu durum etkisini yakındakilere taşır.", 1, 1, .durumTasi),
            s("ALIŞKIN EL", "Hasar +%5.", 1, 2, .hasar, 5),
            d("RUH PATLAMASI", "Ruh'un doluyken biçtiğin düşman patlar.", 2, 0, .ruhPatlamasi),
            d("SOĞUYAN KAN", "Kanayan düşman ölünce kanı yerde kalır, basanı kanatır.", 2, 1, .soguyanKan),
            d("ÇAĞRILAN TIRPAN", "Ruh İptali dönen bir ruh çarkı fırlatır.", 2, 2, .cagrilanTirpan),
            d("HASAT PAYI", "Büyük Hasat biçtiği her düşman için can verir.", 3, 0, .hasatIyilestirir),
            s("UZUN IZDIRAP", "Durum etkileri %8 uzun sürer.", 3, 1, .durumSuresi, 8),
            d("RUH BAĞI", "Vurduğun iki düşman bağlanır: birine vuran öbürünün dengesini de yer.", 3, 2, .ruhBagi),
            d("BORÇLU İKSİR", "Ruh doluyken iksir hak harcamaz, Ruh harcar.", 4, 0, .borcluIksir),
            d("SON NEFES", "Durum etkisiyle ölen düşman bir Ruh gözü bırakır.", 4, 1, .sonNefes),
            s("ÇİFT SİLAH", "Denge hasarı +%6.", 4, 2, .denge, 6),
            d("ÇİFTE HASAT", "Büyük Hasat 4 gözle açılır, 5 gözle iki kez biçer.", 5, 0, .cifteHasat),
            d("RUH FIRTINASI", "Üç ayrı durum taşıyan düşman fırtına çıkarır, etkiler yayılır.", 5, 1, .ruhFirtinasi),
            d("ÖLÜLER SAFI", "Son Vuruş'la biçilen düşmanın hayaleti kısa süre yanında dövüşür.", 5, 2, .olulerSafi),
        ],
    ]
    /// Davranıştan düğümüne: Dipsiz Kuyu'nun lütufları adını ve açıklamasını buradan alır
    static let davranis: [DavranisEtki: (yol: Yol, q: Dugum, buyuk: Bool)] = {
        var r: [DavranisEtki: (yol: Yol, q: Dugum, buyuk: Bool)] = [:]
        for (y, l) in agac { for q in l { switch q.etki { case .davranis(let e): r[e] = (y, q, false); case .buyuk(let e): r[e] = (y, q, true); case .sayi: break } } }
        return r
    }()
    /// "yol:kod" ile düğüm ("0:00"); tanınmayan kod nil
    static func bul(_ k: String) -> Dugum? { let p = k.split(separator: ":"); guard p.count == 2, let y = Int(p[0]).flatMap(Yol.init(rawValue:)) else { return nil }; return agac[y]!.first { $0.kod == p[1] } }
    /// Düğüm açılabilir mi: altındaki açık olmalı; büyük düğümlerden yolda yalnız biri.
    static func acilir(_ yol: Yol, _ q: Dugum, _ acik: Set<String>) -> Bool {
        if acik.contains(q.kod) || (q.sira > 0 && !acik.contains("\(q.sira - 1)\(q.sutun)")) { return false }
        return q.sira < siraSayisi - 1 || !agac[yol]!.contains { $0.sira == siraSayisi - 1 && acik.contains($0.kod) }
    }
}
