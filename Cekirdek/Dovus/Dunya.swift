// Dünya: tek 60 Hz adım. Aynı tohum + aynı girdi = aynı sonuç. Vuruş hissinin bütün katmanları vur() içinde birlikte olur.
struct Iz { var ad: String, no: Int, kare = 0, bagli = true, x = 0, y = 0, yon = 1 }
struct Efekt { var ad: String, x: Int, y: Int, yon: Int, tut: Int, kare = 0, son: Int }
struct Golge { var gorsel: String, x: Int, y: Int, yon: Int, kare = 0 }
enum ParcaTur { case kemik, et, zirh, tas, ahsap, ruh, kor, lila }
struct Parca { var x, y, vx, vy: Int, omur: Int, renk: UInt32, boy: Int, cekim: Int }
struct Sayi { var deger: Int, x: Int, y: Int, kare = 0, crit: Bool }
/// Ölçüm: botlar ve denetim buradan okur; oyunu etkilemez.
struct Olcum {
    var vurus = 0, eksikVurus = 0, alinan = 0, alinanVurus = 0, gorulmeden = 0
    var karsilamaDeneme = 0, karsilama = 0, kilPayi = 0, infaz = 0, saldiri = 0, crit = 0
    var enUzunHava = 0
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
    let genislik = Sahneler.odaGenislik
    static let zeminY = 178                       // ayak çizgisi (ekranda)
    var kare = 0
    var o = Oyuncu()
    var d: [Dusman] = []
    var mermiler: [Mermi] = []
    var efektler: [Efekt] = [], golgeler: [Golge] = [], parcalar: [Parca] = [], sayilar: [Sayi] = []
    var iz: Iz? = nil
    var olaylar: [Olay] = [], gecikmeli: [(Int, Olay)] = []
    var rast: Rastgele, gorselRast: Rastgele
    var ayar = OyunAyar()
    var kamX = 0
    var sarsGuc = 0, sarsKare = 0, sarsX = 0, sarsY = 0
    var yavasDusman = 0, yavasHepsi = 0
    var jetonBekle = 0
    var sahne: Int                                 // 0 his odası, 1… dövüş turu
    var dalga = 0, turBitti = 0, olumSayac = 0, turSayac = 0
    var sonNo = 0, disaridan = false
    var olcum = Olcum()
    var hasarKaydi: [String] = []

    init(tohum: UInt64, sahne: Int, ayar: OyunAyar = OyunAyar(), bos: Bool = false) {
        rast = Rastgele(tohum); gorselRast = Rastgele(tohum ^ 0xABCD); self.sahne = sahne; self.ayar = ayar; disaridan = bos
        o.x = px(Sahneler.oyuncuX)
        if !bos { if sahne == 0 { dusmanEkle(.kukla, Sahneler.kuklaX) } else { dalgaKur() } }
        kamX = hedefKam()
    }
    @discardableResult func dusmanEkle(_ t: DusmanTur, _ x: Int, dogus: Bool = false) -> Int {
        sonNo += 1
        let c = DusmanVeri.tablo[t]!.canHV * HareketVeri.HV
        var q = Dusman(no: sonNo, tur: t, x: px(x), can: c, enCok: c, gecikenCan: c)
        q.yon = q.x > o.x ? -1 : 1; q.bekleme = 8 + rast.arasi(0, 24); q.hal = dogus ? .dogus : .dolan
        d.append(q); return d.count - 1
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
        girdiIsle(g)
        var hepsi = true, dus = true
        if yavasHepsi > 0 { yavasHepsi -= 1; hepsi = kare % 2 == 0 }
        if yavasDusman > 0 { yavasDusman -= 1; dus = kare % 3 == 0 }
        if hepsi {
            if o.donma > 0 { o.donma -= 1 } else { oyuncuAdim(); izAdim() }
        }
        if hepsi && dus { jetonDagit() }
        for i in d.indices {
            if d[i].parla > 0 { d[i].parla -= 1 }
            if d[i].gorunCubuk > 0 { d[i].gorunCubuk -= 1 }
            if d[i].canSayac > 0 { d[i].canSayac -= 1 } else if d[i].gecikenCan > d[i].can { d[i].gecikenCan = max(d[i].can, d[i].gecikenCan - max(1, d[i].enCok / 60)) }
            if d[i].donma > 0 { if hepsi { d[i].donma -= 1 } } else if hepsi && dus { dusmanAdim(i) }
        }
        if hepsi && dus { mermiAdim(); ayir() }
        if o.parla > 0 { o.parla -= 1 }
        d.removeAll { $0.hal == .olu && $0.kare > 62 }
        gorselAdim()
        kamX += sinirla((hedefKam() - kamX) / 14, -px(3), px(3))
        if sarsKare > 0 { sarsKare -= 1 }
        turAdim()
    }
    func ayir() {      // iç içe girmesinler
        for i in d.indices where d[i].canli && d[i].tur != .kukla && d[i].y < px(20) {
            for j in d.indices where j > i && d[j].canli && d[j].tur != .kukla && d[j].y < px(20) && abs(d[i].x - d[j].x) < px(22) { let y = d[i].x <= d[j].x ? -1 : 1; d[i].x += y * 90; d[j].x -= y * 90 }
        }
        defer { for i in d.indices { d[i].x = sinirla(d[i].x, px(14), px(genislik - 14)) } }
        guard o.hal != .kacin, o.hal != .olu, o.y < px(26) else { return }
        for i in d.indices where d[i].canli && d[i].y < px(26) && abs(d[i].x - o.x) < px(27) && d[i].hal != .yerde && !(o.hal == .hareket && o.ad == .kosuv && o.kare < 6) {
            let y = d[i].x >= o.x ? 1 : -1
            if d[i].tur == .kukla { o.x -= y * 260 } else { d[i].x += y * 200; if !d[i].saldiriyor && o.hal == .yer { o.x -= y * 60 } }
        }
        o.x = sinirla(o.x, px(12), px(genislik - 12))
    }
    func turAdim() {
        guard sahne > 0, !disaridan else { return }
        turSayac += 1
        if o.hal == .olu { olumSayac += 1; return }
        let canli = d.filter { $0.hal != .olu }.count
        let t = Sahneler.turlar[(sahne - 1) % Sahneler.turlar.count]
        if dalga + 1 < t.count { if canli <= (t[dalga].count > 1 ? 1 : 0) { dalga += 1; dalgaKur() } }
        else if canli == 0 { turBitti += 1 }
    }
    func hedefKam() -> Int {
        var h = o.x + o.yon * px(18)
        let canli = d.filter { $0.canli && abs($0.x - o.x) < px(330) }
        if !canli.isEmpty { let en = canli.map(\.x); h = (o.x * 2 + (en.min()! + en.max()!) / 2) / 3 }
        // sağ altta düğmeler var: dövüş ekranın biraz soluna oturur, oda kenarında da düğmelerin altına girmez
        return sinirla(h - px(EKRAN_G / 2 - Sahneler.kamKayma), -px(Sahneler.kamSol), px(genislik - EKRAN_G + Sahneler.kamSag))
    }

    // MARK: oyuncunun vuruşu
    func vuruslariBul() {
        let k = o.h.kutu.tasi(piksel(o.x), piksel(o.y), o.yon)
        for i in d.indices where d[i].canli && !o.vurulanlar.contains(d[i].no) && k.kesisir(d[i].govdeK) {
            o.vurulanlar.append(d[i].no); vur(i)
        }
    }
    static func ust(_ s: VurusSinif) -> VurusSinif { s == .hafif ? .ucuncu : (s == .ucuncu ? .agir : s) }

    func vur(_ i: Int, asagi: Bool = false) {
        let h = o.h, ad = o.ad, q = d[i]
        let yone = ad == .hasat || ad == .cakma ? (q.x >= o.x ? 1 : -1) : o.yon
        let onden = q.yon == -yone
        let degX = (q.x * 3 + o.x) / 4, degY = q.y + px(q.v.govde.y1 * (h.yon == .yukari ? 66 : h.yon == .orta ? 58 : 48) / 100)
        olcum.vurus += 1; o.isabet = true
        // uyum: aynı hareketi üst üste yiyen orta/ağır düşman beşincide siper alır
        if d[i].sonHareket == ad { if d[i].uyumNo != o.hareketNo { d[i].ayniSayi += 1 } } else { d[i].sonHareket = ad; d[i].ayniSayi = 1 }
        d[i].uyumNo = o.hareketNo
        if q.v.sinif != .hafif && q.tur != .kukla && d[i].ayniSayi > DusmanVeri.uyumEsik && [.dolan, .yaklas, .vuruldu].contains(q.hal) { d[i].sersemSure = 34; d[i].ayniSayi = 0; gec(i, .siper); d[i].yon = -yone }
        // kalkan
        if d[i].kalkanli && onden {
            if h.sinif == .agir || h.sinif == .sonVurus {
                d[i].kalkan = DusmanVeri.kalkanAcik; d[i].sersemSure = DusmanVeri.kalkanAcik; ses("kalkan_ac", x: q.x); efekt("kirik", q.x - yone * px(8), q.y + px(24), yone, 3)
            } else { engellendi(i, yone, degX, degY); return }
        }
        let dolu = ad != .agir || o.agirDolu
        var hasar = h.hasar * (dolu ? 100 : 70) / 100, denge = h.denge * (dolu ? 100 : 70) / 100
        if o.crit { hasar = hasar * OyuncuVeri.critYuzde / 100; olcum.crit += 1 }
        if q.hal == .yerde { hasar /= 2 }
        if ad == .infaz && q.no == o.infazHedef { hasar = max(hasar, q.can); olcum.infaz += 1 }
        d[i].can -= hasar; d[i].canSayac = HisVeri.canErimeKare; d[i].gorunCubuk = 200
        if q.hal != .sersem { d[i].denge += denge; d[i].dengeSayac = 0 }
        let olur = d[i].can <= 0 && q.tur != .kukla
        if q.tur == .kukla { d[i].can = max(d[i].can, 1); d[i].salinim = 90 }
        let kirilir = !olur && d[i].denge >= 100 && q.tur != .kukla
        let sinif = olur && h.sinif != .sonVurus ? Dunya.ust(h.sinif) : h.sinif
        hisUygula(i, sinif, crit: o.crit, yone: yone, x: degX, y: degY, yon: h.yon, malzeme: q.v.malzeme)
        for s in sayilar.indices where abs(sayilar[s].x - q.x) < px(16) { sayilar[s].y += px(9) }      // üst üste binmesin
        sayilar.append(Sayi(deger: hasar, x: q.x + px(gorselRast.arasi(-5, 5)), y: q.y + px(q.v.govde.y1 + 4), crit: o.crit || h.sinif == .sonVurus))
        ruhKazan(ad, h.sinif)
        // tepki
        let itme = HisVeri.tablo[sinif]!.itme * (o.crit ? HisVeri.critItmeYuzde : 100) / 100
        let vx = yone * itme * BIR / 5
        d[i].poz = h.yon; d[i].ardisik += 1
        if olur { oldur(i, yone, sinif, firlat: h.firlat); return }
        if kirilir { dengeKir(i, yone); return }
        switch q.hal {
        case .havada:
            d[i].havaVurus += 1
            let f = h.firlat * max(0, 100 - DusmanVeri.havadaKisalma * d[i].havaVurus) / 100
            d[i].vy = asagi || h.firlat < 0 ? -1900 : f; d[i].vx = asagi ? 0 : vx / 3 + yone * 60
            if !asagi && h.havada { o.vy = OyuncuVeri.havaAsili; if h.firlat < 0 { o.vy = 500 } }
        case .sersem: d[i].vx = vx / 3
        case .yerde: d[i].vx = vx
        default:
            if h.firlat > 0 && q.v.sinif == .hafif || h.firlat > 0 && q.v.sinif == .orta && q.tur != .kukla && !(q.v.onuKapali && onden && d[i].kalkan == 0) {
                if q.havaBagisik == 0 { d[i].vy = h.firlat; d[i].y = max(q.y, 1); d[i].vx = yone * 90; d[i].havaVurus = 0; gec(i, .havada); break }
            }
            // ağır vuruş hafif düşmanı yerden keser
            if h.sinif == .agir && q.v.sinif == .hafif && dolu { d[i].vy = 820; d[i].y = max(q.y, 1); d[i].vx = yone * 760; d[i].havaVurus = 1; gec(i, .havada); break }
            // kararlılık: orta sınıf bütün hazırlıkta, hafif sınıf son karelerde hafif vuruşla kesilmez (yine de tepki verir)
            if h.sinif == .hafif && q.saldiriyor && (q.v.sinif != .hafif || q.ofke || q.kare >= q.s.hazirlik - DusmanVeri.kararli) { d[i].vx = 0; break }
            if d[i].ardisik > 7 && q.tur != .kukla { d[i].ardisik = 0; if q.v.uzak { sicra(i) } else { d[i].sersemSure = 26; d[i].vx = yone * 700; gec(i, .siper) }; break }
            d[i].sersemSure = d[i].kalkan == DusmanVeri.kalkanAcik ? DusmanVeri.kalkanAcik : [16, 20, 32, 30, 40][sinif.rawValue]
            if d[i].ardisik >= 3 && h.sinif == .ucuncu && q.tur != .kukla { d[i].ofke = true; d[i].sersemSure = 12 }
            let acildi = d[i].kalkan == DusmanVeri.kalkanAcik      // açılan kalkan yakında kalır: ardından gelen kombo ödüldür
            d[i].vx = acildi ? vx * 2 / 5 : vx; gec(i, acildi ? .acik : .vuruldu)
            if h.havada && !o.yerde { o.vy = max(o.vy, OyuncuVeri.havaAsili) }
        }
    }
    /// §8: bir vuruşun değdiği karede duraksama, sarsıntı, parlama, parçacık, ses ve titreşim hep birlikte.
    func hisUygula(_ i: Int, _ s: VurusSinif, crit: Bool, yone: Int, x: Int, y: Int, yon: VurusYon, malzeme: Malzeme) {
        let r = HisVeri.tablo[s]!
        o.donma = max(o.donma, ayar.his.dondur(r.vuran + (crit ? HisVeri.critVuran : 0)))      // kalabalıkta toplanmaz
        d[i].donma = max(d[i].donma, ayar.his.dondur(r.vurulan + (crit ? HisVeri.critVurulan : 0)))
        d[i].parla = HisVeri.parlamaKare
        sars(r.sarsinti + (crit ? HisVeri.critSarsinti : 0), yone, yon == .yukari ? 1 : (yon == .asagi ? -1 : 0))
        efekt(r.kivilcim, x, y, yone, s == .hafif ? 2 : 3)
        if crit { efekt("kiv_crit", x, y, yone, 3); ses("crit", x: x) }
        let t: ParcaTur = [.kemik: .kemik, .et: .et, .zirh: .zirh, .tas: .tas, .ahsap: .ahsap][malzeme]!
        parcaSac(x, y, r.parca, t, yone, guc: s == .hafif ? 1 : (s == .ucuncu ? 2 : 3), yukari: yon == .yukari ? 2 : (yon == .asagi ? 0 : 1)); if crit { parcaSac(x, y, 5, .kor, yone, guc: 3) }
        if s == .sonVurus { olaylar.append(Olay(ses: "_sus", siddet: 6)); sonra(6, Olay(ses: "son_vurus")); sonra(6, Olay(ses: "vur_" + malzeme.rawValue, cesit: gorselRast.arasi(0, 3), perde: 82)) }
        else {
            ses(s == .hafif ? "temas" : "temas_agir", cesit: 4, x: x); ses("vur_" + malzeme.rawValue, cesit: 4, siddet: s == .hafif ? 80 : 100, x: x)
            if r.bas > 0 { ses("bas", siddet: r.bas, x: x) }
            if s == .agir { ses("cinlama", siddet: 60, x: x) }
        }
        titre(crit ? .cift : r.titresim)
        // denetim: katmanlardan biri eksikse say
        if o.donma == 0 || d[i].donma == 0 || efektler.last == nil || (r.sarsinti > 0 && sarsKare == 0 && ayar.his.sarsintiYuzde > 0) { olcum.eksikVurus += 1 }
    }
    func engellendi(_ i: Int, _ yone: Int, _ x: Int, _ y: Int) {
        o.donma = max(o.donma, ayar.his.dondur(4)); d[i].donma = max(d[i].donma, ayar.his.dondur(3)); d[i].parla = 1
        d[i].denge += 7; d[i].dengeSayac = 0; d[i].gorunCubuk = 200; if d[i].hal == .dolan { d[i].vx = yone * 200; d[i].x += yone * px(2) }
        o.x -= yone * px(3)
        efekt("kiv_engel", d[i].x - yone * px(11), y, yone, 2); parcaSac(d[i].x - yone * px(11), y, 5, .kor, -yone, guc: 2); sars(1, -yone, 0)
        ses("kalkan", cesit: 4, x: x); titre(.hafif)
        if d[i].denge >= 100 { dengeKir(i, yone) }
    }
    func dengeKir(_ i: Int, _ yone: Int) {
        d[i].denge = 100; d[i].kalkan = 0; d[i].vx = yone * 700; d[i].havaVurus = 0; d[i].ardisik = 0
        if d[i].y > 0 { d[i].y = 0; d[i].vy = 0 }
        d[i].yon = -yone; gec(i, .sersem); efekt("kirik", d[i].x, d[i].y + px(28), 1, 3); ses("denge_kir", x: d[i].x); parcaSac(d[i].x, px(30), 8, .kor, 0, guc: 2)
    }
    func oldur(_ i: Int, _ yone: Int, _ s: VurusSinif, firlat: Int) {
        d[i].can = 0; d[i].infazla = s == .sonVurus; gec(i, .olu); d[i].denge = 0
        d[i].vx = yone * (s == .sonVurus ? 1000 : s == .agir ? 1150 : 620); d[i].vy = s == .hafif ? 0 : max(500, firlat / 2); d[i].y = max(d[i].y, d[i].vy > 0 ? 1 : 0); d[i].yon = -yone
        parcaSac(d[i].x, d[i].y + px(24), s == .sonVurus ? 26 : 12, d[i].tur == .kalkanli ? .zirh : .kemik, yone, guc: 3); parcaSac(d[i].x, d[i].y + px(26), 8, .ruh, 0, yavas: true)
        ses("olum_" + d[i].v.gorsel, x: d[i].x)
        if sahne > 0 || disaridan, !d.contains(where: { $0.hal != .olu }) { yavasHepsi = HisVeri.sonDusmanYavas * 2 }
    }
    func geriVur(_ i: Int, _ m: Mermi) {
        d[i].can -= Mermi.geriHasar; d[i].canSayac = HisVeri.canErimeKare; d[i].gorunCubuk = 200; d[i].poz = .yukari
        let y = m.vx > 0 ? 1 : -1, od = o.donma
        hisUygula(i, .ucuncu, crit: false, yone: y, x: d[i].x, y: m.y, yon: .yukari, malzeme: d[i].v.malzeme); o.donma = od
        sayilar.append(Sayi(deger: Mermi.geriHasar, x: d[i].x, y: d[i].y + px(d[i].v.govde.y1 + 4), crit: true))
        if d[i].can <= 0 { oldur(i, y, .agir, firlat: 900) } else { dengeKir(i, y) }
    }
    func ruhKazan(_ ad: HareketAd, _ s: VurusSinif) {
        let ayni = o.sonHareketler.filter { $0 == ad }.count
        o.sonHareketler.append(ad); if o.sonHareketler.count > 5 { o.sonHareketler.removeFirst() }
        if ad == .hasat { return }
        let e = [14, 22, 32, 0, 40][s.rawValue] * [100, 55, 25, 10, 5, 5][min(5, ayni)] / 100
        ruhEkle(e)
    }
    func ruhEkle(_ e: Int) { let once = o.ruh / 100; o.ruh = min(OyuncuVeri.ruhEnCok, o.ruh + e); if o.ruh / 100 > once { ses("ruh", perde: 90 + 6 * (o.ruh / 100)) } }

    // MARK: düşmanın vuruşu. true = sonuçlandı (değdi, karşılandı ya da kaçıldı)
    func saldiriDeger(_ k: Kutu, isaret: Isaret, hasar: Int, agir: Bool, x: Int, sahip: Int?, mermi: Int? = nil) -> Bool {
        if o.hal == .olu { return false }
        let yone = x >= o.x ? 1 : -1       // saldıranın yönü
        if o.hal == .kacin && o.kare >= OyuncuVeri.dokunulmazBas && o.kare <= OyuncuVeri.dokunulmazSon {
            let eski = OyuncuVeri.govde.tasi(piksel(o.kacinX), piksel(o.y), o.yon)
            guard k.kesisir(o.govde) || k.kesisir(eski) else { return false }
            if o.kare <= OyuncuVeri.kilPayiSon && !o.kilPayiVerildi {
                o.kilPayiVerildi = true; o.critHazir = 90; olcum.kilPayi += 1; yavasDusman = HisVeri.kilPayiYavas; ruhEkle(100)
                efekt("halka", o.x, o.y + px(24), 1, 2); ses("kil_payi"); titre(.cift)
            }
            return true
        }
        guard k.kesisir(o.govde), o.savunmasiz else { return false }
        if karsilaAcik && isaret == .karsila && o.yon == yone { karsilandi(sahip, mermi, yone); return true }
        if (o.hal == .siper || (o.hal == .karsila && o.karsilaAni == 0)) && o.yon == yone && isaret != .kac && !karsilaAcik {
            let h = hasar * (100 - OyuncuVeri.siperKesme) / 100
            o.siperDenge -= hasar * 2; o.vx = -yone * 700; o.donma = ayar.his.dondur(4); if let i = sahip { d[i].donma = ayar.his.dondur(4) }
            efekt("kiv_engel", o.x + yone * px(14), o.y + px(26), yone, 2); ses("siper", cesit: 2); titre(.hafif); sars(1, -yone, 0); canAl(h)
            if o.hal != .olu && o.siperDenge <= 0 { o.siperDenge = 0; o.hal = .sersem; o.kare = 0; efekt("kirik", o.x, o.y + px(26), 1, 3); ses("denge_kir", perde: 80) } else if o.hal != .olu { o.hal = .siper; o.kare = 0 }
            return true
        }
        // yedin
        izKopar(); o.hal = .yarali; o.kare = 0; o.vx = -yone * (agir ? 1300 : 850); if o.y > 0 { o.vy = 300 }
        o.donma = ayar.his.dondur(6); if let i = sahip { d[i].donma = ayar.his.dondur(5); if !d[i].ekranda { olcum.gorulmeden += 1 } }
        o.parla = 2; o.dokunulmaz = OyuncuVeri.dokunulmazYara; o.zincir = 0; o.zincirSayac = 0; o.yon = yone
        efekt("kiv_oyuncu", o.x + yone * px(6), o.y + px(26), -yone, 3); parcaSac(o.x, o.y + px(26), 8, .lila, -yone, guc: 2); sars(agir ? 3 : 2, -yone, 0)
        ses("yaralan", cesit: 2); ses("bas", siddet: 60); titre(agir ? .guclu : .orta); canAl(hasar)
        return true
    }
    func canAl(_ h: Int) {
        let e = max(1, h * ayar.zorluk.hasarYuzde / 100); o.can -= e; o.canSayac = HisVeri.canErimeKare; olcum.alinan += e; olcum.alinanVurus += 1
        if o.can <= 0 { o.can = 0; o.hal = .olu; o.kare = 0; olumSayac = 0; ses("oldun"); titre(.son); yavasHepsi = 30 }
    }
    func karsilandi(_ sahip: Int?, _ mermi: Int?, _ yone: Int) {
        olcum.karsilama += 1; o.karsilaAni = 16; o.kare = 0; o.siperDenge = OyuncuVeri.siperDenge; o.dokunulmaz = max(o.dokunulmaz, 6); ruhEkle(100); o.vx = 0
        let r = HisVeri.tablo[.karsilama]!
        o.donma = ayar.his.dondur(r.vuran); sars(r.sarsinti, -yone, 0)
        let cx = o.x + yone * px(16), cy = o.y + px(30)
        efekt("halka", cx, cy, yone, 3); efekt("kiv_orta", cx, cy, yone, 3); parcaSac(cx, cy, r.parca, .kor, yone, guc: 2); ses("can"); ses("bas", siddet: r.bas); titre(.cinlama)
        if let m = mermi { mermiler[m].bizim = true; mermiler[m].vx = yone * Mermi.geriHiz; mermiler[m].yon = yone; mermiler[m].omur = 200 }
        guard let i = sahip else { return }
        d[i].donma = ayar.his.dondur(r.vurulan); d[i].parla = 2; d[i].gorunCubuk = 200; d[i].denge += d[i].v.sinif == .agir ? 50 : 100
        if d[i].denge >= 100 { dengeKir(i, yone) } else { d[i].sersemSure = 40; d[i].vx = yone * 500; gec(i, .vuruldu) }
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
    func efekt(_ ad: String, _ x: Int, _ y: Int, _ yon: Int, _ tut: Int) { efektler.append(Efekt(ad: ad, x: x, y: y, yon: yon, tut: tut, son: Dunya.efektBoy[ad] ?? 4)) }
    static let efektBoy = ["halka": 5, "halka_yer": 5, "toz": 5, "toz_buyuk": 5, "dalga": 5, "parilti": 5]
    func golge() { golgeler.append(Golge(gorsel: oyuncuGorsel(), x: o.x, y: o.y, yon: o.yon)) }
    func izKopar() { if var i = iz, i.bagli { i.bagli = false; i.x = o.x; i.y = o.y; i.yon = o.yon; iz = i } }
    func izAdim() {
        guard var i = iz else { return }
        i.kare += 1; if i.bagli { i.x = o.x; i.y = o.y; i.yon = o.yon }
        iz = i.kare >= 8 ? nil : i
    }
    static let renkler: [ParcaTur: [UInt32]] = [.kemik: [0xf7f0dc, 0xd3c9bd, 0x9c93a4], .et: [0xa4bea0, 0x6a8a7e, 0x3f5a5c, 0xd3c9bd], .zirh: [0xffe08c, 0xd0966a, 0x9a6148], .tas: [0xa4adc4, 0x737b98], .ahsap: [0xeace88, 0xc09a56, 0x7e5444], .ruh: [0x9af6ee, 0x58e0e0, 0x2aa6b4], .kor: [0xfff0b0, 0xffc850, 0xe88828], .lila: [0xf0d8ff, 0xc494f0, 0x9060c8]]
    func parcaSac(_ x: Int, _ y: Int, _ n: Int, _ t: ParcaTur, _ yone: Int, guc: Int = 1, yukari: Int = 1, yavas: Bool = false) {
        let r = Dunya.renkler[t]!
        for _ in 0..<n where parcalar.count < HisVeri.enCokParca {
            var vx = gorselRast.arasi(100, 420 + guc * 260) * (yone == 0 ? (gorselRast.yuzde(50) ? 1 : -1) : (gorselRast.yuzde(82) ? yone : -yone)), vy = gorselRast.arasi(-120 + yukari * 160, 300 + guc * 170 + yukari * 260)
            if yavas { vx /= 5; vy = gorselRast.arasi(60, 240) }
            parcalar.append(Parca(x: x + px(gorselRast.arasi(-3, 3)), y: y + px(gorselRast.arasi(-4, 4)), vx: vx, vy: vy, omur: gorselRast.arasi(12, 22 + guc * 6), renk: r[gorselRast.arasi(0, r.count - 1)], boy: gorselRast.arasi(1, guc > 1 ? 3 : 2), cekim: yavas ? -2 : 62))
        }
    }
    func gorselAdim() {
        for i in efektler.indices { efektler[i].kare += 1 }; efektler.removeAll { $0.kare >= $0.son * $0.tut }
        for i in golgeler.indices { golgeler[i].kare += 1 }; golgeler.removeAll { $0.kare > 12 }
        for i in sayilar.indices { sayilar[i].kare += 1 }; sayilar.removeAll { $0.kare > 34 }
        for i in parcalar.indices {
            parcalar[i].omur -= 1; parcalar[i].vy -= parcalar[i].cekim; parcalar[i].x += parcalar[i].vx; parcalar[i].y += parcalar[i].vy; parcalar[i].vx = parcalar[i].vx * 95 / 100
            if parcalar[i].y < 0 && parcalar[i].cekim > 0 { parcalar[i].y = 0; parcalar[i].vy = -parcalar[i].vy * 35 / 100; parcalar[i].vx = parcalar[i].vx * 6 / 10 }
        }
        parcalar.removeAll { $0.omur <= 0 }
        for i in d.indices { d[i].ekranda = ekrandaMi(d[i].x) }
    }
    /// Tekrar denetimi: oyunu etkileyen her şeyin özeti.
    var ozet: UInt64 {
        var h: UInt64 = 0xcbf2_9ce4_8422_2325
        func e(_ v: Int) { h = (h ^ UInt64(bitPattern: Int64(v))) &* 0x100_0000_01b3 }
        for v in [kare, o.x, o.y, o.vx, o.vy, o.yon, o.hal.rawValue, o.kare, o.can, o.ruh, o.donma, o.zincir, o.hak, kamX, yavasDusman, jetonBekle, sahne, dalga, Int(truncatingIfNeeded: rast.durum)] { e(v) }
        for q in d { for v in [q.no, q.x, q.y, q.vx, q.vy, q.can, q.hal.rawValue, q.kare, q.denge, q.donma, q.bekleme] { e(v) } }
        for m in mermiler { e(m.x); e(m.omur) }
        return h
    }
}
