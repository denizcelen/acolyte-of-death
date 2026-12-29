// Test odasının dövüş yanı: kurallar, düz odayı doldurma, boss'un karşısına koyma, ölçüm. Dunya.test yokken hiçbiri çalışmaz.
struct TestOlcer {
    var kombo = 0, vurus = 0, enKombo = 0, sonKare = -999, onceHasar = 0, onceVurus = 0
    var son: [(kare: Int, hasar: Int)] = []      // son beş saniyenin hasarı
    var sure = 0
    var karsilaBas = -999, kacinBas = -999, yendi = -999, bekleyen: Isaret? = nil
    var yazi = "", iyi = false, yaziKare = 999
    /// Kapıdan geçince: toplamlar kalır, eski dünyanın kareleri silinir
    func tasi() -> TestOlcer { var y = TestOlcer(); y.kombo = kombo; y.vurus = vurus; y.enKombo = enKombo; y.onceHasar = onceHasar; y.onceVurus = onceVurus; y.sure = sure; return y }
    var saniyede: Int { guard let ilk = son.first, let s = son.last else { return 0 }; return son.reduce(0) { $0 + $1.hasar } * 60 / max(60, s.kare - ilk.kare + 1) }
}
extension Dunya {
    /// Düşmanın can ve hasar yüzdesi: bölümden, düz odada seçilen bölümün sayısından
    var canYuzde: Int { if let b = bolum { return b.can }; guard let t = test, t.guc > 0 else { return 100 }; return BolumVeri.hepsi[t.guc].can }
    var hasarYuzde: Int { if let b = bolum { return b.hasar }; guard let t = test, t.guc > 0 else { return 100 }; return BolumVeri.hepsi[t.guc].hasar }
    /// Yalnız seçilen saldırı tekrarlansın
    func testSaldiri(_ i: Int) -> Int? { guard let t = test, t.saldiri >= 0, "\(d[i].tur)" == t.saldiriTur, d[i].v.saldirilar.indices.contains(t.saldiri) else { return nil }; return t.saldiri }

    func testAdim() {
        guard let t = test else { return }
        if t.ruh, o.ruh < OyuncuVeri.ruhEnCok { o.ruh = min(OyuncuVeri.ruhEnCok, o.ruh + 25) }
        if t.iksir { o.iksir = max(3, o.iksir) }
        if t.olmez, o.hal != .olu, kare - olcer.yendi > 120, o.can < nit.can { o.can = min(nit.can, o.can + 1); o.gecikenCan = max(o.gecikenCan, o.can) }
        olcerAdim()
        guard bolum == nil else { return }
        if o.hal == .olu { olumSayac += 1; return }
        if !t.yenile || testTurler.isEmpty || d.contains(where: { $0.hal != .olu }) { testBos = 0 } else { testBos += 1; if testBos == TestVeri.doldurma { testDogur(dogus: true) } }
    }
    /// Sıradaki düşmanlar: listede sırayla döner, yanına düşmez
    func testDogur(dogus: Bool) {
        for k in 0..<testSayi {
            let t = testTurler[testSira % testTurler.count]; testSira += 1
            var x = TestVeri.yer[k % TestVeri.yer.count]; if abs(px(x) - o.x) < px(70) { x += px(x) >= o.x ? 80 : -80; x = sinirla(x, 40, genislik - 40) }
            let v = DusmanVeri.dizi[t.rawValue], i = dusmanEkle(t, x, dogus: dogus && t != .kukla, huy: v.boss || t == .kukla ? nil : testHuy); d[i].bekleme = 40 + k * 14; if v.boss { testEvre(i, testBossEvre) }
            if dogus { efekt("toz_buyuk", d[i].x, 0, 1, 4) }
        }
        if dogus { ses("dogus") }
    }
    /// Boss istenen evreden başlar: canı o evrenin eşiğinde
    func testEvre(_ i: Int, _ e: Int) {
        let l = d[i].v.evreler, n = sinirla(e, 1, l.count + 1); d[i].evre = e >= 3 && d[i].tur == .orsAbi ? 3 : n      // ikizlerin üçüncü evresi: kardeşi düşmüş sayılır (sahneKur)
        if n > 1 { d[i].can = max(1, d[i].enCok * l[n - 2] / 100); d[i].gecikenCan = d[i].can }
    }
    /// Boss kapısının önü (test odası ve yenilgiden sonraki dönüş): arenaya boss sunağının geldiği yandan girilir
    func testKapida() {
        guard let b = bolum, let m = harita, let a = b.arenalar.first(where: \.boss) else { return }
        let sx = b.nesneler.filter { $0.tur == .sunak }.map(\.x).min { abs($0 - a.k.ortaX) < abs($1 - a.k.ortaX) } ?? 0, y = px(a.dalgalar[0][0].2), sol = a.k.x0 - 28, sag = a.k.x1 + 28
        for x in sx <= a.k.ortaX ? [sol, sag] : [sag, sol] where x > 20 && x < genislik - 20 && abs(m.zemin(px(x), y + px(24), px(7)) - y) < px(40) && !m.carpar(px(x), m.zemin(px(x), y + px(24), px(7)), px(8), px(40)) {
            o.x = px(x); o.y = m.zemin(px(x), y + px(24), px(7)); o.zem = o.y; o.yon = x < a.k.ortaX ? 1 : -1; o.kilit = 0; o.guvenX = o.x; o.guvenY = o.y; o.guvenYon = o.yon; kamY = o.y; kamX = hedefKam(); for _ in 0..<200 { kamAdim() }; return
        }
    }
    /// Kendi arenasında, karşısında ve ayakta: tanıtım atlanır
    func testBoss(_ n: Int, evre: Int) {
        guard let b = bolum else { return }; let a = b.arenalar[n]
        o.kilit = 0; o.x = px(a.k.x0 + 60); o.y = px(a.dalgalar[0][0].2); o.zem = zeminAl(o.x, o.y + px(4), px(7)); o.y = o.zem; o.yon = 1; o.guvenX = o.x; o.guvenY = o.y; o.guvenYon = 1; o.hal = .yer
        arenaAdim(b); for i in d.indices where d[i].v.boss && d[i].alan == n + 1 { gec(i, .dolan); d[i].bekleme = 46; testEvre(i, evre) }
        if evre >= 3 { d.removeAll { $0.tur == .orsKardes && $0.alan == n + 1 } }
        b.adKare = 0; b.bossKare = 0; sarsKare = 0; for _ in 0..<400 { kamAdim() }
    }

    // MARK: ölçüm
    private func olcerAdim() {
        olcer.yaziKare += 1; let h = olcum.verilen - olcer.onceHasar, v = olcum.vurus - olcer.onceVurus; olcer.onceHasar = olcum.verilen; olcer.onceVurus = olcum.vurus
        if h > 0 { if kare - olcer.sonKare > TestVeri.komboAra { olcer.kombo = 0; olcer.vurus = 0 }; olcer.kombo += h; olcer.vurus += v; olcer.sonKare = kare; olcer.enKombo = max(olcer.enKombo, olcer.kombo); olcer.son.append((kare, h)) }
        while let q = olcer.son.first, kare - q.kare > TestVeri.pencere { olcer.son.removeFirst() }
        if o.hal != .olu, olcum.verilen + olcum.alinan + olcum.saldiri > 0, d.contains(where: { $0.canli && !$0.uyku && $0.tur != .kukla }) { olcer.sure += 1 }
        if olcer.bekleyen != nil, kare - olcer.yendi > TestVeri.gecSayilir { olcer.bekleyen = nil }
    }
    private func olcerYaz(_ s: String, _ iyi: Bool) { olcer.yazi = s; olcer.iyi = iyi; olcer.yaziKare = 0; olcer.bekleyen = nil }
    var karsilaPencere: Int { ayar.zorluk.karsilaPencere + nit.karsilaEk }
    /// Savunma düğmesine basıldı: az önce yenen vuruşa geç mi kaldı
    func olcerBasti(karsila: Bool) {
        if let i = olcer.bekleyen, (i == .karsila) == karsila { olcerYaz("\(karsila ? "KARŞILAMA" : "KAÇIŞ") \(kare - olcer.yendi) KARE GEÇ", false) }
        if karsila { olcer.karsilaBas = kare } else { olcer.kacinBas = kare }
    }
    /// Vuruş değdi: basış ne kadar erkendi, hiç basılmadıysa sıradaki basış beklenir
    func olcerYedi(_ i: Isaret, ters: Bool, siper: Bool = false) {
        if siper { olcer.yendi = kare; let a = kare - olcer.karsilaBas; if i == .karsila, a <= 50, a >= karsilaPencere { olcerYaz("KARŞILAMA \(a - karsilaPencere + 1) KARE ERKEN", false) }; return }
        olcer.yendi = kare; olcer.bekleyen = nil; let a = kare - olcer.karsilaBas, b = kare - olcer.kacinBas, son = OyuncuVeri.dokunulmazSon + nit.dokunulmazEk
        switch i {
        case .karsila: if a <= 50 { olcerYaz(a >= karsilaPencere ? "KARŞILAMA \(a - karsilaPencere + 1) KARE ERKEN" : (ters ? "KARŞILAMA: YÜZÜN DÖNÜK DEĞİLDİ" : "KARŞILAMA: HAMLEN BİTMEMİŞTİ"), false) } else { olcer.bekleyen = i }
        case .zipla: olcerYaz("BU VURUŞUN ÜSTÜNDEN ATLANIR", false)
        default:
            if b <= 50, b > son { olcerYaz("KAÇIŞ \(b - son) KARE ERKEN", false) } else if b < OyuncuVeri.dokunulmazBas { olcerYaz("KAÇIŞ \(OyuncuVeri.dokunulmazBas - b) KARE GEÇ", false) }
            else if a <= 30 { olcerYaz("BU İŞARET KARŞILANMAZ", false) } else { olcer.bekleyen = i }
        }
    }
    func olcerTuttu(karsila: Bool) { olcerYaz(karsila ? "KARŞILADIN: \(kare - olcer.karsilaBas + 1). KARE, PENCERE \(karsilaPencere)" : "KIL PAYI: \(o.kare). KARE, PENCERE \(OyuncuVeri.kilPayiSon)", true) }
}
