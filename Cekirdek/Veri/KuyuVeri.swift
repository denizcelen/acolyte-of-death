// Dipsiz Kuyu: sonu olmayan dalga kipi (docs/BOLUMLER.md "Dipsiz Kuyu"). Her dalgadan sonra bir lütuf, her beşinci dalgada boss ve yeni kat. Kurallar: Dovus/Kuyu.swift
enum KuyuVeri {
    static let ilkBolum = 12, kat = 5             // haritalar bu bölüm numarasından başlar (kat, boss çukuru, kat…); bir katta kaç dalga var, sonuncusu boss
    /// Bu numaradaki harita kuyunun mu (öteki numaralar yolculuğun yerleri: BolumVeri.yolculuk)
    static func kuyuMu(_ no: Int) -> Bool { no >= ilkBolum && no < ilkBolum + havuz.count * 2 }
    static func bossMu(_ d: Int) -> Bool { d % kat == 0 }
    static func bolum(_ d: Int) -> Int { ilkBolum + (d - 1) / kat % havuz.count * 2 + (bossMu(d) ? 1 : 0) }
    /// Derinliğe göre can, hasar ve kül yüzdeleri
    static func can(_ d: Int) -> Int { 100 + 17 * (d - 1) + 26 * (d - 1) * (d - 1) / 10 }
    static func hasar(_ d: Int) -> Int { 100 + 11 * (d - 1) + 7 * (d - 1) * (d - 1) / 10 }
    static func kul(_ d: Int) -> Int { 9 + d }
    /// Bir dalganın toplam tehdidi ve aynı anda en çok düşman
    static func butce(_ d: Int) -> Int { min(34, 4 + d * 5 / 4) }
    static func ayniAnda(_ d: Int) -> Int { min(5, 2 + (d + 1) / 3) }
    /// Katların düşmanları: (tür, ilk göründüğü derinlik, seçilme payı)
    static let havuz: [[(DusmanTur, Int, Int)]] = [
        [(.ayaklanan, 1, 10), (.tazi, 1, 6), (.okcu, 2, 5), (.kalkanli, 2, 7), (.usak, 3, 4), (.agitci, 4, 3), (.kazmaci, 4, 4)],
        [(.korKafa, 6, 8), (.zincirci, 6, 8), (.yigin, 6, 6), (.ors, 7, 4), (.korukcu, 7, 4), (.madenci, 8, 4), (.kalkanli, 6, 3)],
        [(.rahip, 11, 6), (.buzSov, 11, 7), (.zipkinci, 11, 6), (.canTas, 12, 4), (.nobetci, 12, 4), (.dipteki, 13, 4), (.tazi, 11, 4)],
        [(.karga, 16, 8), (.cellat, 16, 6), (.avci, 16, 5), (.ipteki, 17, 5), (.yildirimci, 18, 4), (.agitci, 16, 2), (.yigin, 16, 4), (.kazmaci, 17, 3)],
        [(.muhafiz, 21, 7), (.duellocu, 21, 7), (.buyucu, 21, 5), (.cirak, 22, 4), (.sancaktar, 22, 4), (.yansima, 23, 4), (.soytari, 23, 4), (.korKafa, 21, 3), (.zincirci, 21, 3)],
    ]
    /// Katın sonunda bunlardan biri; ilk turdan sonra hepsi gelebilir
    static let boss: [[[DusmanTur]]] = [[[.bekci]], [[.orsAbi, .orsKardes], [.ana]], [[.zangoc], [.basrahip]], [[.golge], [.atli]], [[.kont], [.eskiCirak], [.kral]]]
    static let bossCan = 62                       // hafif vuruş sayısı; derinliğin can yüzdesiyle çarpılır, ikili boss bölüşür
    static func bossKul(_ d: Int) -> Int { 12 * butce(d) * kul(d) / 100 }
    // olay dalgası: her katın üçüncüsü, derinde bazen dördüncüsü de
    static let suru: [[DusmanTur]] = [[.ayaklanan, .tazi, .ayaklanan], [.korKafa, .yigincik], [.tazi, .ayaklanan], [.karga, .tazi, .karga], [.korKafa, .yigincik, .tazi]]
    static let duellocu: [[DusmanTur]] = [[.kalkanli], [.zincirci], [.buzSov], [.cellat], [.duellocu, .cirak, .muhafiz]]
    static let suruCan = 45, suruParca = 6, duelloCan = 240, karanlik = 34      // sürünün ve düellocunun canı (yüzde), sürüde aynı anda kaç düşman, ek karanlık
    static func suruSayi(_ d: Int) -> Int { min(15, 6 + d / 3) }
    // seçkin düşman: adıyla gelir, bir kuralı değiştirir
    static let seckinIlk = 3, seckinPay = 34      // görüldüğü ilk derinlik, dalga başına yüzde
    // dalga sonu
    static let nefes = 8, bossNefes = 45          // dolan can (yüzde)
    static let bekle = 54, temiz = 44, inis = 50  // kare
    static func yenileBedel(_ kez: Int, _ d: Int) -> Int { (10 + 4 * d) << min(5, kez) }
    /// İlk kez inilen derinliğin kalıcı ödülü
    static let esik: [(Int, String)] = [(5, "tas:1"), (10, "tas:2"), (15, "silah:testere puan:1"), (20, "tas:3"), (25, "puan:1"), (30, "tas:3"), (40, "puan:1 tas:3"), (50, "puan:1 tas:5")]
    /// Derinden başlama: o katın boss'u ve bir sonraki kat geçilmişse açılır; atlanan kat başına iki lütuf
    static func baslar(_ rekor: Int) -> [Int] { [1] + stride(from: 6, through: max(1, rekor - 4), by: kat).filter { $0 > 1 } }
}
/// Dalgaların temposunu değiştiren olaylar; ödülü de kendine göre
enum DalgaOlay: Int, CaseIterable { case suru, duello, karanlik
    static let adlar = ["SÜRÜ", "DÜELLO", "KARANLIK"]
    static let sozler = ["Çoklar ama ince. Külü iki kat.", "Tek ama sert. Ödülü büyük güç.", "Yalnız fenerin var. Ödülü iksir."]
}
enum SeckinHuy: Int, CaseIterable { case zirhli, ofkeli, lanetli, emen, koruyan
    static let adlar = ["ZIRHLI", "ÖFKELİ", "LANETLİ", "RUH EMEN", "KORUYAN"]
    var renk: UInt32 { [0xc8d4f0, 0xff9040, 0xc070ff, 0xff78b8, 0xffd870][rawValue] }
    static let can = [170, 150, 160, 150, 130]    // yüzde
    static let ilk = [3, 3, 3, 6, 8]              // görüldüğü ilk derinlik
    static let kabuk = 45                         // zırhlı: dengesi kırılana dek hasarın kesilen yüzdesi
    static let hiz = 135                          // öfkeli: yürüyüş (yüzde); iki saldırı arasını da yarı sürede bekler
    static let emme = 22, emilenRuh = 60          // ruh emen: isabetinde dolan canı (yüzde) ve senden aldığı Ruh (100 = bir damla)
    static let koruma = 55, korumaUzak = 130      // koruyan: yakınındakilerin aldığı hasardan kesilen yüzde ve erişimi (piksel)
}
/// Kuyu boyunca süren güç. Ağaç davranışı, tılsım ve öz yolculuktakiyle aynı kuralı kullanır.
enum Lutuf: Hashable {
    case yol(DavranisEtki), tilsim(TilsimAd), oz(Oz), silah(SilahAd), sayi(Guc)
    enum Guc: Int, CaseIterable { case agiz, kemik, ruh, goz, ayak, ayin, tokat, nefes, sise }
    /// (ad, açıklama, simge, en çok kaç kez)
    static let gucler: [(ad: String, acik: String, ikon: String, enCok: Int)] = [
        ("BİLENMİŞ AĞIZ", "Hasar +%15.", "nitelik_0", 6), ("KALIN KEMİK", "Can +25, hemen dolar.", "nitelik_2", 6), ("RUH ÇEKEN", "Ruh kazancı +%30.", "nitelik_3", 3),
        ("SOĞUK GÖZ", "Crit hasarı +%35.", "lutuf_goz", 4), ("ÇEVİK AYAK", "Bir kaçınma hakkı daha.", "nitelik_1", 2), ("KARA AYİN", "Yetenek hasarı +%35.", "lutuf_ayin", 3),
        ("AĞIR TOKAT", "Denge hasarı +%25.", "lutuf_tokat", 3), ("DERİN NEFES", "Canının yarısı hemen dolar.", "lutuf_nefes", 99), ("DOLU ŞİŞE", "İki iksir.", "iksir", 99),
    ]
    /// Ağaçta altındakine dayanan güçler kuyuda tek başına gelebilir: kaynağını da getirir, sözü buna göredir
    static let tekBasina: [DavranisEtki: String] = [
        .kanBorcu: "Boştayken Ruh düğmesi: can ver, Ruh al. Verdiğin can altı saniye içinde vurdukça geri gelir.",
        .hayaletPatlar: "Son Vuruş hayalet kaldırır. Büyük Hasat bütün hayaletlerini patlatır.",
        .olulerSafi: "Son Vuruş hayalet kaldırır, beşe dek kalırlar. Üçüncü vuruşunda hepsi birden vurur.",
    ]
    var ad: String {
        switch self { case .yol(let e): return AgacVeri.davranis[e]!.ad; case .tilsim(let t): return TilsimAd.adlar[t.rawValue]; case .oz(let o): return Oz.adlar[o.rawValue]; case .silah(let s): return SilahVeri.bilgi[s.rawValue].ad; case .sayi(let g): return Lutuf.gucler[g.rawValue].ad }
    }
    var acik: String {
        switch self { case .yol(let e): return Lutuf.tekBasina[e] ?? AgacVeri.davranis[e]!.acik; case .tilsim(let t): return TilsimAd.aciklar[t.rawValue]; case .oz(let o): return "Bütün silahların taşır. " + Oz.aciklar[o.rawValue] + "."; case .silah(let s): return "Öbür elindekinin yerine. " + SilahVeri.bilgi[s.rawValue].acik; case .sayi(let g): return Lutuf.gucler[g.rawValue].acik }
    }
    var ikon: String {
        switch self { case .yol(let e): return AgacVeri.davranis[e]!.ikon; case .tilsim(let t): return "tilsim_\(t.rawValue)"; case .oz(let o): return "oz_\(o.rawValue)"; case .silah(let s): return "silah_\(s.rawValue)"; case .sayi(let g): return Lutuf.gucler[g.rawValue].ikon }
    }
    var tur: String {
        switch self { case .yol(let e): let q = AgacVeri.davranis[e]!; return q.buyuk ? "BÜYÜK GÜÇ" : Yol.adlar[q.yol.rawValue] + " YOLU"; case .tilsim: return "TILSIM"; case .oz: return "ÖZ"; case .silah: return "SİLAH"; case .sayi(let g): return g == .nefes || g == .sise ? "DERMAN" : "GÜÇ" }
    }
    var renk: UInt32 {
        switch self { case .yol(let e): return AgacVeri.davranis[e]!.buyuk ? 0xffc850 : 0x58e0e0; case .tilsim: return 0xc494f0; case .oz(let o): return o.renk; case .silah: return 0xc8d4f0; case .sayi(let g): return g == .nefes || g == .sise ? 0x9af6ee : 0xb0a4d8 }
    }
    /// Eski ağacın gücü yeni ağaçtaki karşılığına döner: yarım kalan iniş eksilmez
    static let eski: [String: String] = ["yol:iptalTekrar": "yol:hayaletCagir", "yol:ruhPatlamasi": "yol:hayaletPatlar", "yol:hasatIyilestirir": "yol:esikte", "yol:silahYankisi": "yol:sarsilmaz", "yol:borcluIksir": "yol:adak", "yol:ruhBagi": "yol:hayaletKalkar", "yol:cagrilanTirpan": "yol:tasanRuh", "yol:soguyanKan": "yol:kanlaOde", "yol:sonNefes": "yol:tasKabuk", "yol:durumTasi": "sayi:0", "yol:ruhFirtinasi": "yol:kanBorcu", "yol:cifteHasat": "yol:buyukYangin", "yol:sabitDur": "yol:siperdenItme", "yol:duvardanSek": "yol:havadaKacin"]
    /// Bir an için etki eden; listede yer tutmaz
    var anlik: Bool { switch self { case .silah, .sayi(.nefes), .sayi(.sise): return true; default: return false } }
}
extension Nitelikler {
    mutating func uygula(_ l: Lutuf) {
        switch l {
        case .yol(let e): etki.insert(e)
        case .tilsim(let t): if tilsim.insert(t).inserted { tilsimSay(t) }
        case .oz(let z): for i in oz.indices { oz[i] = z }
        case .silah: break
        case .sayi(let g):
            switch g { case .agiz: hasar += 15; case .kemik: can += 25; case .ruh: ruh += 30; case .goz: crit += 35; case .ayak: kacinHak += 1; case .ayin: yetenek += 35; case .tokat: denge += 25; case .nefes, .sise: break }
        }
    }
}
