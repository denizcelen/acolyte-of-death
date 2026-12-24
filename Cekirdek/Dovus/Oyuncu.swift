// Oyuncu: girdi saklama, iptal kuralları, hareketler, savunma. Kurallar docs/DOVUS.md §2–5.
enum OHal: Int { case yer, hava, hareket, kacin, karsila, siper, yarali, sersem, iksir, olu }
/// Saklanan niyet. Savunma ayrı yuvada durur ve öne geçer.
enum Niyet: Int { case hafif, kaldir, cak, zipla, ruh, iksir, kacin, karsila }

struct Oyuncu {
    var x = 0, y = 0, vx = 0, vy = 0, yon = 1
    var hal = OHal.yer, kare = 0
    var can = OyuncuVeri.can, gecikenCan = OyuncuVeri.can, canSayac = 0
    var ruh = 0, iksir = OyuncuVeri.iksir
    var siperDenge = OyuncuVeri.siperDenge
    var donma = 0, dokunulmaz = 0, parla = 0
    // hareket
    var ad = HareketAd.hafif1
    var isabet = false, crit = false, vurulanlar: [Int] = [], hareketNo = 0
    var agirTut = false, agirSayac = 0, agirDolu = false, bekliyor = false
    var zincir = 0, zincirSayac = 0, havaZincir = 0
    var nisanKalan = 0
    var cakmaDus = false
    var parlamaSayac = -1            // 2. hafiften sonra ağız parlar; pencerede basılan 3. vuruş crit olur
    var critHazir = 0                // kıl payından sonra sıradaki vuruş
    // girdi
    var saldiriN: Niyet? = nil, saldiriYas = 0, saldiriParlama = false
    var savunmaN: Niyet? = nil, savunmaYas = 0
    var onceki: UInt16 = 0, gx = 0, gy = 0, basili: UInt16 = 0
    // kaçınma
    var hak = OyuncuVeri.kacinHak, hakDolum = 0, kacinX = 0, kilPayiVerildi = false
    var koseSayac = 0, karsilaAni = 0, kosuKare = 0, konma = 0
    var sonHareketler: [HareketAd] = []
    var infazHedef = -1
    var yerde: Bool { y <= 0 && vy <= 0 }
    var h: Hareket { HareketVeri.tirpan[ad]! }
    var govde: Kutu { OyuncuVeri.govde.tasi(piksel(x), piksel(y), yon) }
    var mesgul: Bool { !(hal == .yer || hal == .hava) }
    var savunmasiz: Bool { hal != .olu && dokunulmaz == 0 && !(hal == .hareket && (ad == .infaz || ad == .hasat)) }
}

extension Dunya {
    // MARK: girdi
    func girdiIsle(_ g: Girdi) {
        let yeni = g.basili & ~o.onceki
        o.onceki = g.basili; o.basili = g.basili; o.gx = g.x; o.gy = g.y
        if o.donma == 0 {      // duraksama boyunca saklanan düğme yaşlanmaz
            if o.saldiriN != nil { o.saldiriYas += 1; if o.saldiriYas > OyuncuVeri.saklama { o.saldiriN = nil } }
            if o.savunmaN != nil { o.savunmaYas += 1; if o.savunmaYas > OyuncuVeri.saklama { o.savunmaN = nil } }
        }
        func s(_ n: Niyet) { o.saldiriN = n; o.saldiriYas = 0; o.saldiriParlama = o.parlamaSayac >= OyuncuVeri.parlamaBasla && o.parlamaSayac < OyuncuVeri.parlamaBasla + OyuncuVeri.parlamaPenceresi }
        if yeni & Girdi.iksir != 0 { s(.iksir) }
        if yeni & Girdi.zipla != 0 { s(.zipla) }
        if yeni & Girdi.saldir != 0 { s(g.y > 0 ? .kaldir : (g.y < 0 ? .cak : .hafif)) }
        if yeni & Girdi.ruh != 0 { s(.ruh) }
        // kaydırma: henüz değmemiş hafif vuruşu kaldırma/çakmaya çevirir
        for (d, n) in [(Girdi.kaldir, Niyet.kaldir), (Girdi.cak, Niyet.cak)] where yeni & d != 0 {
            s(n)
            if o.hal == .hareket, [.hafif1, .hafif2, .hafif3, .agir, .hava1, .hava2, .hava3].contains(o.ad), o.kare < o.h.hazirlik { o.hal = o.yerde ? .yer : .hava; o.agirTut = false }
        }
        if yeni & Girdi.karsila != 0 { o.savunmaN = .karsila; o.savunmaYas = 0 }
        if yeni & Girdi.kacin != 0 { o.savunmaN = .kacin; o.savunmaYas = 0 }
    }

    /// İptal kuralı: hangi niyet şu an başlayabilir?
    func olur(_ n: Niyet) -> Bool {
        switch o.hal {
        case .yer, .hava: return true
        case .siper: return true
        case .karsila: return n == .kacin || (o.karsilaAni > 0)
        case .kacin: return n == .kacin ? o.kare >= 18 : o.kare >= 15
        case .yarali: return n == .kacin && o.kare >= 11
        case .iksir: return n == .kacin
        case .sersem, .olu: return false
        case .hareket:
            let h = o.h
            if o.ad == .infaz || o.ad == .hasat { return o.kare >= h.boy - 10 }
            if n == .ruh { return o.ruh >= 100 }
            let toparlanma = o.kare >= h.hazirlik + h.etkin
            if n == .kacin { return o.kare < h.hazirlik || toparlanma }
            if n == .karsila { return o.kare < h.hazirlik || (toparlanma && o.isabet) }
            guard toparlanma, o.isabet else { return false }
            let ek: Int
            switch o.ad {
            case .hafif3, .cakma: ek = 8
            case .agir: ek = 10
            case .kosuv: ek = 4
            case .hava3: ek = n == .zipla ? 2 : 10
            default: ek = 2
            }
            return o.kare >= h.hazirlik + h.etkin + ek
        }
    }

    func niyetleriUygula() {
        if let n = o.savunmaN, olur(n) {
            if n == .kacin {
                if o.hak > 0 { o.savunmaN = nil; o.saldiriN = nil; kacinBasla(); return }
            } else if o.yerde { o.savunmaN = nil; karsilaBasla(); return }
        }
        guard let n = o.saldiriN else { return }
        if n == .ruh {
            if o.ruh >= OyuncuVeri.ruhEnCok, o.yerde, ![.yarali, .sersem, .olu].contains(o.hal), !(o.hal == .hareket && (o.ad == .infaz || o.ad == .hasat)) { o.saldiriN = nil; o.ruh = 0; hareketBasla(.hasat); return }
            if o.hal == .hareket, o.ruh >= 100, olur(.ruh) { o.saldiriN = nil; ruhIptal() }
            return
        }
        guard olur(n) else { return }
        switch n {
        case .zipla:
            if o.yerde || o.koseSayac > 0 { o.saldiriN = nil; zipla() }
        case .iksir:
            if o.yerde, o.iksir > 0, o.can < OyuncuVeri.can { o.saldiriN = nil; o.hal = .iksir; o.kare = 0; ses("iksir") } else { o.saldiriN = nil }
        case .kaldir:
            if o.yerde { o.saldiriN = nil; hareketBasla(.kaldir) } else { havaVur() }
        case .cak: o.saldiriN = nil; hareketBasla(.cakma)
        case .hafif:
            if !o.yerde { havaVur(); return }
            o.saldiriN = nil
            if let i = infazAdayi() { o.infazHedef = d[i].no; hareketBasla(.infaz); return }
            if o.hal == .kacin || (o.kosuKare > 14 && o.zincirSayac == 0) { hareketBasla(.kosuv); return }
            let ad: HareketAd = [.hafif1, .hafif2, .hafif3][o.zincir]
            let parlamali = ad == .hafif3 && o.saldiriParlama
            hareketBasla(ad)
            if parlamali { o.crit = true }
        default: break
        }
    }
    func havaVur() {
        guard o.havaZincir < 3 else { return }
        o.saldiriN = nil
        let ad: HareketAd = [.hava1, .hava2, .hava3][o.havaZincir % 3]
        o.havaZincir += 1; hareketBasla(ad)
    }
    func infazAdayi() -> Int? {
        d.indices.filter { d[$0].hal == .sersem && d[$0].tur != .kukla && abs(d[$0].x - o.x) <= px(DusmanVeri.infazMenzil) }.min { abs(d[$0].x - o.x) < abs(d[$1].x - o.x) }
    }

    // MARK: başlatmalar
    func hareketBasla(_ ad: HareketAd) {
        izKopar()
        let hucum = o.hal == .kacin
        o.hal = .hareket; o.ad = ad; o.kare = 0; o.kosuKare = 0; o.isabet = false; o.vurulanlar = []; o.hareketNo += 1
        o.crit = false; o.agirDolu = false; o.agirSayac = 0; o.cakmaDus = false; o.nisanKalan = 0; o.karsilaAni = 0; o.parlamaSayac = -1
        o.agirTut = [.hafif1, .hafif2, .hafif3].contains(ad) && o.basili & Girdi.saldir != 0
        if o.critHazir > 0 { o.crit = true; o.critHazir = 0 }
        switch ad {
        case .hafif1: o.zincir = 1
        case .hafif2: o.zincir = 2
        case .hafif3, .agir, .infaz, .hasat, .cakma: o.zincir = 0
        default: break
        }
        if ad == .infaz, let i = d.firstIndex(where: { $0.no == o.infazHedef }) { o.yon = d[i].x >= o.x ? 1 : -1; o.nisanKalan = max(0, abs(d[i].x - o.x) - px(o.h.ara)) }
        else if ayar.yumusakNisan { nisanAl(hucum: hucum) } else if o.gx != 0 { o.yon = o.gx }
        if ad == .cakma && o.yerde { o.vy = 980; o.y = 1 }
        if ad == .hasat { ses("hasat"); efekt("halka", o.x, o.y + px(24), 3, 5) }
        if ad == .kosuv { efekt("toz", o.x - o.yon * px(8), 0, o.yon, 3) }
    }
    /// En yakın uygun düşmana dön, en çok 14 piksel yaklaş. Çubuk bir yön gösteriyorsa o yön kazanır.
    /// Kaçınmadan çıkan vuruş arkada kalan düşmana döner: karşı saldırı boşa gitmez.
    func nisanAl(hucum: Bool = false) {
        var en: Int? = nil, puan = Int.max
        for q in d where q.canli && abs(q.y - o.y) < px(70) {
            let f = piksel(q.x - o.x), u = abs(f)
            guard u <= OyuncuVeri.nisanMenzil + (hucum ? 34 : 0) else { continue }
            if o.gx != 0 && f * o.gx < -6 && !hucum { continue }
            let p = u + (f * o.yon < 0 && !hucum ? 22 : 0)
            if p < puan { puan = p; en = f }
        }
        guard let f = en else { if o.gx != 0 { o.yon = o.gx }; return }
        if abs(f) > 5 { o.yon = f > 0 ? 1 : -1 }
        o.nisanKalan = o.h.havada ? 0 : px(sinirla(abs(f) - o.h.ara, -OyuncuVeri.geriAdim, OyuncuVeri.nisanAdim))      // çok yakınsa hazırlıkta yarım adım geri çekilir
    }
    func kacinBasla() {
        izKopar()
        if o.gx != 0 { o.yon = o.gx }
        o.hal = .kacin; o.kare = 0; o.hak -= 1; o.kacinX = o.x; o.kilPayiVerildi = false; o.zincirSayac = 0; o.siperDenge = max(o.siperDenge, 20)
        ses("kacin", cesit: 2); if o.yerde { efekt("toz", o.x, 0, o.yon, 3) }
    }
    func karsilaBasla() {
        izKopar()
        o.hal = .karsila; o.kare = 0; o.karsilaAni = 0
        // saldırmakta olan en yakına dön
        if let q = d.filter({ $0.saldiriyor && abs($0.x - o.x) < px(120) }).min(by: { abs($0.x - o.x) < abs($1.x - o.x) }) { o.yon = q.x >= o.x ? 1 : -1 }
        else if let m = mermiler.first(where: { !$0.bizim && $0.tur == .ok && abs($0.x - o.x) < px(160) && ($0.x - o.x) * $0.vx < 0 }) { o.yon = m.x >= o.x ? 1 : -1 }
        else if o.gx != 0 { o.yon = o.gx }
        ses("karsila_kalk")
    }
    func zipla() {
        izKopar()
        let kombo = o.hal == .hareket
        o.hal = .hava; o.kare = 0; o.vy = OyuncuVeri.ziplama; o.y = max(o.y, 1); o.koseSayac = 0; o.havaZincir = 0
        if kombo { o.vx = o.gx * 300 }
        ses("zipla", cesit: 2); efekt("toz", o.x, 0, o.yon, 3)
    }
    func ruhIptal() {
        izKopar()
        o.ruh -= 100; o.hal = o.yerde ? .yer : .hava; o.kare = 0; o.donma = 0; o.havaZincir = 0; o.sonHareketler = []
        if o.zincirSayac < 1 { o.zincirSayac = 20 }
        yavasDusman = max(yavasDusman, HisVeri.ruhIptalYavas * 3)
        efekt("halka", o.x, o.y + px(24), 1, 2); ses("ruh_iptal"); titre(.orta); parcaSac(o.x, o.y + px(24), 10, .ruh, 0)
    }

    // MARK: kare adımı
    func oyuncuAdim() {
        if o.hakDolum > 0 { o.hakDolum -= 1; if o.hakDolum == 0 { o.hak += 1; if o.hak < OyuncuVeri.kacinHak { o.hakDolum = OyuncuVeri.kacinDolum } } } else if o.hak < OyuncuVeri.kacinHak { o.hakDolum = OyuncuVeri.kacinDolum }
        if o.dokunulmaz > 0 { o.dokunulmaz -= 1 }
        if o.critHazir > 0 { o.critHazir -= 1 }
        if o.zincirSayac > 0 { o.zincirSayac -= 1; if o.zincirSayac == 0 { o.zincir = 0 } }
        if o.parlamaSayac >= 0 { o.parlamaSayac += 1; if o.parlamaSayac == OyuncuVeri.parlamaBasla { ses("parilti") }; if o.parlamaSayac > 40 { o.parlamaSayac = -1 } }
        if o.hal != .siper && o.hal != .sersem && kare % 2 == 0 && o.siperDenge < OyuncuVeri.siperDenge { o.siperDenge += 1 }
        if o.karsilaAni > 0 { o.karsilaAni -= 1 }
        if o.koseSayac > 0 { o.koseSayac -= 1 }
        if o.konma > 0 { o.konma -= 1 }
        niyetleriUygula()
        switch o.hal {
        case .yer: yerAdim()
        case .hava: havaAdim()
        case .hareket: hareketAdim()
        case .kacin:
            let e = o.kare < 12 ? 100 : max(10, 100 - (o.kare - 11) * 11)
            o.vx = o.yon * OyuncuVeri.kacinHiz * e / 100
            if o.kare < 14 { o.vy = 0 }
            if o.kare == 2 || o.kare == 6 || o.kare == 10 { golge() }
            o.kare += 1
            if o.kare >= OyuncuVeri.kacinKare { serbest() }
        case .karsila:
            o.vx = o.vx * 7 / 10; o.kare += 1
            if o.karsilaAni == 0 {
                let p = ayar.zorluk.karsilaPencere
                if o.kare >= p && o.basili & Girdi.karsila != 0 { o.hal = .siper; o.kare = 0 }
                else if o.kare >= p + OyuncuVeri.karsilaBosToparlanma { serbest() }
            } else if o.karsilaAni == 1 || o.gx != 0 && o.karsilaAni < 8 { o.karsilaAni = 0; serbest() }
        case .siper:
            o.vx = o.vx * 7 / 10; o.kare += 1
            if o.basili & Girdi.karsila == 0 && o.kare > 3 { serbest() }
        case .yarali: o.vx = o.vx * 88 / 100; o.kare += 1; if o.kare >= OyuncuVeri.yarali { serbest() }
        case .sersem: o.vx = o.vx * 8 / 10; o.kare += 1; if o.kare >= OyuncuVeri.siperKirilma { o.siperDenge = 60; serbest() }
        case .iksir:
            o.vx = o.vx * 7 / 10; o.kare += 1
            if o.kare == OyuncuVeri.iksirAn { o.iksir -= 1; o.can = min(OyuncuVeri.can, o.can + OyuncuVeri.iksirCan); o.gecikenCan = o.can; ses("iyiles"); parcaSac(o.x, px(20), 12, .ruh, 0) }
            if o.kare >= OyuncuVeri.iksirKare { serbest() }
        case .olu: o.vx = o.vx * 9 / 10; o.kare += 1
        }
        // fizik
        let yerdeydi = o.y <= 0
        o.x = sinirla(o.x + o.vx, px(12), px(genislik - 12))
        if o.y > 0 || o.vy > 0 {
            if !(o.hal == .kacin && o.kare < 14) { o.vy = max(o.vy - (o.vy > 0 && o.hal == .hava && o.basili & Girdi.zipla == 0 ? OyuncuVeri.cekimBirak : OyuncuVeri.cekim), -OyuncuVeri.enHizliDusus) }
            o.y += o.vy
            if o.y <= 0 { o.y = 0; let v = o.vy; o.vy = 0; kondu(v) }
        } else if !yerdeydi { o.koseSayac = OyuncuVeri.koseHakki }
        if o.canSayac > 0 { o.canSayac -= 1 } else if o.gecikenCan > o.can { o.gecikenCan = max(o.can, o.gecikenCan - 2) }
    }
    func serbest() { izKopar(); o.hal = o.yerde ? .yer : .hava; o.kare = 0 }
    func kondu(_ v: Int) {
        o.havaZincir = 0
        if o.hal == .hava { o.hal = .yer; o.kare = 0; o.konma = v < -900 ? 6 : 3; ses("kon", siddet: 60); efekt("toz", o.x, 0, o.yon, 3) }
        else if o.hal == .hareket {
            if o.ad == .cakma { if o.cakmaDus { o.kare = o.h.hazirlik; o.cakmaDus = false; o.vx = 0; efekt("dalga", o.x + o.yon * px(12), 0, o.yon, 3); efekt("toz_buyuk", o.x + o.yon * px(8), 0, o.yon, 4); sars(2, 0, -1); ses("yer_vur"); titre(.orta) } }
            else if o.h.havada { serbest(); o.konma = 4 }
        }
    }
    func yerAdim() {
        if o.gx != 0 {
            o.yon = o.gx
            let hedef = o.gx * OyuncuVeri.kosu
            o.vx += sinirla(hedef - o.vx, -OyuncuVeri.ivme * (o.vx * o.gx < 0 ? 2 : 1), OyuncuVeri.ivme * (o.vx * o.gx < 0 ? 2 : 1))
            o.kosuKare += 1
            if o.kosuKare % 14 == 6 { ses("adim", cesit: 4, siddet: 40) }
        } else { o.vx -= sinirla(o.vx, -OyuncuVeri.fren, OyuncuVeri.fren); o.kosuKare = 0 }
        o.kare += 1
        if ayar.otoVurus, o.saldiriN == nil, d.contains(where: { $0.canli && $0.tur != .kukla && abs($0.x - o.x) < px(46) && abs($0.y - o.y) < px(30) }) { o.saldiriN = .hafif; o.saldiriYas = 0; o.saldiriParlama = false }
    }
    func havaAdim() {
        if o.gx != 0 { o.yon = o.gx; o.vx += sinirla(o.gx * OyuncuVeri.kosu - o.vx, -OyuncuVeri.havaIvme, OyuncuVeri.havaIvme) } else { o.vx = o.vx * 94 / 100 }
        o.kare += 1; o.kosuKare = 0
    }
    func hareketAdim() {
        let h = o.h
        // hız
        var v = 0
        for (a, b, hiz) in h.ilerle where o.kare >= a && o.kare <= b { v = hiz * o.yon }
        if o.nisanKalan != 0 && o.kare < h.hazirlik { let k = max(1, h.hazirlik - o.kare), e = o.nisanKalan / k; v += e * o.yon; o.nisanKalan -= e }
        if h.havada { o.vx = o.vx * 90 / 100 } else if o.ad != .cakma || o.yerde { o.vx = v } else { o.vx = o.vx * 92 / 100 + (o.kare == 0 ? o.yon * 160 : 0) }
        // düşmanın içinden geçme: önünde duran varsa ilerleme kesilir
        if v * o.yon > 0, d.contains(where: { $0.canli && ($0.x - o.x) * o.yon > 0 && abs($0.x - o.x) < px(h.ara) + abs(v) && $0.y < px(30) }) { o.vx = 0 }
        // basılı tutma: hafif -> ağır
        if o.agirTut {
            if o.basili & Girdi.saldir == 0 { o.agirTut = false }
            o.agirSayac += 1
            if o.ad != .agir {
                if o.agirTut && o.agirSayac >= OyuncuVeri.agirEsik { o.ad = .agir; o.kare = OyuncuVeri.agirEsik; o.zincir = 0; if ayar.yumusakNisan { nisanAl() }; ses("agir_kur"); return }
                else if o.agirTut && o.kare == h.hazirlik - 1 { return }
            } else if o.agirTut && o.kare == 18 {
                if !o.agirDolu { o.agirDolu = true; ses("agir_dolu"); titre(.hafif); efekt("parilti", o.x - o.yon * px(24), o.y + px(14), o.yon, 1) }
                if o.agirSayac < OyuncuVeri.agirEnGec { return }
                o.agirTut = false
            }
        }
        if o.ad == .cakma && o.y > 0 {
            if o.kare >= h.hazirlik { o.cakmaDus = true; o.vy = -OyuncuVeri.enHizliDusus; o.vx = 0; if o.kare == h.hazirlik { ses("savur_agir", cesit: 2); iz = Iz(ad: "hava3", no: o.hareketNo) }; o.kare = h.hazirlik + 1; cakmaHavada(); return }
            o.vy = max(o.vy, -100)
        }
        let savur = max(0, h.hazirlik - 2)
        if o.kare == savur && o.ad != .cakma {
            switch h.sinif { case .hafif: ses("savur", cesit: 4); case .ucuncu: ses("savur_orta", cesit: 2); default: ses("savur_agir", cesit: 2) }
        }
        if o.kare == h.hazirlik {
            iz = Iz(ad: h.gorsel, no: o.hareketNo)
            if o.ad == .agir { efekt("dalga", o.x + o.yon * px(52), 0, o.yon, 3); efekt("toz_buyuk", o.x + o.yon * px(46), 0, o.yon, 4); sars(1, 0, -1); ses("yer_vur", siddet: 70) }
            if o.ad == .hasat { sars(2, o.yon, 0) }
        }
        if o.kare >= h.hazirlik && o.kare < h.hazirlik + h.etkin { vuruslariBul() }
        o.kare += 1
        let yavasBitis = o.ad == .hafif2 && o.kare == h.hazirlik + h.etkin && o.isabet
        if yavasBitis { o.parlamaSayac = 0 }
        if o.kare >= h.boy {
            if [.hafif1, .hafif2].contains(o.ad) { o.zincirSayac = 14 }
            serbest()
        }
    }
    /// Çakarken havadaki düşmanı da yere indirir.
    func cakmaHavada() {
        let k = Kutu(-14, -18, 58, 58).tasi(piksel(o.x), piksel(o.y), o.yon)
        for i in d.indices where d[i].canli && d[i].y > px(6) && !o.vurulanlar.contains(d[i].no) && k.kesisir(d[i].govdeK) { o.vurulanlar.append(d[i].no); vur(i, asagi: true) }
    }
    var karsilaAcik: Bool { o.hal == .karsila && o.karsilaAni == 0 && o.kare < ayar.zorluk.karsilaPencere }
}
