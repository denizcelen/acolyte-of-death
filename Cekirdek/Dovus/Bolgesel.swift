// Bölgeye özgü on iki düşmanın kuralları. Saldırıları: Veri/BolgeDusmanVeri.swift · sayılar: Veri/ImzaVeri.swift · ortak imza akışı: Imza.swift · çizim: Arayuz/ImzaCiz.swift
extension Dunya {
    /// Seni görmemiş hâli kendine özgü olanlar. true: olağan uyku işlemez
    func bolgeUyku(_ i: Int) -> Bool {
        let q = d[i], u = abs(piksel(o.x - q.x)), dy = piksel(q.y - o.y)
        switch q.tur {
        case .madenci, .ipteki:
            guard q.im.asili else { return false }
            d[i].vx = 0; if o.hal != .olu, u < 150, dy > -40, dy < 230 { uyandir(i) }
        case .nobetci: d[i].vx = 0; d[i].im.donuk = true; if o.hal != .olu, abs(dy) < 60, u < 70 || u < 210 && (q.x - o.x) * o.yon < 0 { uyandir(i) }      // heykel sanıp geçersen arkandan yürür
        case .dipteki: d[i].vx = 0; if o.hal != .olu, abs(dy) < 40, u < 110 { uyandir(i) }
        case .yansima: d[i].vx = 0; if o.hal != .olu, abs(dy) < 60, u < 190 { uyandir(i) }
        case .yalan: d[i].vx = 0; if o.hal != .olu, abs(dy) < 36, u < ImzaVeri.yalanUzak { uyandir(i); d[i].bekleme = 0; ses("sandik", perde: 78, x: q.x); parcaSac(q.x, q.y + px(16), 10, .ahsap, 0, guc: 2, yukari: 2); soz("YALAN", q.x, q.y + px(40)) }      // sandık sanıp yanına gelirsen açılır
        default: return false
        }
        return true
    }
    func bolgeAdim(_ i: Int, _ u: Int, _ yone: Int, _ bos: Bool, _ seviye: Bool) -> Bool {
        if !d[i].im.tanitti { d[i].im.tanitti = true; imzaGoster(d[i].tur) }
        let q = d[i]
        switch q.tur {
        case .madenci: return madenciAdim(i, u, yone)
        case .ipteki:
            if q.im.dustu { return dusenKondu(i) }
            guard q.im.asili else { return false }
            if q.hal == .dolan { d[i].yon = yone; if d[i].bekleme > 0 { d[i].bekleme -= 1 }; return true }      // sırasını ipte bekler
            if q.hal == .yaklas { if abs(piksel(o.x - q.im.capaX)) < 112 { saldiriBasla(i) } else if q.kare > 60 { d[i].bekleme = 30; gec(i, .dolan) }; return true }
        case .nobetci:
            let bakiyor = o.hal != .olu && (q.x - o.x) * o.yon > 0 && u < ImzaVeri.bakUzak && abs(o.y - q.y) < px(90)
            if !q.im.kirik, bakiyor, bos || q.hal == .saldiri && q.kare < q.s.hazirlik - 12 {
                if !q.im.donuk { d[i].im.donuk = true; ses("buz_don", siddet: 45, x: q.x); parcaSac(q.x, q.y + px(30), 5, .buz, 0) }
                if q.hal != .dolan { gec(i, .dolan) }; d[i].vx = 0; d[i].bekleme = min(d[i].bekleme, 10); return true
            }
            if q.im.donuk { d[i].im.donuk = false; ses("catla", siddet: 60, x: q.x) }
            if bos, !q.im.kirik { d[i].bekleme = min(d[i].bekleme, 6) }
        case .dipteki:
            if q.im.dalgic { if ![.dolan, .yaklas, .saldiri].contains(q.hal) { d[i].im.dalgic = false }; return false }
            guard q.hal == .dolan else { return false }      // dışarıda: vurulacağı an
            d[i].yon = yone; d[i].vx = 0; d[i].im.sayac += 1
            if d[i].im.sayac >= ImzaVeri.disarida { d[i].im.alt += 1; if d[i].im.alt == 1 { ses("su_dalga", siddet: 60, x: q.x) }; if d[i].im.alt >= ImzaVeri.dalis { d[i].im.dalgic = true; d[i].im.sayac = 0; d[i].im.alt = 0; d[i].bekleme = 36 } }
            return true
        case .yansima: return yansimaAdim(i, u, yone)
        case .soytari:
            if q.im.bicak < ImzaVeri.bicakSay { d[i].im.sayac += 1; if d[i].im.sayac >= ImzaVeri.bicakYenile { d[i].im.sayac = 0; d[i].im.bicak = ImzaVeri.bicakSay; ses("tak", x: q.x); parcaSac(q.x, q.y + px(56), 6, .zirh, 0) } }
        default: break
        }
        return false
    }
    func bolgeEtki(_ i: Int, _ z: OzelEtki) {
        let q = d[i]
        switch z {
        case .kanIc:
            guard let j = d.firstIndex(where: { $0.no == q.im.hedef && $0.canli }) else { return }
            d[i].can = min(q.enCok, q.can + q.enCok * ImzaVeri.icVerir / 100); d[i].gecikenCan = max(q.gecikenCan, d[i].can); d[i].im.hiz = 240
            parcaSac(q.x, q.y + px(30), 16, .lila, 0, guc: 2, yukari: 2); ses("iyiles", perde: 74, x: q.x); canDus(j, d[j].enCok * ImzaVeri.icAlir / 100, etiket: "KANI İÇİLDİ")
        case .cubuk:
            let x = sinirla(o.x, max(px(solSinir + 24), q.x - px(ImzaVeri.cubukUzak)), min(px(sagSinir - 24), q.x + px(ImzaVeri.cubukUzak))), y = zeminAl(x, max(o.zem, q.y) + px(18), px(4), canli: false)
            alanEkle(x, y, 9, .cubuk, ImzaVeri.cubukSure, sahip: q.no); ses("ok_at", perde: 70, x: q.x)
        case .simsek: break      // hazırlıkta çağrılır (simsekCagir)
        case .sus: o.sus = ImzaVeri.susSure; o.ruh = max(0, o.ruh - ImzaVeri.susRuh); ses("sus", x: q.x); efekt("halka", q.x, q.y + px(40), 1, 4); parcaSac(o.x, o.y + px(28), 14, .ruh, q.x > o.x ? 1 : -1, guc: 4, yukari: 1); soz("SUSTUN", o.x, o.y + px(58)); titre(.orta)
        case .sancak: alanEkle(q.x + q.yon * px(16), q.y, 12, .sancak, ImzaVeri.sancakSure, sahip: q.no, can: ImzaVeri.sancakCan); ses("sancak", x: q.x); sars(2, 0, -1); efekt("toz_buyuk", q.x + q.yon * px(16), q.y, 1, 3)
        default: break
        }
    }
    /// Şimşek çubuklara iner; çubuk yoksa bulunduğun yere
    func simsekCagir(_ i: Int) {
        let q = d[i], v = MermiSatir.dizi[Mermi.Tur.yildirim.rawValue]; var l = alanlar.filter { $0.tur == .cubuk && $0.sahip == q.no }.map { ($0.x, $0.y) }; if l.isEmpty { l = [(o.x, zeminAl(o.x, o.y + px(4), px(4), canli: false))] }
        for (n, (x, y)) in l.enumerated() { var m = Mermi(tur: .yildirim, x: x, y: y, vx: 0, vy: 0, yon: 1, hasar: q.s.hasar, omur: v.bekle + v.etkin + 8 + n * 9, sahip: q.no); m.bekle = v.bekle + n * 9; mermiler.append(m) }; ses("yer_isaret", x: q.x)
    }

    // MARK: Suskun
    /// Halkasında Ruh dolmaz, yetenek çalışmaz; dengesi kırılınca halka da söner
    func susturur(_ q: Dusman) -> Bool { q.tur == .suskun && q.canli && !q.uyku && ![.sersem, .yerde, .havada, .dogus].contains(q.hal) }
    var sustu: Bool { o.sus > 0 || d.contains { susturur($0) && abs($0.x - o.x) < px(ImzaVeri.susUzak) && abs($0.y - o.y) < px(80) } }

    // MARK: Kan Uşağı
    /// İçeceği yaralı dost: en yakını
    func kanAdayi(_ i: Int) -> Int? { d.indices.filter { yakinMi(i, $0, ImzaVeri.icUzak) && !d[$0].v.boss && d[$0].tur != .usak && !d[$0].gizli && d[$0].im.kopya == 0 && d[$0].can * 100 < d[$0].enCok * ImzaVeri.icEsik }.min { abs(d[$0].x - d[i].x) < abs(d[$1].x - d[i].x) } }

    // MARK: Körükçü
    /// Önündeki herkesi iter, yerdeki alevi uzatır ve sürükler
    func ufle(_ i: Int, _ k: Int) {
        let q = d[i], y = q.yon; imz.ruzgar = y; imz.ruzgarKare = 3; imz.ruzgarX = q.x
        if k == 0 { ses("koruk", x: q.x) }
        func onde(_ x: Int, _ dy: Int) -> Bool { (x - q.x) * y > 0 && abs(x - q.x) < px(ImzaVeri.ufleUzak) && abs(dy) < px(60) }
        if onde(o.x, o.y - q.y), ![.kacin, .olu, .dinlen].contains(o.hal), o.kilit == 0 { oyuncuIt(y * ImzaVeri.ufleIt) }
        for j in d.indices where j != i && d[j].canli && !d[j].uyku && !d[j].v.boss && d[j].v.sinif != .agir && !d[j].im.asili && onde(d[j].x, d[j].y - q.y) { ite(j, y * ImzaVeri.ufleDusman) }
        for n in alanlar.indices where alanlar[n].tur == .kor && onde(alanlar[n].x, alanlar[n].y - q.y) {
            alanlar[n].ruzgar = 6; if k % 3 == 0 { alanlar[n].yar = min(ImzaVeri.alevYar, alanlar[n].yar + 2) }; alanlar[n].omur = max(alanlar[n].omur, 40)
            let x = alanlar[n].x + y * 200; if x > px(solSinir + 16), x < px(sagSinir - 16), harita == nil || abs(harita!.zemin(x, alanlar[n].y + px(4), px(4)) - alanlar[n].y) < px(3) { alanlar[n].x = x }
        }
        if kare % 3 == 0 { parcaSac(q.x + y * px(26), q.y + px(rast2(14, 40)), 1, .kemik, y, guc: 3, yukari: 0) }
    }
    private func rast2(_ a: Int, _ b: Int) -> Int { gorselRast.arasi(a, b) }

    // MARK: tavan ve ip
    /// Baş üstündeki tavan: asılınca ayağının durduğu yükseklik
    func tavanBul(_ x: Int, _ zem: Int) -> Int? {
        guard let m = harita else { return px(128) }
        for h in stride(from: ImzaVeri.tavanEn, through: ImzaVeri.tavanCok, by: 8) { let y = zem + px(h); if let t = m.tavan(x, y, px(8), px(46)) { return t > zem + px(56) ? t : nil } }
        return nil
    }
    func ipKur(_ i: Int) {
        let z = d[i].zem; var u = ImzaVeri.ipYuksek + ImzaVeri.ipBoy
        if let m = harita { for h in stride(from: 60, through: u, by: 8) where m.tavan(d[i].x, z + px(h), px(4), px(4)) != nil { u = h; break } }
        guard u >= 100 else { return }      // ip sığmayan yerde yaya dövüşür
        d[i].im.asili = true; d[i].im.capaX = d[i].x; d[i].im.capaY = z + px(u); d[i].y = z + px(ImzaVeri.ipYuksek)
    }
    /// Tavandaki ya da ipteki düşmanın fiziği
    func asiliFizik(_ i: Int) {
        let q = d[i]; d[i].zem = zeminAl(q.tur == .ipteki ? q.im.capaX : q.x, q.y + px(4), px(6), canli: false); d[i].engel = 0; d[i].vy = 0
        if q.tur == .madenci {
            var x = q.x + q.vx; if let m = harita { x = m.yatay(q.x, q.y, q.vx, px(8), px(38), basamak: false).0 }
            if x != q.x, let t = tavanBul(x, d[i].zem), abs(t - q.im.capaY) < px(20) { d[i].x = arena != nil && q.alan == arenaNo ? sinirla(x, px(solSinir + 16), px(sagSinir - 16)) : x; d[i].im.capaY = t }
            d[i].y += sinirla(d[i].im.capaY - q.y, -px(6), px(5)); return
        }
        let L = q.im.capaY - (d[i].zem + px(ImzaVeri.ipYuksek)), k = q.kare, h = q.s.hazirlik, e = q.s.etkin
        func kos(_ t: Int, _ n: Int) -> Int { let a = sinirla(t * 32 / max(1, n), 0, 32); return a <= 16 ? Dunya.sinus[16 - a] : -Dunya.sinus[a - 16] }      // 256 … −256
        let durgun = { () -> Int in let a = (self.kare + q.no * 41) % ImzaVeri.ipDonem * 64 / ImzaVeri.ipDonem, c = a % 32, s = c <= 16 ? Dunya.sinus[c] : Dunya.sinus[32 - c]; return ImzaVeri.ipSalla * (a < 32 ? s : -s) }()
        if q.hal == .saldiri, q.s.ozel == .salla {
            if k < h { d[i].im.sapma += (-q.im.yon * ImzaVeri.ipSavur * 256 - q.im.sapma) / 10 }
            else if k < h + e { d[i].im.sapma = -q.im.yon * ImzaVeri.ipSavur * kos(k - h, e); if k == h { ses("savur_agir", cesit: 2, x: q.x) } }
            else { d[i].im.sapma += (durgun - q.im.sapma) / 12 }
        } else { d[i].im.sapma += (durgun - q.im.sapma) / 10 }
        let s = d[i].im.sapma, a = L / 16, b = s / 16; d[i].x = q.im.capaX + s; d[i].y = q.im.capaY - kok(max(1, a * a - b * b)) * 16; d[i].vx = 0
    }
    func ipKutu(_ i: Int) -> Kutu { let x = piksel((d[i].x + d[i].im.capaX) / 2), g = abs(piksel(d[i].im.sapma)) / 2 + 5; return Kutu(x - g, piksel(d[i].y) + d[i].v.govde.y1 + 2, x + g, piksel(d[i].im.capaY)) }
    /// İp koptu ya da tavandan düşürüldü
    func ipKes(_ i: Int, _ yone: Int) {
        guard d[i].im.asili else { return }
        d[i].im.asili = false; d[i].im.dustu = true; d[i].vy = -260; d[i].vx = yone * 160; d[i].havaVurus = 0; d[i].gorunCubuk = 200; gec(i, .havada); imzaGoster(d[i].tur)
        ses("ip_kop", x: d[i].x); parcaSac(d[i].x, d[i].y + px(d[i].v.govde.y1 + 6), 8, .ahsap, 0, guc: 2); o.donma = max(o.donma, ayar.his.dondur(3)); titre(.orta); if d[i].tur == .ipteki { soz("İP KOPTU", d[i].x, d[i].y + px(60)) }
    }
    /// Düşen, altındakileri de ezer
    private func dusenKondu(_ i: Int) -> Bool {
        guard d[i].hal == .havada else { d[i].im.dustu = false; return false }
        guard d[i].y <= d[i].zem, d[i].vy <= 0 else { return false }
        d[i].im.dustu = false; d[i].y = d[i].zem; d[i].vy = 0; d[i].vx = 0; efekt("toz_buyuk", d[i].x, d[i].y, 1, 4); ses("yere_dus", x: d[i].x); ses("bas", siddet: 80); sars(3, 0, -1)
        for j in d.indices where j != i && yakinMi(i, j, ImzaVeri.ipYar, 40) && !d[j].gizli && !d[j].im.asili { alanVurusu(j, hasar: ImzaVeri.ipHasar, denge: ImzaVeri.ipDenge, sinif: .agir, yone: d[j].x >= d[i].x ? 1 : -1, etiket: "ÜSTÜNE DÜŞTÜ") }
        if d[i].canli { dengeKir(i, d[i].x >= o.x ? 1 : -1) }; return true
    }

    // MARK: Asılı Madenci
    private func madenciAdim(_ i: Int, _ u: Int, _ yone: Int) -> Bool {
        let q = d[i]
        if q.im.dustu { return dusenKondu(i) }
        if q.im.asili {
            guard q.hal == .dolan || q.hal == .yaklas else { if q.hal != .saldiri { ipKes(i, 0) }; return false }
            if q.hal == .yaklas { gec(i, .dolan) }
            if d[i].bekleme > 0 { d[i].bekleme -= 1 }; d[i].yon = yone; d[i].vx = u > 8 ? yone * ImzaVeri.tavanHiz : 0; d[i].yururken = u > 8; d[i].yuruKare += 1
            if u < 30, d[i].bekleme == 0, o.y < q.y, q.im.capaY - q.y < px(4), yakinHakki, jetonUygun(i), let k = q.v.saldirilar.firstIndex(where: { $0.ozel == .dus && ($0.isaret == .tut) == (o.silahlar.count > 1) }) { d[i].vx = 0; d[i].im.alt = 0; d[i].sIdx = k; saldiriBasla(i) }
            return true
        }
        guard q.hal == .dolan else { return false }
        d[i].im.sayac += 1; if d[i].im.sayac > ImzaVeri.yerdeKal, u > 40 || d[i].im.sayac > ImzaVeri.yerdeKal * 2, let t = tavanBul(q.x, q.zem) { d[i].im.asili = true; d[i].im.capaY = t; d[i].im.sayac = 0; d[i].bekleme = 50; d[i].vx = 0; ses("zincir_cek", siddet: 60, x: q.x); return true }
        return false
    }
    /// Toz dökülür, yer belli olur, bırakır kendini
    func dususAdim(_ i: Int) -> Bool {
        let s = d[i].s, k = d[i].kare, h = s.hazirlik
        if k < h {
            d[i].vx = k < h - 18 ? sinirla(o.x - d[i].x, -ImzaVeri.tavanHiz * 2, ImzaVeri.tavanHiz * 2) : 0
            if k % 4 == 0 { parcaSac(d[i].x + px(gorselRast.arasi(-10, 10)), d[i].y + px(44), 1, .tas, 0, yukari: 0) }; if k == 2 { ses("catla", siddet: 70, x: d[i].x) }; if k == h - 8 { ses("uyari_son", siddet: 45, x: d[i].x) }
            return true
        }
        if k == h, d[i].im.asili { d[i].im.asili = false; d[i].im.alt = 1; d[i].vy = -ImzaVeri.dusHiz; ses("dalis", x: d[i].x) }
        if d[i].y > d[i].zem { d[i].vx = 0; d[i].vy = min(d[i].vy, -ImzaVeri.dusHiz + 200); if k >= h + s.etkin - 2 { d[i].kare = h + 1 } }
        else if d[i].im.alt == 1 { d[i].im.alt = 0; d[i].im.sayac = 0; efekt("toz_buyuk", d[i].x, d[i].y, 1, 4); ses("yer_vur", x: d[i].x); sars(2, 0, -1); d[i].kare = max(d[i].kare, h + s.etkin - 2) }
        return false
    }

    // MARK: Yansıma
    /// Ne yaparsan tersini: koşunca öbür yana koşar, zıplayınca zıplar, vurunca vurur
    private func yansimaAdim(_ i: Int, _ u: Int, _ yone: Int) -> Bool {
        if d[i].im.sayac > 0 { d[i].im.sayac -= 1 }; if d[i].im.alt > 0 { d[i].im.alt -= 1 }
        guard d[i].hal == .dolan else { d[i].im.kos = 0; return false }
        if d[i].bekleme > 0 { d[i].bekleme -= 1 }
        let q = d[i], hz = o.hal == .tutulu ? 0 : sinirla(-o.vx, -760, 760)
        d[i].yon = -o.yon; d[i].vx = hz; d[i].yururken = abs(hz) > 120; if abs(hz) > 120 { d[i].yuruKare += isaretli(hz) == d[i].yon ? 1 : -1 }
        if q.y <= q.zem, o.vy > 900, o.y > o.zem, o.y - o.zem < px(24), q.im.kos >= 0 { d[i].vy = o.vy; d[i].y += 1 }
        // duvara, alan kenarına sürülünce çatlar
        let kenar = q.engel != 0 && q.engel == isaretli(hz) || q.x <= px(solSinir + 16) && hz < 0 || q.x >= px(sagSinir - 16) && hz > 0
        d[i].im.kos = kenar && abs(hz) > 300 ? q.im.kos + 1 : max(0, q.im.kos - 1)
        if d[i].im.kos >= ImzaVeri.catlaKosu, q.im.alt == 0 { d[i].im.kos = 0; d[i].im.alt = ImzaVeri.catlaBekle; parcaSac(q.x, q.y + px(26), 16, .buz, -isaretli(hz), guc: 3); ses("buz_kir", x: q.x); soz("ÇATLADI", q.x, q.y + px(58)); dengeKir(i, isaretli(hz)); return true }
        if o.hal == .hareket, o.kare <= 2, !o.son, !o.ad.yetenek, u < ImzaVeri.yansiUzak, q.im.sayac == 0, q.y <= q.zem, abs(o.y - q.y) < px(40), jetonUygun(i), test?.saldirmaz != true { d[i].im.sayac = 60; d[i].yon = yone; d[i].sIdx = 0; saldiriBasla(i) }
        return true
    }

    // MARK: Soytarı
    /// Karşılanan bıçak eline geçer; sonraki vuruşunla kendiliğinden geri uçar
    func bicakCal(_ m: Int) -> Bool {
        guard mermiler[m].tur == .soyBicak else { return false }
        mermiler[m].omur = 0; imz.calinti = min(ImzaVeri.bicakSay, imz.calinti + 1); ses("tak", perde: 120); parcaSac(o.x + o.yon * px(12), o.y + px(30), 8, .zirh, 0, guc: 2); soz("BIÇAK SENDE", o.x, o.y + px(58)); return true
    }
    func bicakAt() {
        guard imz.calinti > 0, o.silah != .fener || o.hal == .hareket, d.contains(where: { $0.canli && !$0.gizli && ($0.x - o.x) * o.yon > 0 && abs($0.x - o.x) < px(270) && abs($0.y - o.y) < px(110) }) else { return }
        imz.calinti -= 1; let q = d.filter { $0.canli && !$0.gizli && ($0.x - o.x) * o.yon > 0 && abs($0.y - o.y) < px(110) }.min { abs($0.x - o.x) < abs($1.x - o.x) }!
        sonNo += 1; let hz = 1900, vy = sinirla((q.y + px(q.v.govde.y1 / 2) - o.y - px(28)) * hz / max(px(24), abs(q.x - o.x)), -1500, 1500)
        var m = Mermi(tur: .geriBicak, x: o.x + o.yon * px(14), y: o.y + px(28), vx: o.yon * hz, vy: vy, yon: o.yon, hasar: ImzaVeri.bicakHasar, bizim: true, omur: 60, sahip: 0); m.no = -1_000_000 - sonNo; m.silah = o.silah; m.alan = true; mermiler.append(m); ses("ok_at", perde: 120)
    }
}
