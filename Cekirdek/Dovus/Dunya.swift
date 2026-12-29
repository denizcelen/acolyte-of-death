// Dünya: tek 60 Hz adım. Aynı tohum + aynı girdi = aynı sonuç. Harita yoksa düz oda (his odası, turlar), varsa bölüm.
struct Iz { var ad: String, no: Int, kare = 0, bagli = true, x = 0, y = 0, yon = 1 }
struct Efekt { var ad: String, x: Int, y: Int, yon: Int, tut: Int, kare = 0, son: Int }
struct Golge { var gorsel: String, x: Int, y: Int, yon: Int, kare = 0, saydam = 42, sure = 12 }
enum ParcaTur { case kemik, et, zirh, tas, ahsap, ruh, kor, lila, buz }
struct Parca { var x, y, vx, vy: Int, omur: Int, renk: UInt32, boy: Int, cekim: Int, taban = 0 }
struct Sayi { var deger: Int, x: Int, y: Int, kare = 0, crit: Bool, etiket = "" }
/// Biçilenden çıkıp oyuncuya akan kül
struct KulTane { var x, y, vx, vy: Int, deger: Int, kare = 0 }
/// Ölçüm: botlar ve denetim buradan okur; oyunu etkilemez.
struct Olcum {
    var vurus = 0, eksikVurus = 0, alinan = 0, alinanVurus = 0, gorulmeden = 0
    var karsilamaDeneme = 0, karsilama = 0, kilPayi = 0, infaz = 0, saldiri = 0, crit = 0
    var enUzunHava = 0, verilen = 0, gecis = 0, yetenek = 0, durum = 0
    var bozma = 0, tutulma = 0, kurtulma = 0      // ◯ kırılan · ⛓ yakalanma, silah değiştirerek kurtulma
    var imza: [DusmanTur: Int] = [:]              // düşman imzaları kaç kez oynandı (test "imza")
    var kural = 0, iade = 0, yutma = 0            // silahın kuralı kaç kez iş gördü · Ruh iadesi · tokmağın yuttuğu
}
struct OyunAyar: Equatable, Codable {
    var his = HisAyar()
    var zorluk = Zorluk.cirak
    var yumusakNisan = true
    var otoVurus = false
    init() {}
    init(from d: Decoder) throws { let c = try d.container(keyedBy: CodingKeys.self); his = c.al(.his, HisAyar()); zorluk = c.al(.zorluk, .cirak); yumusakNisan = c.al(.yumusakNisan, true); otoVurus = c.al(.otoVurus, false) }
}

final class Dunya {
    static let zeminY = 178                       // ayak çizgisi (ekranda)
    let genislik: Int                             // piksel
    var kare = 0
    var o = Oyuncu()
    var d: [Dusman] = []
    var mermiler: [Mermi] = []
    var dengeDene = (can: 100, guc: 100, yet: 100)      // yalnız ölçüm: boss tablosu derlemeden denenir (test/bossbak.swift DENGE)
    var efektler: [Efekt] = [], golgeler: [Golge] = [], parcalar: [Parca] = [], sayilar: [Sayi] = [], kuller: [KulTane] = []
    var iz: Iz? = nil
    var olaylar: [Olay] = [], gecikmeli: [(Int, Olay)] = []
    var rast: Rastgele, gorselRast: Rastgele
    var ayar = OyunAyar()
    var nit = Nitelikler()                        // takılı donanımdan ve ağaçtan çıkan sayılar
    var kamX = 0, kamY = 0
    var sarsGuc = 0, sarsKare = 0, sarsX = 0, sarsY = 0
    var yavasDusman = 0, yavasHepsi = 0
    var jetonBekle = 0
    var sahne: Int                                 // 0 his odası, 1… dövüş turu, 100+ bölüm
    var dalga = 0, turBitti = 0, olumSayac = 0, turSayac = 0
    var sonNo = 0, disaridan = false
    var olcum = Olcum()
    var hasarTut = false, hasarKaydi: [String] = []      // denetim: yenen her vuruşun kaynağı ve o anki durum
    // ikinci prototip
    var harita: Harita? = nil
    var bolum: Bolum? = nil
    var kah = Kahraman(), kahDegisti = false       // kalıcı gelişim; kabuk değişince kaydeder
    var arena: Kutu? = nil, arenaNo = 0            // kilitli dövüş alanı (piksel) ve sırası + 1
    var kuyu: Kuyu? = nil                          // Dipsiz Kuyu'da süren iniş
    var kuyuDurak = false                          // kabuk inişi kayda yazsın (KuyuKayit.swift)
    var hayalet: Hayalet? = nil                    // fenerin hayaleti
    var yankilar: [Yanki] = [], patlamalar: [Patlama] = [], alanlar: [Alan] = []
    var ahenk = 0, ahenkBekle = 0, enAhenk = 0     // çeşitli ve kesintisiz dövüş ölçeri
    var bs: BossSahne? = nil, zeminler: [CanliZemin] = []      // boss'un kuralı ve dövüş boyunca var olan platformlar (BossKural.swift)
    var imz = ImzaDunya()                          // düşman imzalarının ortak hâli (Imza.swift)
    var karartma = 0                               // karanlık dalgada ek karanlık, yavaşça iner kalkar
    var sahneKare = 0                              // son vuruşta kararan sahne
    var yoldaslar: [Yoldas] = [], sonOlen: DusmanTur? = nil      // çağrılan hayaletler (RuhYolu.swift), İptal'in çağıracağı
    var firtinada = false                          // üç durumun fırtınası sürüyor: yayılan etki yenisini açmaz
    var istek: Istek? = nil                        // kabuktan istenen (kapıdan geçiş, dinlenme…)
    // test odası (TestAdim.swift): kural yoksa hiçbiri çalışmaz
    var test: TestKural? = nil, olcer = TestOlcer()
    var testTurler: [DusmanTur] = [], testSayi = 1, testHuy: SeckinHuy? = nil, testBossEvre = 1, testBos = 0, testSira = 0
    var vurSayac = 0, ardKarsilaSay = 0, ahenkParla = 0, kulParla = 0, sonKulSes = 0

    init(tohum: UInt64, sahne: Int, ayar: OyunAyar = OyunAyar(), bos: Bool = false, kah: Kahraman? = nil) {
        rast = Rastgele(tohum); gorselRast = Rastgele(tohum ^ 0xABCD); self.sahne = sahne; self.ayar = ayar; disaridan = bos
        if sahne >= 100 { let b = Bolum(BolumVeri.hepsi[(sahne - 100) % BolumVeri.hepsi.count], tur: kah?.tur ?? 0); bolum = b; harita = b.harita; genislik = b.v.g * KARO } else { genislik = Sahneler.odaGenislik }
        if let k = kah { self.kah = k; nitKur(); o.silahlar = k.takili.compactMap(SilahAd.init(rawValue:)); o.hak = nit.kacinHak; o.iksir = k.iksir + (k.nitelik[2] >= 10 ? 1 : 0); o.can = nit.can; o.gecikenCan = nit.can }
        if bolum != nil { return }                 // bölümü kabuk kurar: bolumKur(kapi:)
        o.x = px(Sahneler.oyuncuX)
        if !bos { if sahne == 0 { dusmanEkle(.kukla, Sahneler.kuklaX) } else { dalgaKur() } }
        kamX = hedefKam()
    }
    var solSinir: Int { arena?.x0 ?? 0 }
    var sagSinir: Int { arena?.x1 ?? genislik }
    /// Altındaki zemin; canli: boss dövüşünün platformları da sayılır (yalnız oyuncu ve mermiler için)
    func zeminAl(_ x: Int, _ y: Int, _ yar: Int = 2048, tek: Bool = true, canli: Bool = true) -> Int {
        var z = harita?.zemin(x, y, yar, tek: tek) ?? 0
        if tek, canli, !zeminler.isEmpty { for q in zeminler where q.y <= y && q.y > z && x + yar > q.x0 && x - yar < q.x1 { z = q.y } }
        return z
    }
    /// Oyuncu bir canlı platformun üstünde mi
    var platformda: Bool { zeminler.contains { $0.y == o.y && o.x + px(6) > $0.x0 && o.x - px(6) < $0.x1 } }

    @discardableResult func dusmanEkle(_ t: DusmanTur, _ x: Int, y: Int = 0, dogus: Bool = false, uyku: Bool = false, huy: SeckinHuy? = nil) -> Int {
        sonNo += 1
        let v = DusmanVeri.dizi[t.rawValue]
        let c = v.canHV * HareketVeri.HV * canYuzde / 100 * (huy.map { SeckinHuy.can[$0.rawValue] } ?? 100) / 100
        var q = Dusman(no: sonNo, tur: t, x: px(x), can: c, enCok: c, gecikenCan: c)
        q.y = px(y); q.zem = harita == nil ? 0 : zeminAl(q.x, q.y + px(4), px(6)); if v.ucan == 0 { if harita != nil { q.y = q.zem } } else { q.y = q.zem + px(v.ucan) }
        q.evX = q.x; q.uyku = uyku; q.evre = 1; q.huy = huy
        q.yon = q.x > o.x ? -1 : 1; q.bekleme = 8 + rast.arasi(0, 24); q.hal = dogus ? .dogus : .dolan
        d.append(q); imzaKur(d.count - 1); return d.count - 1
    }
    func dalgaKur() {
        let t = Sahneler.turlar[(sahne - 1) % Sahneler.turlar.count]
        for (tur, x) in t[dalga] {
            var x = x
            if dalga > 0 && abs(px(x) - o.x) < px(90) { x = piksel(o.x) > genislik / 2 ? x % 200 + 30 : genislik - 30 - x % 200 }    // oyuncunun dibinde doğmaz
            let i = dusmanEkle(tur, x, dogus: true); efekt("toz_buyuk", d[i].x, 0, 1, 4)
        }
        if dalga > 0 { ses("dogus") }
    }

    // MARK: adım
    func adim(_ g: Girdi) {
        kare += 1; olaylar.removeAll(keepingCapacity: true)
        if !gecikmeli.isEmpty { for (k, e) in gecikmeli where k <= kare { olaylar.append(e) }; gecikmeli.removeAll { $0.0 <= kare } }
        girdiIsle(o.kilit > 0 ? Girdi() : g)
        var hepsi = true, dus = true
        if yavasHepsi > 0 { yavasHepsi -= 1; hepsi = kare % 2 == 0 }
        if yavasDusman > 0 { yavasDusman -= 1; dus = kare % 3 == 0 }
        if sahneKare > 0 { sahneKare -= 1 }
        if o.silah == .can { ritimAdim() }             // tempo gerçek zamanda akar: duraksama da yavaşlama da bozmaz
        if hepsi {
            bossSahneAdim(); imzaSahne(); kuralAdim(); ruhYoluAdim()
            if o.donma > 0 { o.donma -= 1 } else { oyuncuAdim(); izAdim() }
        }
        if hepsi && dus { jetonDagit() }
        for i in d.indices {
            if !yakin(i) { if d[i].hal == .saldiri || d[i].hal == .yaklas { gec(i, .dolan) }; continue }      // uzakta kalan saldırısını yarıda bırakır
            if d[i].parla > 0 { d[i].parla -= 1 }
            if d[i].gorunCubuk > 0 { d[i].gorunCubuk -= 1 }
            if d[i].canSayac > 0 { d[i].canSayac -= 1 } else if d[i].gecikenCan > d[i].can { d[i].gecikenCan = max(d[i].can, d[i].gecikenCan - max(1, d[i].enCok / 60)) }
            if d[i].donma > 0 { if hepsi { d[i].donma -= 1 } } else if hepsi && dus { durumAdim(i); if d[i].donmusKare() { continue }; dusmanAdim(i) }
        }
        if hepsi && dus { mermiAdim(dusman: true); ayir() }
        if hepsi { mermiAdim(dusman: false); etkiAdim() }
        if o.parla > 0 { o.parla -= 1 }
        if kulParla > 0 { kulParla -= 1 }
        olenleriTopla()
        gorselAdim()
        kamAdim()
        if sarsKare > 0 { sarsKare -= 1 }
        ahenkAdim()
        turAdim(); bolumAdim(); if test != nil { testAdim() }
    }
    /// Uzaktaki düşman beklemede kalır: ne düşünür ne çizilir
    func yakin(_ i: Int) -> Bool { harita == nil || arena != nil && (d[i].alan == arenaNo || d[i].hal == .olu) || arena == nil && (abs(d[i].x - o.x) < px(EKRAN_G - 15) && abs(d[i].y - o.y) < px(300) || d[i].hal == .olu) }
    func olenleriTopla() {
        for i in d.indices where d[i].hal == .olu && d[i].kare == 6 && !d[i].sayildi { d[i].sayildi = true; if !disaridan { bicildi(i) } }
        d.removeAll { $0.hal == .olu && $0.kare > ($0.v.boss ? 150 : 62) }
    }
    func ayir() {      // iç içe girmesinler
        for i in d.indices where d[i].canli && d[i].tur != .kukla && d[i].y < d[i].zem + px(20) && !d[i].im.dalgic && !d[i].im.asili && yakin(i) {
            for j in d.indices where j > i && d[j].canli && d[j].tur != .kukla && d[j].y < d[j].zem + px(20) && !d[j].im.dalgic && !d[j].im.asili && !(d[i].im.es == d[j].no && d[i].im.es != 0) && abs(d[i].x - d[j].x) < px(d[i].im.sayac > 0 && d[i].tur == .yigincik ? 10 : 22) && abs(d[i].y - d[j].y) < px(30) { let y = d[i].x <= d[j].x ? -1 : 1; ite(i, y * 90); ite(j, -y * 90) }
        }
        defer { if harita == nil { for i in d.indices { d[i].x = sinirla(d[i].x, px(solSinir + 14), px(sagSinir - 14)) } } }
        guard o.hal != .kacin, o.hal != .olu, o.y < o.zem + px(26), !(o.hal == .hareket && (o.h.gecer || o.h.dalis)) else { return }
        for i in d.indices where d[i].canli && d[i].v.ucan == 0 && !d[i].im.dalgic && !d[i].im.asili && d[i].y < d[i].zem + px(26) && abs(d[i].y - o.y) < px(30) && abs(d[i].x - o.x) < px(18 + d[i].v.govde.x1) && d[i].hal != .yerde && !(o.hal == .hareket && o.ad == .kosuv && o.kare < 6) {
            let y = d[i].x >= o.x ? 1 : -1
            if d[i].tur == .kukla { oyuncuIt(-y * 260) } else if d[i].v.boss { oyuncuIt(-y * 230) } else { ite(i, y * 200); if !d[i].saldiriyor && o.hal == .yer { oyuncuIt(-y * 60) } }
        }
        if harita == nil { o.x = sinirla(o.x, px(solSinir + 12), px(sagSinir - 12)) }
    }
    /// Duvara girmeden kaydır
    func ite(_ i: Int, _ v: Int) {
        if let h = harita { let r = h.yatay(d[i].x, d[i].y, v, px(8), px(20), basamak: false); d[i].x = arena != nil && d[i].alan == arenaNo ? sinirla(r.0, px(solSinir + 10), px(sagSinir - 10)) : r.0 } else { d[i].x += v }
    }
    func oyuncuIt(_ v: Int) {
        if let h = harita { let r = h.yatay(o.x, o.y, v, px(7), px(43), basamak: false); o.x = sinirla(r.0, px(solSinir + 12), px(sagSinir - 12)) } else { o.x += v }
    }
    func turAdim() {
        guard sahne > 0, sahne < 100, !disaridan else { return }
        turSayac += 1
        if o.hal == .olu { olumSayac += 1; return }
        let canli = d.filter { $0.hal != .olu }.count
        let t = Sahneler.turlar[(sahne - 1) % Sahneler.turlar.count]
        if dalga + 1 < t.count { if canli <= (t[dalga].count > 1 ? 1 : 0) { dalga += 1; dalgaKur() } }
        else if canli == 0 { turBitti += 1 }
    }

    // MARK: kamera
    func hedefKam() -> Int {
        if harita == nil {
            var h = o.x + o.yon * px(18)
            let canli = d.filter { $0.canli && abs($0.x - o.x) < px(330) }
            if !canli.isEmpty { let en = canli.map(\.x); h = (o.x * 2 + (en.min()! + en.max()!) / 2) / 3 }
            // sağ altta düğmeler var: dövüş ekranın biraz soluna oturur, oda kenarında da düğmelerin altına girmez
            return sinirla(h - px(EKRAN_G / 2 - Sahneler.kamKayma), -px(Sahneler.kamSol), px(genislik - EKRAN_G + Sahneler.kamSag))
        }
        var h = o.x + o.yon * px(26), sayi = 0, top = 0
        for q in d where q.canli && !q.uyku && abs(q.x - o.x) < px(EKRAN_G / 2 + 8) && abs(q.y - o.y) < px(110) { sayi += 1; top += q.x }
        if sayi > 0 { h = (o.x * 2 + top / sayi) / 3 }
        let sol = arena.map { $0.x0 } ?? 0, sag = arena.map { $0.x1 } ?? genislik
        let a = px(sol - Sahneler.kamSol), b = px(sag - EKRAN_G + Sahneler.kamSag)
        return a > b ? (a + b) / 2 : sinirla(h - px(EKRAN_G / 2 - Sahneler.kamKayma), a, b)
    }
    /// Dikey kamera: yerdeyken ayağı, havadayken pencereyi izler
    func hedefKamY() -> Int {
        guard let m = harita else { return 0 }
        var h = kamY
        if o.yerde || o.hal == .olu { h = o.y } else if o.y < kamY - px(6) { h = o.y + px(6) } else if o.y > kamY + px(64) { h = o.y - px(64) }
        if o.bakis > 0 { h -= px(min(64, (o.bakis - 24) * 4)) }
        if let a = arena { h = min(max(h, px(a.y0)), px(max(a.y0, a.y1 - 150))) }
        return sinirla(h, px(40), px(max(40, m.h * KARO - 150)))
    }
    func kamAdim() {
        if harita == nil { kamX += sinirla((hedefKam() - kamX) / 14, -px(3), px(3)); return }
        let f = hedefKam() - kamX; kamX += sinirla(f / 11, -px(7), px(7))
        let e = hedefKamY() - kamY; kamY += sinirla(e / (e < 0 && !o.yerde ? 5 : 11), -px(9), px(6))
    }

    // MARK: ses, titreşim, görsel yardımcılar
    func ses(_ ad: String, cesit: Int = 1, perde: Int = 100, siddet: Int = 100, x: Int? = nil) {
        var c = 0; if cesit > 1 { c = gorselRast.arasi(0, cesit - 1); if sonCesit[ad] == c { c = (c + 1) % cesit }; sonCesit[ad] = c }      // aynı ses üst üste çalmaz
        olaylar.append(Olay(ses: ad, cesit: c, perde: perde + (cesit > 1 ? gorselRast.arasi(-6, 6) : 0), siddet: siddet, x: x.map { sinirla((piksel($0) - piksel(kamX) - EKRAN_G / 2) * 100 / EKRAN_G, -100, 100) } ?? 0))
    }
    var sonCesit: [String: Int] = [:]
    func sonra(_ k: Int, _ e: Olay) { gecikmeli.append((kare + k, e)) }
    func titre(_ t: Olay.Titresim) { olaylar.append(Olay(titresim: t)) }
    func sars(_ g: Int, _ x: Int, _ y: Int) {
        let g = min(HisVeri.enCokSarsinti, (g * ayar.his.sarsintiYuzde + 50) / 100)
        guard g > 0, sarsKare == 0 || g >= sarsGuc else { return }
        sarsGuc = g; sarsKare = HisVeri.sarsintiKare; sarsX = x; sarsY = y
    }
    var sarsKayma: (Int, Int) {
        guard sarsKare > 0 else { return (0, 0) }
        let g = (sarsGuc * sarsKare * 2 + HisVeri.sarsintiKare) / (2 * HisVeri.sarsintiKare), i = (HisVeri.sarsintiKare - sarsKare) / 2 % 2 == 0 ? 1 : -1
        return (sarsX * g * i, sarsY * g * i)
    }
    func efekt(_ ad: String, _ x: Int, _ y: Int, _ yon: Int, _ tut: Int) { if efektler.count < 90 { efektler.append(Efekt(ad: ad, x: x, y: y, yon: yon, tut: tut, son: Dunya.efektBoy[ad] ?? 4)) } }
    static let efektBoy = ["halka": 5, "halka_yer": 5, "toz": 5, "toz_buyuk": 5, "dalga": 5, "dalga_kac": 5, "dalga_zipla": 5, "halka_kac": 5, "parilti": 5, "patlama": 6, "patlama_ruh": 6, "patlama_buz": 6, "iz_hafif1": 5, "iz_hafif3": 5]
    func golge() { golgeler.append(Golge(gorsel: oyuncuGorsel(), x: o.x, y: o.y, yon: o.yon)) }
    func izKopar() { if var i = iz, i.bagli { i.bagli = false; i.x = o.x; i.y = o.y; i.yon = o.yon; iz = i } }
    func izAdim() {
        guard var i = iz else { return }
        i.kare += 1; if i.bagli { i.x = o.x; i.y = o.y; i.yon = o.yon }
        iz = i.kare >= 8 ? nil : i
    }
    static let renkler: [ParcaTur: [UInt32]] = [.kemik: [0xf7f0dc, 0xd3c9bd, 0x9c93a4], .et: [0xa4bea0, 0x6a8a7e, 0x3f5a5c, 0xd3c9bd], .zirh: [0xffe08c, 0xd0966a, 0x9a6148], .tas: [0xa4adc4, 0x737b98], .ahsap: [0xeace88, 0xc09a56, 0x7e5444], .ruh: [0x9af6ee, 0x58e0e0, 0x2aa6b4], .kor: [0xfff0b0, 0xffc850, 0xe88828], .lila: [0xf0d8ff, 0xc494f0, 0x9060c8], .buz: [0xffffff, 0xc3d2e8, 0x7e8cb0]]
    func parcaSac(_ x: Int, _ y: Int, _ n: Int, _ t: ParcaTur, _ yone: Int, guc: Int = 1, yukari: Int = 1, yavas: Bool = false) {
        let r = Dunya.renkler[t]!, tb = harita == nil ? 0 : zeminAl(x, y + px(4), px(4))
        for _ in 0..<n where parcalar.count < HisVeri.enCokParca {
            var vx = gorselRast.arasi(100, 420 + guc * 260) * (yone == 0 ? (gorselRast.yuzde(50) ? 1 : -1) : (gorselRast.yuzde(82) ? yone : -yone)), vy = gorselRast.arasi(-120 + yukari * 160, 300 + guc * 170 + yukari * 260)
            if yavas { vx /= 5; vy = gorselRast.arasi(60, 240) }
            parcalar.append(Parca(x: x + px(gorselRast.arasi(-3, 3)), y: y + px(gorselRast.arasi(-4, 4)), vx: vx, vy: vy, omur: gorselRast.arasi(12, 22 + guc * 6), renk: r[gorselRast.arasi(0, r.count - 1)], boy: gorselRast.arasi(1, guc > 1 ? 3 : 2), cekim: yavas ? -2 : 62, taban: tb))
        }
    }
    func gorselAdim() {
        for i in efektler.indices { efektler[i].kare += 1 }; efektler.removeAll { $0.kare >= $0.son * $0.tut }
        for i in golgeler.indices { golgeler[i].kare += 1 }; golgeler.removeAll { $0.kare > $0.sure }
        for i in sayilar.indices { sayilar[i].kare += 1 }; sayilar.removeAll { $0.kare > 34 }
        for i in parcalar.indices {
            parcalar[i].omur -= 1; parcalar[i].vy -= parcalar[i].cekim; parcalar[i].x += parcalar[i].vx; parcalar[i].y += parcalar[i].vy; parcalar[i].vx = parcalar[i].vx * 95 / 100
            if parcalar[i].y < parcalar[i].taban && parcalar[i].cekim > 0 { parcalar[i].y = parcalar[i].taban; parcalar[i].vy = -parcalar[i].vy * 35 / 100; parcalar[i].vx = parcalar[i].vx * 6 / 10 }
        }
        parcalar.removeAll { $0.omur <= 0 }
        for i in d.indices { d[i].ekranda = ekrandaMi(d[i].x) }
    }
    /// Tekrar denetimi: oyunu etkileyen her şeyin özeti.
    var ozet: UInt64 {
        var h: UInt64 = 0xcbf2_9ce4_8422_2325
        func e(_ v: Int) { h = (h ^ UInt64(bitPattern: Int64(v))) &* 0x100_0000_01b3 }
        let a: [Int] = [kare, o.x, o.y, o.vx, o.vy, o.yon, o.hal.rawValue, o.kare, o.can, o.ruh, o.donma, o.zincir, o.hak, o.elde, o.gecisBekle, kamX, kamY, yavasDusman, jetonBekle, sahne, dalga, ahenk, zeminler.count, kah.kul]
        let b: [Int] = [bs?.sure ?? 0, bs?.su ?? 0, bs?.sira ?? 0, hayalet?.x ?? 0, hayalet?.kare ?? 0, yoldaslar.first?.x ?? 0]
        let c: [Int] = [o.ritim, o.uc, o.nabiz, o.isi, o.sakli, o.bagSayac, imz.duello, imz.calinti, imz.olenler.count, yankilar.count, patlamalar.count, alanlar.count, yoldaslar.count, o.adakBorc, o.tasan, o.yangin, Int(truncatingIfNeeded: rast.durum)]
        for v in a { e(v) }; for v in b { e(v) }; for v in c { e(v) }
        for q in d { for v in [q.no, q.x, q.y, q.vx, q.vy, q.can, q.hal.rawValue, q.kare, q.denge, q.donma, q.bekleme, q.evre, q.bh.hx, q.bh.ard, q.bh.borc, q.bh.taraf, q.iz, q.dikis, q.ok, q.im.sayac, q.im.alt, q.im.zirh, q.im.sapma, q.durum[0], q.durum[1], q.durum[2], q.durum[3]] { e(v) } }
        for m in mermiler { e(m.x); e(m.y); e(m.omur) }
        return h
    }
}
