// Test odası: kurulumu dövüşe çevirir, panelini ve ölçümünü çizer. Yolculuk kaydına (`ayar.kah`, `ayar.kuyu`, ipuçları) dokunmaz; yalnız kendi kurulumunu yazar.
extension Oyun {
    // MARK: akış
    /// Son kurulumla baştan. YENİDEN düğmesi de budur: geçiş karanlığı beklenmez
    func testBasla() {
        testElde(); let t = ayar.test, boss = testBossu; yeniTohum(); deneme = t.kah; testDonus = nil; testGirdi = Girdi(); testSay = 0; duyuru = nil; ipucu = nil
        func dunya(_ s: Int) { w = Dunya(tohum: tohum, sahne: s, ayar: ayar.oyun, bos: s == 0, kah: t.kah); w.disaridan = false; w.test = t.kural; testKural() }
        if t.kip == .bolum { dunya(100 + t.bolum); w.bolumKur(kapi: 1, sunak: t.yer == 1 ? 0 : nil); if t.yer == 2 { w.testKapida() } }
        else if t.kip == .boss, let no = boss.bolum { dunya(100 + no); w.bolumKur(); w.testBoss(boss.arena, evre: t.evre) }
        else {
            dunya(0); let b = t.kip == .boss; w.testTurler = b ? boss.turler : t.turListe; w.testSayi = b ? boss.turler.count : t.sayi; w.testHuy = SeckinHuy(rawValue: t.huy); w.testBossEvre = t.evre
            w.testDogur(dogus: false); w.kamX = w.hedefKam()
        }
        kayit = Kayit(tohum: tohum, sahne: w.sahne); kapanis = 10; dok.birak(); yigin = [.oyun]
    }
    /// Kurallar oynanan dünyaya anında geçer
    func testKural() { var a = ayar.oyun; a.zorluk = ayar.test.kural.zorluk; w.ayar = a; w.test = ayar.test.kural }
    /// Düşünce ve sunaktan kalkınca: dinlenilen sunak varsa oradan, yoksa baştan
    func testDonAdim() { if let (b, s) = testDonus { bolumeGir(b, sunak: s, tasi: false) } else { testBasla() } }
    func testIstek() {
        w.kahDegisti = false; guard let i = w.istek else { return }; w.istek = nil
        switch i {
        case .gecis(let b, let k): if BolumVeri.varMi(b) { karart { [self] in bolumeGir(b, kapi: k, tasi: true) } }
        case .dinlen(let s): dinlen(s)
        case .sonSahne: karart { [self] in testBasla() }
        case .lutuf, .kuyuKat: break
        }
    }
    /// Yarım ve çeyrek hız: dünya iki ya da dört karede bir ilerler, aradaki basışlar birikir
    func testYavas(_ g: Girdi) -> Girdi? {
        let n = [1, 2, 4][ayar.test.kural.hiz]; guard n > 1 else { return g }
        testGirdi.basili |= g.basili; if g.x != 0 { testGirdi.x = g.x }; if g.y != 0 { testGirdi.y = g.y }; testSay += 1; guard testSay % n == 0 else { return nil }
        let r = testGirdi; testGirdi = Girdi(); return r
    }

    // MARK: listeler ("yalnız karşılaştıkların" açıksa yolculukta görülenler)
    func testGordu(_ no: Int) -> Bool { !ayar.test.yalniz || ayar.kah.gezilen["\(no)"] != nil }
    func testSilah(_ i: Int) -> Bool { !ayar.test.yalniz || ayar.kah.silahlar.contains(i) }
    var testGruplar: [TestGrup] { TestVeri.gruplar.filter { !ayar.test.yalniz || $0.turler == [.kukla] || $0.bolum.map(testGordu) == true } }
    var testBosslar: [TestBoss] { TestVeri.bosslar.filter { b in guard ayar.test.yalniz else { return true }; guard let n = b.bolum else { return false }; let k = ayar.kah; return k.tur > 0 || k.bossOlum[n] > 0 || k.bayrak.contains { $0.hasPrefix("\(n):boss") } } }
    /// Listeden çıkan seçimler kurulumdan da düşer
    private func testSuz() {
        let t = Set(testGruplar.flatMap(\.turler)), b = testBosslar; degis { $0.test.turler = $0.test.turler.filter { BolumVeri.turAd[$0].map(t.contains) == true }; if $0.test.turler.isEmpty { $0.test.turler = ["kukla"] }; $0.test.grup = 0; $0.test.kural.saldiri = -1; $0.test.kural.saldiriTur = ""; if let i = b.first, !b.map(\.kod).contains($0.test.boss) { $0.test.boss = i.kod; $0.test.evre = 1 } }
        if !testGordu(ayar.test.bolum) { degis { $0.test.bolum = $0.kah.gezilen.keys.compactMap(Int.init).filter(BolumVeri.varMi).min() ?? 0; $0.test.yer = 0 } }
        testElde()
    }
    /// Test kahramanının elindekiler: her şey (yeni eklenen silah da kendiliğinden) ya da yalnız yolculukta bulunanlar
    private func testElde() {
        let y = ayar.test.yalniz, g = ayar.kah; var k = ayar.test.kah; k.silahlar = y ? g.silahlar : SilahAd.allCases.map(\.rawValue); k.tilsimlar = y ? g.tilsimlar : Array(TilsimAd.allCases.indices); k.ozler = y ? g.ozler : Oz.allCases.map(\.rawValue)
        k.takili = k.takili.filter(k.silahlar.contains); if k.takili.isEmpty { k.takili = [k.silahlar[0]] }; k.takiliTilsim = k.takiliTilsim.filter(k.tilsimlar.contains); k.oz = k.oz.map { k.ozler.contains($0) ? $0 : -1 }
        if k != ayar.test.kah { testKah { $0 = k } }
    }
    /// Panelden gelişim değişikliği: test odasında değilken de (denetim, kare aracı) yolculuğa yazmaz
    private func testKah(_ f: (inout Kahraman) -> Void) { var k = ayar.test.kah; f(&k); ayar.test.kah = k; ayarDegisti = true; if deneme != nil { deneme = k; w.donat(k) } }
    private func testKahKur(_ n: Int) { let t = ayar.test; testKah { $0 = .testHazir(n, bolum: t.hazir, takili: t.kah.takili) }; testElde(); w.o.can = w.nit.can; w.o.gecikenCan = w.o.can; cal("seviye", .cift) }
    private var testBossu: TestBoss { TestVeri.bosslar.first { $0.kod == ayar.test.boss } ?? TestVeri.bosslar[0] }

    // MARK: dövüş üstündeki düğmeler ve ölçüm
    func testDugmeleri(_ u: Ui) {
        guard w.test != nil, w.kare > 1, w.o.hal != .dinlen else { return }
        u.dugme("PANEL", 188, 6, 50, 20) { [self] in ac(.test) }; u.dugme("YENİDEN", 242, 6, 62, 20) { [self] in cal("menu"); testBasla() }
        if kolda { u.gorsel("tus_harita", 306, 9) }
    }
    static func ondalik(_ kare: Int) -> String { "\(kare / 60),\(kare % 60 * 10 / 60)" }
    func olcumHud(_ l: inout [Cizim]) {
        let q = w.olcer, y0 = kolda ? 80 : 44; var y = y0
        func yaz(_ a: String, _ b: String, _ t: Character = "a") { Yazi.yaz(a, 12, y, ton: "s", saydam: 80, &l); Yazi.yaz(b, 66, y, ton: t, &l); y += 12 }
        yaz("KOMBO", "\(q.kombo)", w.kare - q.sonKare < TestVeri.komboAra ? "r" : "a"); yaz("SANİYEDE", "\(q.saniyede)")
        if let i = testHedef { yaz("DENGE", "\(min(w.d[i].denge, w.d[i].v.dengeEnCok))/\(w.d[i].v.dengeEnCok)") }
        yaz("SÜRE", Oyun.ondalik(q.sure)); yaz("YENEN", "\(w.olcum.alinanVurus)")
    }
    /// En yakın canlı düşman
    private var testHedef: Int? { w.d.indices.filter { w.d[$0].canli && !w.d[$0].uyku && w.yakin($0) }.min { abs(w.d[$0].x - w.o.x) < abs(w.d[$1].x - w.o.x) } }
    func zamanlamaHud(_ l: inout [Cizim]) {
        let q = w.olcer; guard !q.yazi.isEmpty, q.yaziKare < 110, w.o.hal != .olu else { return }; let s = min(100, (110 - q.yaziKare) * 6), g = Yazi.en(q.yazi) + 14
        l.append(.kutu(222 - g / 2, 30, g, 16, 0x0d0b18, saydam: s * 7 / 10)); Yazi.yaz(q.yazi, 222, 32, ton: q.iyi ? "r" : "k", orta: true, saydam: s, &l)
    }

    // MARK: panel
    func testEkrani(_ u: Ui) {
        let t = ayar.test; u.panel(4, 4, 437, 242)
        for (i, s) in TestVeri.sekmeler.enumerated() { u.dugme(s, 13 + i * 60, 10, 58, 20, sec: i == t.sekme) { [self] in degis { $0.test.sekme = i } } }
        switch t.sekme { case 0: testDusman(u); case 1: testBossSekme(u); case 2: testSilahSekme(u); case 3: testGelisim(u); case 4: testKurallar(u); case 5: testOlcum(u); default: testBolum(u) }
        u.dugme("DÖVÜŞE DÖN", 14, 216, 100, acik: w.test != nil) { [self] in yigin = [.oyun]; cal("geri") }
        let kip: TestKurulum.Kip? = [0: .dusman, 1: .boss, 6: .bolum][t.sekme], ad = kip == .dusman ? "BU DÜŞMANLA DÖVÜŞ" : (kip == .boss ? "BU BOSSLA DÖVÜŞ" : (kip == .bolum ? "BÖLÜME GİT" : "YENİDEN BAŞLA"))
        u.dugme(ad, 122, 216, 190, sec: true, acik: kip != .boss || !testBosslar.isEmpty, ilk: true) { [self] in if let k = kip { degis { $0.test.kip = k } }; cal("basla", .orta); testBasla() }
        u.dugme("AÇILIŞ EKRANI", 320, 216, 110) { [self] in cal("menu"); karart { [self] in baslikKur() } }
    }
    private func testDusman(_ u: Ui) {
        let t = ayar.test, g = testGruplar, n = min(t.grup, g.count - 1), q = g[n]
        u.dugme("<", 14, 36, 22, 20) { [self] in degis { $0.test.grup = (n + g.count - 1) % g.count } }; u.yazi(q.ad, 112, 39, "k", orta: true); u.dugme(">", 190, 36, 22, 20) { [self] in degis { $0.test.grup = (n + 1) % g.count } }
        for (i, a) in q.turler.enumerated() { let k = "\(a)"; u.dugme(DusmanVeri.dizi[a.rawValue].ad, 14 + i % 2 * 101, 60 + i / 2 * 22, 98, 20, sec: t.turler.contains(k)) { [self] in degis { if !$0.test.karisik { $0.test.turler = [k] } else if let j = $0.test.turler.firstIndex(of: k) { if $0.test.turler.count > 1 { $0.test.turler.remove(at: j) } } else { $0.test.turler.append(k) } } } }
        u.dugme("BU BÖLÜMÜN HEPSİ", 220, 36, 110, 20, acik: q.turler.count > 1, { [self] in degis { $0.test.turler = q.turler.map { "\($0)" }; $0.test.karisik = true; $0.test.sayi = min(TestVeri.enCok, max($0.test.sayi, q.turler.count)) } })
        u.dugme("KARIŞIK: \(t.karisik ? "AÇIK" : "KAPALI")", 334, 36, 96, 20, sec: t.karisik) { [self] in degis { $0.test.karisik.toggle(); if !$0.test.karisik { $0.test.turler = [$0.test.turler[0]] } } }
        u.yazi("AYNI ANDA", 220, 66, "s"); for i in 1...TestVeri.enCok { u.dugme("\(i)", 286 + (i - 1) * 29, 62, 27, 20, sec: t.sayi == i) { [self] in degis { $0.test.sayi = i } } }
        u.yazi("SEÇKİN", 220, 92, "s"); u.dugme("YOK", 286, 88, 44, 20, sec: t.huy < 0) { [self] in degis { $0.test.huy = -1 } }
        for h in SeckinHuy.allCases { let i = h.rawValue; u.dugme(SeckinHuy.adlar[i], 220 + i % 3 * 71, 111 + i / 3 * 23, 68, 20, sec: t.huy == i) { [self] in degis { $0.test.huy = i } } }
        if t.turler.count == 1, let a = t.turListe.first, let i = ImzaVeri.bilgi[a] { u.yazi(DusmanVeri.dizi[a.rawValue].ad, 220, 160, "k"); u.metin(i.imza, 220, 172, 210, "a", ara: 11); u.metin(i.cevap, 220, 194, 210, "s", ara: 11); return }      // imzası ve cevabı
        u.metin(t.turListe.prefix(8).map { DusmanVeri.dizi[$0.rawValue].ad }.joined(separator: ", ") + (t.turler.count > 8 ? ", +\(t.turler.count - 8)" : ""), 220, 160, 210, "a", ara: 12)
    }
    private func testBossSekme(_ u: Ui) {
        let t = ayar.test, l = testBosslar, q = testBossu
        if l.isEmpty { u.metin("Yolculukta henüz boss görmedin.", 222, 110, 300, "s", orta: true); return }
        for (i, b) in l.enumerated() { u.dugme(b.ad, 14 + i % 2 * 121, 38 + i / 2 * 23, 118, 21, sec: b.kod == q.kod) { [self] in degis { $0.test.boss = b.kod; $0.test.evre = 1; $0.test.kural.saldiri = -1; $0.test.kural.saldiriTur = "" } } }
        u.yazi(q.ad, 262, 40, "k"); u.yazi(q.bolum.map { BolumVeri.hepsi[$0].ad } ?? "DÜZ ODA", 262, 54, "s")
        u.yazi("EVRE", 262, 76, "s"); for e in 1...q.evreler { u.dugme("\(e)", 300 + (e - 1) * 31, 72, 28, 20, sec: min(t.evre, q.evreler) == e) { [self] in degis { $0.test.evre = e } } }
        u.yazi("YALNIZ BU SALDIRI", 262, 102, "s"); testSaldiriSec(u, 262, 116, 168, q.turler)
        u.dugme("YOLCULUK +: \(t.kural.ileri ? "AÇIK" : "KAPALI")", 262, 164, 168, 20, sec: t.kural.ileri) { [self] in degis { $0.test.kural.ileri.toggle() } }
        u.metin(t.kural.ileri ? "Boss bir hareket daha bilir." : "Kendi arenasında başlar. Son evreler azalmış canla gelir.", 262, 188, 168, "s", ara: 12)
    }
    /// Yalnız seçilen saldırı: ileri geri düğmeleri, işareti ve cevabı
    private func testSaldiriSec(_ u: Ui, _ x: Int, _ y: Int, _ en: Int, _ turler: [DusmanTur]) {
        let l = turler.flatMap { t in DusmanVeri.dizi[t.rawValue].saldirilar.indices.map { ("\(t)", $0) } }, k = ayar.test.kural, n = l.firstIndex { $0.0 == k.saldiriTur && $0.1 == k.saldiri } ?? -1
        func git(_ d: Int) { let m = (n + 1 + d + l.count + 1) % (l.count + 1) - 1; degis { $0.test.kural.saldiriTur = m < 0 ? "" : l[m].0; $0.test.kural.saldiri = m < 0 ? -1 : l[m].1 } }
        u.dugme("<", x, y, 22, 20, acik: !l.isEmpty) { git(-1) }; u.dugme(">", x + en - 22, y, 22, 20, acik: !l.isEmpty) { git(1) }
        guard n >= 0, let t = BolumVeri.turAd[l[n].0] else { u.yazi("HEPSİ", x + en / 2, y + 3, "a", orta: true); return }
        let v = DusmanVeri.dizi[t.rawValue], s = v.saldirilar[l[n].1]; u.yazi("\(n + 1)/\(l.count) " + Yazi.buyuk(s.gorsel), x + en / 2, y + 3, "k", orta: true)
        u.gorsel("isaret_\(s.isaret.rawValue)_1", x + 10, y + 30); u.metin(turler.count > 1 ? v.ad : s.isaret.cevap, x + 26, y + 24, en - 26, "a", ara: 12)
    }
    private func testSilahSekme(_ u: Ui) {
        let k = ayar.test.kah, y = min(secYuva, 1), s = k.takili[min(y, k.takili.count - 1)], bos = y >= k.takili.count, v = SilahVeri.bilgi[s], sv = k.silahSeviye[s]
        u.yazi("YUVA", 14, 38, "s"); for i in 0..<2 { let v = i < k.takili.count; u.simge("silah_\(v ? k.takili[i] : 0)", 14 + i * 40, 52, 34, sec: i == y) { [self] in secYuva = i; cal("tak") }; if !v { u.kutu(17 + i * 40, 55, 28, 28, 0x1b1636); u.yazi("BOŞ", 31 + i * 40, 62, "s", orta: true) } }
        for a in SilahAd.allCases { let i = a.rawValue; u.simge("silah_\(i)", 108 + i % 6 * 34, 38 + i / 6 * 34, 30, sec: k.takili.contains(i), var_: testSilah(i)) { [self] in testTak(i) } }
        u.dugme("2. YUVAYI BOŞALT", 320, 38, 110, 20, acik: k.takili.count > 1) { [self] in testKah { $0.takili = [$0.takili[0]] }; cal("geri") }
        u.dugme("SİLAH AĞACI", 320, 61, 110, 20, acik: deneme != nil) { [self] in secSilah = s; bakBicim = 0; bakGel = 0; ac(.dovme) }; u.metin("Tek silahla tutan saldırı gelmez.", 320, 84, 110, "s", ara: 11)
        if bos { u.metin("Bu yuva boş: üstten bir silah seç.", 14, 120, 300, "s"); return }
        let q = KuralVeri.hepsi[s]; u.yazi(v.ad + " · " + q.ad, 14, 107, "k"); u.metin(q.acik, 14, 119, 416, "s", ara: 11)
        u.yazi("SEVİYE", 14, 147, "s"); for i in 0...Kahraman.enCokSilah { u.dugme("+\(i)", 62 + i * 33, 143, 30, 20, sec: sv == i) { [self] in testKah { $0.silahSeviye[s] = i }; cal("tak") } }
        u.yazi("ÖZ", 14, 172, "s"); u.dugme("YOK", 62, 166, 34, 24, sec: k.oz[s] < 0) { [self] in testKah { $0.oz[s] = -1 }; cal("tak") }
        for o in Oz.allCases { let i = o.rawValue; u.simge("oz_\(i)", 100 + i * 30, 166, 24, sec: k.oz[s] == i, var_: k.ozler.contains(i)) { [self] in testKah { $0.oz[s] = i }; cal("tak") } }
        for i in 0..<2 { let ac = i == 0 || sv >= 2; u.gorsel("yet_\(s)_\(i)", 268, 143 + i * 24, saydam: ac ? 100 : 30); u.yazi(ac ? v.yetAd[i] + " · " + q.isler[i].ad : "+2 OLUNCA AÇILIR", 293, 147 + i * 24, ac ? "a" : "s") }
        // biçim (+3) ve yetenek geliştirmesi (+4): seçiliye bir daha basınca boşalır
        for i in 0..<4 { let b = i < 2, n = i % 2, ac = sv >= (b ? 3 : 4), sec = (b ? k.bicim[s] : k.gelisim[s]) == n; u.dugme(b ? q.bicim[n].ad : q.gel[n].ad, 14 + i * 105, 193, 102, 20, sec: ac && sec, acik: ac) { [self] in testKah { if b { $0.bicim[s] = sec ? -1 : n } else { $0.gelisim[s] = sec ? -1 : n } }; cal("tak", .orta) } }
    }
    private func testTak(_ i: Int) { let y = secYuva; testKah { if let j = $0.takili.firstIndex(of: i) { if y < $0.takili.count { $0.takili.swapAt(j, y) } } else if y < $0.takili.count { $0.takili[y] = i } else { $0.takili.append(i) } }; cal("tak", .orta) }
    private func testGelisim(_ u: Ui) {
        let t = ayar.test, k = t.kah
        u.yazi("HAZIR AYAR", 14, 36, "s"); u.dugme("YENİ BAŞLAYAN", 14, 50, 100, 22) { [self] in testKahKur(0) }; u.dugme("HER ŞEY AÇIK", 118, 50, 92, 22) { [self] in testKahKur(1) }
        u.dugme("<", 214, 50, 22, 22) { [self] in degis { $0.test.hazir = $0.test.hazir > 1 ? $0.test.hazir - 1 : KuyuVeri.ilkBolum - 1 } }; u.dugme("BÖLÜM \(t.hazir)'\(TestVeri.ek[t.hazir]) GELEN OYUNCU", 239, 50, 166, 22) { [self] in testKahKur(2) }; u.dugme(">", 408, 50, 22, 22) { [self] in degis { $0.test.hazir = $0.test.hazir % (KuyuVeri.ilkBolum - 1) + 1 } }
        for i in 0..<4 { let y = 82 + i * 30; u.gorsel("nitelik_\(i)", 14, y); u.yazi(NitelikAd.adlar[i], 40, y + 4, "a"); u.yazi("\(k.nitelik[i])", 162, y + 4, "k", orta: true)
            for (a, x, d) in [("-", 126, -1), ("+", 176, 1)] { u.dugme(a, x, y, 24, 22, acik: d < 0 ? k.nitelik[i] > 0 : k.nitelik[i] < Kahraman.enCokNitelik) { [self] in testKah { $0.nitelik[i] = sinirla($0.nitelik[i] + d, 0, Kahraman.enCokNitelik) }; cal("tak") } } }
        u.dugme("YOL AĞACI: \(k.agac.count) DÜĞÜM", 220, 82, 210, 24, acik: deneme != nil, ikon: "puan") { [self] in ac(.agac) }; u.dugme("TILSIM VE SİLAH", 220, 110, 210, 24, acik: deneme != nil, ikon: "silah_\(k.takili[0])") { [self] in ac(.donanim) }
        for (i, (kod, ad)) in [("duvar", "DUVAR TIRNAĞI"), ("cift", "RUH KANADI")].enumerated() { let v = k.beceri.contains(kod); u.dugme(ad, 220 + i * 107, 140, 103, 22, sec: v) { [self] in testKah { if v { $0.beceri.removeAll { $0 == kod } } else { $0.beceri.append(kod) } }; cal("tak") } }
        for i in 0..<2 { let X = 220 + i * 107; if i < k.takiliTilsim.count { let a = k.takiliTilsim[i]; u.gorsel("tilsim_\(a)", X, 172); u.metin(TilsimAd.adlar[a], X + 26, 172, 78, ara: 11) } else { u.cerceve(X, 172, 22, 22, 0x453d70); u.yazi("TILSIM YOK", X + 26, 176, "s") } }
    }
    private func testKurallar(_ u: Ui) {
        let t = ayar.test, k = t.kural
        for (i, (ad, yol)) in [("ÖLMEZLİK", \TestKural.olmez), ("BİTMEYEN RUH", \TestKural.ruh), ("BİTMEYEN İKSİR", \TestKural.iksir), ("SALDIRMASINLAR", \TestKural.saldirmaz), ("ÖLEN YENİLENSİN", \TestKural.yenile), ("VURUŞ KUTULARI", \TestKural.kutu), ("ÖLÇÜM GÖRÜNSÜN", \TestKural.olcum)].enumerated() { u.dugme(ad, 14, 37 + i * 24, 126, 21, sec: k[keyPath: yol]) { [self] in degis { $0.test.kural[keyPath: yol].toggle() } } }
        func sira(_ y: Int, _ ad: String, _ l: [String], _ sec: Int, _ f: @escaping (Int) -> Void) { u.yazi(ad, 152, y + 3, "s"); for (i, s) in l.enumerated() { u.dugme(s, 236 + i * 66, y, 62, 20, sec: sec == i) { f(i) } } }
        sira(37, "HIZ", TestVeri.hizAd, k.hiz) { [self] i in degis { $0.test.kural.hiz = i } }
        sira(60, "ZORLUK", Zorluk.adlar, k.zorluk.rawValue) { [self] i in degis { $0.test.kural.zorluk = Zorluk(rawValue: i)! } }
        sira(83, "VURUŞ HİSSİ", HisAyar.adlar, ayar.oyun.his.hazir.rawValue) { [self] i in degis { $0.oyun.his.hazir = HisAyar.Hazir(rawValue: i)! } }
        u.yazi("YALNIZ BU", 152, 107, "s"); u.yazi("SALDIRI", 152, 119, "s"); testSaldiriSec(u, 236, 106, 194, t.kip == .boss ? testBossu.turler : t.turListe)
        u.yazi("DÜŞMAN GÜCÜ", 152, 159, "s"); let n = KuyuVeri.ilkBolum; u.dugme("<", 236, 156, 22, 20) { [self] in degis { $0.test.kural.guc = ($0.test.kural.guc + n - 1) % n } }; u.dugme(">", 408, 156, 22, 20) { [self] in degis { $0.test.kural.guc = ($0.test.kural.guc + 1) % n } }
        u.yazi(k.guc == 0 ? "TABAN" : "BÖLÜM \(k.guc)", 333, 159, "k", orta: true)
        u.dugme("YALNIZ KARŞILAŞTIKLARIN: \(t.yalniz ? "AÇIK" : "KAPALI")", 152, 184, 278, 21, sec: t.yalniz) { [self] in degis { $0.test.yalniz.toggle() }; testSuz() }
    }
    private func testOlcum(_ u: Ui) {
        let q = w.olcer, o = w.olcum
        for (i, (a, b)) in [("SON KOMBO", "\(q.kombo) HASAR, \(q.vurus) VURUŞ"), ("EN İYİ KOMBO", "\(q.enKombo) HASAR"), ("SANİYELİK HASAR", "\(q.saniyede)"), ("VERDİĞİN HASAR", "\(o.verilen)"), ("DÖVÜŞ SÜRESİ", "\(Oyun.ondalik(q.sure)) SN"), ("YEDİĞİN VURUŞ", "\(o.alinanVurus), \(o.alinan) CAN"), ("KARŞILAMA", "\(o.karsilama)"), ("KIL PAYI KAÇIŞ", "\(o.kilPayi)"), ("BOZDUĞUN HAZIRLIK", "\(o.bozma)"), ("YAKALANMA, KURTULMA", "\(o.tutulma), \(o.kurtulma)")].enumerated() { let x = 14 + i / 5 * 214, y = 42 + i % 5 * 20; u.yazi(a, x, y, "s"); u.yazi(b, x + 200, y, "k", sag: true) }
        u.yazi("SON ZAMANLAMA", 14, 150, "s"); u.yazi(q.yazi.isEmpty ? "HENÜZ YOK" : q.yazi, 116, 150, q.iyi ? "r" : "a")
        u.metin("Kaç kare erken ya da geç bastığın dövüşte de çıkar. 60 kare bir saniye.", 14, 168, 300, "s"); u.dugme("SIFIRLA", 330, 172, 100, 22) { [self] in w.olcer = TestOlcer(); w.olcum = Olcum(); cal("geri") }
    }
    private func testBolum(_ u: Ui) {
        let t = ayar.test, boss = BolumVeri.hepsi[t.bolum].arenalar.contains(where: \.boss)
        for (n, v) in BolumVeri.yolculuk.enumerated() { let i = v.no, g = testGordu(i); u.dugme(g ? v.ad : "GÖRÜLMEDİ", 14 + n % 2 * 137, 37 + n / 2 * 22, 134, 20, sec: t.bolum == i, acik: g) { [self] in degis { $0.test.bolum = i; if $0.test.yer == 2, !v.arenalar.contains(where: \.boss) { $0.test.yer = 0 } } } }
        u.yazi("NEREDEN", 296, 40, "s"); for (i, a) in TestVeri.yerAd.enumerated() { u.dugme(a, 296, 54 + i * 26, 134, 23, sec: t.yer == i, acik: i < 2 || boss) { [self] in degis { $0.test.yer = i } } }
        u.metin("Seçtiğin silah ve gelişimle. Kapılar açık, yolculuğun değişmez.", 296, 138, 134, "s", ara: 12)
    }
}
extension Isaret {
    /// Test panelinde işaretin cevabı
    var cevap: String { switch self { case .karsila: return "Karşıla ya da kaç."; case .kac: return "Karşılanmaz: kaç."; case .zipla: return "Üstünden atla."; case .boz: return "Dolmadan vur, dengesini kır."; case .tut: return "Kaç. Yakalanırsan silah değiştir." } }
}
