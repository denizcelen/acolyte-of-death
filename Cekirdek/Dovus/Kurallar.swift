// Silahların kuralları: her silahın tek fikri ve silah ağacının davranışı. Sayılar ve metin: Veri/KuralVeri.swift
/// Fenerin hayaleti: çırağın gölgesi, tırpanla vurur. Emir gelince hedefe kayar, vurunca olduğu yerde kalır.
struct Hayalet {
    var x: Int, y: Int, yon = 1
    var ad: HareketAd? = nil, kare = 0, hedef = 0, hx = 0, hy = 0, crit = false     // ad: süren vuruş
    var kuyruk: HareketAd? = nil, zincir = 0, zincirSayac = 0, vurulan: [Int] = [], no = 0, vurus = 0, yolda = false
}
extension Dunya {
    /// Eldeki (ya da verilen) silahın ağaç hâli
    func hal(_ s: SilahAd? = nil) -> SilahHal { nit.hal[(s ?? o.silah).rawValue] }
    func bicim(_ s: SilahAd? = nil) -> Bicim? { let s = s ?? o.silah, b = nit.hal[s.rawValue].bicim; return b < 0 ? nil : KuralVeri.hepsi[s.rawValue].bicim[b] }
    /// Biçim seçili mi: 0 A, 1 B
    func bicimi(_ s: SilahAd, _ n: Int) -> Bool { nit.hal[s.rawValue].bicim == n }
    func geli(_ s: SilahAd, _ n: Int) -> Bool { nit.hal[s.rawValue].gel == n }
    func isi(_ s: SilahAd, _ ad: HareketAd) -> Is? { ad.yetenek ? KuralVeri.hepsi[s.rawValue].isler[ad == .yet1 ? 0 : 1] : nil }
    /// Hareketin kare hızı (yüzde): biçim, mızrağın hızı, sıcak yumruk
    var hareketHiz: Int {
        if o.ad == .infaz || o.ad == .hasat { return 100 }
        var y = o.ad.yetenek ? 100 : bicim()?.hiz ?? 100
        if o.silah == .mizrak { y += o.uc * KuralVeri.ucHiz } else if o.silah == .yumruk, o.nabiz > 0, !o.ad.yetenek { y += 12 }
        return y
    }
    /// Ekrandaki canlı düşmanlar (iz, dikiş ve ok sökümü bunlara işler)
    func uzaktakiler(_ f: (Dusman) -> Int) -> [(Int, Int)] { d.indices.compactMap { i in let n = f(d[i]); return n > 0 && d[i].canli && !d[i].gizli && abs(d[i].x - o.x) < px(KuralVeri.menzil) && abs(d[i].y - o.y) < px(170) ? (i, n) : nil } }

    // MARK: Ruh iadesi
    /// Yetenek doğru işarete kullanıldı: harcadığının yarısı döner. ◯ bozan yetenekle; ✖ ve ⛓ kurtaran yetenekle
    func iadeEt(_ x: Int, _ y: Int) {
        guard o.odenen > 0 else { return }
        let g = o.odenen * KuralVeri.iade / 100; o.odenen = 0; ruhEkle(g); olcum.iade += 1; ahenkEkle(30)
        sayiEkle(g / 10, x, y, crit: false, "DOĞRU İŞARET"); ses("ruh", perde: 120); efekt("halka", o.x, o.y + px(24), 1, 2); parcaSac(o.x, o.y + px(24), 10, .ruh, 0, yavas: true)
    }
    /// Kurtaran yetenek basılırken üstüne kaçılacak bir vuruş geliyor mu
    func kacilacakVar(_ isaretler: [Isaret]) -> Bool {
        d.contains { $0.canli && !$0.gizli && $0.hal == .saldiri && isaretler.contains($0.s.isaretAl($0.kare)) && $0.temasaKalan >= 0 && $0.temasaKalan <= 30 && abs($0.x - o.x) < px(max(70, $0.s.menzil.upperBound + 30)) && abs($0.y - o.y) < px(90) }
            || mermiler.contains { !$0.bizim && isaretler.contains($0.v.isaret) && abs($0.x - o.x) < px(80) && abs($0.y - o.y) < px(90) && $0.bekle < 24 }
    }

    // MARK: vuruş kancaları (Vurus.swift çağırır)
    /// Kuralın hasar ve denge yüzdesi
    func kuralYuzde(_ k: Kaynak) -> (Int, Int) {
        guard k.ad != .infaz, !k.alan else { return (100, 100) }
        var h = 100, z = 100; let b = bicim(k.silah); if let b, k.ad != .hasat { h = b.hasar; z = b.denge }
        switch k.silah {
        case .tokmak where k.ad == .agir && k.dogrudan: h = h * KuralVeri.kurHasar[o.kurulus] / 100; z = z * [100, 110, 125, 145][o.kurulus] / 100
        case .yumruk where k.dogrudan && !k.ad.yetenek && k.ad != .hasat: h = h * (o.nabiz > 0 ? KuralVeri.sicak : KuralVeri.soguk) / 100
        case .can where k.dogrudan && !k.ad.yetenek && k.ad != .hasat: h = h * (o.tempoVurus ? KuralVeri.tempoda : KuralVeri.tempoDisi) / 100
        case .fener where hal(.fener).guclu && !k.dogrudan: h = h * 120 / 100
        default: break
        }
        return (h, z)
    }
    /// Vuruş değdi (düşman ayakta): iz, dikiş, ok. true = kural düşmanı devraldı, olağan tepki işlemez
    func kuralVurdu(_ i: Int, _ k: Kaynak, arkadan: Bool) -> Bool {
        guard !k.alan, d[i].canli else { return false }
        switch k.silah {
        case .tirpan:
            if k.ad == .hafif3 && k.dogrudan && o.parlakVurus && !bicimi(.tirpan, 0) || k.ad == .yet1 { izEkle(i, k.ad == .yet1 ? 1 : (hal(.tirpan).guclu ? 2 : 1)) }
            else if k.ad == .hafif2 && k.dogrudan && bicimi(.tirpan, 1) { izEkle(i, 1) }
            else if k.ad == .yet2, k.donus, d[i].iz > 0 { izTopla(i); return true }
        case .hancer:
            let yet = k.ad == .yet1; guard k.dogrudan || k.ad == .hasat, yet || arkadan || bicimi(.hancer, 0) || k.ad == .hasat && hal(.hancer).usta else { return false }
            let once = d[i].dikis; d[i].dikis = min(hal(.hancer).guclu ? 12 : KuralVeri.dikisEnCok, once + (yet && geli(.hancer, 0) ? 2 : 1)); d[i].dikisSayac = KuralVeri.dikisSure
            if d[i].dikis > once { ses("dikis", cesit: 3, perde: 90 + 6 * d[i].dikis, siddet: 60, x: d[i].x); parcaSac(d[i].x, d[i].y + px(26), 2, .ruh, k.yon) }
        case .yay where k.ok > 0:
            d[i].ok = min(hal(.yay).guclu ? 12 : KuralVeri.okEnCok, d[i].ok + k.ok * (bicimi(.yay, 0) ? 2 : 1)); ses("ok_saplan", siddet: 45, x: d[i].x)
        case .yumruk: if k.ad == .yet1, geli(.yumruk, 0) { nabizVer(18) }; if k.ad == .yet2 { d[i].carpHasar = 28; d[i].carpPatlar = geli(.yumruk, 1) }
        case .tabut: if k.ad == .yet1, geli(.tabut, 0) { d[i].denge += 24; d[i].dengeSayac = 0 }
        case .testere: if k.ad == .yet1, geli(.testere, 0) { o.isi = min(KuralVeri.isiDolu - 1, o.isi + 60) }
        default: break
        }
        return false
    }
    /// Hareketin temas karesi: silahın kuralı burada işler
    func kuralTemas(_ h: Hareket) {
        switch o.silah {
        case .tirpan:
            if o.parlakVurus, bicimi(.tirpan, 0) { for i in d.indices where d[i].canli && !d[i].gizli && abs(d[i].x - o.x) < px(96) && abs(d[i].y - o.y) < px(60) { izEkle(i, hal(.tirpan).guclu ? 2 : 1) } }
            if o.ad == .agir || o.ad == .agir2 { izBic() }
        case .hancer: if o.ad == .agir || o.ad == .agir2, bicimi(.hancer, 1) { dikisSok() }
        case .zincir: if o.bagYon != 0 { bagAt() }
        case .can:
            if o.ad == .yet1 { if geli(.can, 0) { dalgaYay(n: 3, yanlar: [1, -1]) } }
            else if o.ad == .yet2 { o.agit = geli(.can, 1) ? 8 : 5; efekt("halka", o.x, o.y + px(30), 1, 4); ses("can_vur", perde: 70) }
            else if o.tempoVurus, !o.son { dalgaYay(n: min(4, o.dizi), yanlar: bicimi(.can, 1) ? [1, -1] : [1]) }
        case .tabut:
            if o.salinan > 0 { salVurusu() }
            if o.ad == .yet2 { ses("tabut_kapan"); if geli(.tabut, 1) { iyiles(12) } }
        case .fener:
            if h.emir { hayaletEmir(o.ad == .agir || o.ad == .agir2 ? .agir : .hafif) } else if o.ad == .yet1 { yerDegis() }
            else if o.ad == .yet2, geli(.fener, 1), let g = hayalet { patlamaEkle(g.x, g.y + px(24), 66, 22, gecikme: 5, ruh: true, denge: 40) }
        case .testere: if o.ad == .yet2 { sogut() }
        default: break
        }
        if o.ad == .hasat { ustaHasat(o.silah) }
    }
    /// Etkin süre bitti
    func kuralSon() {
        if o.ad == .hasat { ustaBitti(o.silah) }
        if o.silah == .mizrak, o.ad == .yet1, geli(.mizrak, 0) { for n in 1...2 { patlamaEkle(o.basX + (o.x - o.basX) * n / 3, o.y + px(24), 46, 18, gecikme: 6 + n * 7, ruh: true, denge: 22) } }      // çatal yıldırım
        if o.silah == .zincir, o.ad == .yet1, geli(.zincir, 0) { disaSavur(120) }
    }
    /// Çevredekiler dışa uçar ve birbirine çarpar
    func disaSavur(_ uzak: Int) {
        let l = d.indices.filter { d[$0].canli && !d[$0].gizli && abs(d[$0].x - o.x) < px(uzak) && abs(d[$0].y - o.y) < px(80) }
        for i in l { savur(i, d[i].x >= o.x ? 1 : -1, KuralVeri.bagHasar) }; if !l.isEmpty { ses("zincir_savur"); titre(.guclu) }
    }

    // MARK: tırpan · iz
    func izEkle(_ i: Int, _ n: Int) {
        d[i].iz = min(KuralVeri.izEnCok, d[i].iz + n); d[i].izSayac = KuralVeri.izSure; ses("iz_kal", perde: 92 + 8 * d[i].iz, siddet: 80, x: d[i].x); efekt("parilti", d[i].x, d[i].y + px(d[i].v.govde.y1 * 6 / 10), 1, 1)
    }
    /// Ağır vuruş: ekrandaki bütün izler aynı karede açılır
    func izBic() {
        let l = uzaktakiler { $0.iz }; guard !l.isEmpty else { return }
        for (i, n) in l { d[i].iz = 0; let y = d[i].x >= o.x ? 1 : -1; efekt("iz_hafif\(n > 2 ? 3 : 1)", d[i].x - y * px(28), d[i].y, y, 2); alanVurusu(i, hasar: KuralVeri.izHasar * n, denge: KuralVeri.izDenge * n, sinif: n > 2 ? .agir : .ucuncu, yone: y, etiket: "BİÇİLDİ", silah: .tirpan) }
        ses("iz_bic"); sars(3, o.yon, 0); titre(.guclu); olcum.kural += 1
    }
    /// Dönen çark izi alır: iz hasarı, düşman sana doğru çekilir
    func izTopla(_ i: Int) {
        let n = d[i].iz; d[i].iz = 0; olcum.kural += 1; let y = o.x >= d[i].x ? 1 : -1
        if geli(.tirpan, 1) { ruhEkle(50 * n) } else { ruhEkle(10 * n) }
        ses("iz_bic", siddet: 70, x: d[i].x); parcaSac(d[i].x, d[i].y + px(26), 6 + 3 * n, .ruh, y); alanVurusu(i, hasar: KuralVeri.izHasar * n * 8 / 10, denge: KuralVeri.izDenge * n, sinif: .ucuncu, yone: y, etiket: "TOPLANDI", silah: .tirpan)
        if d[i].canli, !d[i].v.boss, d[i].v.sinif != .agir, d[i].hal != .sersem, d[i].tur != .kukla { d[i].sersemSure = 24; d[i].cekKare = 9; d[i].vx = sinirla((o.x - y * px(38) - d[i].x) / 9, -2400, 2400); d[i].hal = .vuruldu; d[i].kare = 0 }
    }

    // MARK: hançer · dikiş
    func dikisSok() {
        let l = uzaktakiler { $0.dikis }; guard !l.isEmpty else { return }
        let g = hal(.hancer).guclu ? 140 : 100; olcum.kural += 1
        for (i, n) in l { d[i].dikis = 0; let y = d[i].x >= o.x ? 1 : -1; parcaSac(d[i].x, d[i].y + px(26), 4 + n * 2, .ruh, y, guc: 2); alanVurusu(i, hasar: KuralVeri.dikisHasar * n * g / 100, denge: KuralVeri.dikisDenge * n, sinif: n > 4 ? .agir : .ucuncu, yone: y, etiket: "SÖKÜLDÜ", silah: .hancer) }
        ses("dikis_sok"); titre(.guclu); sars(2, o.yon, 0)
    }

    // MARK: tokmak · kuruluş
    /// Basılı tutarken üç tık. true = hareket bekler
    func kurAdim() -> Bool {
        let t = o.agirSayac, pen = kurPencere
        if let n = KuralVeri.kurTik.firstIndex(of: t) {
            o.kurTik = n + 1; ses("kur_tik", perde: 88 + 16 * n); titre(n == 2 ? .orta : .hafif); efekt("parilti", o.x - o.yon * px(20), o.y + px(26 + 6 * n), o.yon, 2); if n == 2 { sars(1, 0, -1) }
        }
        return t <= KuralVeri.kurTik[2] + pen      // son tık kaçtı: kendiliğinden, sıradan iner
    }
    var kurPencere: Int { (hal(.tokmak).guclu ? KuralVeri.kurPencere + 4 : KuralVeri.kurPencere) * max(100, bicim(.tokmak)?.hiz ?? 100) / 100 }
    /// Şu an bırakılırsa tutar mı (gösterge ve bot buna bakar); 0 = hayır
    var kurAcik: Int { let t = o.agirSayac, p = kurPencere; for (n, k) in KuralVeri.kurTik.enumerated() where t >= k && t <= k + p { return n + 1 }; return 0 }
    func kurBirak() {
        let n = kurAcik; o.kurulus = n; o.kurTik = 0; guard n > 0 else { return }
        o.yut = true; olcum.kural += 1; ses("kur_tam", perde: 92 + 8 * n); titre(.guclu); o.parla = 2; efekt("halka", o.x, o.y + px(24), 1, 2); parcaSac(o.x, o.y + px(6), 8, .tas, 0, guc: 2, yukari: 2)
    }

    // MARK: mızrak · uçta kal
    func ucDegdi() { o.uc = min(KuralVeri.ucEnCok + (hal(.mizrak).guclu ? 2 : 0), o.uc + 1); o.ucSayac = max(o.ucSayac, KuralVeri.ucSure); if o.uc == 3 { olcum.kural += 1 }; ses("uc_hiz", perde: 86 + 7 * o.uc, siddet: 55) }
    /// Sırıkla atlama: düşmana doğru zıplarsan üstünden aşıp arkasına inersin
    func sirikla() -> Bool {
        guard o.silah == .mizrak, o.yerde, o.gx != 0, let q = d.filter({ $0.canli && !$0.gizli && !$0.uyku && $0.v.ucan == 0 && ($0.x - o.x) * o.gx > 0 && abs($0.x - o.x) < px(88) && abs($0.y - o.y) < px(24) }).min(by: { abs($0.x - o.x) < abs($1.x - o.x) }) else { return false }
        let en = q.v.govde.x1 + 34, hx = q.x + o.gx * px(en); if let m = harita, m.carpar(hx, max(o.y, q.y) + px(2), px(7), px(40)) || m.zemin(hx, o.y + px(8), px(5)) < o.y - px(40) { return false }      // arkası duvar ya da uçurumsa düz zıplar
        if hx < px(solSinir + 14) || hx > px(sagSinir - 14) { return false }
        izKopar(); o.saldiriN = nil; o.hal = .hava; o.kare = 0; o.vy = max(1560, 1250 + (q.v.govde.y1 - 44) * 16); o.y += 1; o.havaZincir = 0; o.kayY = 0; o.koseSayac = 0
        let t = 2 * o.vy / OyuncuVeri.cekim; o.vx = (hx - o.x) / max(12, t); o.yon = o.gx; o.duvarKilit = t - 2; o.atlayis = true; olcum.kural += 1
        ses("sirik"); ses("zipla", cesit: 2); efekt("toz_buyuk", o.x, o.y, o.yon, 3); golge(); titre(.orta); return true
    }

    // MARK: zincir · bağ
    func bagla(kanca i: Int) {
        let no = d[i].no, cok = geli(.zincir, 1) && o.ad == .yet2 || o.ad == .hasat ? 3 : 1
        if !o.baglar.contains(no) { if cok == 1 || o.bagSayac == 0 { o.baglar = [] }; if o.baglar.count < cok { o.baglar.append(no) } }
        o.bagSayac = KuralVeri.bagSure * (hal(.zincir).guclu ? 150 : 100) / 100
        ses("bag", x: d[i].x)
    }
    var bagliler: [Int] { o.baglar.compactMap { n in d.firstIndex { $0.no == n && $0.canli } } }
    /// Yön + saldır: hafifi savurur, ağıra kendini çeker. true = iş görüldü
    func bagSavur() -> Bool {
        guard o.silah == .zincir, o.gx != 0, o.bagSayac > 0 else { return false }
        let l = bagliler; guard let i = l.first else { return false }
        o.saldiriN = nil
        if d[i].v.boss || d[i].v.sinif == .agir {
            let y = d[i].x >= o.x ? 1 : -1; guard y == o.gx else { return false }
            hareketBasla(o.yerde ? .gecis : .hava1); o.yon = y; o.cekKare = 10; o.cekHiz = sinirla((d[i].x - y * px(d[i].v.govde.x1 + 34) - o.x) / 10, -3000, 3000); o.crit = true; if !o.yerde || d[i].y > o.y + px(20) { o.vy = sinirla((d[i].y - o.y) / 10 + 400, 0, 1700); if o.vy > 0 { o.y = max(o.y, o.zem + 1) } }
            o.baglar = []; o.bagSayac = 0; ses("zincir_cek"); olcum.kural += 1; return true
        }
        hareketBasla(o.yerde ? .agir2 : .hava2); o.yon = o.gx; o.vurulanlar = l.map { d[$0].no }; o.bagYon = o.gx; return true
    }
    /// Savuruş anı: bağlılar o yöne uçar, çarptığını da yıkar
    func bagAt() {
        let y = o.bagYon; o.bagYon = 0; let g = hal(.zincir).guclu ? 150 : 100
        for i in bagliler { savur(i, y, KuralVeri.bagHasar * g / 100) }
        o.baglar = []; o.bagSayac = 0; ses("zincir_savur"); titre(.guclu); sars(2, y, 0); olcum.kural += 1
    }
    func savur(_ i: Int, _ y: Int, _ hasar: Int, patlar: Bool = false) {
        guard d[i].canli, !d[i].gizli, !d[i].v.boss, d[i].v.sinif != .agir, d[i].hal != .sersem else { return }
        alanVurusu(i, hasar: 8, denge: 12, sinif: .ucuncu, yone: y); guard d[i].canli, d[i].hal != .sersem, d[i].tur != .kukla else { return }
        d[i].y = max(d[i].y, d[i].zem + 1); d[i].vx = y * 2700; d[i].vy = 520; d[i].havaVurus = 0; d[i].carpan = 46; d[i].carpHasar = hasar; d[i].carpPatlar = patlar; gec(i, .havada)
    }

    // MARK: yumruk · nabız
    func nabizVer(_ v: Int) { guard o.silahlar.contains(.yumruk) else { return }; let once = o.nabiz; o.nabiz = min(KuralVeri.nabizEnCok * (hal(.yumruk).guclu ? 135 : 100) / 100, o.nabiz + v); if once == 0 { ses("nabiz"); efekt("halka", o.x, o.y + px(26), 1, 2) } }

    // MARK: yay · saplanan ok
    func okPatlat() {
        let l = uzaktakiler { $0.ok }; guard !l.isEmpty else { return }
        let g = hal(.yay).guclu ? 130 : 100; olcum.kural += 1
        for (j, (i, n)) in l.enumerated() { d[i].ok = 0; patlamaEkle(d[i].x, d[i].y + px(d[i].v.govde.y1 / 2), 40 + 2 * n, KuralVeri.okHasar * n * g / 100, gecikme: 2 + j * 4, ruh: true, denge: KuralVeri.okDenge * n) }
        ses("ok_patla")
    }

    // MARK: çan · ritim
    /// Vuruş tempoda mıydı: tutarsa dizi uzar, dördüncüden sonra hepsi crit
    func tempoSay(_ tuttu: Bool) { o.tempoVurus = tuttu; if tuttu { o.dizi += 1; o.diziSayac = 4; if o.dizi >= 4 { o.crit = true } } else { o.dizi = 0 } }
    var tempoBoy: Int { let b = hal(.can).bicim; return KuralVeri.tempo[b < 0 ? 0 : b + 1] }
    var tempoPencere: Int { KuralVeri.tempoPencere + (hal(.can).guclu ? 2 : 0) + (tempoBoy > 40 ? 1 : 0) }
    /// En yakın vuruma uzaklık (kare)
    var tempoFark: Int { min(o.ritim, tempoBoy - o.ritim) }
    var dovuste: Bool { d.contains { $0.canli && !$0.uyku && !$0.gizli && abs($0.x - o.x) < px(280) && abs($0.y - o.y) < px(120) } }
    func ritimAdim() {
        o.ritim = (o.ritim + 1) % tempoBoy
        if o.ustaKare > 0 { o.ustaKare -= 1 }
        guard o.ritim == 0 else { return }
        if o.diziSayac > 0 { o.diziSayac -= 1; if o.diziSayac == 0 { o.dizi = 0 } }
        if dovuste { ses("tempo", perde: 100 + 7 * min(5, o.dizi), siddet: 70); titre(.hafif) }
        guard o.agit > 0 else { return }
        o.agit -= 1; efekt("halka_yer", o.x, o.y, 1, 4); efekt("halka", o.x, o.y + px(28), 1, 4); ses("can_vur", perde: 76)
        for i in d.indices where d[i].canli && !d[i].gizli && abs(d[i].x - o.x) < px(150) && abs(d[i].y - o.y) < px(80) {
            if d[i].v.boss || d[i].v.sinif == .agir { d[i].denge += d[i].hal == .sersem ? 0 : 12; d[i].dengeSayac = 0; d[i].irkil = 8; d[i].gorunCubuk = 200; if d[i].denge >= d[i].v.dengeEnCok, d[i].hal != .sersem { dengeKir(i, d[i].x >= o.x ? 1 : -1) } }
            else if ![.sersem, .havada, .yerde, .olu, .kukre].contains(d[i].hal) { d[i].sersemSure = 24; d[i].poz = .asagi; d[i].vx = 0; gec(i, .vuruldu) }
        }
    }
    /// Tempodaki vuruşun dalgası
    func dalgaYay(n: Int, yanlar: [Int]) {
        let g = bicimi(.can, 0) ? 200 : 100
        for y in yanlar { sonNo += 1; var m = Mermi(tur: .cinlama, x: o.x + y * o.yon * px(34), y: o.y + px(26), vx: y * o.yon * 1500, vy: 0, yon: y * o.yon, hasar: KuralVeri.dalgaHasar * (100 + 20 * n) / 100, bizim: true, omur: 20 + 3 * n, sahip: 0); m.no = -1_000_000 - sonNo; m.ad = .gecis; m.silah = .can; m.yuzde = g; m.alan = true; mermiler.append(m) }
        ses("can_vur", perde: 92 + 6 * n); efekt("halka", o.x + o.yon * px(34), o.y + px(26), 1, 2); olcum.kural += n == 3 ? 1 : 0
    }

    // MARK: tabut · saklama
    var depo: Int { (KuralVeri.depo + (bicimi(.tabut, 0) ? 40 : (bicimi(.tabut, 1) ? -18 : 0))) * (hal(.tabut).guclu ? 150 : 100) / 100 }
    /// Siperde yenen hasar cana değil tabuta gider. true = tabut dayandı
    func sakla(_ h: Int) -> Bool {
        o.sakli += h; ses("tabut_al", perde: 80 + 40 * min(depo, o.sakli) / depo)
        if o.sakli <= depo { return true }
        o.sakli = 0; o.siperDenge = 0; ses("tabut_kir"); parcaSac(o.x + o.yon * px(12), o.y + px(24), 18, .ahsap, o.yon, guc: 3); return false
    }
    func tabutSal() {
        let s = o.sakli, dolu = s * 100 >= depo * 70; o.sakli = 0; o.saldiriN = nil; hareketBasla(.agir2); o.salinan = s; o.crit = dolu; ses("tabut_ac")
    }
    /// Salınan hasar önüne boşalır
    func salVurusu() {
        let v = KuralVeri.saliHasar + o.salinan * (KuralVeri.saliYuzde * (bicimi(.tabut, 1) ? 140 : 100) / 100) / 100; o.salinan = 0; olcum.kural += 1
        patlamaGorsel(o.x + o.yon * px(52), o.y + px(24)); let k = Kutu(0, -4, 118, 78).tasi(piksel(o.x), piksel(o.y), o.yon)
        for i in d.indices where d[i].canli && !d[i].gizli && k.kesisir(d[i].govdeK) { alanVurusu(i, hasar: v * (o.crit ? 130 : 100) / 100, denge: 20 + v / 2, sinif: v > 45 ? .agir : .ucuncu, yone: o.yon, etiket: "SALINDI", silah: .tabut) }
        kirVurus(k)
    }

    // MARK: testere · ısınma
    /// Ağır vuruş basılı tutulurken döner. true = kesmeyi sürdürür
    func testereAdim(_ h: Hareket) {
        let tut = o.basili & o.agirDugme != 0, usta = o.ustaKare > 0; o.agirDolu = true
        if tut {
            if o.isi < KuralVeri.isiDolu || !usta { let once = o.isi; o.isi += KuralVeri.isiHiz * (bicimi(.testere, 0) ? 65 : (bicimi(.testere, 1) ? 200 : 100)) / 100; if once < KuralVeri.isiDolu && o.isi >= KuralVeri.isiDolu { ses("sicak"); titre(.guclu); efekt("parilti", o.x + o.yon * px(46), o.y + px(26), o.yon, 2); o.parla = 1 } }
            if o.isi >= isiKilit {      // geç kaldı: dişler kilitlenir
                o.isi = 0; o.hal = .sersem; o.kare = OyuncuVeri.siperKirilma - KuralVeri.kilitKare; o.vx = 0; izKopar(); ses("testere_kilit"); titre(.cift); parcaSac(o.x + o.yon * px(40), o.y + px(24), 14, .kor, o.yon, guc: 2, yukari: 2); return
            }
            if o.kare % 3 == 0 { parcaSac(o.x + o.yon * px(gorselRast.arasi(24, 60)), o.y + px(26), 1, o.isi > 500 ? .kor : .kemik, -o.yon, yukari: 2) }
            if o.kare >= h.hazirlik + h.etkin - 1 { o.kare = h.hazirlik - 1; o.vurulanlar = []; o.doluSayac += 1 }      // başa sarar
            return
        }
        guard o.kare < h.hazirlik + h.etkin, tamSicak || o.doluSayac > 0 || o.kare >= h.hazirlik + 6 else { return }      // kısa basış da bir ısırık alır
        o.kare = h.hazirlik + h.etkin; if o.isi >= KuralVeri.isiDolu { if !usta { o.isi = 0 }; sicakPatla() }
    }
    var isiKilit: Int { KuralVeri.isiKilit + (hal(.testere).guclu ? 110 : 0) + (bicimi(.testere, 1) ? 140 : 0) }
    var tamSicak: Bool { o.isi >= KuralVeri.isiDolu }
    func sicakPatla() {
        let kucuk = bicimi(.testere, 1), x = o.x + o.yon * px(46), y = o.y + px(24), r = kucuk ? 50 : 66; olcum.kural += 1; olcum.crit += 1
        patlamaGorsel(x, y, ad: "patlama"); ses("sicak_patla"); o.donma = max(o.donma, ayar.his.dondur(8)); let k = Kutu(-r, -r, r, r).tasi(piksel(x), piksel(y), 1)
        for i in d.indices where d[i].canli && !d[i].gizli && k.kesisir(d[i].govdeK) { alanVurusu(i, hasar: KuralVeri.isiPatlama * (kucuk ? 60 : 100) / 100, denge: kucuk ? 34 : 60, sinif: .agir, yone: d[i].x >= o.x ? 1 : -1, etiket: "TAM SICAK", silah: .testere); birik(i, .kor, 60) }
        kirVurus(k)
    }

    /// Soğutma: biriken ısı çevreye boşalır, yer bir süre yanar
    func sogut() {
        let e = o.isi, genis = geli(.testere, 1); if o.ustaKare == 0 { o.isi = 0 }
        ses("sogut"); efekt("halka_yer", o.x, o.y, 1, 4); parcaSac(o.x, o.y + px(20), 10 + e / 60, .kor, 0, guc: 3, yukari: 2)
        for n in genis ? [-2, -1, 0, 1, 2] : [-1, 0, 1] { alanEkle(o.x + px(n * 42), o.y, 22, .iz, genis ? 420 : 240) }
        guard e > 100 else { return }
        for i in d.indices where d[i].canli && !d[i].gizli && abs(d[i].x - o.x) < px(genis ? 120 : 86) && abs(d[i].y - o.y) < px(60) { alanVurusu(i, hasar: 34 * e / KuralVeri.isiDolu, denge: 30 * e / KuralVeri.isiDolu, sinif: .ucuncu, yone: d[i].x >= o.x ? 1 : -1, silah: .testere); birik(i, .kor, 60) }
    }

    // MARK: fener · emir
    func hayaletKur() { hayalet = Hayalet(x: o.x - o.yon * px(28), y: o.y, yon: o.yon); parcaSac(o.x - o.yon * px(28), o.y + px(24), 10, .ruh, 0, yavas: true) }
    /// Hafif: hayaletin yakınındaki. Ağır: baktığın yöndeki, arkasına geçerek. Kaldırma: aynı, havaya atar
    func hayaletEmir(_ n: Niyet) {
        if hayalet == nil { hayaletKur() }
        guard var h = hayalet else { return }
        var ad: HareketAd; switch n { case .agir: ad = .agir; case .kaldir: ad = .kaldir; default: ad = [.hafif1, .hafif2, .hafif3][h.zincir % 3] }
        if h.ad != nil { h.kuyruk = ad; hayalet = h; return }      // meşgulse sıraya girer
        let yn = o.gx != 0 ? o.gx : o.yon, uygun = d.filter { $0.canli && !$0.gizli && abs($0.x - o.x) < px(KuralVeri.hayaletUzak) && abs($0.y - o.y) < px(130) }
        let yakin_ = uygun.filter { abs($0.x - h.x) < px(KuralVeri.hayaletYakin) && abs($0.y - h.y) < px(90) }.min { abs($0.x - h.x) < abs($1.x - h.x) }, onde = uygun.filter { ($0.x - o.x) * yn > -px(8) }.min { abs($0.x - o.x) < abs($1.x - o.x) }
        let q = n == .agir ? onde ?? yakin_ : yakin_ ?? onde ?? uygun.min { abs($0.x - o.x) < abs($1.x - o.x) }
        if ad == .agir { ad = .kosuv; if q != nil { ad = .agir2 } }
        let v = SilahVeri.tablo[0][ad.rawValue]
        if let q {
            // ağır arkasına geçer: oyuncunun karşı yanı; hafif bulunduğu yandan vurur
            let yan = n == .agir ? (q.x >= o.x ? 1 : -1) : (h.x >= q.x ? 1 : -1); h.hedef = q.no; h.hx = q.x + yan * px(v.ara); h.hy = q.y; h.yon = -yan
            if let m = harita, m.carpar(h.hx, q.y + px(2), px(6), px(30)) { h.hx = q.x - yan * px(v.ara); h.yon = yan }
        } else if let e = bolum?.nesneler.first(where: { $0.tur == .engel && $0.durum == 0 && $0.silah == SilahAd.fener.rawValue && abs(px($0.x) - o.x) < px(150) && (px($0.x) - o.x) * yn > 0 && abs(px($0.y) - o.y) < px(70) }) { h.hedef = 0; h.hx = px(e.x) - yn * px(v.ara); h.hy = o.y; h.yon = yn      // gölge duvarının önünde durur, arkasına geçmez
        } else { h.hedef = 0; h.hx = sinirla(o.x + yn * px(110), px(solSinir + 14), px(sagSinir - 14)); h.hy = zeminAl(h.hx, o.y + px(30), px(6)); if abs(h.hy - o.y) > px(60) { h.hy = o.y }; h.yon = yn }
        if ad.hafif { h.zincir += 1; h.zincirSayac = 60 } else { h.zincir = 0 }
        h.ad = ad; h.kare = 0; h.vurulan = []; h.yolda = true; sonNo += 1; h.no = -sonNo; ses("emir", perde: n == .agir ? 84 : 100); golgeler.append(Golge(gorsel: "oyuncu_kos_2", x: h.x, y: h.y, yon: h.yon)); hayalet = h
        if bicimi(.fener, 0), let q { sonNo += 1; var y = Yanki(silah: .tirpan, ad: ad, x: q.x - (h.hx - q.x), y: q.y, yon: -h.yon, bekle: 14, yuzde: 50, no: -sonNo, hedefli: false); y.kaynak = .fener; if yankilar.count < 8 { yankilar.append(y) } }
    }
    func hayaletAdim() {
        guard o.silah == .fener, o.hal != .olu else { if let h = hayalet { parcaSac(h.x, h.y + px(24), 10, .ruh, 0, yavas: true); hayalet = nil }; return }
        if hayalet == nil { hayaletKur() }
        guard var h = hayalet else { return }
        h.kare += 1; if h.zincirSayac > 0 { h.zincirSayac -= 1; if h.zincirSayac == 0 { h.zincir = 0 } }
        guard let ad = h.ad else {      // beklemede: olduğu yerde süzülür; çok uzaklaşırsan yanına döner
            let uzak = abs(h.x - o.x) > px(210) || abs(h.y - o.y) > px(110), hx = o.x - o.yon * px(30)
            if uzak || h.yolda { h.yolda = abs(h.x - hx) > px(10) || abs(h.y - o.y) > px(10); h.x += sinirla((hx - h.x) / 8, -px(8), px(8)); h.y += sinirla((o.y - h.y) / 8, -px(8), px(8)) }
            else if !dovuste, abs(h.x - hx) > px(4) { h.x += sinirla((hx - h.x) / 18, -px(4), px(4)); h.y += (o.y - h.y) / 10 }      // dövüş yokken yanında yürür
            if let q = d.filter({ $0.canli && !$0.uyku && !$0.gizli && abs($0.x - h.x) < px(200) }).min(by: { abs($0.x - h.x) < abs($1.x - h.x) }) { h.yon = q.x >= h.x ? 1 : -1 } else { h.yon = o.yon }
            hayalet = h; return
        }
        let v = SilahVeri.tablo[0][ad.rawValue]
        if h.yolda {      // hedefe kayar, varınca vuruş başlar
            if let q = d.first(where: { $0.no == h.hedef && $0.canli }) { let yan = -h.yon; h.hx = q.x + yan * px(v.ara); h.hy = q.y }
            let dx = h.hx - h.x, dy = h.hy - h.y, a = px(KuralVeri.hayaletHiz); h.x += sinirla(dx, -a, a); h.y += sinirla(dy, -a, a)
            if h.kare % 2 == 0 { golgeler.append(Golge(gorsel: "oyuncu_kos_\(h.kare / 2 % 8)", x: h.x, y: h.y, yon: h.yon)) }
            if abs(dx) <= a && abs(dy) <= a || h.kare > 16 { h.yolda = false; h.kare = 0 }
            hayalet = h; return
        }
        let hiz = bicimi(.fener, 1) && h.kare % 4 == 0 ? 1 : 0; h.kare += hiz
        for (a, b, z) in v.ilerle where h.kare >= a && h.kare <= b && h.hedef == 0 { h.x += z * h.yon }
        if h.kare == max(1, v.hazirlik - 2) { ses(v.sinif == .hafif ? "savur" : "savur_orta", cesit: 2, siddet: 70, x: h.x) }
        if h.kare >= v.hazirlik, h.kare < v.hazirlik + v.etkin + hiz {
            let k = v.kutu.tasi(piksel(h.x), piksel(h.y), h.yon); let l = d.indices.filter { d[$0].canli && !d[$0].gizli && !h.vurulan.contains(d[$0].no) && k.kesisir(d[$0].govdeK) }
            hayalet = h
            for i in l {
                hayalet!.vurulan.append(d[i].no); hayalet!.vurus += 1; let ara_ = (d[i].x - o.x) * (d[i].x - h.x) < 0 && abs(d[i].x - o.x) < px(150)      // ikinizin arasında
                vur(i, Kaynak(h: v, ad: ad, silah: .fener, crit: ara_ && (ad != .hafif1 && ad != .hafif2 || d[i].yon == h.yon), yon: h.yon, x: h.x, y: h.y, dogrudan: false, no: h.no)); olcum.kural += ara_ ? 1 : 0
                if bicimi(.fener, 1), hayalet!.vurus % 3 == 0 { iyiles(2) }
            }
            kirVurus(k); h = hayalet!
        }
        if h.kare >= v.hazirlik + v.etkin + (ad.hafif ? 6 : 12) { h.ad = nil; h.kare = 0; if let n = h.kuyruk { h.kuyruk = nil; hayalet = h; hayaletEmir(n == .agir ? .agir : (n == .kaldir ? .kaldir : .hafif)); return } }
        hayalet = h
    }
    /// Yer Değiştir: ikiniz de bir an görünmez, sen hayaletin yerindesin
    func yerDegis() {
        guard var h = hayalet else { return }
        let x = h.x, y = h.y, ex = o.x, ey = o.y; h.ad = nil; h.kuyruk = nil; h.yolda = false
        for (a, b) in [(x, y), (ex, ey)] { parcaSac(a, b + px(24), 14, .ruh, 0, guc: 2); efekt("halka", a, b + px(24), 1, 2) }
        golge(); let iyi = harita.map { !$0.carpar(x, y + 256, px(7), px(40)) } ?? true
        if iyi { o.x = sinirla(x, px(solSinir + 12), px(sagSinir - 12)); o.y = y; o.zem = zeminAl(o.x, o.y + px(4), px(7)); if o.y < o.zem + px(3) { o.y = o.zem }; o.vy = 0; h.x = ex; h.y = ey }
        o.dokunulmaz = max(o.dokunulmaz, 20); h.yon = o.x >= h.x ? 1 : -1; hayalet = h
        if geli(.fener, 0) { patlamaEkle(ex, ey + px(22), 58, 22, gecikme: 6, ruh: true, denge: 26) }
        if let q = d.filter({ $0.canli && !$0.gizli }).min(by: { abs($0.x - o.x) < abs($1.x - o.x) }), abs(q.x - o.x) < px(200) { o.yon = q.x >= o.x ? 1 : -1 }
    }

    // MARK: Büyük Hasat · ustalık (+5)
    func ustaHasat(_ s: SilahAd) {
        guard hal(s).usta else { return }
        let l = d.indices.filter { d[$0].canli && !d[$0].gizli && abs(d[$0].x - o.x) < px(KuralVeri.menzil) && abs(d[$0].y - o.y) < px(140) }
        switch s {
        case .tirpan: for i in l { izEkle(i, 3) }; izBic()
        case .hancer: break                       // her vuruş dikiş atar (kuralVurdu), bitişte sökülür
        case .tokmak: for k in [-1, 1, 2] { patlamaEkle(o.x + o.yon * px(k * 62), o.y + px(14), 56, 26, gecikme: 34 + abs(k) * 12, ruh: true, denge: 40, tas: true) }
        case .mizrak: o.uc = KuralVeri.ucEnCok + 2; o.ucSayac = 300; o.ucKoru = 300
        case .zincir: break                       // çekilenler bağlanır, bitişte savrulur
        case .yay: break                          // oklar saplanır, bitişte patlar
        case .yumruk: nabizVer(9999); o.ustaKare = 480
        case .can: o.ustaKare = 480
        case .tabut: o.sakli = depo; for y in [-1, 1] { for n in 0..<2 { patlamaEkle(o.x + y * px(58 + 56 * n), o.y + px(24), 52, 20, gecikme: 6 + 10 * n, ruh: true, denge: 24) } }; iyiles(8)
        case .fener: for n in 0..<4 { yankiEkle(.tirpan, n % 2 == 0 ? .hafif3 : .agir2, gecikme: 8 + n * 16, yuzde: 80, hedefli: true) }
        case .testere: o.isi = KuralVeri.isiDolu; o.ustaKare = 360
        }
    }
    /// Hasat biterken: sökülen, savrulan, patlayan
    func ustaBitti(_ s: SilahAd) {
        guard hal(s).usta else { return }
        switch s {
        case .hancer: dikisSok()
        case .zincir: disaSavur(150)
        case .yay: o.okBekle = 74
        default: break
        }
    }

    // MARK: kare adımı
    /// Kuralların sayaçları (çanın temposu ayrı: ritimAdim)
    func kuralAdim() {
        if o.silah != .can, o.agit > 0 { o.agit = 0 }
        if o.okBekle > 0 { o.okBekle -= 1; if o.okBekle == 0 { okPatlat() } }
        if o.silah == .fener || hayalet != nil { hayaletAdim() }
        if o.ustaKare > 0, o.silah != .can { o.ustaKare -= 1 }
        if o.nabiz > 0, !(o.silah == .yumruk && o.ustaKare > 0), !(bicimi(.yumruk, 0) && kare % 2 == 0) { o.nabiz -= 1; if o.nabiz == 0, o.silah == .yumruk { ses("nabiz", perde: 70, siddet: 50) } }
        if o.isi > 0, !(o.hal == .hareket && (o.ad == .agir || o.ad == .yet1) && o.silah == .testere), o.ustaKare == 0 { o.isi = max(0, o.isi - KuralVeri.isiSogu) }
        if o.ucKoru > 0 { o.ucKoru -= 1 }
        if o.ucSayac > 0 { o.ucSayac -= 1; if o.ucSayac == 0 { o.uc = 0 } }
        if o.uc > 0, o.ucKoru == 0, o.yerde, o.hal != .kacin, d.contains(where: { $0.canli && !$0.uyku && !$0.gizli && ![.sersem, .yerde, .olu].contains($0.hal) && $0.tur != .kukla && abs($0.y - o.y) < px(30) && abs($0.x - o.x) < px($0.v.govde.x1 + KuralVeri.ucDip) }) {
            let once = o.uc; o.uc = bicimi(.mizrak, 1) ? o.uc / 2 : 0; o.ucKoru = KuralVeri.ucKoru; if once > 1 { ses("uc_hiz", perde: 60, siddet: 60) }
        }
        if o.bagSayac > 0 {
            o.bagSayac -= 1; let x = o.x; o.baglar.removeAll { n in !d.contains { $0.no == n && $0.canli && abs($0.x - x) < px(KuralVeri.bagUzak) } }
            if o.baglar.isEmpty || o.silah != .zincir || o.hal == .olu { o.baglar = []; o.bagSayac = 0; o.bagYon = 0 }
        }
        if o.atlayis, o.yerde { o.atlayis = false; if bicimi(.mizrak, 0) { efekt("halka_yer", o.x, o.y, 1, 3); ses("yer_vur"); sars(2, 0, -1); for i in d.indices where d[i].canli && !d[i].gizli && abs(d[i].x - o.x) < px(72) && abs(d[i].y - o.y) < px(30) { alanVurusu(i, hasar: 12, denge: 26, sinif: .ucuncu, yone: d[i].x >= o.x ? 1 : -1) } } }
        for i in d.indices {
            if d[i].izSayac > 0 { d[i].izSayac -= 1; if d[i].izSayac == 0 { d[i].iz = 0 } }
            if d[i].dikisSayac > 0 { d[i].dikisSayac -= 1; if d[i].dikisSayac == 0 { d[i].dikis = 0 } }
        }
    }
    /// Silah değişince eldeki silahın geçici hâli kapanır
    func kuralBirak(_ eski: SilahAd) {
        if eski == .hancer { dikisSok() }
        if eski == .zincir { o.baglar = []; o.bagSayac = 0; o.bagYon = 0 }
        o.kurTik = 0; o.kurulus = 0; o.yut = false; o.sakli = 0; o.tempoVurus = false; o.ritim = 0
    }
}
