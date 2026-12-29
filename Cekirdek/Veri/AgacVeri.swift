// Yol ağaçları: 3 yol × 12 düğüm, hepsi davranış (docs/GELISIM.md). Yüzdeler niteliklerdedir (KahramanVeri). Davranışlar Dovus/ içinde aranır, Ruh yolu Dovus/RuhYolu.swift'te.
// Yerleşim: üç sütun, dört sıra; en üst sıra büyük düğümdür, yolda yalnız biri açık olur. Her sütun kuyuda bir kümedir (Kume).
enum Yol: Int, Codable, CaseIterable { case kemik, golge, ruh; static let adlar = ["KEMİK", "GÖLGE", "RUH"] }
/// Sıra bozulmaz: yol × sütun × sıra; düğümün simgesi ve kümesi buradan çıkar
enum DavranisEtki: String, Codable, CaseIterable {
    // Kemik: karşılama · siper · ağır
    case dalgaliKarsilama, karsilamaIptal, borcuOde, cenazeCani
    case siperdenItme, okuGeriYolla, kemikKalkan, olumsuzDurus
    case zirhliAgir, yereMihla, sonVurusSarsar, mezarTasi
    // Gölge: kaçış · hava · sırt
    case patlayanGolge, izBirakma, kusursuzKacin, ikizGolge
    case havadaKacin, dususCiz, cifteCakma, ucurumDansi
    case arkayaGecis, golgeVurus, sessizAdim, geceYarisi
    // Ruh: adak · çağıran · biriktiren
    case adak, kanlaOde, esikte, kanBorcu
    case hayaletKalkar, hayaletCagir, hayaletPatlar, olulerSafi
    case tasKabuk, sarsilmaz, tasanRuh, buyukYangin
}
struct Dugum {
    /// kisa: ağaç ekranında dokunmadan okunan söz; acik: seçilince okunan tam kural
    let ad: String, kisa: String, acik: String, yol: Yol, sira: Int, sutun: Int, etki: DavranisEtki
    var buyuk: Bool { sira == AgacVeri.siraSayisi - 1 }
    /// Altındaki düğüm açılmadan açılmaz: aynı sütunda bir alt sıra
    var kod: String { "\(sira)\(sutun)" }
    var kume: Kume { Kume(rawValue: yol.rawValue * AgacVeri.sutunSayisi + sutun)! }
    var ikon: String { "dugum_\(kume.rawValue * AgacVeri.siraSayisi + sira)" }
}
enum AgacVeri {
    static let siraSayisi = 4, sutunSayisi = 3
    /// Her satır (ad, kısa, açıklama); DavranisEtki sırasıyla
    private static let metin: [(String, String, String)] = [
        ("ÇAN DALGASI", "Karşılayınca çevren sendeler", "Karşılama çevreye dalga yayar, yakındakiler sendeler."),
        ("KESİNTİSİZ", "Kendi vuruşunu kesip karşıla", "Karşılama, kendi vuruşunun bitişini de iptal eder."),
        ("BORCUNU ÖDE", "Karşıla, yaranın yarısı dönsün", "Aldığın son vuruşun yarısı, 3 saniye içinde karşılarsan geri gelir."),
        ("CENAZE ÇANI", "Üç karşılama herkesi sersemletir", "Art arda üçüncü karşılama ekrandaki herkesi sersemletir."),
        ("OMUZ", "Siperden it, duvara çarptır", "Siperde itilmezsin. Siperdeyken saldır: önündekini iter, duvara çarptırır."),
        ("GERİ GÖNDER", "Çevrilen mermi iki kat vurur", "Geri dönen mermi iki kat vurur, önündekileri deler."),
        ("KEMİK KALKAN", "Dengesini kırdığın sana kalkan olur", "Dengesi kırılan düşman sana tek vuruşluk kalkan bırakır."),
        ("ÖLÜMSÜZ DURUŞ", "Ölümcül vuruş bir kez 1 canla durur", "Oda başına bir kez ölümcül vuruş 1 canla durur, düşmanlar yavaşlar."),
        ("ZIRHLI KOL", "Ağırı kurarken bir vuruş bozmaz", "Ağır vuruş kurulurken bir hafif vuruş seni bozmaz."),
        ("YERE MIHLA", "Ağır vuruş yerdekini mıhlar", "Yerdeki düşmana ağır vuruş onu bir süre kalkamaz yapar. Mıhlanan yerde de tam hasar yer."),
        ("SARSINTI", "Son Vuruş çevreyi savurur", "Son Vuruş çevredeki düşmanları savurur."),
        ("MEZAR TAŞI", "Dolu ağır vuruş patlayan taş diker", "Tam basılı ağır vuruş önüne mezar taşı diker, taş az sonra patlar."),

        ("GERİDE KALAN", "Son anda kaç, gölgen patlasın", "Son anda kaçınınca gölgen yerinde kalır ve patlar."),
        ("KARANLIK İZ", "Kaçtığın yol yanar", "Kaçınma yolu yanar, üstünden geçen düşman yavaşlar."),
        ("ZAMAN KIRIĞI", "Son anda kaç, zaman ağırlaşsın", "Son anda kaçınınca düşmanlar iki kat uzun yavaşlar."),
        ("İKİZ", "Kaçışın doluyken gölgen de vurur", "Kaçınma hakkın doluyken zincirin üçüncü vuruşunu gölgen de vurur."),
        ("HAVADA KAÇIN", "Havadaki ilk kaçış bedava", "Havadaki ilk kaçınma hak harcamaz. Duvardan sıçrayınca ilk vuruşun crit olur."),
        ("DÜŞÜŞ ÇİZGİSİ", "Havadan vur, hazırlananı boz", "Saldırıya hazırlanan düşmanı havadan vurmak dengesini yarı yarıya doldurur."),
        ("ÇİFTE ÇAKMA", "Çakma yere değince patlar", "Çakma yere değince çevresinde bir patlama daha çıkar."),
        ("UÇURUM DANSI", "Havada biç, yeniden zıpla", "Havada öldürdüğün her düşman zıplamanı ve kaçınmanı yeniler."),
        ("OMUZDAN GEÇ", "İçinden geçtiğin düşman ters kalır", "Kaçınma düşmanın içinden geçince yüzü bir an ters kalır."),
        ("GÖLGE VURUŞU", "Kaçış vuruşunu gölgen yineler", "Kaçınmadan çıkan vuruşu gölgen bir kez tekrarlar."),
        ("SESSİZ ADIM", "Arkadan vur, dengesini çabuk kır", "Arkadan vuruş dengeyi iki kat bozar. Seni fark etmemiş düşmana ilk vuruş üç kat vurur."),
        ("GECE YARISI", "Arkadan Son Vuruş sıradakine taşır", "Arkadan Son Vuruş seni sıradaki düşmanın arkasına taşır."),

        ("ADAK", "Boşta Ruh düğmesi: can ver, Ruh al", "Yerde boştayken Ruh düğmesine bas: canının onda birini verip bir Ruh alırsın."),
        ("KANLA ÖDE", "Ruh yoksa yetenek canla ödenir", "Ruh'un yetmezse yetenek canınla ödenir. Seni öldürecekse çıkmaz."),
        ("EŞİKTE", "Az canla sert vur, biçtikçe iyileş", "Canın yarının altındayken %20 sert vurursun, biçtiğin her düşman can verir."),
        ("KAN BORCU", "Verdiğin can vurdukça geri gelir", "Verdiğin can altı saniye borç sayılır, vurdukça geri gelir. Vurulursan borç silinir."),
        ("KALK", "Son Vuruş'la biçtiğin sana uyar", "Son Vuruş'la biçtiğin düşmanın hayaleti kalkar, on saniye yanında dövüşür. En çok üç."),
        ("ÇAĞRI", "Ruh İptali bir hayalet çağırır", "Ruh İptali yanına bir hayalet çağırır."),
        ("SON GÖREV", "Hasat'ta hayaletler patlar", "Büyük Hasat bütün hayaletlerini patlatır."),
        ("ÖLÜLER SAFI", "Beş hayalet, hep birlikte vurur", "Hayaletlerin gitmez, sayıları beşe çıkar. Zincirinin üçüncü vuruşunda hep birlikte vururlar."),
        ("TAŞ KABUK", "Dolu her Ruh vuruşu yumuşatır", "Dolu her Ruh gözü gelen vuruşu %6 yumuşatır."),
        ("SARSILMAZ", "Dört Ruh doluyken sendelemezsin", "Dört Ruh doluyken hafif vuruşlar seni sendeletmez. Her biri çeyrek Ruh yer."),
        ("TAŞAN RUH", "Doluyken taşan Ruh dalga olur", "Ruh'un doluyken kazandığın fazlası birikir, çevrene dalga olup vurur."),
        ("BÜYÜK YANGIN", "Beklettikçe Büyük Hasat büyür", "Dolu Ruh'u tuttukça Büyük Hasat iki kata dek büyür ve ekrandaki herkesi yakar."),
    ]
    static let agac: [Yol: [Dugum]] = {
        var r: [Yol: [Dugum]] = [:]
        for (n, e) in DavranisEtki.allCases.enumerated() { let y = Yol(rawValue: n / (siraSayisi * sutunSayisi))!, m = metin[n]; r[y, default: []].append(Dugum(ad: m.0, kisa: m.1, acik: m.2, yol: y, sira: n % siraSayisi, sutun: n / siraSayisi % sutunSayisi, etki: e)) }
        return r
    }()
    /// Davranıştan düğümüne: Dipsiz Kuyu'nun lütufları adını, simgesini ve kümesini buradan alır
    static let davranis: [DavranisEtki: Dugum] = Dictionary(uniqueKeysWithValues: agac.values.flatMap { $0 }.map { ($0.etki, $0) })
    /// "yol:kod" ile düğüm ("0:00"); tanınmayan kod nil
    static func bul(_ k: String) -> Dugum? { let p = k.split(separator: ":"); guard p.count == 2, let y = Int(p[0]).flatMap(Yol.init(rawValue:)) else { return nil }; return agac[y]!.first { $0.kod == p[1] } }
    /// Düğüm açılabilir mi: altındaki açık olmalı; büyük düğümlerden yolda yalnız biri.
    static func acilir(_ yol: Yol, _ q: Dugum, _ acik: Set<String>) -> Bool {
        if acik.contains(q.kod) || (q.sira > 0 && !acik.contains("\(q.sira - 1)\(q.sutun)")) { return false }
        return !q.buyuk || !agac[yol]!.contains { $0.buyuk && acik.contains($0.kod) }
    }
}
/// Aynı işi büyüten güçler: ağacın dokuz sütunu ve öz. Kuyuda ikinci güç birincisini büyütür (KumeVeri).
enum Kume: Int, CaseIterable { case karsilama, siper, agir, kacis, hava, sirt, adak, cagiran, biriktiren, oz
    static let adlar = ["KARŞILAMA", "SİPER", "AĞIR", "KAÇIŞ", "HAVA", "SIRT", "ADAK", "ÇAĞIRAN", "BİRİKTİREN", "ÖZ"]
    var ad: String { Kume.adlar[rawValue] }
}
