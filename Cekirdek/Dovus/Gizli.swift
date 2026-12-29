// Silah kapıları: her yeni silah eski bölümlerde bir gizli yer açar. Hiçbiri ana yol için gerekmez. Sayılar ve sözler: Veri/GizliVeri.swift.
extension Dunya {
    /// Engelin vurulacak yeri: kendisi ya da (yay) karşıdaki nişan
    func engelKutu(_ q: Nesne) -> Kutu { q.hedef > 0 ? Kutu(q.hedef - 12, q.hedefKapi, q.hedef + 12, q.hedefKapi + 24) : Kutu(q.sure * KARO - 4, q.faz * KARO, (q.sure + q.g) * KARO + 4, (q.faz + q.h) * KARO + 10) }
    /// Bir vuruş engele değdi: doğru silah ilerletir, yanlışı yalnız tıkırdar
    func engelVurus(_ b: Bolum, _ n: Int, _ k: Kutu) {
        let q = b.nesneler[n]; guard engelKutu(q).kesisir(k), kare - q.vuran >= GizliVeri.ara || q.vuran == 0, let s = SilahAd(rawValue: q.silah), let v = GizliVeri.kapi[s] else { return }
        b.nesneler[n].vuran = kare; let x = px(q.hedef > 0 ? q.hedef : q.x), y = px(q.hedef > 0 ? q.hedefKapi + 12 : q.y + q.h * 8)
        guard o.silah == s, s != .tabut || o.salinan > 0 else { ses("vur_tas", cesit: 4, siddet: 45, x: x); parcaSac(x, y, 3, .tas, o.x <= x ? -1 : 1); return }
        let agir = s == .tokmak && o.hal == .hareket && (o.h.sinif.rawValue >= VurusSinif.agir.rawValue || o.h.dalis), guc = s == .tabut || agir ? v.gerek : (s == .can && o.tempoVurus ? 2 : 1)
        engelIlerle(b, n, guc, x, y); sars(1, 1, 0); titre(.orta); o.donma = max(o.donma, ayar.his.dondur(3))
    }
    func engelIlerle(_ b: Bolum, _ n: Int, _ guc: Int, _ x: Int, _ y: Int) {
        guard let v = GizliVeri.kapi[SilahAd(rawValue: b.nesneler[n].silah) ?? .tirpan] else { return }
        b.nesneler[n].deger += guc; parcaSac(x, y, 8, v.parca, o.x <= x ? -1 : 1, guc: 2); ses(v.ses, cesit: v.ses == "vur_kemik" ? 4 : (v.ses == "dikis" ? 3 : 1), siddet: 80, x: x)
        if b.nesneler[n].deger >= v.gerek { engelAc(b, n, v) }
    }
    func engelAc(_ b: Bolum, _ n: Int, _ v: SilahKapi) {
        let q = b.nesneler[n]; b.nesneler[n].durum = 1; b.nesneler[n].kare = 0
        for y in 0..<q.h { for x in 0..<q.g { b.harita.koy(q.sure + x, q.faz + y, .bos); parcaSac(px((q.sure + x) * KARO + 8), px((q.faz + y) * KARO + 8), 5, v.parca, 0, guc: 3) } }
        kah.bayrak.append(b.bayrak("engel", q.no)); kahDegisti = true; ses("duvar"); ses("gizli"); sars(3, 1, 0); titre(.guclu); efekt("halka", px(q.x), px(q.y + q.h * 8), 1, 3)
        b.bildirimler.append(Bildirim(ad: "GİZLİ YER AÇILDI", alt: q.hedef > 0 ? "Gözlü kapı aralandı." : "", ikon: "silah_\(q.silah)"))
    }
    /// Yakındaki kapının sözü; tabut siperle açılır. Dönen: ekrana yazılacak söz
    func gizliAdim(_ b: Bolum, _ n: Int, _ q: Nesne) -> String? {
        let ox = piksel(o.x), oy = piksel(o.y)
        switch q.tur {
        case .engel where q.durum == 0:
            let k = engelKutu(q), yan = max(0, k.x0 - ox, ox - k.x1), dik = max(0, k.y0 - oy, oy - k.y1), kendi = q.hedef == 0 || abs(q.x - ox) < 58 && abs(q.y - oy) < 60
            guard yan < 44 && dik < 40 || kendi && q.hedef > 0 else { return nil }
            if q.silah == SilahAd.tabut.rawValue, o.silah == .tabut, o.hal == .siper, yan < 30 {
                if o.kare % 9 == 1 { engelIlerle(b, n, 9, px(q.x), px(q.y + q.h * 8)); titre(.hafif) } }
            return GizliVeri.kapi[SilahAd(rawValue: q.silah) ?? .tirpan]?.soz
        case .halka: return abs(q.x - ox) < 70 && q.y - oy > 0 && q.y - oy < GizliVeri.halkaUst && o.yerde ? GizliVeri.halkaSoz : nil
        case .yuva: return abs(q.x - ox) < 40 && abs(q.y - oy) < 20 ? GizliVeri.yuvaSoz : nil
        default: return nil
        }
    }
    // MARK: zincir · ruh halkası
    /// Yukarı + saldır (havada yalnız saldır): zincir halkaya dolanır, seni çeker. true = iş görüldü
    func halkaTut() -> Bool {
        guard o.silah == .zincir, o.halkaKare == 0, let b = bolum, let m = harita else { return false }
        let ox = piksel(o.x), oy = piksel(o.y)
        guard let n = b.nesneler.indices.filter({ let q = b.nesneler[$0]; return q.tur == .halka && abs(q.x - ox) < GizliVeri.halkaYan && q.y - oy > GizliVeri.halkaAlt && q.y - oy < GizliVeri.halkaUst }).min(by: { abs(b.nesneler[$0].x - ox) < abs(b.nesneler[$1].x - ox) }) else { return false }
        let q = b.nesneler[n], hy = px(q.y - GizliVeri.elYeri); for y in [-px(7), px(7)] where !m.gorur(o.x + y, o.y + px(30), px(q.x) + y, hy + px(30)) { return false }      // yolu kapalıysa uzanmaz
        izKopar(); o.saldiriN = nil; o.hal = .hava; o.kare = 0; o.havaZincir = 0; o.kayY = 0; o.koseSayac = 0; o.halka = n; o.halkaKare = GizliVeri.halkaKare; o.y += 1; if q.x != ox { o.yon = q.x > ox ? 1 : -1 }
        ses("zincir_cek"); titre(.orta); olcum.kural += 1; efekt("toz_buyuk", o.x, o.y, o.yon, 3); return true
    }
    func halkaAdim() {
        guard o.halkaKare > 0 else { return }
        guard o.hal == .hava, let b = bolum, b.nesneler.indices.contains(o.halka) else { o.halkaKare = 0; return }      // vurulan ya da başka işe geçen bırakır
        let q = b.nesneler[o.halka], dx = px(q.x) - o.x, dy = px(q.y - GizliVeri.elYeri) - o.y, u = max(1, kok(dx * dx + dy * dy)); o.halkaKare -= 1
        if u < GizliVeri.halkaBirak || o.halkaKare == 0 { o.halkaKare = 0; o.vy = GizliVeri.halkaSicra; o.vx = o.gx * 480; o.ciftHak = true; o.atlayis = false; ses("zipla", cesit: 2); efekt("halka", px(q.x), px(q.y), 1, 2); parcaSac(px(q.x), px(q.y), 10, .ruh, 0, guc: 2); return }
        o.vx = dx * GizliVeri.halkaHiz / u; o.vy = dy * GizliVeri.halkaHiz / u + OyuncuVeri.cekim; o.duvarKilit = 2; if kare % 3 == 0 { golge() }
    }
    // MARK: mızrak · derin yuva
    /// Mızrağı yuvaya saplayıp sırık gibi eğer: çok yükseğe atar. true = iş görüldü
    func yuvaZipla() -> Bool {
        guard o.silah == .mizrak, o.yerde, let b = bolum, let q = b.nesneler.first(where: { $0.tur == .yuva && abs($0.x - piksel(o.x)) < GizliVeri.yuvaYan && abs($0.y - piksel(o.y)) < 12 }) else { return false }
        izKopar(); o.saldiriN = nil; o.hal = .hava; o.kare = 0; o.x = px(q.x); o.vx = 0; o.vy = GizliVeri.yuvaSicra; o.y += 1; o.havaZincir = 0; o.kayY = 0; o.koseSayac = 0; o.duvarKilit = 30; o.atlayis = true; olcum.kural += 1
        ses("sirik"); ses("zipla", cesit: 2, perde: 84); efekt("toz_buyuk", o.x, o.y, o.yon, 3); efekt("halka_yer", o.x, o.y, 1, 3); golge(); titre(.guclu); return true
    }
}
