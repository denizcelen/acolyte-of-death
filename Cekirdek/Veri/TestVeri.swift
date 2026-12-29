// Test odası: kurulum (kayda yazılır, yolculuğa dokunmaz), kurallar ve seçim listeleri. Listeler veriden türer: yeni tür, boss ve silah kendiliğinden düşer (test/main.swift "veri" denetler).
struct TestKural: Codable, Equatable {
    var olmez = false, ruh = false, iksir = false, saldirmaz = false, kutu = false
    var yenile = true                    // hepsi ölünce yenileri gelir
    var olcum = true                     // ölçüm dövüşte görünür
    var saldiriTur = "", saldiri = -1    // yalnız bu türün bu saldırısı; -1 hepsi
    var hiz = 0                          // 0 tam, 1 yarım, 2 çeyrek
    var zorluk = Zorluk.cirak
    var ileri = false                    // boss'lar Yeni Yolculuk +'daki hareketini de yapar
    var guc = 0                          // düz odada düşmanın can ve hasarı hangi bölümünki; 0 taban
    init() {}
    init(from d: Decoder) throws {
        let c = try d.container(keyedBy: CodingKeys.self); olmez = c.al(.olmez, false); ruh = c.al(.ruh, false); iksir = c.al(.iksir, false); saldirmaz = c.al(.saldirmaz, false); kutu = c.al(.kutu, false); yenile = c.al(.yenile, true); olcum = c.al(.olcum, true); ileri = c.al(.ileri, false)
        saldiriTur = c.al(.saldiriTur, ""); saldiri = c.al(.saldiri, -1); hiz = sinirla(c.al(.hiz, 0), 0, 2); zorluk = c.al(.zorluk, .cirak); guc = sinirla(c.al(.guc, 0), 0, BolumVeri.hepsi.count - 1)
        if let t = BolumVeri.turAd[saldiriTur], DusmanVeri.dizi[t.rawValue].saldirilar.indices.contains(saldiri) {} else { saldiriTur = ""; saldiri = -1 }
    }
}
struct TestKurulum: Codable, Equatable {
    enum Kip: Int, Codable { case dusman, boss, bolum }
    var kip = Kip.dusman, sekme = 0
    var turler = ["kukla"], sayi = 1, huy = -1, grup = 0
    var boss = "bekci", evre = 1
    var bolum = 1, yer = 0               // 0 giriş, 1 sunak, 2 boss kapısı
    var hazir = 1                        // "bölüm N'e gelen" ayarındaki N
    var kah = Kahraman.testHazir(1, bolum: 1, takili: [0, 1])
    var kural = TestKural()
    var yalniz = false                   // yalnız karşılaştıkların
    var karisik = false                  // düşman listesinde dokunuş ekler çıkarır; kapalıyken yalnız onu seçer
    init() {}
    init(from d: Decoder) throws {
        let c = try d.container(keyedBy: CodingKeys.self); kip = c.al(.kip, .dusman); sekme = sinirla(c.al(.sekme, 0), 0, TestVeri.sekmeler.count - 1); turler = c.al(.turler, ["kukla"]).filter { BolumVeri.turAd[$0] != nil }; if turler.isEmpty { turler = ["kukla"] }
        sayi = sinirla(c.al(.sayi, 1), 1, TestVeri.enCok); huy = sinirla(c.al(.huy, -1), -1, SeckinHuy.allCases.count - 1); grup = max(0, c.al(.grup, 0)); boss = c.al(.boss, "bekci"); if BolumVeri.turAd[boss] == nil { boss = "bekci" }; evre = sinirla(c.al(.evre, 1), 1, 9)
        bolum = c.al(.bolum, 1); if !BolumVeri.varMi(bolum) { bolum = 1 }; yer = sinirla(c.al(.yer, 0), 0, 2); hazir = sinirla(c.al(.hazir, 1), 1, KuyuVeri.ilkBolum - 1); kah = c.al(.kah, .testHazir(1, bolum: 1, takili: [0, 1])); kural = c.al(.kural, TestKural()); yalniz = c.al(.yalniz, false); karisik = c.al(.karisik, false)
    }
    var turListe: [DusmanTur] { turler.compactMap { BolumVeri.turAd[$0] } }
}
struct TestGrup { let ad: String, bolum: Int?; var turler: [DusmanTur] }
struct TestBoss { let ad: String, turler: [DusmanTur], bolum: Int?, arena: Int
    var evreler: Int { turler.count > 1 ? 3 : (turler.map { DusmanVeri.dizi[$0.rawValue].evreler.count }.max() ?? 0) + 1 }
    var kod: String { "\(turler[0])" }
}
enum TestVeri {
    static let sekmeler = ["DÜŞMAN", "BOSS", "SİLAH", "GELİŞİM", "KURAL", "ÖLÇÜM", "BÖLÜM"]
    static let enCok = 5, doldurma = 50          // aynı anda en çok düşman; hepsi ölünce yenilerin gelme süresi (kare)
    static let gecSayilir = 24                   // yenen vuruştan sonra bu kadar kare içindeki basış "geç" sayılır
    static let komboAra = 70, pencere = 300      // iki vuruş arası bundan uzunsa yeni kombo; saniyelik hasarın ölçüldüğü süre
    static let yer = [340, 170, 410, 110, 470]   // düz odada doğdukları yerler (piksel)
    static let ek = ["A", "E", "YE", "E", "E", "E", "YA", "YE", "E", "A", "A", "E"]      // "bölüm 6'ya gelen"
    static let hizAd = ["TAM", "YARIM", "ÇEYREK"], yerAd = ["GİRİŞ", "SUNAK", "BOSS KAPISI"]
    /// Bir bölümde görülebilecek türler: gezenler, arenalar ve bölünenler
    static func turler(_ v: BolumVeri) -> [DusmanTur] {
        var g: [DusmanTur] = []; func ekle(_ t: DusmanTur) { if !DusmanVeri.dizi[t.rawValue].boss, !g.contains(t) { g.append(t); if let b = DusmanVeri.dizi[t.rawValue].bolun { ekle(b.0) } } }
        for q in v.dusmanlar { ekle(q.0) }; for q in v.seckinler { ekle(q.tur) }; for a in v.arenalar { for d in a.dalgalar { for q in d { ekle(q.0) } } }
        return g.sorted { $0.rawValue < $1.rawValue }
    }
    /// Kukla, bölüm bölüm düşmanlar; hiçbir bölümde olmayanlar sonda YENİ grubunda
    static let gruplar: [TestGrup] = {
        var g = [TestGrup(ad: "ANTRENMAN", bolum: nil, turler: [.kukla])]
        for v in BolumVeri.yolculuk { let t = turler(v); if !t.isEmpty { g.append(TestGrup(ad: v.ad, bolum: v.no, turler: t)) } }
        let var_ = Set(g.flatMap(\.turler)), yeni = DusmanTur.allCases.filter { !var_.contains($0) && !DusmanVeri.dizi[$0.rawValue].boss }
        if !yeni.isEmpty { g.append(TestGrup(ad: "YENİ", bolum: nil, turler: yeni)) }
        return g
    }()
    /// Boss'lar kendi arenalarıyla; henüz arenası olmayan düz odada dövüşür
    static let bosslar: [TestBoss] = {
        var b: [TestBoss] = []
        for v in BolumVeri.yolculuk { for (n, a) in v.arenalar.enumerated() where a.boss { let t = a.dalgalar[0].map(\.0); b.append(TestBoss(ad: t.count > 1 ? "ÖRS KARDEŞLER" : DusmanVeri.dizi[t[0].rawValue].ad, turler: t, bolum: v.no, arena: n)) } }
        let var_ = Set(b.flatMap(\.turler)); for t in DusmanTur.allCases where DusmanVeri.dizi[t.rawValue].boss && !var_.contains(t) { b.append(TestBoss(ad: DusmanVeri.dizi[t.rawValue].ad, turler: [t], bolum: nil, arena: 0)) }
        return b
    }()
}
extension Kahraman {
    static func beceriler(_ no: Int) -> [String] { no >= 5 ? ["duvar", "cift"] : (no >= 3 ? ["duvar"] : []) }
    /// Bölüme girerken beklenen kahraman (sefer botunun ortalaması); denge ölçümü ve test odası aynı hesabı kullanır
    static func beklenen(_ no: Int, _ silah: Int, _ tohum: Int = 0) -> Kahraman {
        let no = sinirla(BolumVeri.derece(no), 0, 11); var k = Kahraman(); k.basladi = true; let sv = [0, 1, 4, 7, 10, 13, 15, 17, 19, 21, 24, 27][no], up = [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5][no]
        k.seviye = 1 + sv; for i in 0..<sv { k.nitelik[[0, 2, 0, 2, 1, 3][i % 6]] += 1 }; k.silahlar = SilahAd.allCases.map(\.rawValue); k.takili = [silah, silah == 0 ? 1 : 0]; k.silahSeviye = k.silahSeviye.map { _ in up }; k.bicim = k.bicim.map { _ in tohum % 2 }; k.gelisim = k.gelisim.map { _ in tohum / 2 % 2 }; k.beceri = beceriler(no); k.iksir = 3 + (no > 3 ? 1 : 0) + (no > 6 ? 1 : 0) + (no > 9 ? 1 : 0)
        let z = Yol(rawValue: tohum % 3)!; var p = k.seviye / puanSeviye + max(0, no - 1); while p > 0, let q = AgacVeri.agac[z]!.first(where: { AgacVeri.acilir(z, $0, Set(k.agac.map { String($0.dropFirst(2)) })) }) { k.agac.append("\(z.rawValue):\(q.kod)"); p -= 1 }
        k.tilsimlar = no > 1 ? [tohum % 18, (tohum * 5 + 3) % 18].filter { $0 != TilsimAd.olumYemini.rawValue } : []; k.takiliTilsim = Array(Set(k.tilsimlar)).sorted(); if no >= 4 { k.ozler = [tohum % 4]; k.oz = k.oz.map { _ in tohum % 4 } }
        return k
    }
    /// Test odasının hazır ayarları; takılı silahlar korunur, seçim serbest kalsın diye bütün eşya eldedir
    static func testHazir(_ n: Int, bolum: Int, takili: [Int]) -> Kahraman {
        var k = n == 0 ? Kahraman() : (n == 1 ? .usta : beklenen(bolum, takili[0], bolum))
        if n == 1 { k.seviye = enCokSeviye; k.nitelik = [10, 10, 10, 10]; k.silahSeviye = k.silahSeviye.map { _ in enCokSilah }; k.bicim = k.bicim.map { _ in 0 }; k.gelisim = k.gelisim.map { _ in 0 }; k.agacDoldur() }
        k.takili = n == 0 || takili.count < 2 && n == 1 ? [takili[0]] : (takili.count < 2 ? k.takili : takili); return k.testte
    }
    /// Üç yolun açılabilen bütün düğümleri
    mutating func agacDoldur() { agac = []; for y in Yol.allCases { var a = Set<String>(); while let q = AgacVeri.agac[y]!.first(where: { !a.contains($0.kod) && AgacVeri.acilir(y, $0, a) }) { a.insert(q.kod); agac.append("\(y.rawValue):\(q.kod)") } } }
    /// Test odasında: her şey elde, harcama serbest, dünyadan iz yok
    var testte: Kahraman {
        var k = self; k.silahlar = SilahAd.allCases.map(\.rawValue); k.tilsimlar = Array(TilsimAd.allCases.indices); k.ozler = Oz.allCases.map(\.rawValue); k.kul = 999_999; k.tas = 99; k.agacPuan = 99
        k.basladi = true; k.bayrak = []; k.gezilen = [:]; k.sunaklar = []; k.bolum = 0; k.sunak = -1; k.dusenBolum = -1; k.dusenKul = 0; k.tur = 0; k.bitti = false; k.bossOlum = k.bossOlum.map { _ in 0 }; k.sure = 0; k.olum = 0; k.oldurme = 0; return k
    }
}
