// Düşman: üç durumlu davranış (dolan → jeton al, saldır → açık ver), tepkiler, denge.
enum DHal: Int { case dogus, dolan, yaklas, saldiri, vuruldu, acik, siper, havada, yerde, sersem, sicra, olu }

struct Dusman {
    var no: Int, tur: DusmanTur
    var x: Int, y = 0, vx = 0, vy = 0, yon = -1
    var can: Int, enCok: Int, gecikenCan: Int, canSayac = 0
    var hal = DHal.dolan, kare = 0
    var donma = 0, parla = 0
    var denge = 0, dengeSayac = 0, baglilik = 0
    var sIdx = 0, degdi = false, bekleme = 40
    var poz = VurusYon.orta, sersemSure = 0
    var havaVurus = 0, ardisik = 0, kalkan = 0, havaBagisik = 0
    var sonHareket: HareketAd? = nil, ayniSayi = 0, uyumNo = -1
    var ekranda = false, yuruKare = 0, yururken = false
    var ofke = false                    // zinciri yedi, ayakta kaldı: hemen karşılık verir ve hafif vuruşla kesilmez
    var gorunCubuk = 0, infazla = false, sicraBekle = 0
    var salinim = 0                     // kukla
    var v: DusmanSatir { DusmanVeri.tablo[tur]! }
    var s: DusmanSaldiri { v.saldirilar[sIdx] }
    var canli: Bool { hal != .olu && hal != .dogus }
    var saldiriyor: Bool { hal == .saldiri && kare < (s.ikinci ?? s.hazirlik) + s.etkin }
    /// Sıradaki temasa kalan kare (bot ve arayüz için)
    var temasaKalan: Int { if let b = s.ikinci, kare >= s.hazirlik + s.etkin { return b - kare }; return s.hazirlik - kare }
    var govdeK: Kutu { v.govde.tasi(piksel(x), piksel(y), yon) }
    var jetonlu: Bool { hal == .yaklas || saldiriyor }
    /// Önü kapalı mı: kalkan yalnız dururken, yürürken ve hazırlıkta tutulur.
    var kalkanli: Bool { v.onuKapali && kalkan == 0 && (hal == .dolan || hal == .yaklas || hal == .siper || (hal == .saldiri && kare < s.hazirlik)) || hal == .siper }
}

extension Dunya {
    func dusmanAdim(_ i: Int) {
        if d[i].kalkan > 0 { d[i].kalkan -= 1 }
        if d[i].havaBagisik > 0 { d[i].havaBagisik -= 1 }
        if d[i].sicraBekle > 0 { d[i].sicraBekle -= 1 }
        if d[i].denge > 0 && d[i].hal != .sersem { d[i].dengeSayac += 1; if d[i].dengeSayac > DusmanVeri.dengeBosalma && kare % 3 == 0 { d[i].denge -= 1 } }
        d[i].kare += 1; d[i].yururken = false
        let fark = o.x - d[i].x, u = abs(piksel(fark)), yone = fark >= 0 ? 1 : -1
        switch d[i].hal {
        case .dogus: if d[i].kare > 34 { gec(i, .dolan) }
        case .dolan:
            if d[i].tur == .kukla { d[i].vx = 0; d[i].salinim = max(0, d[i].salinim - 1); if d[i].salinim == 0 { d[i].can = d[i].enCok; d[i].ardisik = 0 }; return }
            d[i].yon = yone; d[i].ardisik = 0
            if d[i].bekleme > 0 { d[i].bekleme -= 1 }
            if d[i].v.uzak && u < 62 && d[i].sicraBekle == 0 && o.hal != .olu { sicra(i); return }
            // tehdit: aralıkta gidip gelir, boş durmaz
            let a = d[i].v.mesafe, faz = (kare + d[i].no * 47) % 170
            var hedef = 0
            if u > a.upperBound { hedef = yone } else if u < a.lowerBound { hedef = -yone } else if faz < 34 { hedef = yone } else if faz > 95 && faz < 130 { hedef = -yone }
            if (d[i].x < px(30) && hedef < 0) || (d[i].x > px(genislik - 30) && hedef > 0) { hedef = 0 }
            yuru(i, hedef, u > a.upperBound + 30 ? 100 : 65)
        case .yaklas:
            d[i].yon = yone
            let m = d[i].s.menzil
            if m.contains(u) && ekrandaMi(d[i].x) { d[i].ofke = false; saldiriBasla(i); return }
            if d[i].kare > 130 { d[i].bekleme = 30; gec(i, .dolan); return }
            yuru(i, u > m.upperBound ? yone : -yone, 150)
            if u < m.lowerBound && (d[i].x < px(26) || d[i].x > px(genislik - 26)) { d[i].bekleme = 20; gec(i, .dolan) }
        case .saldiri: saldiriAdim(i)
        case .vuruldu, .acik, .siper:
            d[i].vx = d[i].vx * 80 / 100
            if d[i].tur == .kukla { d[i].salinim = 90 }
            if d[i].kare >= d[i].sersemSure {
                if d[i].hal == .siper { d[i].bekleme = 0 }
                if d[i].ofke && d[i].hal == .vuruldu && o.hal != .olu {
                    d[i].yon = yone
                    if d[i].v.uzak { d[i].ofke = false; sicra(i); return }
                    if d.filter({ !$0.v.uzak && $0.jetonlu }).count < ayar.zorluk.yakinJeton, ekrandaMi(d[i].x), let k = saldiriSec(i, u) { d[i].sIdx = k; saldiriBasla(i); return }
                    d[i].bekleme = 0
                }
                gec(i, .dolan)
            }
        case .sersem:
            d[i].vx = d[i].vx * 80 / 100
            if d[i].kare >= DusmanVeri.sersemlik { d[i].denge = 0; d[i].bekleme = 20; gec(i, .dolan) }
        case .havada:
            d[i].vy -= 74 + d[i].havaVurus * 6; d[i].y += d[i].vy; d[i].vx = d[i].vx * 97 / 100
            if d[i].y <= 0 {
                d[i].y = 0
                if d[i].vy < -1200 { d[i].vy = -d[i].vy * 30 / 100; d[i].y = 1; efekt("toz_buyuk", d[i].x, 0, 1, 3); ses("yere_dus", x: d[i].x); sars(1, 0, -1) }
                else { d[i].vy = 0; gec(i, .yerde); efekt("toz", d[i].x, 0, 1, 3); ses("yere_dus", siddet: 60, x: d[i].x) }
            }
        case .yerde: d[i].vx = d[i].vx * 78 / 100; if d[i].kare > 26 { d[i].havaVurus = 0; d[i].havaBagisik = 40; d[i].ardisik = 0; d[i].bekleme = min(d[i].bekleme, 30); gec(i, .dolan) }
        case .sicra:
            d[i].vy -= 74; d[i].y = max(0, d[i].y + d[i].vy)
            if d[i].y == 0 && d[i].kare > 6 { d[i].vx = 0; if d[i].kare > 28 { gec(i, .dolan); d[i].bekleme = min(d[i].bekleme, 25) } }
        case .olu:
            d[i].vx = d[i].vx * (d[i].y > 0 ? 98 : 84) / 100
            if d[i].y > 0 || d[i].vy > 0 { d[i].vy -= 80; d[i].y += d[i].vy; if d[i].y <= 0 { d[i].y = 0; d[i].vy = 0; efekt("toz", d[i].x, 0, 1, 3); ses("yere_dus", siddet: 70, x: d[i].x) } }
            if d[i].kare > 34 && d[i].kare % 3 == 0 { parcaSac(d[i].x + px(rast.arasi(-16, 16)), px(rast.arasi(2, 8)), 1, .ruh, 0, yavas: true) }
        }
        // duvar
        let yeni = d[i].x + d[i].vx, sol = px(14), sag = px(genislik - 14)
        if (yeni < sol || yeni > sag) && abs(d[i].vx) > 900 && (d[i].hal == .havada || d[i].hal == .vuruldu) { d[i].vx = -d[i].vx * 45 / 100; efekt("toz_buyuk", sinirla(yeni, sol, sag), d[i].y, 1, 3); ses("duvar", x: d[i].x); sars(2, isaretli(yeni - d[i].x), 0) }
        d[i].x = sinirla(yeni, sol, sag)
    }
    func saldiriBasla(_ i: Int) { d[i].degdi = false; gec(i, .saldiri); d[i].vx = 0; olcum.saldiri += 1; ses("uyari_" + d[i].s.isaret.rawValue, x: d[i].x) }
    func gec(_ i: Int, _ h: DHal) { d[i].hal = h; d[i].kare = 0; if h == .dolan { d[i].vx = 0 } }
    func yuru(_ i: Int, _ yone: Int, _ yuzde: Int) {
        d[i].vx = yone * d[i].v.hiz * yuzde / 100
        if yone != 0 { d[i].yururken = true; d[i].yuruKare += yone == d[i].yon ? 1 : -1 }
    }
    func sicra(_ i: Int) {
        var y = d[i].x >= o.x ? 1 : -1
        if (y < 0 && d[i].x < px(90)) || (y > 0 && d[i].x > px(genislik - 90)) { y = -y }
        d[i].vx = y * (d[i].x < px(90) || d[i].x > px(genislik - 90) ? 1150 : 800); d[i].vy = 900; d[i].y = 1; gec(i, .sicra); d[i].sicraBekle = 150; ses("zipla", cesit: 2, siddet: 60, x: d[i].x)
    }
    func saldiriAdim(_ i: Int) {
        let s = d[i].s, k = d[i].kare
        var v = 0
        for (a, b, h) in s.ilerle where k >= a && k <= b { v = h * d[i].yon }
        if v != 0 && abs(d[i].x + v - o.x) < px(30) && o.y < px(30) && o.hal != .kacin { v = 0 }
        d[i].vx = v
        if k == 1 { d[i].yon = o.x >= d[i].x ? 1 : -1 }
        if k == s.ikinci { d[i].degdi = false; ses("savur_orta", cesit: 2, siddet: 70, x: d[i].x) }
        if let b = s.ikinci, k == s.hazirlik + s.etkin { d[i].yon = o.x >= d[i].x ? 1 : -1; if b - k > 10 { ses("uyari_son", siddet: 45, x: d[i].x) } }
        if k == s.hazirlik - 8 { ses("uyari_son", siddet: 45, x: d[i].x) }
        if s.gorsel == "cakma" && k == s.hazirlik { efekt("dalga", d[i].x + d[i].yon * px(26), 0, d[i].yon, 3); efekt("toz_buyuk", d[i].x + d[i].yon * px(24), 0, d[i].yon, 4); sars(2, 0, -1); ses("yer_vur", x: d[i].x) }
        if k == s.hazirlik {
            if let m = s.mermi { mermiAt(i, m) } else { ses(d[i].tur == .kalkanli ? "savur_agir" : "savur_orta", cesit: 2, siddet: 70, x: d[i].x) }
        }
        if s.etkinMi(k) && s.mermi == nil && !d[i].degdi {
            let kutu = s.kutu.tasi(piksel(d[i].x), piksel(d[i].y), d[i].yon)
            if saldiriDeger(kutu, isaret: s.isaret, hasar: s.hasar, agir: s.agir, x: d[i].x, sahip: i) { d[i].degdi = true }
        }
        if d[i].hal == .saldiri && k >= s.boy { d[i].ofke = false; d[i].bekleme = s.bekleme + rast.arasi(0, 40); gec(i, .dolan) }
    }

    // MARK: jeton
    func jetonDagit() {
        if jetonBekle > 0 { jetonBekle -= 1; return }
        guard o.hal != .olu, sahne != 0 || disaridan else { return }
        for uzak in [false, true] {
            let kullanan = d.filter { $0.v.uzak == uzak && $0.jetonlu }.count
            guard kullanan < (uzak ? 1 : ayar.zorluk.yakinJeton) else { continue }
            let aday = d.indices.filter { d[$0].hal == .dolan && d[$0].tur != .kukla && d[$0].v.uzak == uzak && d[$0].bekleme == 0 && ekrandaMi(d[$0].x) }
            guard let i = aday.min(by: { (abs(d[$0].x - o.x), d[$0].no) < (abs(d[$1].x - o.x), d[$1].no) }) else { continue }
            let u = abs(piksel(d[i].x - o.x))
            d[i].sIdx = saldiriSec(i, u) ?? rast.arasi(0, d[i].v.saldirilar.count - 1)
            gec(i, .yaklas); jetonBekle = 8
        }
    }
    /// Uzaklığa uyan saldırılardan ağırlıklı seçim
    func saldiriSec(_ i: Int, _ u: Int) -> Int? {
        let l = d[i].v.saldirilar, uyan = l.indices.filter { l[$0].menzil.contains(u) }
        guard !uyan.isEmpty else { return nil }
        var t = rast.arasi(1, uyan.reduce(0) { $0 + l[$1].agirlik })
        for q in uyan { t -= l[q].agirlik; if t <= 0 { return q } }
        return uyan.last
    }
    func ekrandaMi(_ x: Int) -> Bool { let e = piksel(x) - piksel(kamX); return e > 14 && e < EKRAN_G - 14 }

    // MARK: mermi
    func mermiAt(_ i: Int, _ t: Mermi.Tur) {
        let q = d[i], s = q.s
        if t == .ok { mermiler.append(Mermi(tur: .ok, x: q.x + q.yon * px(20), y: q.y + px(32), vx: q.yon * Mermi.hiz, vy: 0, yon: q.yon, hasar: s.hasar, sahip: q.no)); ses("ok_at", x: q.x) }
        else { mermiler.append(Mermi(tur: .yerOku, x: sinirla(o.x + o.vx * 10, px(16), px(genislik - 16)), y: 0, vx: 0, vy: 0, yon: 1, hasar: s.hasar, omur: Mermi.yerGecikme + Mermi.yerEtkin, sahip: q.no)); ses("ok_at", perde: 80, x: q.x) }
    }
    func mermiAdim() {
        for m in mermiler.indices {
            mermiler[m].omur -= 1
            let q = mermiler[m]
            if q.tur == .yerOku {
                if q.omur == Mermi.yerEtkin { efekt("dalga", q.x, 0, 1, 3); ses("ok_saplan", x: q.x); ses("yer_vur", siddet: 50, x: q.x) }
                if q.omur < Mermi.yerEtkin && q.omur >= 0 {
                    let k = Kutu(-Mermi.yerGenis, 0, Mermi.yerGenis, Mermi.yerYuksek).tasi(piksel(q.x), 0, 1)
                    if saldiriDeger(k, isaret: .zipla, hasar: q.hasar, agir: false, x: q.x, sahip: nil) { mermiler[m].omur = 0 }
                }
                continue
            }
            mermiler[m].x += q.vx
            let k = Kutu(-9, -3, 11, 3).tasi(piksel(q.x), piksel(q.y), q.yon)
            if q.bizim {
                if let i = d.indices.first(where: { d[$0].canli && k.kesisir(d[$0].govdeK) }) { mermiler[m].omur = 0; geriVur(i, q) }
            } else if saldiriDeger(k, isaret: .karsila, hasar: q.hasar, agir: false, x: q.x - q.vx * 6, sahip: nil, mermi: m) { if !mermiler[m].bizim { mermiler[m].omur = 0; efekt("kiv_engel", q.x, q.y, q.yon, 2) } }
            if mermiler[m].x < 0 || mermiler[m].x > px(genislik) { mermiler[m].omur = 0; ses("ok_saplan", siddet: 50, x: q.x) }
        }
        mermiler.removeAll { $0.omur <= 0 }
    }
}
