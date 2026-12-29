// Etki: hayalet vuruşlar, gecikmeli patlamalar, yerdeki izler, durum etkileri, ahenk, kül. Sayılar EtkiVeri'de.
enum EtkiVeri {
    /// Vuruş sınıfına göre öz birikimi; eşik 100 (boss 170 ve her başlayışta +60)
    static let birikim = [13, 22, 38, 0, 50], esik = 100, bossEsik = 170, bossArtis = 60
    static let sure = [180, 150, 300, 240]                  // yanık, don, kanama, sarsıntı (kare)
    static let yanikAra = 30, yanikHasar = 3, yanikEnCok = 8
    static let kanDolu = 6, kanPatlama = 10, kanPatlamaBoss = 3      // yüzde can
    static let ahenkEsik = [0, 80, 180, 300, 440, 600], ahenkEnCok = 700
    static let ahenkAd = ["", "AĞIT", "ÇAN", "CENAZE", "HASAT", "KIYAMET"]
    static let ahenkRuh = 8, ahenkKul = 10                  // her basamakta yüzde
}
/// Hareketi gölge olarak yeniden oynatır
struct Yanki { var silah: SilahAd, ad: HareketAd, x: Int, y: Int, yon: Int, bekle: Int, kare = 0, yuzde: Int, no: Int, hedefli: Bool, vurulan: [Int] = [], kaynak: SilahAd? = nil }
struct Patlama { var x: Int, y: Int, r: Int, hasar: Int, denge: Int, bekle: Int, ruh: Bool, buz = false, dusmanca = false, tas = false, golge: String? = nil, yon = 1, kare = 0 }
/// Yerde kalan iz. İkinci sıradakiler düşman imzalarından (Imza.swift): sahip koyan düşman, can kaç vuruşa ya da kez dayandığı
struct Alan { enum Tur: Int { case iz, kan, kor, cukur, su, buzlu, kapan, ors, cubuk, sancak }; var x: Int, y: Int, yar: Int, tur: Tur, omur: Int, kare = 0, sahip = 0, can = 0, vuran = -1, ruzgar = 0 }

extension Dunya {
    // MARK: hayalet vuruş
    func yankiEkle(_ s: SilahAd, _ ad: HareketAd, gecikme: Int, yuzde: Int, hedefli: Bool = false) {
        guard yankilar.count < 6 else { return }
        sonNo += 1; yankilar.append(Yanki(silah: s, ad: ad, x: o.x, y: o.y, yon: o.yon, bekle: gecikme, yuzde: yuzde, no: -sonNo, hedefli: hedefli))
    }
    func yankiAdim() {
        for n in yankilar.indices {
            if yankilar[n].bekle > 0 {
                yankilar[n].bekle -= 1
                if yankilar[n].bekle == 0, yankilar[n].hedefli {      // hayalet en yakın düşmanın yanında belirir
                    if let q = d.filter({ $0.canli && !$0.gizli && !$0.uyku && $0.tur != .kukla }).min(by: { abs($0.x - o.x) < abs($1.x - o.x) }), abs(q.x - o.x) < px(240) { let y = q.x >= o.x ? 1 : -1; yankilar[n].yon = y; yankilar[n].x = q.x - y * px(44); yankilar[n].y = q.y } else { yankilar[n].kare = 900 }
                }
                continue
            }
            yankilar[n].kare += 1
            let y = yankilar[n], h = SilahVeri.tablo[y.silah.rawValue][y.ad.rawValue]
            for (a, b, v) in h.ilerle where y.kare >= a && y.kare <= b { yankilar[n].x += v * y.yon }
            for m in h.mermi where m.kare == y.kare { oyuncuMermisi(m, x: y.x, y: y.y, yon: y.yon, yuzde: y.yuzde, silah: y.silah, ad: y.ad) }
            guard y.kare >= h.hazirlik, y.kare < h.hazirlik + h.etkin, h.kutu.x1 > h.kutu.x0 else { continue }
            if h.tekrar > 0, y.kare > h.hazirlik, (y.kare - h.hazirlik) % h.tekrar == 0 { yankilar[n].vurulan = [] }
            let k = h.kutu.tasi(piksel(y.x), piksel(y.y), y.yon)
            for i in d.indices where d[i].canli && !d[i].gizli && !yankilar[n].vurulan.contains(d[i].no) && k.kesisir(d[i].govdeK) {
                yankilar[n].vurulan.append(d[i].no)
                vur(i, Kaynak(h: h, ad: y.ad, silah: y.kaynak ?? y.silah, yon: y.yon, x: y.x, y: y.y, yuzde: y.yuzde, dogrudan: false, no: y.no))
            }
        }
        yankilar.removeAll { $0.bekle == 0 && $0.kare >= SilahVeri.tablo[$0.silah.rawValue][$0.ad.rawValue].hazirlik + SilahVeri.tablo[$0.silah.rawValue][$0.ad.rawValue].etkin + 8 }
    }

    // MARK: patlama
    func patlamaEkle(_ x: Int, _ y: Int, _ r: Int, _ hasar: Int, gecikme: Int, ruh: Bool, denge: Int, buz: Bool = false, dusmanca: Bool = false, tas: Bool = false, golge: String? = nil, yon: Int = 1) {
        guard patlamalar.count < 12 else { return }
        patlamalar.append(Patlama(x: x, y: y, r: r, hasar: hasar, denge: denge, bekle: gecikme, ruh: ruh, buz: buz, dusmanca: dusmanca, tas: tas, golge: golge, yon: yon))
    }
    func patlamaGorsel(_ x: Int, _ y: Int, ad: String = "patlama_ruh", _ tut: Int = 3) { efekt(ad, x, y, 1, tut); sars(3, 1, 0); ses("patlama", x: x); titre(.guclu) }
    func patlamaAdim() {
        for n in patlamalar.indices {
            patlamalar[n].kare += 1; patlamalar[n].bekle -= 1
            guard patlamalar[n].bekle == 0 else { continue }
            let p = patlamalar[n]
            efekt(p.buz ? "patlama_buz" : (p.ruh ? "patlama_ruh" : "patlama"), p.x, p.y, 1, 3); sars(p.r > 50 ? 3 : 2, 1, 0); ses(p.buz ? "buz_kir" : "patlama", x: p.x); titre(.orta)
            parcaSac(p.x, p.y, p.r / 4, p.buz ? .buz : (p.ruh ? .ruh : .kor), 0, guc: 3)
            let k = Kutu(-p.r, -p.r, p.r, p.r).tasi(piksel(p.x), piksel(p.y), 1)
            for i in d.indices where d[i].canli && !d[i].gizli && k.kesisir(d[i].govdeK) { alanVurusu(i, hasar: p.hasar, denge: p.denge, sinif: .ucuncu, yone: d[i].x >= p.x ? 1 : -1); if p.buz && d[i].canli { birik(i, .buz, 40) } }
            if p.buz { for n in alanlar.indices where alanlar[n].tur == .su && abs(alanlar[n].x - p.x) < px(p.r + alanlar[n].yar) && abs(alanlar[n].y - p.y) < px(p.r + 10) { suDon(n) } }
            if p.dusmanca { _ = saldiriDeger(k, isaret: .kac, hasar: min(p.hasar, 16), agir: false, x: p.x, sahip: nil) }
            kirVurus(k)
        }
        patlamalar.removeAll { $0.bekle <= 0 }
    }

    // MARK: yerdeki iz
    func alanEkle(_ x: Int, _ y: Int, _ yar: Int, _ t: Alan.Tur, _ sure: Int, sahip: Int = 0, can: Int = 0) {
        if sahip == 0, alanlar.contains(where: { $0.tur == t && abs($0.x - x) < px(yar) && abs($0.y - y) < px(8) && $0.omur > sure - 20 }) { return }
        if alanlar.count >= 18 { alanlar.removeFirst() }
        alanlar.append(Alan(x: x, y: harita == nil ? 0 : zeminAl(x, y + px(4), px(3), canli: false), yar: yar, tur: t, omur: sure, sahip: sahip, can: can))
    }
    func alanAdim() {
        for n in alanlar.indices {
            alanlar[n].omur -= 1; alanlar[n].kare += 1; if alanlar[n].ruzgar > 0 { alanlar[n].ruzgar -= 1 }
            if imzaAlan(n) { continue }
            let a = alanlar[n]
            if a.tur == .kor {
                if a.kare > 6, a.kare % 6 == 0 { let k = Kutu(-a.yar, 0, a.yar, 12).tasi(piksel(a.x), piksel(a.y), 1); _ = saldiriDeger(k, isaret: .kac, hasar: 9, agir: false, x: a.x, sahip: nil) }
                if a.ruzgar > 0, a.kare % 18 == 0 { for i in d.indices where d[i].canli && !d[i].gizli && d[i].v.ucan == 0 && d[i].tur != .korukcu && abs(d[i].x - a.x) < px(a.yar + 6) && abs(d[i].y - a.y) < px(12) { canDus(i, 8); if d[i].canli { birik(i, .kor, 40) } } }      // körüğün uzattığı alev herkese
                continue
            }
            guard a.kare % 20 == 5 else { continue }
            for i in d.indices where d[i].canli && !d[i].uyku && abs(d[i].x - a.x) < px(a.yar + 9) && abs(d[i].y - a.y) < px(12) {
                if a.tur == .iz { birik(i, .kor, 26); d[i].yavasSayac = 40; canDus(i, 2) } else { birik(i, .kan, 40) }
            }
        }
        alanlar.removeAll { $0.omur <= 0 }
    }
    func etkiAdim() { if !yankilar.isEmpty { yankiAdim() }; if !patlamalar.isEmpty { patlamaAdim() }; if !alanlar.isEmpty { alanAdim() }; if !kuller.isEmpty { kulAdim() } }

    // MARK: durum etkileri
    func ozEkle(_ i: Int, _ s: SilahAd, _ sinif: VurusSinif) {
        guard d[i].canli else { return }
        if d[i].durum[2] > 0 {      // kanayan her vuruşta biraz daha açılır, sonunda boşalır
            d[i].kanYigin += 1
            if d[i].kanYigin >= EtkiVeri.kanDolu {
                d[i].kanYigin = 0; d[i].durum[2] = 0; let h = max(8, d[i].enCok * (d[i].v.boss ? EtkiVeri.kanPatlamaBoss : EtkiVeri.kanPatlama) / 100)
                parcaSac(d[i].x, d[i].y + px(26), 18, .lila, 0, guc: 3); ses("kan_patla", x: d[i].x); canDus(i, d[i].tur == .kukla ? 20 : h, etiket: "KAN")
                if !d[i].canli { return }
            }
        }
        if sinif == .agir || sinif == .sonVurus, d[i].durum[0] > 0, d[i].durum[3] > 0 { d[i].durum[0] = 0; d[i].durum[3] = 0; patlamaEkle(d[i].x, d[i].y + px(24), 64, 22, gecikme: 2, ruh: false, denge: 30) }
        if let z = nit.oz[s.rawValue] { birik(i, z, EtkiVeri.birikim[sinif.rawValue]) }
    }
    func birik(_ i: Int, _ z: Oz, _ v: Int) {
        guard d[i].canli, d[i].durum[z.rawValue] == 0 else { return }
        d[i].birikim[z.rawValue] += v
        if d[i].birikim[z.rawValue] >= (d[i].v.boss ? EtkiVeri.bossEsik + EtkiVeri.bossArtis * d[i].durumSay : EtkiVeri.esik) { durumBaslat(i, z) }
    }
    func durumBaslat(_ i: Int, _ z: Oz) {
        let k = z.rawValue; d[i].birikim[k] = 0; d[i].durum[k] = EtkiVeri.sure[k] * nit.durumSure / 100; d[i].durumSay += 1; olcum.durum += 1
        if z == .kan { d[i].kanYigin = 1 }
        ses(["yan", "don", "kana", "can"][k], siddet: 80, x: d[i].x); parcaSac(d[i].x, d[i].y + px(26), 10, [.kor, .buz, .lila, .zirh][k], 0, guc: 2)
        if nit.etki.contains(.ruhFirtinasi), d[i].durum.filter({ $0 > 0 }).count >= 3 {
            for n in 0..<3 { patlamaEkle(d[i].x + px((n - 1) * 46), d[i].y + px(24), 48, 18, gecikme: 6 + n * 9, ruh: true, denge: 20) }
            durumYay(i, uzak: 130); d[i].durum = [0, 0, 0, 0]
        }
    }
    /// Üstündeki etkileri yakındakilere taşır
    func durumYay(_ i: Int, uzak: Int = 90) {
        for j in d.indices where j != i && d[j].canli && !d[j].uyku && abs(d[j].x - d[i].x) < px(uzak) && abs(d[j].y - d[i].y) < px(50) { for k in 0..<4 where d[i].durum[k] > 0 && d[j].durum[k] == 0 { durumBaslat(j, Oz(rawValue: k)!) } }
    }
    func durumAdim(_ i: Int) {
        if d[i].yavasSayac > 0 { d[i].yavasSayac -= 1 }
        if d[i].durum[0] | d[i].durum[1] | d[i].durum[2] | d[i].durum[3] == 0 { return }
        guard d[i].canli else { d[i].durum = [0, 0, 0, 0]; return }
        for k in 0..<4 where d[i].durum[k] > 0 { d[i].durum[k] -= 1; if k == 2 && d[i].durum[2] == 0 { d[i].kanYigin = 0 } }
        if d[i].durum[0] > 0, d[i].durum[0] % EtkiVeri.yanikAra == 0 { canDus(i, min(EtkiVeri.yanikEnCok, EtkiVeri.yanikHasar + d[i].enCok / 160) * (nit.tilsim.contains(.korTanesi) ? 2 : 1)); parcaSac(d[i].x, d[i].y + px(30), 2, .kor, 0, yavas: true) }
        else if d[i].durum[0] > 0, kare % 7 == 0 { parcaSac(d[i].x, d[i].y + px(gorselRast.arasi(6, d[i].v.govde.y1)), 1, .kor, 0, yavas: true) }
        if d[i].durum[2] > 0, kare % 16 == 0 { parcaSac(d[i].x, d[i].y + px(24), 1, .lila, 0) }
        if d[i].durum[1] > 0, kare % 14 == 0 { parcaSac(d[i].x, d[i].y + px(gorselRast.arasi(6, d[i].v.govde.y1)), 1, .buz, 0, yavas: true) }
    }
    /// Hasar sayısı: yakındaki eskileri yukarı iter, aynı söz yan yana iki kez yazılmaz
    func sayiEkle(_ v: Int, _ x: Int, _ y: Int, crit: Bool, _ etiket: String) {
        let ayni = sayilar.contains { $0.etiket == etiket && $0.kare < 14 && abs($0.x - x) < px(110) }, soz = ayni ? "" : etiket
        for s in sayilar.indices where abs(sayilar[s].x - x) < px(20) { sayilar[s].y += px(soz.isEmpty ? 11 : 22) }
        if sayilar.count > 24 { sayilar.removeFirst() }
        sayilar.append(Sayi(deger: v, x: x, y: y, crit: crit, etiket: soz))
    }
    /// Vuruş hissi olmadan can düşürür (yanık, kan)
    func canDus(_ i: Int, _ h: Int, etiket: String = "") {
        guard d[i].canli else { return }
        if d[i].tur == .ayna { return }
        if d[i].im.kopya != 0 { dagil(i); return }
        d[i].can -= h; if d[i].v.boss { canKilit(i) }; d[i].canSayac = HisVeri.canErimeKare; d[i].gorunCubuk = max(d[i].gorunCubuk, 120); olcum.verilen += h
        if d[i].tur == .kukla { d[i].can = max(1, d[i].can) }
        if h > 2 { sayiEkle(h, d[i].x + px(gorselRast.arasi(-8, 8)), d[i].y + px(d[i].v.govde.y1), crit: !etiket.isEmpty, etiket) }
        if d[i].can <= 0 { oldur(i, d[i].x >= o.x ? 1 : -1, .hafif, firlat: 0) }
    }
    /// Ruh bağı: son vurulan iki düşman birbirinin dengesini de yer
    func bagla(_ i: Int, _ denge: Int) {
        guard nit.etki.contains(.ruhBagi) else { return }
        let no = d[i].no
        if sonVurulan.last != no { sonVurulan.append(no); if sonVurulan.count > 2 { sonVurulan.removeFirst() } }
        guard denge > 0, let on = sonVurulan.first(where: { $0 != no }), let j = d.firstIndex(where: { $0.no == on && $0.canli }), abs(d[j].x - d[i].x) < px(280), d[j].hal != .sersem, d[j].tur != .kukla else { return }
        d[j].denge += denge / 2; d[j].dengeSayac = 0; d[j].gorunCubuk = 120; if d[j].denge >= d[j].v.dengeEnCok { dengeKir(j, d[j].x >= o.x ? 1 : -1) }
    }

    // MARK: ahenk
    var ahenkSeviye: Int { var s = 0; for (i, e) in EtkiVeri.ahenkEsik.enumerated() where ahenk >= e { s = i }; return s }
    func ahenkEkle(_ v: Int) {
        guard v > 0 else { return }
        let once = ahenkSeviye; ahenk = min(EtkiVeri.ahenkEnCok, ahenk + v); ahenkBekle = 150
        if ahenkSeviye > once { ses("ahenk", perde: 84 + 8 * ahenkSeviye); ahenkParla = 24 }
        if ahenkSeviye > enAhenk { enAhenk = ahenkSeviye }
    }
    func ahenkAdim() { if ahenkParla > 0 { ahenkParla -= 1 }; if ahenkBekle > 0 { ahenkBekle -= 1 } else if ahenk > 0 { ahenk = max(0, ahenk - 1 - ahenkSeviye / 2) } }

    // MARK: kül
    func kulSac(_ x: Int, _ y: Int, _ k: Int) {
        guard k > 0 else { return }
        let n = min(16, 2 + k / 12), taban = zeminAl(x, y + px(4), px(4))
        for i in 0..<n { let p = k * (i + 1) / n - k * i / n; if p > 0 { kuller.append(KulTane(x: x, y: max(y, taban + px(6)), vx: rast.arasi(-520, 520), vy: rast.arasi(300, 1000), deger: p)) } }
    }
    func kulAdim() {
        var alinan = 0
        for n in kuller.indices {
            kuller[n].kare += 1
            if kuller[n].kare < 26 { kuller[n].vy -= 52; kuller[n].vx = kuller[n].vx * 94 / 100 }
            else {      // süzülüp oyuncuya akar
                let dx = o.x - kuller[n].x, dy = o.y + px(22) - kuller[n].y, h = min(2600, 200 + (kuller[n].kare - 26) * 90), (vx, vy) = yonHiz(dx, dy, h)
                kuller[n].vx = (kuller[n].vx * 3 + vx) / 4; kuller[n].vy = (kuller[n].vy * 3 + vy) / 4
                if abs(dx) < px(12) && abs(dy) < px(22) || kuller[n].kare > 260 { alinan += kuller[n].deger; kuller[n].deger = 0 }
            }
            kuller[n].x += kuller[n].vx; kuller[n].y += kuller[n].vy
        }
        if alinan > 0 { kah.kul += alinan; if kuyu != nil { kuyu!.kul += alinan }; kahDegisti = true; kulParla = 14; if kare - sonKulSes > 3 { sonKulSes = kare; ses("kul", cesit: 3, siddet: 55) } }
        kuller.removeAll { $0.deger == 0 }
    }
    func bicildi(_ i: Int) {
        let q = d[i], v = q.v
        if let (t, n) = v.bolun { for k in 0..<n { let j = dusmanEkle(t, piksel(q.x) + (k * 2 - 1) * 12, y: piksel(q.y)); d[j].alan = q.alan; d[j].y = q.y + 1; d[j].zem = q.zem; d[j].vy = 760; d[j].vx = (k * 2 - 1) * 430; d[j].bekleme = 40; d[j].im.kurdu = q.im.kurdu; gec(j, .havada) } }
        if q.im.calinan > 0 { kulSac(q.x, q.y, q.im.calinan * 2); soz("İKİ KATI", q.x, q.y + px(30)) }
        guard bolum != nil else { return }
        kulSac(q.x, q.y + px(20), (v.boss ? kuyu.map { KuyuVeri.bossKul($0.derinlik) } ?? v.kul * (100 + Kahraman.turKul * kah.tur) / 100 : max(1, v.tehdit) * (q.huy == nil ? 9 : 24) * bolum!.kul / 100 + (kuyu == nil ? 0 : 1)) * nit.kul / 100 * (100 + EtkiVeri.ahenkKul * ahenkSeviye) / 100)
        bolumBicildi(q)
    }
}
/// Tam sayı karekök
func kok(_ n: Int) -> Int { if n <= 0 { return 0 }; var x = n, y = (x + 1) / 2; while y < x { x = y; y = (x + n / x) / 2 }; return x }
/// (dx,dy) yönünde h hızı
func yonHiz(_ dx: Int, _ dy: Int, _ h: Int) -> (Int, Int) { let a = dx / 16, b = dy / 16, u = max(1, kok(a * a + b * b)); return (a * h / u, b * h / u) }
