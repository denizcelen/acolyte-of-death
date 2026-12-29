// Dipsiz Kuyu: dalgaları seçer, sayar, arada lütuf sunar. Kilitli alan bütün odadır; harita ve tuzaklar bölüm düzenini kullanır. Sayılar: Veri/KuyuVeri.swift
struct Kuyu {
    enum Faz { case bekle, dovus, temiz, sec, inis }
    struct Dogan { var tur: DusmanTur, huy: SeckinHuy? = nil }
    var derinlik: Int, ilk: Int                   // süren dalga, inişin başladığı dalga
    var lutuflar: [Lutuf] = [], secenek: [Lutuf] = []
    var secim = 0, buyuk = false                  // bekleyen seçim sayısı; bu seçim büyük güçlerden mi
    var faz = Faz.bekle, kare = 0, parca = 0, gecildi = false
    var dalgalar: [[[Dogan]]] = []                // bu katın dalgaları → ardışık parçaları
    var olaylar: [DalgaOlay?] = []                // katın her dalgası için
    var olay: DalgaOlay? { olaylar.indices.contains(dalgaNo) ? olaylar[dalgaNo] : nil }
    var bicilen = 0, kul = 0, sure = 0, yenile = 0, yara = 0, kusursuz = 0, eskiRekor = 0
    var katNo: Int { (derinlik - 1) / KuyuVeri.kat }
    var dalgaNo: Int { (derinlik - 1) % KuyuVeri.kat }
    var bossta: Bool { KuyuVeri.bossMu(derinlik) }
    /// Geçilen en derin dalga
    var gecilen: Int { derinlik - (gecildi ? 0 : 1) }
    /// Derinden başlayana atladığı her kat için iki lütuf
    init(ilk: Int, rekor: Int) { derinlik = ilk; self.ilk = ilk; eskiRekor = rekor; secim = (ilk - 1) / KuyuVeri.kat * 2 }
    func say(_ l: Lutuf) -> Int { lutuflar.reduce(0) { $0 + ($1 == l ? 1 : 0) } }
}

extension Dunya {
    /// Takılı donanım ve kuyuda toplanan lütuflar → sayılar
    func nitKur() {
        nit = Nitelikler(kah); guard let k = kuyu else { return }
        var say = KumeVeri.basla(kah); for l in k.lutuflar { nit.uygula(l); if let q = l.kume { say[q.rawValue] += 1; if say[q.rawValue] > 1 { nit.kumeBuyu(q) } } }
    }
    /// Kümede toplanan güç sayısı (ağaçtan ve tılsımdan gelen bir dahil)
    func kumeSay(_ q: Kume) -> Int { KumeVeri.basla(kah)[q.rawValue] + (kuyu?.lutuflar.reduce(0) { $0 + ($1.kume == q ? 1 : 0) } ?? 0) }
    private func karistir<T>(_ a: [T]) -> [T] { var a = a; for i in stride(from: a.count - 1, to: 0, by: -1) { a.swapAt(i, rast.arasi(0, i)) }; return a }

    // MARK: kat ve dalga
    /// Katı ya da boss çukurunu kurar: dalgalarını seçer, oyuncuyu kuyunun ağzından bırakır
    func kuyuKur(_ b: Bolum) {
        guard let k = kuyu else { return }
        let a = b.arenalar[0].k, ilk = k.katNo * KuyuVeri.kat + 1
        arena = a; arenaNo = 1; b.arenalar[0].durum = 1; b.arenalar[0].boss = false
        let ol: [DalgaOlay?] = (ilk..<ilk + KuyuVeri.kat).map { let n = ($0 - 1) % KuyuVeri.kat; return n == 2 || n == 3 && $0 > 10 && rast.yuzde(35) ? DalgaOlay.allCases[rast.arasi(0, DalgaOlay.allCases.count - 1)] : nil }
        let l = ol.enumerated().map { KuyuVeri.bossMu(ilk + $0.offset) == k.bossta ? kuyuDalga(ilk + $0.offset, $0.element) : [] }
        b.arenalar[0].dalgalar = l.map { $0.flatMap { $0 }.map { ($0.tur, 0, 0) } }      // görseller geçiş karanlığında yüklenir
        kuyu!.dalgalar = l; kuyu!.olaylar = ol; kuyu!.faz = k.gecildi ? .temiz : .bekle; kuyu!.kare = 0; kuyu!.parca = 0      // gecildi: kayıttan, güç seçimine dönülüyor
        // altında platform olmayan, ortaya en yakın yer
        let orta = a.ortaX, bosmu = { (x: Int) -> Bool in stride(from: a.y0, to: a.y1, by: KARO).allSatisfy { y in [-10, 10].allSatisfy { b.harita.altindaki(px(x + $0), px(y), px(2)) != .tek } } }
        o.x = px(stride(from: 0, to: 200, by: 8).flatMap { [orta + $0, orta - $0] }.first(where: bosmu) ?? orta); o.y = px(a.y1 - 56); o.zem = zeminAl(o.x, o.y, px(7), tek: false); o.vy = 0; o.hal = .hava; o.kare = 0; o.yon = 1; o.kilit = 0
        o.guvenX = o.x; o.guvenY = o.zem; o.guvenYon = 1
        kamY = o.zem; kamX = hedefKam(); for _ in 0..<40 { kamAdim() }
        b.adKare = 150; yuzdeKur(b); if k.bossta, !k.gecildi { bossKoy(b, l[k.dalgaNo][0].map(\.tur)) }
    }
    private func yuzdeKur(_ b: Bolum) { let dl = kuyu!.derinlik; b.can = KuyuVeri.can(dl); b.hasar = KuyuVeri.hasar(dl); b.kul = KuyuVeri.kul(dl) }
    /// Bir dalganın düşmanları: bütçe dolana dek paylarına göre seçilir, ekrana sığacak parçalara bölünür
    func kuyuDalga(_ d: Int, _ olay: DalgaOlay? = nil) -> [[Kuyu.Dogan]] {
        let kat = (d - 1) / KuyuVeri.kat, y = kat % KuyuVeri.havuz.count, tur = kat / KuyuVeri.havuz.count
        func biri<T>(_ l: [T]) -> T { l[rast.arasi(0, l.count - 1)] }
        if olay == .duello { return [[Kuyu.Dogan(tur: biri(KuyuVeri.duellocu[y]), huy: biri([.zirhli, .ofkeli, .emen]))]] }
        if olay == .suru { let n = KuyuVeri.suruSayi(d); return stride(from: 0, to: n, by: KuyuVeri.suruParca).map { ($0..<min(n, $0 + KuyuVeri.suruParca)).map { _ in Kuyu.Dogan(tur: biri(KuyuVeri.suru[y])) } } }
        if d % KuyuVeri.kat == 0 { let l = tur == 0 ? KuyuVeri.boss[y] : KuyuVeri.boss.flatMap { $0 }; return [l[rast.arasi(0, l.count - 1)].map { Kuyu.Dogan(tur: $0) }] }
        var havuz = KuyuVeri.havuz[y].filter { $0.1 <= d }
        if tur > 0 { havuz += KuyuVeri.havuz[(y + rast.arasi(1, KuyuVeri.havuz.count - 1)) % KuyuVeri.havuz.count] }
        var kalan = KuyuVeri.butce(d), r: [[Kuyu.Dogan]] = []; let enCok = KuyuVeri.ayniAnda(d)
        while kalan > 0, r.count < 4 {
            var p: [Kuyu.Dogan] = []
            while p.count < enCok, kalan > 0 {
                let uzak = p.filter { DusmanVeri.dizi[$0.tur.rawValue].uzak }.count, agir = p.filter { DusmanVeri.dizi[$0.tur.rawValue].sinif == .agir }.count
                let l = havuz.filter { let v = DusmanVeri.dizi[$0.0.rawValue]; return max(1, v.tehdit) <= kalan && (!v.uzak || uzak < 2 && uzak * 2 <= p.count) && (v.sinif != .agir || agir < 1 + d / 20) }
                guard !l.isEmpty else { break }
                var z = rast.arasi(1, l.reduce(0) { $0 + $1.2 }), t = l[0].0; for q in l { z -= q.2; if z <= 0 { t = q.0; break } }
                p.append(Kuyu.Dogan(tur: t)); kalan -= max(1, DusmanVeri.dizi[t.rawValue].tehdit)
            }
            if p.isEmpty { break }; r.append(p)
        }
        // seçkinler: ağır ve uçan dışında, son parçada
        if d >= KuyuVeri.seckinIlk { for _ in 0..<(d > 20 ? 2 : 1) where rast.yuzde(min(90, KuyuVeri.seckinPay + d * 2)) {
            let n = r.count - 1, l = r[n].indices.filter { let v = DusmanVeri.dizi[r[n][$0].tur.rawValue]; return v.sinif != .agir && v.ucan == 0 && !v.patlar && r[n][$0].huy == nil }
            let h = SeckinHuy.allCases.filter { SeckinHuy.ilk[$0.rawValue] <= d && ($0 != .koruyan || r[n].count > 1 && !r[n].contains { $0.huy != nil }) }      // koruyanın koruyacağı biri olmalı
            if !l.isEmpty { r[n][l[rast.arasi(0, l.count - 1)]].huy = h[rast.arasi(0, h.count - 1)] }
        } }
        return r
    }
    /// Süren parçayı doğurur: oyuncudan ve birbirinden uzağa; okçular platforma da çıkar
    private func kuyuDogur(_ b: Bolum) {
        let k = kuyu!, a = arena!; yuzdeKur(b); if k.bossta { bossUyandir(b); return }
        var dolu: [Int] = []
        for q in k.dalgalar[k.dalgaNo][k.parca] {
            var x = 0; for deneme in 0..<14 { x = rast.arasi(a.x0 + 36, a.x1 - 36); if abs(x - piksel(o.x)) > 96 - deneme * 3, dolu.allSatisfy({ abs($0 - x) > 34 - deneme * 2 }) { break } }
            dolu.append(x); var y = a.y0
            if DusmanVeri.dizi[q.tur.rawValue].uzak, rast.yuzde(55), let h = harita, let r = stride(from: a.y0 + 5 * KARO, to: a.y0 + KARO, by: -KARO).first(where: { h.altindaki(px(x), px($0), px(2)) == .tek }) { y = r }
            let i = dusmanEkle(q.tur, x, y: y, dogus: true, huy: q.huy); d[i].alan = 1
            if let z = k.olay, z != .karanlik { let c = d[i].enCok * (z == .suru ? KuyuVeri.suruCan : KuyuVeri.duelloCan) / 100; d[i].can = c; d[i].enCok = c; d[i].gecikenCan = c }
            efekt("toz_buyuk", d[i].x, d[i].zem, 1, 4)
        }
        ses("dogus")
    }
    /// Boss çukurda bekler; canı derinliğe göre biçilir, ikizler bölüşür
    private func bossKoy(_ b: Bolum, _ l: [DusmanTur]) {
        let a = arena!, top = l.reduce(0) { $0 + DusmanVeri.dizi[$1.rawValue].canHV }
        for (n, t) in l.enumerated() {
            let i = dusmanEkle(t, a.x1 - 90 - n * 80, y: a.y0, uyku: true), c = KuyuVeri.bossCan * HareketVeri.HV * b.can / 100 * (t == .kral ? 130 : 100 + 20 * (l.count - 1)) / 100 * DusmanVeri.dizi[t.rawValue].canHV / top
            d[i].can = c; d[i].enCok = c; d[i].gecikenCan = c; d[i].alan = 1; d[i].yon = -1
        }
        b.bossAd = l.count > 1 ? "ÖRS KARDEŞLER" : DusmanVeri.dizi[l[0].rawValue].ad
    }
    private func bossUyandir(_ b: Bolum) {
        for i in d.indices where d[i].v.boss && d[i].canli { d[i].uyku = false; d[i].bekleme = 30; d[i].yon = o.x >= d[i].x ? 1 : -1; gec(i, .kukre); d[i].kare = -20 }
        b.arenalar[0].boss = true; b.bossKare = 170; ses("arena_kapan"); titre(.orta)
    }
    /// Yakınında ayakta bir koruyan varken düşman daha az hasar alır
    func koruyan(_ q: Dusman) -> Dusman? { q.huy == .koruyan ? nil : d.first { $0.huy == .koruyan && $0.canli && abs($0.x - q.x) < px(SeckinHuy.korumaUzak) && abs($0.y - q.y) < px(100) } }
    /// Ruh emen isabet edince iyileşir, bir parça Ruh'unu alır
    func ruhEm(_ i: Int) {
        guard d[i].huy == .emen, d[i].canli else { return }
        d[i].can = min(d[i].enCok, d[i].can + d[i].enCok * SeckinHuy.emme / 100); d[i].gecikenCan = max(d[i].gecikenCan, d[i].can); o.ruh = max(0, o.ruh - SeckinHuy.emilenRuh)
        efekt("halka", d[i].x, d[i].y + px(24), 1, 4); parcaSac(o.x, o.y + px(26), 14, .ruh, d[i].x > o.x ? 1 : -1, guc: 4, yukari: 1); ses("iyiles", siddet: 60, x: d[i].x)
    }
    func kuyuAdim(_ b: Bolum) {
        kuyu!.kare += 1; kuyu!.sure += 1; let k = kuyu!; karartma += (max(k.olay == .karanlik && !k.gecildi ? KuyuVeri.karanlik : 0, bs.map { $0.bitti > 0 ? 0 : $0.karanlik } ?? 0) - karartma).signum()
        switch k.faz {
        case .bekle:
            if k.kare == 6, k.secim == 0, let z = k.olay { b.bildirimler = [Bildirim(ad: DalgaOlay.adlar[z.rawValue], alt: DalgaOlay.sozler[z.rawValue], ikon: "")]; ses("uyandi") }
            guard o.yerde, k.kare >= KuyuVeri.bekle else { return }
            if k.secim > 0 { lutufSun(); return }
            kuyu!.faz = .dovus; kuyu!.kare = 0; kuyu!.parca = 0; kuyu!.yara = olcum.alinan; kuyuDogur(b); kuyuDurak = true
        case .dovus:
            let canli = d.reduce(0) { $0 + ($1.hal != .olu && $1.alan == 1 ? 1 : 0) }, p = k.dalgalar[k.dalgaNo]
            if k.bossta {
                guard k.kare > 40, !d.contains(where: { $0.v.boss && $0.hal != .olu }) else { return }
                for i in d.indices where d[i].canli && d[i].alan == 1 { oldur(i, 1, .ucuncu, firlat: 400) }      // çağırdıkları da dağılır
                if !d.contains(where: { $0.v.boss && $0.kare < 110 }) { dalgaBitti(b) }
            } else if k.parca + 1 < p.count { if canli <= (p[k.parca].count > 2 ? 1 : 0), k.kare > 40 { kuyu!.parca += 1; kuyu!.kare = 0; imz.yeni = nil; kuyuDogur(b) } }
            else if canli == 0, k.kare > 40 { dalgaBitti(b) }
        case .temiz: if k.kare >= KuyuVeri.temiz { lutufSun() }
        case .sec: break
        case .inis: if k.kare == 1 { ses("duvar"); sars(4, 0, -1); titre(.guclu); efekt("toz_buyuk", o.x, o.zem, 1, 5) }; if k.kare == KuyuVeri.inis { istek = .kuyuKat }
        }
    }
    private func dalgaBitti(_ b: Bolum) {
        let k = kuyu!, dl = k.derinlik; kuyu!.faz = .temiz; kuyu!.kare = 0; kuyu!.secim = 1; kuyu!.buyuk = k.bossta || k.olay == .duello; kuyu!.gecildi = true; if k.olay == .karanlik { o.iksir = min(9, o.iksir + 1) }
        ses(k.bossta ? "boss_bitti" : "arena_ac"); titre(.cift); efekt("halka", o.x, o.y + px(24), 1, 5)
        b.bildirimler = []      // akış hızlı: yalnız bu dalganın sözü görünür
        if k.bossta { b.arenalar[0].boss = false; iyiles(nit.can * KuyuVeri.bossNefes / 100); o.iksir = min(9, o.iksir + 1) } else { iyiles(nit.can * KuyuVeri.nefes / 100) }
        var kul = 5 * KuyuVeri.butce(dl) * KuyuVeri.kul(dl) / 100 * (k.olay == .suru ? 2 : 1)
        if olcum.alinan == k.yara { kul *= 2; kuyu!.kusursuz += 1; ruhEkle(100); b.bildirimler.append(Bildirim(ad: "KUSURSUZ DALGA", alt: "Yara almadın: bir Ruh, çift kül.", ikon: "")) }
        kulSac(o.x, o.y + px(30), kul * nit.kul / 100)
        if dl > kah.kuyuRekor { kah.kuyuRekor = dl; kahDegisti = true; if k.eskiRekor > 0, dl == k.eskiRekor + 1 { b.bildirimler.insert(Bildirim(ad: "YENİ REKOR", alt: "Derinlik \(dl)", ikon: "", buyuk: true), at: 0); ses("odul_buyuk") } }
        kuyuDurak = true
        for (e, s) in KuyuVeri.esik where e > kah.kuyuEsik && dl >= e { kah.kuyuEsik = e; for q in s.split(separator: " ") { odulVer(String(q)) } }
    }

    // MARK: lütuf
    /// Üç seçenek: yoldan bir davranış, bir tılsım ya da öz, bir güç ya da silah. Boss'tan sonra büyük güçler. Başlanmış küme öne geçer: ikinci güç birincisini büyütür
    func lutufSecenek(buyuk: Bool) -> [Lutuf] {
        guard let k = kuyu else { return [] }
        let say = Kume.allCases.map(kumeSay)
        func sec(_ l: [Lutuf]) -> [Lutuf] { var a = karistir(l); if rast.yuzde(KumeVeri.cekim), let i = a.firstIndex(where: { $0.kume.map { say[$0.rawValue] > 0 } ?? false }) { a.swapAt(0, i) }; return a }
        let yol = sec(DavranisEtki.allCases.filter { !nit.etki.contains($0) && AgacVeri.davranis[$0]!.buyuk == buyuk }.map(Lutuf.yol))
        let tilsim = sec(TilsimAd.allCases.filter { !nit.tilsim.contains($0) }.map(Lutuf.tilsim)), oz = karistir(Oz.allCases.filter { nit.oz[o.silah.rawValue] != $0 }.map(Lutuf.oz)), silah = karistir(SilahAd.allCases.filter { !o.silahlar.contains($0) }.map(Lutuf.silah))
        let guc = sec(Lutuf.Guc.allCases.filter { k.say(.sayi($0)) < Lutuf.gucler[$0.rawValue].enCok && ($0 != .nefes || o.can * 100 < nit.can * 70) && ($0 != .sise || o.iksir < 5) }.map(Lutuf.sayi))
        if buyuk { return Array((yol + guc + tilsim + oz).prefix(3)) }      // özler hiç tükenmez
        var r: [Lutuf] = []; for l in [yol.first ?? guc.last, rast.yuzde(28) ? oz.first : tilsim.first ?? oz.first, rast.yuzde(24) ? silah.first : guc.first] { if let l, !r.contains(l) { r.append(l) } }
        if o.can * 100 < nit.can * 40, !r.contains(.sayi(.nefes)), rast.yuzde(65) { r[r.count - 1] = .sayi(.nefes) }
        for l in guc + tilsim + oz where r.count < 3 && !r.contains(l) { r.append(l) }
        return karistir(r)
    }
    func lutufSun() { kuyu!.faz = .sec; if kuyu!.secenek.isEmpty { kuyu!.secenek = lutufSecenek(buyuk: kuyu!.buyuk) }; istek = .lutuf; kuyuDurak = true }
    /// Kül verip üç seçeneği değiştir
    func lutufYenile() {
        guard let k = kuyu, k.faz == .sec else { return }; let b = KuyuVeri.yenileBedel(k.yenile, k.derinlik); guard kah.kul >= b else { return }
        kah.kul -= b; kahDegisti = true; kuyu!.yenile += 1; kuyu!.secenek = lutufSecenek(buyuk: k.buyuk)
    }
    func lutufAl(_ i: Int) {
        guard let k = kuyu, k.faz == .sec, k.secenek.indices.contains(i) else { return }
        let l = k.secenek[i], can = nit.can, hak = nit.kacinHak; kuyu!.secim -= 1; kuyu!.secenek = []; if !l.anlik { kuyu!.lutuflar.append(l) }; nitKur()
        if nit.can > can { o.can += nit.can - can } else { o.can = min(o.can, nit.can) }; if nit.kacinHak > hak { o.hak += nit.kacinHak - hak }
        switch l {
        case .sayi(.nefes): iyiles(nit.can / 2)
        case .sayi(.sise): o.iksir = min(9, o.iksir + 2)
        case .silah(let s): if o.silahlar.count < 2 { o.silahlar.append(s) } else { o.silahlar[1 - o.elde] = s }
        default: break
        }
        o.gecikenCan = max(o.gecikenCan, o.can); efekt("halka", o.x, o.y + px(24), 1, 4); parcaSac(o.x, o.y + px(24), 18, .ruh, 0, guc: 2, yukari: 3)
        if kuyu!.secim > 0 { lutufSun(); return }
        kuyu!.kare = 0; kuyu!.buyuk = false
        if k.gecildi { if k.dalgaNo >= KuyuVeri.kat - 2 { kuyu!.faz = .inis } else { kuyu!.derinlik += 1; kuyu!.gecildi = false; kuyu!.faz = .bekle } } else { kuyu!.faz = .bekle }
    }
}
