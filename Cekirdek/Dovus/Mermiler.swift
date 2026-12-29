// Uçan, düşen, yerden çıkan her şey. Biçim ve sayılar MermiSatir'da, davranış burada.
extension Dunya {
    // MARK: düşmanın attığı
    func mermiAt(_ i: Int, _ m: MermiAt) {
        let q = d[i], s = q.s, v = MermiSatir.dizi[m.tur.rawValue], bx = q.x + q.yon * px(q.v.govde.x1 + 8), by = q.y + px(m.dy)
        func ekle(_ x: Int, _ y: Int, _ vx: Int, _ vy: Int, bekle: Int = 0, omur: Int? = nil) {
            var x = x; if vx != 0, let h = harita { var k = 0; while k < 40, h.carpar(x, y, px(3), px(4)) { x -= isaretli(vx) * 256; k += 1 } }
            var a = Mermi(tur: m.tur, x: x, y: y, vx: vx, vy: vy, yon: vx == 0 ? q.yon : isaretli(vx), hasar: q.im.kopya != 0 ? s.hasar / 2 : s.hasar, omur: omur ?? v.omur, sahip: q.no); a.bekle = bekle; a.ozel = s.ozel; mermiler.append(a)
        }
        /// Oyuncunun çevresinde aralıklı yerler: ortadan başlayıp iki yana
        func cevre(_ f: (Int, Int, Int) -> Void) {
            let orta = o.x + o.vx * 8
            for k in 0..<abs(m.adet) { let sira = (k + 1) / 2 * (k % 2 == 1 ? 1 : -1), x = sinirla(orta + px(sira * m.yayil), px(solSinir + 10), px(sagSinir - 10)); f(k, x, zeminAl(x, max(o.zem, o.y) + px(18), px(4))) }
        }
        let hy = o.y + px(24)
        switch m.tur {
        case .ok: ekle(q.x + q.yon * px(20), q.y + px(32), q.yon * Mermi.hiz, 0); ses("ok_at", x: q.x)
        case .yerOku:
            let x = sinirla(o.x + o.vx * 10, px(solSinir + 16), px(sagSinir - 16)); mermiler.append(Mermi(tur: .yerOku, x: x, y: zeminAl(x, o.y + px(18), px(4)), vx: 0, vy: 0, yon: 1, hasar: s.hasar, omur: Mermi.yerGecikme + Mermi.yerEtkin, sahip: q.no)); ses("ok_at", perde: 80, x: q.x)
        case .ruhTopu:
            let (vx, vy) = yonHiz(o.x - bx, hy - by, v.hiz)
            for k in 0..<m.adet { ekle(bx, by, vx, vy + (2 * k - m.adet + 1) * m.yayil / 2) }; ses("ruh_at", cesit: 2, x: q.x)
        case .zipkin:
            let vx = q.yon * v.hiz; ekle(bx, by, vx, sinirla((hy - by) * v.hiz / max(px(30), abs(o.x - bx)), -700, 700)); ses("ok_at", perde: 70, x: q.x)
        case .karaHilal: ekle(bx, by, q.yon * v.hiz, 0); ses("hilal", perde: 80, x: q.x)
        case .soyBicak:
            guard d[i].im.bicak > 0 || q.v.boss else { return }; d[i].im.bicak -= 1; d[i].im.sayac = 0
            let (vx, vy) = yonHiz(o.x + o.vx * 6 - bx, hy - by, v.hiz); ekle(bx, by, vx, vy); ses("savur_orta", cesit: 2, x: q.x)
        case .alev, .tas, .mum, .ors, .kapan:
            for k in 0..<m.adet {      // yay çizer; ortadaki oyuncuya düşer (Bekçi gördüğü yere atar)
                let ox = m.tur == .kapan ? q.x + (hedefX(i) - q.x) * 6 / 10 : hedefX(i), t = max(26, min(62, abs(piksel(ox - bx)) * 256 / v.hiz)), sapma = (2 * k - m.adet + 1) * m.yayil / 2
                ekle(bx, by, (ox - bx) / t + sapma, (hy - px(12) - by) / t + v.cekim * t / 2)
            }
            ses([.tas, .kapan].contains(m.tur) ? "savur_orta" : (m.tur == .ors ? "savur_agir" : "alev_at"), x: q.x)
        case .dalga, .halka:
            if m.adet < 0 { for y in [-1, 1] { ekle(q.x + y * px(18), q.y, y * v.hiz, 0) } } else { ekle(q.x + q.yon * px(18), q.y, q.yon * v.hiz, 0) }
            ses(m.tur == .halka ? "can_halka" : "su_dalga", x: q.x)
        case .kor, .kanMizragi, .simsek: cevre { k, x, y in if abs(y - o.zem) < px(70) { ekle(x, y, 0, 0, bekle: v.bekle + k * 7, omur: v.bekle + k * 7 + v.etkin + 8) } }; ses("yer_isaret", x: q.x)
        case .buz, .bicak, .gokOku: cevre { k, x, y in
            var ust = max(o.y, y) + px(m.tur == .gokOku ? 170 : 118); if let h = harita, let t = h.tavan(x, ust, px(4), px(12)) { ust = max(y + px(60), min(ust, t)) }
            ekle(x, ust, 0, 0, bekle: v.bekle + k * 6) }; ses(m.tur == .gokOku ? "ok_at" : "buz_as", perde: m.tur == .gokOku ? 80 : 100, x: q.x)
        default: break
        }
    }
    // MARK: oyuncunun attığı
    func oyuncuMermisi(_ m: OkAt, x: Int? = nil, y: Int? = nil, yon: Int? = nil, yuzde: Int = 100, silah: SilahAd? = nil, ad: HareketAd? = nil) {
        let ox = x ?? o.x, oy = y ?? o.y, yn = yon ?? o.yon, a = ad ?? o.ad, s = silah ?? o.silah, h = SilahVeri.tablo[s.rawValue][a.rawValue]
        sonNo += 1; let no = -1_000_000 - sonNo
        func ekle(_ x: Int, _ y: Int, _ vx: Int, _ vy: Int, bekle: Int = 0, omur: Int? = nil) {
            let v = MermiSatir.dizi[m.tur.rawValue]
            var x = x; if vx != 0, let h = harita { var k = 0; while k < 16, h.carpar(x, y, px(3), px(4)) { x -= isaretli(vx) * 256; k += 1 } }      // duvara yaslıyken ok duvarın öte yanında çıkmaz
            var q = Mermi(tur: m.tur, x: x, y: y, vx: vx, vy: vy, yon: vx == 0 ? yn : isaretli(vx), hasar: m.hasar, bizim: true, omur: omur ?? v.omur, sahip: 0)
            q.bekle = bekle; q.crit = ad == nil && o.crit; q.no = no; q.ad = a; q.silah = s; q.yuzde = yuzde; q.firlat = h.firlat; q.dolu = a != .agir || o.agirDolu || ad != nil; q.karsilik = ad == nil && o.karsilikVurus; q.havadan = oy > o.zem + px(4)
            if m.tur == .okAgir && a == .agir && o.agirDolu && o.doluSayac <= 9 && ad == nil { q.crit = true }      // tam gerildiği an bırakıldı
            mermiler.append(q)
        }
        /// Önündeki en yakın hedef (yumuşak nişan)
        let hedef = d.filter { $0.canli && !$0.gizli && ($0.x - ox) * yn > -px(6) && abs($0.x - ox) < px(270) && abs($0.y - oy) < px(110) }.min { abs($0.x - ox) < abs($1.x - ox) }
        switch m.tur {
        case .okB, .okAgir, .delici:
            var vy = m.vy
            if ayar.yumusakNisan, let q = hedef, m.vy == 0 || oy > o.zem + px(4) { let dy = q.y + px(q.v.govde.y1 * 55 / 100) - (oy + px(m.dy)); vy = sinirla(dy * m.vx / max(px(24), abs(q.x - ox)), -1700, 1100) + (h.mermi.count > 1 ? m.vy / 3 : 0) }
            ekle(ox + yn * px(14), oy + px(m.dy), yn * m.vx, vy); ses(m.tur == .okB ? "yay_at" : "yay_agir", cesit: m.tur == .okB ? 3 : 1); efekt("parilti", ox + yn * px(18), oy + px(m.dy), yn, 1)
            if m.tur != .okB { sars(1, -yn, 0) }
        case .hilal: ekle(ox + yn * px(26), oy + px(m.dy), yn * m.vx, 0); ses("hilal")
        case .cark: ekle(ox + yn * px(18), oy + px(m.dy), yn * m.vx, 0, omur: 110); ses("cark")
        case .yarik: ekle(ox + isaretli(m.vx) * yn * px(26), oy, m.vx * yn, 0, omur: MermiSatir.dizi[m.tur.rawValue].omur * (geli(.tokmak, 0) ? 2 : 1))
        case .kazik: for yan in geli(.mizrak, 1) && ad == nil ? [1, -1] : [1] { let yn = yn * yan; for k in 0..<5 { let kx = ox + yn * px(34 + k * 30), ky = zeminAl(kx, oy + px(18), px(4)); if abs(ky - oy) < px(40), harita == nil || !harita!.carpar(kx, ky, px(3), px(20)) { ekle(kx, ky, 0, 0, bekle: 2 + k * 5, omur: MermiSatir.dizi[m.tur.rawValue].etkin + 8 + k * 5) } } }; ses("kazik")
        case .yagmur:
            let cx = hedef?.x ?? ox + yn * px(110), n = a == .hasat ? 18 : (geli(.yay, 0) ? 22 : 11)
            for k in 0..<n { let x = cx + px(rast.arasi(-58, 58)); var ust = oy + px(200); if let hr = harita { let t = zeminAl(cx, oy + px(20), px(4)); var y = t + px(20); while y < oy + px(200), !hr.carpar(x, y, px(3), px(10)) { y += px(16) }; ust = y - px(8) }; ekle(x, ust, 0, -2500, bekle: k * (a == .hasat ? 3 : 4), omur: 60 + k * 4) }
            ses("yay_agir", perde: 120)
        default: break
        }
    }

    // MARK: adım
    /// Havadaki düşman mermilerini söndürür. Mermi döngüsünün içinden de çağrılır: diziyi kısaltmaz, ömrü bitirir
    func mermiSustur() { for m in mermiler.indices where !mermiler[m].bizim { mermiler[m].omur = 0 } }
    func mermiAdim(dusman: Bool) {
        guard !mermiler.isEmpty else { return }
        for m in mermiler.indices where mermiler[m].bizim != dusman && mermiler[m].omur > 0 {
            mermiler[m].omur -= 1; mermiler[m].kare += 1
            let q = mermiler[m], v = q.v
            if q.tur == .yerOku {
                if q.omur == Mermi.yerEtkin { efekt("dalga", q.x, q.y, 1, 3); ses("ok_saplan", x: q.x); ses("yer_vur", siddet: 50, x: q.x) }
                if q.omur < Mermi.yerEtkin, saldiriDeger(Kutu(-Mermi.yerGenis, 0, Mermi.yerGenis, Mermi.yerYuksek).tasi(piksel(q.x), piksel(q.y), 1), isaret: .zipla, hasar: q.hasar, agir: false, x: q.x, sahip: nil, mermi: m) { mermiler[m].omur = 0 }
                continue
            }
            if q.bekle > 0 {
                mermiler[m].bekle -= 1
                if mermiler[m].bekle == 0 { switch q.tur {
                    case .kor: ses("alev_at", siddet: 70, x: q.x); efekt("toz_buyuk", q.x, q.y, 1, 3)
                    case .kanMizragi, .kazik: ses("kazik", siddet: 70, x: q.x); parcaSac(q.x, q.y + px(6), 5, .kemik, 0, guc: 2)
                    case .simsek, .yildirim: ses("simsek", x: q.x); sars(2, 0, -1); efekt("halka_yer", q.x, q.y, 1, 3)
                    default: break } }
                continue
            }
            // yerden çıkan
            if v.etkin > 0 {
                mermiler[m].vx += 1      // etkin yaşı burada sayılır
                if q.vx < v.etkin { mermiVurdu(m, v) }
                continue
            }
            var vx = q.vx, vy = q.vy
            if q.tur == .cark {      // gider, yavaşlar, döner
                if q.kare < 22 { vx = vx * 94 / 100 } else { let (a, b) = yonHiz(o.x - q.x, o.y + px(24) - q.y, min(2400, 300 + (q.kare - 22) * 110)); vx = (vx * 3 + a) / 4; vy = (vy * 3 + b) / 4; if abs(q.x - o.x) < px(16), abs(q.y - o.y - px(24)) < px(30) { mermiler[m].omur = 0; continue } }
                if q.kare % 8 == 0 { mermiler[m].vurulan = [] }
                if q.kare % 9 == 1 { ses("savur", cesit: 4, siddet: 45, x: q.x) }
            }
            if v.gudum > 0, !q.bizim, o.hal != .olu, q.kare < 130 { let (a, b) = yonHiz(o.x - q.x, o.y + px(24) - q.y, v.hiz); vx += sinirla(a - vx, -v.gudum, v.gudum); vy += sinirla(b - vy, -v.gudum, v.gudum) }
            vy -= v.cekim
            if v.yerde {
                let nx = q.x + vx, z = zeminAl(nx, q.y + px(17), px(3))
                if let h = harita, abs(z - q.y) > px(17) || h.carpar(nx, z + 1, px(3), px(8)) || nx < px(solSinir) || nx > px(sagSinir) { mermiler[m].omur = 0; efekt("toz", q.x, q.y, q.yon, 3); continue }
                if q.ozel == .yavaslat, !q.bizim, q.kare == 16 || q.kare == 46, imzaOlur(.rahip) { alanEkle(nx, z, ImzaVeri.suYar, .su, ImzaVeri.suSure); imzaGoster(.rahip) }      // dalga birikinti bırakır
                mermiler[m].x = nx; mermiler[m].y = z; if q.kare % 6 == 0 { parcaSac(nx, z + px(4), 1, q.tur == .yarik ? .tas : .ruh, 0) }
            } else {
                mermiler[m].x += vx; mermiler[m].y += vy; if q.tur == .buz, suDondur(m) { continue }
                let n = mermiler[m]
                if harita == nil ? (n.y <= 0 && v.cekim + (q.tur == .yagmur ? 1 : 0) > 0) : harita!.carpar(n.x, n.y, px(3), px(4)) {
                    if q.tur == .cark { mermiler[m].kare = max(22, q.kare); mermiler[m].x = q.x; vx = -vx / 2 } else { mermiCarpti(m, q); continue }
                }
            }
            mermiler[m].vx = vx; mermiler[m].vy = vy; if vx != 0 && q.tur != .cark { mermiler[m].yon = isaretli(vx) }
            mermiVurdu(m, v)
            if harita == nil, mermiler[m].x < 0 || mermiler[m].x > px(genislik) { if q.tur == .zipkin { zipkinSapla(q) }; mermiler[m].omur = 0; if q.tur == .ok || q.tur == .okB { ses("ok_saplan", siddet: 50, x: q.x) } }
        }
        mermiler.removeAll { $0.omur <= 0 }
    }
    /// Duvara ya da yere değdi
    func mermiCarpti(_ m: Int, _ q: Mermi) {
        mermiler[m].omur = 0; if q.bizim { let n = mermiler[m]; kirVurus(Kutu(piksel(n.x) - 10, piksel(n.y) - 8, piksel(n.x) + 10, piksel(n.y) + 8)) }      // ok da çatlak duvarı kırar
        switch q.tur {
        case .alev: alanEkle(q.x, q.y + px(4), 13, .kor, 110); efekt("toz", q.x, q.y, 1, 3); ses("alev_at", siddet: 40, x: q.x)
        case .buz: if let n = suBul(q.x, q.y, 10) { suDon(n) }; parcaSac(q.x, q.y + px(6), 8, .buz, 0, guc: 2, yukari: 2); ses("buz_kir", siddet: 60, x: q.x)
        case .tas: parcaSac(q.x, q.y + px(6), 6, .kemik, 0, guc: 2); ses("vur_kemik", cesit: 4, siddet: 50, x: q.x)
        case .ruhTopu, .mum, .hilal: efekt("kiv_engel", q.x, q.y, -q.yon, 2); parcaSac(q.x, q.y, 6, .ruh, 0)
        case .bicak: ses("ok_saplan", siddet: 60, x: q.x); parcaSac(q.x, q.y + px(4), 5, .kor, 0, guc: 2)
        case .ors: alanEkle(q.x, q.y + px(4), 14, .ors, ImzaVeri.orsKal, sahip: q.sahip); efekt("toz_buyuk", q.x, q.y, 1, 4); ses("yer_vur", x: q.x); sars(3, 0, -1)
        case .kapan: alanEkle(q.x, q.y + px(4), 12, .kapan, ImzaVeri.kapanSure, sahip: q.sahip, can: 1); ses("tak", x: q.x)
        case .zipkin: zipkinSapla(q); ses("ok_saplan", siddet: 40, x: q.x); efekt("toz", q.x, q.y, -q.yon, 2)
        case .yagmur, .okB, .ok, .okAgir, .delici, .gokOku, .soyBicak, .geriBicak: ses("ok_saplan", siddet: 40, x: q.x); efekt("toz", q.x, q.y, -q.yon, 2)
        default: break
        }
    }
    func mermiVurdu(_ m: Int, _ v: MermiSatir) {
        let q = mermiler[m], k = v.kutu.tasi(piksel(q.x), piksel(q.y), q.yon)
        if q.bizim {
            if q.sahip != 0 || q.tur.rawValue < Mermi.Tur.okB.rawValue {      // karşılanıp geri dönen
                for i in d.indices where d[i].canli && !d[i].gizli && !q.vurulan.contains(d[i].no) && k.kesisir(d[i].govdeK) { geriVur(i, q); if nit.etki.contains(.okuGeriYolla) { mermiler[m].vurulan.append(d[i].no) } else { mermiler[m].omur = 0; return } }
                return
            }
            for i in d.indices where d[i].canli && !d[i].gizli && !mermiler[m].vurulan.contains(d[i].no) && k.kesisir(d[i].govdeK) {
                if yansit(m, i) { return }
                mermiler[m].vurulan.append(d[i].no)
                var h = Hareket(gorsel: "", hazirlik: 0, etkin: 1, toparlanma: 0, tut: [], kutu: Kutu(0, 0, 0, 0), hasar: q.hasar, denge: v.denge, sinif: v.sinif, yon: q.tur == .yagmur ? .asagi : (v.yerde ? .yukari : .orta), firlat: q.firlat)
                if q.tur == .cark || q.tur == .yagmur { h.itme = 1 }
                vur(i, Kaynak(h: h, ad: q.ad, silah: q.silah, crit: q.crit, yon: q.vx == 0 || v.etkin > 0 ? (d[i].x >= o.x ? 1 : -1) : q.yon, x: q.x - q.yon * px(10), y: q.y, yuzde: q.yuzde, dogrudan: false, no: q.no, dolu: q.dolu, karsilik: q.karsilik, havadan: q.havadan, alan: q.alan, donus: q.tur == .cark && q.kare >= 22, ok: q.tur == .okB || q.tur == .yagmur || q.tur == .okAgir && !q.dolu ? 1 : (q.tur == .delici ? (geli(.yay, 1) ? 4 : 2) : 0)))
                if q.tur == .okAgir, q.ad == .agir, q.dolu { okPatlat() }      // tam gerilen atış bütün okları patlatır
                if o.hal == .hareket && o.ad == q.ad { o.isabet = true }      // ok isabeti de zinciri açar
                if !v.deler { mermiler[m].omur = 0; return }
            }
            if q.kare % 2 == 0 { kirVurus(k) }
            return
        }
        if v.herkese { for i in d.indices where d[i].canli && !d[i].gizli && !q.vurulan.contains(d[i].no) && d[i].no != q.sahip && d[i].tur != .kukla && k.kesisir(d[i].govdeK) { mermiler[m].vurulan.append(d[i].no); ortakVur(i, "", denge: ImzaVeri.ortakDenge) } }      // üstüne çekilen düşman da yer
        guard !q.vurulan.contains(0), q.tur != .kapan else { return }
        if saldiriDeger(k, isaret: v.isaret, hasar: q.hasar, agir: false, x: v.yerde ? q.x : q.x - q.vx * 6, sahip: nil, mermi: m, ozel: q.ozel), !mermiler[m].bizim {
            if v.deler || v.etkin > 0 { mermiler[m].vurulan = [0] } else { mermiler[m].omur = 0; efekt("kiv_engel", q.x, q.y, q.yon, 2) }
        }
    }
}
