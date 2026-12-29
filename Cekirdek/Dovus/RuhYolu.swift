// Ruh yolu, üç yaşama biçimi: Adak (can verip Ruh al, eşikte yaşa) · Çağıran (Ruh'u hayalete çevir) · Biriktiren (harcama, taş gibi ol). Sayılar: Veri/RuhVeri.swift
/// Çağıranın hayaleti: biçilen düşmanın kendisi, ruh renginde. tur yoksa senin gölgen
struct Yoldas { var no: Int, tur: DusmanTur?, x: Int, y: Int, yon = 1, omur = RuhVeri.omur, kare = 0, bekle = 34, vurus = -1, vurulan: [Int] = [], yurur = false
    /// Düşmanın yakın saldırısı: hayalet onun görüntüsünü iki kat hızlı oynatır
    var s: DusmanSaldiri? { tur.flatMap { DusmanVeri.dizi[$0.rawValue].saldirilar.first { $0.kutu.x1 > $0.kutu.x0 && $0.ozel == nil && $0.on == nil && $0.sicra == nil && $0.isinla == nil } } }
    var temas: Int { tur == nil ? SilahVeri.tablo[0][HareketAd.hafif3.rawValue].hazirlik : (s.map { $0.hazirlik / 2 } ?? 14) }
    var boy: Int { temas + 14 }
}

extension Dunya {
    // MARK: adak
    var esikte: Bool { nit.etki.contains(.esikte) && o.can * 2 < nit.can }
    /// Yerde boştayken Ruh düğmesi: canın onda biri, bir Ruh. Küme büyüdükçe bedel düşer
    var adakBedel: Int { max(1, nit.can * RuhVeri.adakCan / nit.buyut(100, Kume.adak)) }
    /// KAN BORCU kuyuda tek başına da gelir: adağı kendi getirir
    var adakVar: Bool { nit.etki.contains(.adak) || nit.etki.contains(.kanBorcu) }
    var adakOlur: Bool { adakVar && o.hal == .yer && o.ruh < OyuncuVeri.ruhEnCok && o.can > adakBedel }
    func adakVer() {
        guard adakOlur, o.adakBekle == 0 else { if o.adakBekle == 0 { ses("bos") }; return }
        o.adakBekle = RuhVeri.adakBekle; canVer(adakBedel); ruhEkle(100); ses("adak"); titre(.orta); sars(1, 0, 1)
        o.donma = max(o.donma, ayar.his.dondur(3)); o.parla = 1; efekt("halka", o.x, o.y + px(26), 1, 2); parcaSac(o.x, o.y + px(26), 10, .lila, 0, guc: 2, yukari: 1); parcaSac(o.x, o.y + px(24), 8, .ruh, 0, yavas: true)
    }
    /// Kendi isteğiyle verilen can: öldürmez, ölçüme işlemez; KAN BORCU varsa vurdukça geri gelir
    func canVer(_ b: Int) {
        o.can = max(1, o.can - b); o.canSayac = HisVeri.canErimeKare; sayiEkle(b, o.x, o.y + px(54), crit: false, "KAN")
        if nit.etki.contains(.kanBorcu) { o.adakBorc += b; o.adakSure = RuhVeri.borcSure }
    }
    /// Yetenek için eksik Ruh'un can karşılığı; ödenemiyorsa nil
    func kanBedel(_ bedel: Int) -> Int? {
        if sustu { return nil }
        guard o.ruh < bedel else { return 0 }
        guard nit.etki.contains(.kanlaOde) else { return nil }
        let b = max(1, (bedel - o.ruh + 99) / 100 * nit.can * RuhVeri.kanBedel / nit.buyut(100, .kanlaOde)); return o.can > b ? b : nil
    }

    // MARK: biriktiren
    /// Dolu Ruh gözlerinin yumuşattığı yüzde
    var kabukYuzde: Int { nit.etki.contains(.tasKabuk) ? min(RuhVeri.kabukEnCok, nit.buyut(RuhVeri.kabuk, .tasKabuk) * (o.ruh / 100)) : 0 }
    var sarsilmaz: Bool { nit.etki.contains(.sarsilmaz) && o.ruh >= RuhVeri.sarsEsik && [.yer, .hava, .hareket].contains(o.hal) }
    /// Doluyken kazanılan Ruh birikir, dalga olur
    func tasir(_ fazla: Int) {
        guard fazla > 0, nit.etki.contains(.tasanRuh) else { return }
        o.tasan += fazla; guard o.tasan >= RuhVeri.tasma else { return }; o.tasan = 0
        patlamaEkle(o.x, o.y + px(22), RuhVeri.tasmaYar, nit.buyut(RuhVeri.tasmaHasar, .tasanRuh), gecikme: 1, ruh: true, denge: nit.buyut(RuhVeri.tasmaDenge, .tasanRuh)); efekt("halka_yer", o.x, o.y, 1, 3); ses("tasma")
    }

    // MARK: Büyük Hasat
    /// Hasat başlarken: hayaletler patlar, tutulan yangın ekranı yakar
    func hasatYolu() {
        o.hasatGuc = 100 + nit.buyut(RuhVeri.yanginEk, .buyukYangin) * o.yangin / RuhVeri.yangin; o.yangin = 0; o.tasan = 0
        if nit.etki.contains(.buyukYangin) { for i in d.indices where d[i].canli && !d[i].uyku && !d[i].gizli && ekrandaMi(d[i].x) { if d[i].v.boss { birik(i, .kor, EtkiVeri.bossEsik) } else if d[i].durum[0] == 0 { durumBaslat(i, .kor) } }; ses("yangin") }
        if nit.etki.contains(.hayaletPatlar) {
            for (n, y) in yoldaslar.enumerated() { patlamaEkle(y.x, y.y + px(22), RuhVeri.vedaYar, nit.buyut(RuhVeri.vedaHasar, .hayaletPatlar), gecikme: 10 + n * 8, ruh: true, denge: RuhVeri.vedaDenge, golge: yoldasGorsel(y), yon: y.yon) }
            yoldaslar = []
        }
    }

    // MARK: çağıran
    /// Çağıranın üst güçleri kuyuda tek başına gelirse hayaletini kendi kaldırır
    var hayaletVar: Bool { nit.etki.contains(.hayaletKalkar) || nit.etki.contains(.hayaletPatlar) || nit.etki.contains(.olulerSafi) }
    func hayaletKaldir(_ t: DusmanTur?, _ x: Int, _ y: Int) {
        let t = t.flatMap { DusmanVeri.dizi[$0.rawValue].boss || [.kukla, .yansima, .yigincik].contains($0) ? nil : $0 }      // görüntüsü olmayan senin gölgen olur
        if yoldaslar.count >= (nit.etki.contains(.olulerSafi) ? RuhVeri.safEnCok : RuhVeri.enCok) { let e = yoldaslar.removeFirst(); parcaSac(e.x, e.y + px(24), 10, .ruh, 0, yavas: true) }      // en eskisi yerini bırakır
        sonNo += 1; yoldaslar.append(Yoldas(no: sonNo, tur: t, x: x, y: y, yon: o.yon))
        efekt("halka_yer", x, y, 1, 3); parcaSac(x, y + px(10), 14, .ruh, 0, guc: 2, yukari: 3); ses("hayalet_kalk", x: x)
    }
    func yoldasGorsel(_ y: Yoldas) -> String {
        guard let t = y.tur else { return y.vurus >= 0 ? Dunya.hareketGorsel(.tirpan, SilahVeri.tablo[0][HareketAd.hafif3.rawValue], y.vurus) : (y.yurur ? "oyuncu_kos_\(y.kare / 3 % 8)" : "oyuncu_bekle_\(y.kare / 9 % 6)") }
        let v = DusmanVeri.dizi[t.rawValue]; if y.vurus >= 0, let s = y.s { return s.kareAdi(v, y.vurus * 2) }
        return y.yurur || y.vurus >= 0 ? "\(v.gorsel)_yuru_\(y.kare / 5 % 6)" : "\(v.gorsel)_bekle_\(y.kare / 11 % 4)"
    }
    /// ÖLÜLER SAFI: zincirin üçüncü vuruşunda hepsi birden
    func safVur() { guard !yoldaslar.isEmpty, nit.etki.contains(.olulerSafi) else { return }; for n in yoldaslar.indices where yoldaslar[n].vurus < 0 { yoldaslar[n].vurus = 0; yoldaslar[n].vurulan = [] }; ses("saf") }
    func yoldasAdim() {
        if o.hal == .olu { for y in yoldaslar { parcaSac(y.x, y.y + px(24), 10, .ruh, 0, yavas: true) }; yoldaslar = []; return }
        let saf = nit.etki.contains(.olulerSafi), hiz = px(RuhVeri.hayHiz)
        for n in yoldaslar.indices {
            var y = yoldaslar[n]; y.kare += 1; if y.bekle > 0 { y.bekle -= 1 }; if !saf { y.omur -= 1 }
            if y.vurus >= 0 {
                y.vurus += 1; if y.vurus == max(1, y.temas - 3) { ses("savur", cesit: 4, siddet: 45, x: y.x) }
                if y.vurus > y.temas - 6, y.vurus <= y.temas { y.x += y.yon * px(2) }
                let vurur = y.vurus >= y.temas && y.vurus < y.temas + 4; if y.vurus >= y.boy { y.vurus = -1; y.bekle = RuhVeri.hayAra - y.boy }
                yoldaslar[n] = y; if vurur { yoldasVur(n) }; continue
            }
            var hx = o.x - o.yon * px(28 + 20 * n), hy = o.y, hedef = false
            if let q = d.filter({ $0.canli && !$0.gizli && !$0.uyku && abs($0.x - o.x) < px(RuhVeri.hayUzak) && abs($0.y - o.y) < px(130) }).min(by: { abs($0.x - y.x) < abs($1.x - y.x) }) {
                hedef = true; let yan = y.x >= q.x ? 1 : -1; hx = q.x + yan * px(24 + q.v.govde.x1 + 7 * n); hy = q.y; y.yon = -yan
            }
            let dx = hx - y.x, dy = hy - y.y; y.x += sinirla(dx / 5, -hiz, hiz); y.y += sinirla(dy / 5, -hiz, hiz); y.yurur = abs(dx) > px(8); if !hedef { y.yon = y.yurur ? (dx > 0 ? 1 : -1) : o.yon }
            if hedef, !saf, y.bekle == 0, abs(dx) < px(10), abs(dy) < px(14) { y.vurus = 0; y.vurulan = [] }
            if y.omur <= 0 { parcaSac(y.x, y.y + px(24), 12, .ruh, 0, yavas: true) }
            yoldaslar[n] = y
        }
        yoldaslar.removeAll { $0.omur <= 0 }
    }
    private func yoldasVur(_ n: Int) {
        let y = yoldaslar[n], saf = nit.etki.contains(.olulerSafi), k = Kutu(-12, -10, 52, 54).tasi(piksel(y.x), piksel(y.y), y.yon)
        let h = Hareket(gorsel: "", hazirlik: 0, etkin: 1, toparlanma: 0, tut: [], kutu: Kutu(0, 0, 0, 0), hasar: nit.buyut(saf ? RuhVeri.safHasar : RuhVeri.hayHasar, .hayaletKalkar), denge: nit.buyut(RuhVeri.hayDenge, .hayaletKalkar), sinif: .hafif, yon: .orta, firlat: 0)
        for i in d.indices where d[i].canli && !d[i].gizli && !d[i].uyku && !y.vurulan.contains(d[i].no) && k.kesisir(d[i].govdeK) {
            yoldaslar[n].vurulan.append(d[i].no)
            var s = Kaynak(h: h, ad: .gecis, silah: o.silah, yon: y.yon, x: y.x, y: y.y, dogrudan: false, no: -y.no * 64 - y.kare % 64); s.alan = true; s.hayalet = true; vur(i, s)
        }
    }

    // MARK: kare adımı
    func ruhYoluAdim() {
        if o.yemin < GizliVeri.yeminSure, nit.tilsim.contains(.sessizYemin) { o.yemin += 1; if o.yemin == GizliVeri.yeminSure, dovuste { ses("ruh", perde: 70) } }
        if o.adakBekle > 0 { o.adakBekle -= 1 }
        if o.adakSure > 0 { o.adakSure -= 1; if o.adakSure == 0 { o.adakBorc = 0 } }
        if o.ruh < OyuncuVeri.ruhEnCok { o.yangin = max(0, o.yangin - 3) } else if o.yangin < RuhVeri.yangin, nit.etki.contains(.buyukYangin), dovuste { o.yangin += 1; if o.yangin == RuhVeri.yangin { ses("yangin", perde: 120); efekt("halka", o.x, o.y + px(24), 1, 3) } }
        if !yoldaslar.isEmpty { yoldasAdim() }
        guard kare % 6 == 0, o.hal != .olu else { return }
        if esikte { parcaSac(o.x, o.y + px(gorselRast.arasi(8, 40)), 1, .lila, 0, yavas: true) }
        if o.yangin > RuhVeri.yangin / 3 { parcaSac(o.x, o.y + px(gorselRast.arasi(4, 44)), o.yangin == RuhVeri.yangin ? 2 : 1, .kor, 0, yavas: true) }
    }
}
