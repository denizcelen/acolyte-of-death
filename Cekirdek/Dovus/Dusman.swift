// Düşman: üç durumlu davranış (dolan → jeton al, saldır → açık ver), tepkiler, denge. Boss kendi jetonuyla dövüşür.
enum DHal: Int { case dogus, dolan, yaklas, saldiri, vuruldu, acik, siper, havada, yerde, sersem, sicra, olu, kukre }

struct Dusman {
    var no: Int, tur: DusmanTur
    var x: Int, y = 0, vx = 0, vy = 0, yon = -1
    var can: Int, enCok: Int, gecikenCan: Int, canSayac = 0
    var hal = DHal.dolan, kare = 0
    var donma = 0, parla = 0
    var denge = 0, dengeSayac = 0
    var sIdx = 0, degdi = false, bekleme = 40
    var poz = VurusYon.orta, sersemSure = 0
    var bozDenge = 0                    // ◯ hazırlığında yediği denge
    var havaVurus = 0, ardisik = 0, kalkan = 0, havaBagisik = 0
    var sonHareket = -1, ayniSayi = 0, uyumNo = 0
    var ekranda = false, yuruKare = 0, yururken = false
    var ofke = false                    // zinciri yedi, ayakta kaldı: hemen karşılık verir ve hafif vuruşla kesilmez
    var gorunCubuk = 0, infazla = false, sicraBekle = 0
    var salinim = 0                     // kukla
    // arazi ve uyku
    var zem = 0, evX = 0, uyku = false, evre = 1, sayildi = false, engel = 0, atlaBekle = 0
    // etkiler
    var durum = [0, 0, 0, 0], birikim = [0, 0, 0, 0], kanYigin = 0, durumSay = 0, yavasSayac = 0, donSayac = 0
    var koruma = 0, gorunmez = false, sasirma = 0, irkil = 0, carpan = 0, carpHasar = 0, cekKare = 0
    var dalisX = 0, dalisY = 0, uyandi = 0
    var alan = 0                        // bağlı olduğu kilitli dövüş alanı (sıra no + 1), 0 yok
    var huy: SeckinHuy? = nil           // seçkin düşman
    var im = ImzaHal()                  // imza hareketi (Imza.swift)
    var adi = "", odul: [String] = [], seckinNo = 0      // yolculuğun adlı seçkini
    var bh = BossHal()                  // boss'un kendi kuralı (BossKural.swift)
    var iz = 0, izSayac = 0, dikis = 0, dikisSayac = 0, ok = 0, carpPatlar = false      // silah kurallarının bıraktığı
    var v: DusmanSatir { DusmanVeri.dizi[tur.rawValue] }
    var s: DusmanSaldiri { v.saldirilar[sIdx] }
    var gizli: Bool { gorunmez || bh.sak || im.dalgic || hal == .dogus || hal == .kukre }      // vurulamaz
    var canli: Bool { hal != .olu && hal != .dogus }
    var saldiriyor: Bool { hal == .saldiri && kare < s.sonTemas + s.etkin }
    /// Sıradaki temasa kalan kare (bot ve arayüz için)
    var temasaKalan: Int { for t in s.temaslar where kare < t + (t == s.sonTemas ? 999 : s.etkin) { return t - kare }; return s.sonTemas - kare }
    /// Attan düşünce gövde küçülür
    var yaya: Bool { tur == .atli && evre >= 3 }
    var govde: Kutu { yaya ? BossKuralVeri.yayaGovde : v.govde }
    var govdeK: Kutu { govde.tasi(piksel(x), piksel(y), yon) }
    var jetonlu: Bool { hal == .yaklas || saldiriyor }
    var ucuyor: Bool { v.ucan > 0 }
    /// ⛓ ne kadar tutar: zincircinin dostu geliyorsa uzun
    var tutSure: Int { im.alt == 1 && tur == .zincirci ? ImzaVeri.tutUzun : s.tutSure }
    /// Önü kapalı mı: kalkan yalnız dururken, yürürken ve hazırlıkta tutulur.
    var kalkanli: Bool { v.onuKapali && kalkan == 0 && durum[1] == 0 && (hal == .dolan || hal == .yaklas || hal == .siper || (hal == .saldiri && kare < s.hazirlik)) || hal == .siper }
    /// Don ve kara iz yavaşlatır: bazı kareleri atlar
    mutating func donmusKare() -> Bool {
        guard durum[1] > 0 || yavasSayac > 0, hal != .olu, hal != .havada else { return false }
        donSayac += 1; return v.boss ? donSayac % 5 == 0 : donSayac % 2 == 0
    }
}

extension Dunya {
    func dusmanAdim(_ i: Int) {
        if d[i].kalkan > 0 { d[i].kalkan -= 1 }
        if d[i].havaBagisik > 0 { d[i].havaBagisik -= 1 }
        if d[i].sicraBekle > 0 { d[i].sicraBekle -= 1 }
        if d[i].atlaBekle > 0 { d[i].atlaBekle -= 1 }
        if d[i].irkil > 0 { d[i].irkil -= 1 }
        if d[i].sasirma > 0 { d[i].sasirma -= 1 }
        if d[i].carpan > 0 { d[i].carpan -= 1 }
        if d[i].uyandi > 0 { d[i].uyandi -= 1 }
        if d[i].denge > 0 && d[i].hal != .sersem { d[i].dengeSayac += 1; if d[i].dengeSayac > DusmanVeri.dengeBosalma && kare % 3 == 0 { d[i].denge -= d[i].v.boss ? 2 : 1; d[i].denge = max(0, d[i].denge) } }
        d[i].kare += 1; d[i].yururken = false
        if d[i].uyku { uykuAdim(i); dusmanFizik(i); return }
        if d[i].v.boss { if bossAdim(i) { dusmanFizik(i); return } } else if imzaAdim(i) { dusmanFizik(i); return }
        let fark = hedefX(i) - d[i].x, u = abs(piksel(fark)), yone = d[i].sasirma > 0 ? d[i].yon : (fark >= 0 ? 1 : -1), v = d[i].v
        switch d[i].hal {
        case .dogus: if d[i].kare > 34 { gec(i, .dolan) }
        case .dolan:
            if d[i].tur == .kukla { d[i].vx = 0; d[i].salinim = max(0, d[i].salinim - 1); if d[i].salinim == 0 { d[i].can = d[i].enCok; d[i].ardisik = 0 }; return }
            d[i].yon = yone; d[i].ardisik = 0
            if d[i].bekleme > 0 { d[i].bekleme -= d[i].huy == .ofkeli || d[i].im.hiz > 0 ? min(2, d[i].bekleme) : 1 }
            if v.uzak && !ucar(i) && u < 62 && d[i].sicraBekle == 0 && o.hal != .olu && abs(o.y - d[i].y) < px(60) { sicra(i); return }
            // tehdit: aralıkta gidip gelir, boş durmaz
            let a = imz.duello != 0 && imz.duello != d[i].no && !v.boss ? ImzaVeri.duelloAra : v.mesafe, faz = (kare + d[i].no * 47) % 170
            var hedef = 0
            if u > a.upperBound { hedef = yone } else if u < a.lowerBound { hedef = -yone } else if faz < 34 { hedef = yone } else if faz > 95 && faz < 130 { hedef = -yone }
            if (d[i].x < px(solSinir + 30) && hedef < 0) || (d[i].x > px(sagSinir - 30) && hedef > 0) { hedef = 0 }
            yuru(i, hedef, u > a.upperBound + 30 ? 100 : 65)
            if hedef == yone, u > 24 { atlaDene(i, yone) }
        case .yaklas:
            d[i].yon = yone
            let s = d[i].s, m = s.menzil, dy = abs(piksel(o.y - d[i].y))
            if m.contains(u) && (v.hiz == 0 || ekrandaMi(d[i].x)) && dy < s.yMenzil && bossHazir(i) && (v.boss || !v.uzak || harita == nil || harita!.gorur(d[i].x, d[i].y + px(30), o.x, o.y + px(24))) { d[i].ofke = false; saldiriBasla(i); return }
            if d[i].kare > 130 { d[i].bekleme = v.boss ? 6 : 30; gec(i, .dolan); return }
            yuru(i, m.contains(u) ? (dy >= s.yMenzil || v.boss && !ekrandaMi(d[i].x) ? yone : 0) : (u > m.upperBound ? yone : -yone), 150)
            atlaDene(i, yone)
            if u < m.lowerBound && (d[i].x < px(solSinir + 26) || d[i].x > px(sagSinir - 26) || d[i].engel != 0) { d[i].bekleme = v.boss ? 4 : 20; gec(i, .dolan) }
        case .saldiri: saldiriAdim(i)
        case .vuruldu, .acik, .siper:
            if d[i].cekKare > 0 { d[i].cekKare -= 1; if d[i].cekKare == 0 { d[i].vx = 0; d[i].vy = 0 } } else { d[i].vx = d[i].vx * 80 / 100 }
            if d[i].tur == .kukla { d[i].salinim = 90 }
            if d[i].kare >= d[i].sersemSure {
                if d[i].hal == .siper { d[i].bekleme = 0 }
                if d[i].ofke && d[i].hal == .vuruldu && o.hal != .olu && test?.saldirmaz != true {
                    d[i].yon = yone
                    if v.uzak { d[i].ofke = false; if !ucar(i) { sicra(i); return } }
                    else if d.filter({ !$0.v.uzak && $0.jetonlu }).count < ayar.zorluk.yakinJeton, ekrandaMi(d[i].x), let k = saldiriSec(i, u) { d[i].sIdx = k; saldiriBasla(i); return }
                    d[i].bekleme = 0
                }
                gec(i, .dolan)
            }
        case .sersem:
            d[i].vx = d[i].vx * 80 / 100
            if d[i].kare >= (v.boss ? DusmanVeri.bossSersem : DusmanVeri.sersemlik) { d[i].denge = 0; d[i].bekleme = v.boss ? 8 : 20; gec(i, .dolan) }
        case .kukre:
            d[i].vx = d[i].vx * 70 / 100; d[i].yon = yone
            if d[i].kare == 22 { ses("kukre", perde: v.sinif == .agir ? 90 : 110, x: d[i].x); sars(4, 1, 0); titre(.guclu); efekt("halka", d[i].x, d[i].y + px(v.govde.y1 * 6 / 10), 1, 6); if u < 130 && o.hal != .olu && o.hal != .kacin { o.vx = yone * 1500; if o.hal != .hava { o.hal = .yarali; o.kare = 8 } } }
            if d[i].kare >= 62 { d[i].bekleme = 4; gec(i, .dolan) }
        case .havada:
            if d[i].y <= d[i].zem && d[i].vy <= 0 {
                d[i].y = d[i].zem
                if d[i].vy < -1200 { d[i].vy = -d[i].vy * 30 / 100; d[i].y += 1; efekt("toz_buyuk", d[i].x, d[i].y, 1, 3); ses("yere_dus", x: d[i].x); sars(1, 0, -1) }
                else { d[i].vy = 0; gec(i, .yerde); efekt("toz", d[i].x, d[i].y, 1, 3); ses("yere_dus", siddet: 60, x: d[i].x) }
            }
        case .yerde: d[i].vx = d[i].vx * 78 / 100; if d[i].kare > 26 { d[i].havaVurus = 0; d[i].havaBagisik = 40; d[i].ardisik = 0; d[i].bekleme = min(d[i].bekleme, 30); gec(i, .dolan) }
        case .sicra: if d[i].y <= d[i].zem && d[i].vy <= 0 && d[i].kare > 6 { d[i].vx = 0; if d[i].kare > 28 { gec(i, .dolan); d[i].bekleme = min(d[i].bekleme, 25) } }
        case .olu:
            d[i].vx = d[i].vx * (d[i].y > d[i].zem ? 98 : 84) / 100
            if d[i].huy == .lanetli && d[i].kare == 4 { patlamaEkle(d[i].x, d[i].zem + px(20), 52, 20, gecikme: 44, ruh: true, denge: 40, dusmanca: true) }
            if v.patlar { fitilAdim(i) }
            if d[i].kare > 34 && d[i].kare % (v.boss ? 2 : 3) == 0 { let g = v.govde.x1 + 6; parcaSac(d[i].x + px(rast.arasi(-g, g)), d[i].y + px(rast.arasi(2, v.boss ? v.govde.y1 / 2 : 8)), 1, .ruh, 0, yavas: true) }
        }
        dusmanFizik(i)
    }
    func ucar(_ i: Int) -> Bool { d[i].v.ucan > 0 }
    /// Yerçekimi, duvar, uçurum, çarpma
    func dusmanFizik(_ i: Int) {
        if d[i].im.asili, d[i].hal != .olu { asiliFizik(i); return }
        let v = d[i].v, icte = arena != nil && d[i].alan == arenaNo, sol = px(icte ? solSinir + 14 : 14), sag = px((icte ? sagSinir : genislik) - 14), hal = d[i].hal
        let savrulan = hal == .havada || hal == .vuruldu || hal == .olu
        var yeni = d[i].x + d[i].vx, duvar = 0
        let yerde = d[i].y <= d[i].zem
        d[i].engel = 0
        if let m = harita, !(v.boss && arena == nil && hal == .dogus) {
            let r = m.yatay(d[i].x, d[i].y, d[i].vx, px(8), px(min(v.ucan > 0 ? 14 : 38, v.govde.y1)), basamak: yerde && v.ucan == 0)
            yeni = r.0; duvar = r.2; if r.1 != d[i].y { d[i].y = r.1 }
            if duvar != 0 { d[i].engel = duvar }
        } else if yeni < sol || yeni > sag { duvar = yeni < sol ? -1 : 1 }
        if icte, yeni < sol || yeni > sag { duvar = yeni < sol ? -1 : 1 }
        if d[i].carpan > 0 && abs(d[i].vx) > 500 { if duvar != 0 { carpma(i, duvar) } else if hal != .olu, let j = d.indices.first(where: { $0 != i && d[$0].canli && !d[$0].gizli && d[$0].tur != .kukla && d[$0].govdeK.kesisir(d[i].govdeK) }) { carpma(i, isaretli(d[i].vx), j) } }
        if duvar != 0 && abs(d[i].vx) > 900 && savrulan { d[i].vx = -d[i].vx * 45 / 100; efekt("toz_buyuk", yeni, d[i].y, 1, 3); ses("duvar", x: d[i].x); sars(2, duvar, 0) }
        d[i].x = harita == nil || icte ? sinirla(yeni, sol, sag) : yeni
        // dikey
        if harita != nil {
            let ay = d[i].y + (yerde ? px(2) : 0); d[i].zem = zeminAl(d[i].x, ay, px(6), canli: false)
            if v.ucan > 0, o.zem < d[i].zem - px(30) { d[i].zem = zeminAl(d[i].x, ay, px(6), tek: false, canli: false) }      // uçan, altındaki ince platformun içinden oyuncuya iner
        }
        let z = d[i].zem
        if v.ucan > 0 && ![.havada, .yerde, .sersem, .olu, .acik].contains(hal) {      // süzülür
            if hal == .saldiri && d[i].s.dalis != nil && d[i].kare >= d[i].s.dalis!.0 && d[i].kare <= d[i].s.dalis!.1 || d[i].cekKare > 0 { d[i].y = max(z + px(6), d[i].y + d[i].vy) }
            else { let taban = max(z, o.zem - px(20) > z && o.zem - z < px(120) ? o.zem : z), h = taban + px(v.ucan) + px(5) * (((kare + d[i].no * 31) % 80) < 40 ? 1 : -1); d[i].vy = 0; d[i].y += sinirla((h - d[i].y) / 14, -px(3), px(2)) }
        } else if hal != .kukre || d[i].y > z {
            if d[i].y > z || d[i].vy > 0 {
                d[i].vy = max(-2300, d[i].vy - (hal == .havada ? 74 + d[i].havaVurus * 6 : (hal == .olu ? 80 : 74)))
                if d[i].vy > 0, let m = harita, let t = m.tavan(d[i].x, d[i].y + d[i].vy, px(6), px(min(38, v.govde.y1))) { d[i].y = max(d[i].y, t); d[i].vy = 0 } else { d[i].y += d[i].vy }
                if d[i].y <= z && d[i].vy <= 0 && hal == .havada { d[i].y = z }      // sekme ya da yatma bir sonraki adımda, hızına göre
                else if d[i].y <= z && d[i].vy <= 0 {
                    let sert = d[i].vy < -900; d[i].y = z; d[i].vy = 0
                    if hal == .olu || sert { efekt("toz", d[i].x, z, 1, 3); ses("yere_dus", siddet: 70, x: d[i].x) }
                }
            } else if d[i].y < z, z - d[i].y < px(20) { d[i].y = z }
        }
        // uçurum ve diken: ittiğin düşman ölür ya da ağır yaralanır
        if let m = harita, hal != .olu, v.ucan == 0 {
            if d[i].y < -px(20) { ses("dus", x: d[i].x); oldur(i, 1, .hafif, firlat: 0); d[i].sayildi = false; d[i].y = -px(60); d[i].vy = 0; d[i].zem = -px(60) }
            else if d[i].y <= z, kare % 24 == 0, !v.boss, m.deger(.diken, d[i].x, d[i].y, px(4), px(8)) { parcaSac(d[i].x, d[i].y + px(10), 10, .kemik, 0, guc: 2); ses("vur_kemik", cesit: 4, x: d[i].x); canDus(i, max(40, d[i].enCok / 3), etiket: "DİKEN"); if d[i].canli { d[i].vy = 900; d[i].y += 1; d[i].vx = -d[i].yon * 500; gec(i, .havada) } }
        }
    }
    /// Savrulan düşman duvara ya da başkasına çarptı
    func carpma(_ i: Int, _ yone: Int, _ j: Int? = nil) {
        let h = d[i].carpHasar; d[i].carpan = 0
        let x = d[i].x + yone * px(8), y = d[i].y + px(24)
        efekt("kiv_agir", x, y, -yone, 3); efekt("toz_buyuk", x, d[i].y, -yone, 3); ses("duvar", x: x); ses("bas", siddet: 80); sars(3, yone, 0); titre(.guclu); ahenkEkle(18)
        if d[i].canli {
            let hs = h * nit.hasar / 100 * nit.crit / 175; olcum.crit += 1
            d[i].denge += 24; canDus(i, hs, etiket: "ÇARPMA"); d[i].donma = max(d[i].donma, ayar.his.dondur(6)); d[i].parla = 2
            if d[i].canli, d[i].denge >= d[i].v.dengeEnCok, d[i].hal != .sersem { dengeKir(i, yone) }
        }
        if d[i].carpPatlar { d[i].carpPatlar = false; patlamaEkle(x, y, 58, 26, gecikme: 1, ruh: true, denge: 36) }
        if let j = j { d[i].vx = d[i].vx / 4; alanVurusu(j, hasar: h, denge: 30, sinif: .agir, yone: yone) }
    }
    func saldiriBasla(_ i: Int) { d[i].degdi = false; if !d[i].v.boss { imzaBasla(i) }; d[i].gorunmez = false; d[i].bozDenge = 0; gec(i, .saldiri); d[i].vx = 0; olcum.saldiri += 1; if d[i].v.boss { bossBasla(i) }; ses("uyari_" + d[i].s.isaret.rawValue, x: d[i].x) }
    func gec(_ i: Int, _ h: DHal) { if d[i].gorunmez && h != .saldiri { d[i].gorunmez = false }; d[i].hal = h; d[i].kare = 0; if h == .dolan { d[i].vx = 0 } }
    func yuru(_ i: Int, _ yone: Int, _ yuzde: Int) {
        var yone = yone; if d[i].v.hiz == 0 { d[i].vx = 0; return }
        if yone != 0, let m = harita, d[i].v.ucan == 0, d[i].y <= d[i].zem {      // kenardan kendi düşmez
            if m.zemin(d[i].x + yone * px(d[i].v.govde.x1 + 5), d[i].y + px(17), px(2)) < d[i].y - px(20) || m.deger(.diken, d[i].x + yone * px(16), d[i].y - px(2), px(3), px(8)) { d[i].engel = yone; yone = 0 }
        }
        if yone != 0, d[i].v.ucan == 0, !d[i].im.dalgic, cukurda(d[i].x + yone * px(d[i].v.govde.x1), d[i].y) { d[i].engel = yone; yone = 0 }
        d[i].vx = yone * (d[i].im.kirik ? ImzaVeri.kirikHiz : d[i].v.hiz) * yuzde / 100 * (d[i].im.hiz > 0 ? ImzaVeri.uluHiz : 100) / 100; if d[i].huy == .ofkeli { d[i].vx = d[i].vx * SeckinHuy.hiz / 100 }
        if yone != 0 { d[i].yururken = true; d[i].yuruKare += yone == d[i].yon ? 1 : -1 }
    }
    func sicra(_ i: Int) {
        var y = d[i].x >= o.x ? 1 : -1
        if (y < 0 && d[i].x < px(solSinir + 90)) || (y > 0 && d[i].x > px(sagSinir - 90)) { y = -y }
        if let m = harita, m.zemin(d[i].x + y * px(90), d[i].y + px(20), px(4)) < d[i].y - px(40) || m.carpar(d[i].x + y * px(30), d[i].y + px(20), px(8), px(30)) { y = -y; if m.zemin(d[i].x + y * px(90), d[i].y + px(20), px(4)) < d[i].y - px(40) { d[i].sicraBekle = 60; return } }
        d[i].vx = y * (d[i].x < px(solSinir + 90) || d[i].x > px(sagSinir - 90) ? 1150 : 800); d[i].vy = 974; d[i].y += 1; gec(i, .sicra); d[i].sicraBekle = 150; ses("zipla", cesit: 2, siddet: 60, x: d[i].x)
    }
    /// Oyuncu başka kattaysa ya da arada boşluk varsa yanına sıçrar
    func atlaDene(_ i: Int, _ yone: Int) {
        // ağır olan sıçramaz; ama ince platformdaysa ve oyuncu alttaysa içinden aşağı iner
        if let m = harita, d[i].v.sinif == .agir, !d[i].v.boss, d[i].v.ucan == 0, d[i].y <= d[i].zem, o.yerde, o.zem < d[i].zem - px(20), m.altindaki(d[i].x, d[i].y, px(6)) == .tek { d[i].y -= px(4); d[i].vy = -300; d[i].atlaBekle = 60; return }
        guard let m = harita, d[i].atlaBekle == 0, d[i].v.ucan == 0, !d[i].v.boss, d[i].v.sinif != .agir, d[i].y <= d[i].zem, o.yerde else { return }
        let dy = piksel(o.zem - d[i].y), u = abs(piksel(o.x - d[i].x))
        guard abs(dy) > 20 || d[i].engel != 0, dy < 84, dy > -170, u < 190 else { return }
        let hx = sinirla(o.x - yone * px(u < 60 ? 0 : 34), px(solSinir + 16), px(sagSinir - 16)), hz = m.zemin(hx, o.zem + px(6), px(6))
        guard abs(hz - o.zem) < px(4), !m.carpar(hx, hz, px(8), px(36)) else { return }
        let t = 34 + max(0, dy) / 5; d[i].vx = sinirla((hx - d[i].x) / t, -1500, 1500); d[i].vy = (hz + px(6) - d[i].y) / t + 74 * t / 2; d[i].y += 1; d[i].yon = yone; gec(i, .sicra); d[i].atlaBekle = 130; ses("zipla", cesit: 2, siddet: 60, x: d[i].x)
    }
    /// Seni görmemiş düşman: yerinde gezinir. Görürse, vurulursa ya da yanındaki uyanırsa kalkar.
    func uykuAdim(_ i: Int) {
        if d[i].tur.rawValue >= DusmanTur.usak.rawValue, bolgeUyku(i) { return }
        let v = d[i].v, u = abs(piksel(o.x - d[i].x)), dy = abs(piksel(o.y - d[i].y))
        let gor = o.hal != .olu && dy < (v.ucan > 0 ? 130 : 70) && ((o.x - d[i].x) * d[i].yon > 0 ? u < (v.uzak ? 210 : 165) : u < 44 && !(o.hal == .yer && o.gx == 0))
        if gor && (harita == nil || harita!.gorur(d[i].x, d[i].y + px(30), o.x, o.y + px(24))) { uyandir(i); return }
        if v.ucan == 0, v.sinif != .agir, !v.uzak {      // devriye
            let f = (kare + d[i].no * 97) % 420
            if f < 150 { if abs(d[i].x + d[i].yon * px(12) - d[i].evX) > px(56) || d[i].engel != 0 { d[i].yon = d[i].engel != 0 ? -d[i].engel : (d[i].evX >= d[i].x ? 1 : -1) }; yuru(i, d[i].yon, 40) } else { d[i].vx = 0; if f == 300 { d[i].yon = -d[i].yon } }
        } else { d[i].vx = 0; if (kare + d[i].no * 97) % 300 == 0 { d[i].yon = -d[i].yon } }
    }
    func uyandir(_ i: Int) {
        d[i].uyku = false; d[i].uyandi = 40; d[i].bekleme = 22 + rast.arasi(0, 16); d[i].yon = o.x >= d[i].x ? 1 : -1; gec(i, .dolan); ses("uyandi", x: d[i].x); seckinUyandi(i)
        for j in d.indices where j != i && d[j].uyku && abs(d[j].x - d[i].x) < px(130) && abs(d[j].y - d[i].y) < px(50) { d[j].uyku = false; d[j].uyandi = 40; d[j].bekleme = 34 + rast.arasi(0, 30); gec(j, .dolan); seckinUyandi(j) }
    }
    func saldiriAdim(_ i: Int) {
        if tutuyor(i) { d[i].kare = min(d[i].kare, d[i].s.hazirlik + d[i].s.etkin); d[i].vx = 0; return }      // ⛓ tutarken bekler
        let s = d[i].s, k = d[i].kare, v = d[i].v
        func don() { if d[i].sasirma == 0 { d[i].yon = hedefX(i) >= d[i].x ? 1 : -1 } }
        if k == 1 || (v.boss && s.isinla == nil && k < s.hazirlik * 4 / 10) { don() }
        if v.boss { if bossSaldiriAdim(i) { return } } else if imzaSaldiri(i) { return }
        // ışınlanma: kaybolur, arkanda belirir; kalan süre tepki payıdır
        if let (a, b) = s.isinla {
            if k == a { d[i].gorunmez = true; parcaSac(d[i].x, d[i].y + px(v.govde.y1 / 2), 16, .lila, 0, guc: 2); ses("kaybol", x: d[i].x) }
            if k == b {
                var hx = d[i].bh.taraf != 0 ? o.x + d[i].bh.taraf * px(BossKuralVeri.sisUzak) : o.x - o.yon * px(v.boss ? 62 : 40), y = o.zem; if v.boss, platformda { y = zeminAl(o.x, o.y, px(6), canli: false) }
                if let m = harita { if m.carpar(hx, y, px(8), px(36)) || abs(m.zemin(hx, y + px(4), px(6)) - y) > px(30) { hx = o.x + o.yon * px(v.boss ? 62 : 40); if m.carpar(hx, y, px(8), px(36)) || abs(m.zemin(hx, y + px(4), px(6)) - y) > px(30) { hx = d[i].x; y = d[i].y } }; y = m.zemin(hx, y + px(20), px(6)) }
                d[i].x = sinirla(hx, px(solSinir + 14), px(sagSinir - 14)); d[i].y = y; d[i].zem = y; d[i].gorunmez = false; don()
                parcaSac(d[i].x, d[i].y + px(v.govde.y1 / 2), 16, .lila, 0, guc: 2); efekt("halka_yer", d[i].x, d[i].y, 1, 3); ses("belir", x: d[i].x)
            }
        }
        // sıçrayış: hazırlık biterken oyuncunun üstüne iner
        if let a = s.sicra, k == a {
            let t = max(8, s.hazirlik - a), hx = sinirla(o.x + o.vx * 8, px(solSinir + 24), px(sagSinir - 24)); d[i].vx = sinirla((hx - d[i].x) / t, -2300, 2300); d[i].vy = max(500, (zeminAl(hx, o.y + px(6), px(6)) - d[i].y) / t + 74 * t / 2); d[i].y += 1; ses("zipla", siddet: 90, x: d[i].x); efekt("toz_buyuk", d[i].x, d[i].y, 1, 3); don()
        }
        let ucusta = s.sicra != nil && k >= s.sicra! && d[i].y > d[i].zem
        if ucusta { if k >= s.hazirlik - 1 && k < s.hazirlik + 30 { d[i].kare = s.hazirlik - 2 } }
        else {
            var hz = 0
            for (a, b, h) in s.ilerle where k >= a && k <= b { hz = h * d[i].yon }
            if d[i].tur == .dipteki, d[i].im.dalgic, k < s.hazirlik - ImzaVeri.dipYol, abs(d[i].x - o.x) > px(3) { hz = isaretli(o.x - d[i].x) * ImzaVeri.dipHiz }      // suyun altından ayağının dibine süzülür, sonra yerinde kalır
            if s.kosul == .kural, d[i].tur == .ayaklanan, abs(d[i].x - o.x) < px(ImzaVeri.tutunDur) { hz = 0 }
            if hz != 0 && abs(d[i].x + hz - o.x) < px(v.boss ? 24 + v.govde.x1 : d[i].im.dalgic ? 0 : 30) && isaretli(o.x - d[i].x) == isaretli(hz) && abs(o.y - d[i].y) < px(30) && o.hal != .kacin && s.gorsel != "hucum" && s.gorsel != "yuvar" { hz = 0 }
            if hz != 0, let m = harita, v.ucan == 0, m.zemin(d[i].x + hz * 3, d[i].y + px(17), px(4)) < d[i].y - px(20) { hz = 0 }      // hamleyle uçurumdan atlamaz
            d[i].vx = hz
        }
        if let (a, b, h) = s.dalis {      // dalış: yönü başlarken kilitlenir
            if k == a { let (vx, vy) = yonHiz(o.x + o.vx * 6 - d[i].x, o.y + px(20) - d[i].y, h); d[i].dalisX = vx; d[i].dalisY = vy; don(); ses("dalis", x: d[i].x) }
            if k >= a && k <= b { d[i].vx = d[i].dalisX; d[i].vy = d[i].dalisY; if d[i].y <= d[i].zem + px(8) && d[i].dalisY < 0 { d[i].dalisY = 0 } }
        }
        if s.ek.contains(k) { d[i].degdi = false; ses("savur_orta", cesit: 2, siddet: 70, x: d[i].x) }
        if !s.ek.isEmpty { for (n, f) in s.ek.enumerated() { let once = (n == 0 ? s.hazirlik : s.ek[n - 1]) + s.etkin; if k == once { don(); if f - k > 10 { ses("uyari_son", siddet: 45, x: d[i].x) } } } }
        if k == s.hazirlik - 8 { ses("uyari_son", siddet: 45, x: d[i].x) }
        if k == s.hazirlik {
            if s.isaret != .karsila && s.isaret != .tut && s.kutu.x1 > 0 && v.ucan == 0 { let u = s.sicra != nil ? 0 : min(60, s.kutu.x1 - 24); efekt(s.isaret == .zipla ? "dalga_zipla" : "dalga_kac", d[i].x + d[i].yon * px(u), d[i].y, d[i].yon, 3); efekt("toz_buyuk", d[i].x + d[i].yon * px(u), d[i].y, d[i].yon, 4); sars(v.boss ? 3 : 2, 0, -1); ses("yer_vur", x: d[i].x); if v.boss && s.sicra != nil { efekt(s.isaret == .kac ? "halka_kac" : "halka_yer", d[i].x, d[i].y, 1, 3) } }
            if s.mermi == nil { if s.kutu.x1 > 0 { ses(v.sinif == .hafif || d[i].tur == .buzSov ? "savur_orta" : "savur_agir", cesit: 2, siddet: 70, x: d[i].x) } }
            if let m = s.mermi { mermiAt(i, MermiAt(kare: k, tur: m)) }
            if s.yerDalgasi { for y in [-1, 1] { var m = Mermi(tur: .dalga, x: d[i].x + y * px(s.sicra != nil ? 30 : 24) + (s.sicra != nil ? 0 : d[i].yon * px(24)), y: d[i].y, vx: y * MermiSatir.dizi[Mermi.Tur.dalga.rawValue].hiz, vy: 0, yon: y, hasar: min(18, s.hasar * 2 / 3), omur: v.boss ? 90 : 34, sahip: d[i].no); m.kare = 1; m.sarsinti = true; mermiler.append(m) } }
            if s.isaret == .boz { efekt("halka_kac", d[i].x, d[i].y + px(v.govde.y1 / 2), 1, 4); ses("can_halka", perde: 80, x: d[i].x); sars(3, 0, -1); titre(.guclu) }      // ◯ doldu: sert sonuç
            if let z = s.ozel { ozelEtki(i, z) }
        }
        if s.ozel == .simsek, k == 6 { simsekCagir(i) }
        for m in s.mermiler where m.kare == k { mermiAt(i, m) }
        if s.etkinMi(k) && s.kutu.x1 > s.kutu.x0 && !d[i].degdi && !d[i].gorunmez {
            var kutu = s.kutu.tasi(piksel(d[i].x), piksel(d[i].y), d[i].yon); if s.isaretAl(k) == .zipla { kutu.y1 = min(kutu.y1, piksel(d[i].y) + 26) }      // "zıpla" diyen vuruşun üstünden atlanabilir
            if saldiriDeger(kutu, isaret: s.isaretAl(k), hasar: s.hasar, agir: s.agir, x: d[i].x, sahip: i, ozel: s.ozel) { if d[i].hal == .saldiri { d[i].degdi = true } }
        }
        if d[i].hal == .saldiri && k >= s.boy {
            if let z = s.zincir, d[i].degdi, o.hal != .olu, testSaldiri(i) == nil { d[i].sIdx = z; saldiriBasla(i); return }
            if let z = s.ardil, o.hal != .olu, let n = v.saldirilar.firstIndex(where: { $0.gorsel == z && $0.kosul == .yok && $0.evre.contains(d[i].evre) }) { d[i].sIdx = n; saldiriBasla(i); return }
            d[i].ofke = false; d[i].bekleme = v.boss ? max(4, s.bekleme - 4 * d[i].evre) + rast.arasi(0, 26 - 5 * d[i].evre) : s.bekleme + rast.arasi(0, 40); gec(i, .dolan)
        }
    }
    func ozelEtki(_ i: Int, _ z: OzelEtki) {
        switch z {
        case .koru:
            let l = d.indices.filter { $0 != i && d[$0].canli && d[$0].v.ucan == 0 && d[$0].koruma == 0 && abs(d[$0].x - d[i].x) < px(240) }.sorted { abs(d[$0].x - o.x) < abs(d[$1].x - o.x) }.prefix(DusmanVeri.koruSay)
            for j in l { d[j].koruma = DusmanVeri.koruma; d[j].can = min(d[j].enCok, d[j].can + d[j].enCok * DusmanVeri.koruCan / 100); d[j].gecikenCan = max(d[j].gecikenCan, d[j].can); efekt("halka", d[j].x, d[j].y + px(24), 1, 3) }; ses("agit", x: d[i].x)
        case .cagir:
            let var_ = d.filter { $0.tur == .korKafa && $0.canli }.count
            for k in 0..<max(0, 2 - var_) { let j = dusmanEkle(.korKafa, piksel(d[i].x) + (k * 2 - 1) * 60, y: piksel(d[i].zem) + 40, dogus: true); d[j].bekleme = 40; d[j].alan = d[i].alan; efekt("toz_buyuk", d[j].x, d[j].y, 1, 4) }; ses("dogus")
        default: imzaEtki(i, z)
        }
    }

    // MARK: jeton
    /// Tavandaki madenci kendi iner: sırayı alıp ötekileri bekletmez
    func jetonDagit() {
        if jetonBekle > 0 { jetonBekle -= 1; return }
        guard o.hal != .olu, o.kilit == 0, sahne != 0 || disaridan || harita != nil || test != nil, test?.saldirmaz != true else { return }
        // boss kendi jetonuyla: tek başınaysa hep, ikiliyse sırayla (ikinci evrede birlikte)
        let bosslar = d.indices.filter { d[$0].v.boss && d[$0].canli && !d[$0].uyku }
        if !bosslar.isEmpty {
            let izin = bosslar.contains { d[$0].evre > 1 } || ayar.zorluk == .usta ? 2 : 1
            for i in bosslar where d[i].hal == .dolan && d[i].bekleme == 0 && bosslar.filter({ d[$0].jetonlu }).count < izin && bossSirasi(i) { let l = evreSaldirilari(i); d[i].sIdx = saldiriSec(i, abs(piksel(d[i].x - hedefX(i)))) ?? l[rast.arasi(0, l.count - 1)]; gec(i, .yaklas); if bosslar.count > 1 { jetonBekle = 26 } }
        }
        for uzak in [false, true] {
            let kullanan = d.filter { $0.v.uzak == uzak && $0.jetonlu && !$0.v.boss }.count
            guard kullanan < (uzak ? 1 : ayar.zorluk.yakinJeton) else { continue }
            let aday = d.indices.filter { d[$0].hal == .dolan && d[$0].tur != .kukla && !(d[$0].tur == .madenci && d[$0].im.asili) && !d[$0].v.boss && !d[$0].uyku && d[$0].v.uzak == uzak && d[$0].bekleme == 0 && ekrandaMi(d[$0].x) && abs(d[$0].y - o.y) < px(d[$0].im.asili ? 230 : 130) && jetonUygun($0) }
            guard let i = aday.min(by: { (abs(d[$0].x - o.x), d[$0].no) < (abs(d[$1].x - o.x), d[$1].no) }) else { continue }
            let u = abs(piksel(d[i].x - o.x))
            let sec = saldiriSec(i, u); if sec == nil, testSaldiri(i) != nil { d[i].bekleme = 10; continue }
            d[i].sIdx = sec ?? { let l = d[i].v.saldirilar.indices.filter { secilir(i, $0) }; return l.isEmpty ? 0 : l[rast.arasi(0, l.count - 1)] }()
            gec(i, .yaklas); jetonBekle = 8
        }
    }
    func evreSaldirilari(_ i: Int) -> [Int] { let l = d[i].v.saldirilar, r = l.indices.filter { l[$0].evre.contains(d[i].evre) && secilir(i, $0) }; return r.isEmpty ? l.indices.filter { l[$0].evre.contains(d[i].evre) } : r }
    /// ⛓ tek silahı olana gelmez: kurtulacak silahı yok
    func secilir(_ i: Int, _ q: Int) -> Bool { (d[i].v.saldirilar[q].isaret != .tut || o.silahlar.count > 1) && (d[i].v.boss ? bossUygun(i, q) : imzaUygun(i, q)) }
    func tutuyor(_ i: Int) -> Bool { o.hal == .tutulu && o.tutan == d[i].no }
    /// Uzaklığa uyan saldırılardan ağırlıklı seçim
    func saldiriSec(_ i: Int, _ u: Int) -> Int? {
        if let q = testSaldiri(i) { if secilir(i, q) || imzaZorla(i, q) { return q }; if !d[i].v.boss { return nil } }      // test odası: seçilen hareket hazır değilse beklenir
        if d[i].v.boss, let q = bossSecimi(i) { return q }
        let l = d[i].v.saldirilar, dy = abs(piksel(o.y - d[i].y)), uyan = l.indices.filter { l[$0].menzil.contains(u) && l[$0].evre.contains(d[i].evre) && secilir(i, $0) && (dy < l[$0].yMenzil || !d[i].v.boss) }
        guard !uyan.isEmpty else { return nil }
        // boss aynı hareketi art arda ikiden çok yapmaz
        func pay(_ q: Int) -> Int { d[i].v.boss && uyan.count > 1 && q == d[i].sIdx ? l[q].agirlik / 4 : l[q].agirlik }
        var t = rast.arasi(1, uyan.reduce(0) { $0 + pay($1) })
        for q in uyan { t -= pay(q); if t <= 0 { return q } }
        return uyan.last
    }
    func ekrandaMi(_ x: Int) -> Bool { let e = piksel(x) - piksel(kamX); return e > 14 && e < EKRAN_G - 14 }
    /// Boss canı eşiğin altına indi: kükrer, yeni evreye geçer
    func evreDene(_ i: Int) -> Bool {
        if let r = bossEvre(i) { return r }
        let e = d[i].v.evreler; guard d[i].evre <= e.count, d[i].can * 100 <= d[i].enCok * e[d[i].evre - 1], d[i].hal != .sersem else { return false }
        d[i].evre += 1; d[i].denge = 0; d[i].durum = [0, 0, 0, 0]; if d[i].y > d[i].zem { d[i].y = d[i].zem; d[i].vy = 0 }
        gec(i, .kukre); yavasHepsi = max(yavasHepsi, 20); parcaSac(d[i].x, d[i].y + px(40), 16, .kor, 0, guc: 3); mermiSustur()
        return true
    }
}
