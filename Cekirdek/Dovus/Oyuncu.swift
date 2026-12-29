// Oyuncu: girdi saklama, iptal kuralları, hareketler, savunma, platform fiziği. Kurallar docs/DOVUS.md §2–6.
enum OHal: Int { case yer, hava, hareket, kacin, karsila, siper, yarali, sersem, iksir, olu, dinlen, tutulu }
/// Saklanan niyet. Savunma ayrı yuvada durur ve öne geçer.
enum Niyet: Int { case hafif, kaldir, cak, zipla, ruh, iksir, kacin, karsila, agir, degis, yet1, yet2 }

struct Oyuncu {
    var x = 0, y = 0, vx = 0, vy = 0, yon = 1
    var zem = 0                       // altındaki zemin; düz odada hep 0
    var hal = OHal.yer, kare = 0
    var can = OyuncuVeri.can, gecikenCan = OyuncuVeri.can, canSayac = 0
    var ruh = 0, iksir = OyuncuVeri.iksir
    var siperDenge = OyuncuVeri.siperDenge
    var donma = 0, dokunulmaz = 0, parla = 0
    // silah
    var silahlar: [SilahAd] = [.tirpan], elde = 0
    var gecisBekle = 0, gecisCrit = 0
    // hareket
    var ad = HareketAd.hafif1
    var isabet = false, crit = false, vurulanlar: [Int] = [], hareketNo = 0
    var agirTut = false, agirSayac = 0, agirDolu = false, bekliyor = false, agirDugme = Girdi.saldir, doluSayac = 0
    var zincir = 0, zincirSayac = 0, havaZincir = 0
    var nisanKalan = 0, cekKare = 0, cekHiz = 0
    var cakmaDus = false
    var parlamaSayac = -1            // 2. hafiften sonra ağız parlar; pencerede basılan 3. vuruş crit olur
    var critHazir = 0                // kıl payından sonra sıradaki vuruş
    var karsilik = 0, karsilikVurus = false      // karşılamadan sonraki pencere
    // girdi
    var saldiriN: Niyet? = nil, saldiriYas = 0, saldiriParlama = false
    var savunmaN: Niyet? = nil, savunmaYas = 0
    var onceki: UInt16 = 0, gx = 0, gy = 0, oncekiY = 0, basili: UInt16 = 0, kullan = false
    // kaçınma
    var hak = OyuncuVeri.kacinHak, hakDolum = 0, kacinX = 0, kilPayiVerildi = false, havaKacin = false
    var dogruKarsila = false      // karşılama gerçekten bir vuruşu çevirdi mi (omuz darbesi değil)
    var koseSayac = 0, karsilaAni = 0, kosuKare = 0, konma = 0
    var sonHareketler: [Int] = []
    var infazHedef = -1
    // platform
    var duvar = 0, duvarSayac = 0, duvarKilit = 0, ciftHak = true, gecZemin = 0, kayY = 0, bakis = 0
    var guvenX = 0, guvenY = 0, guvenYon = 1
    var kilit = 0, kilitYon = 0      // kapıdan yürürken girdi kapalı
    var yavas = 0, sus = 0           // düşman büyüsü; sus: Suskun ağzını kapattı
    var yemin = 0                    // SESSİZLİK YEMİNİ: yeteneksiz geçen süre
    var tutan = 0, tutHasar = 0      // ⛓ tutan düşman; kurtulamazsa yiyeceği hasar
    var halka = 0, halkaKare = 0     // zincirin çektiği ruh halkası (Gizli.swift)
    // ağaç
    var kalkan = false, ardKarsila = 0, borc = 0, borcSure = 0, duzunVar = true, zirhHak = true
    // Ruh yolu (RuhYolu.swift): adak bekleyişi, geri gelecek can ve süresi · taşan Ruh, tutulan yangın, Hasat'ın gücü (yüzde)
    var adakBekle = 0, adakBorc = 0, adakSure = 0, tasan = 0, yangin = 0, hasatGuc = 100
    // silah kuralları (Kurallar.swift)
    var tempoArtik = 0, sonHiz = 0, odenen = 0, parlakVurus = false, basX = 0, ustaKare = 0
    var kurTik = 0, kurulus = 0, yut = false                                        // tokmak: duyulan tık, tuttuğu tık, bir vuruş yutar
    var uc = 0, ucSayac = 0, ucKoru = 0, atlayis = false                            // mızrak: hız basamağı, sırıkla atlama
    var baglar: [Int] = [], bagSayac = 0, bagYon = 0                                // zincir: takılı düşmanlar
    var nabiz = 0, okBekle = 0                                                      // yumruk ısısı · yayın ustalık patlaması
    var ritim = 0, dizi = 0, diziSayac = 0, agit = 0, tempoVurus = false, saldiriTempo = false      // çan
    var sakli = 0, salinan = 0                                                      // tabutta biriken, salınan
    var isi = 0                                                                     // testere
    var yerde: Bool { y <= zem && vy <= 0 }
    var silah: SilahAd { silahlar[min(elde, silahlar.count - 1)] }
    var h: Hareket { SilahVeri.tablo[silah.rawValue][ad.rawValue] }
    var govde: Kutu { OyuncuVeri.govde.tasi(piksel(x), piksel(y), yon) }
    var mesgul: Bool { !(hal == .yer || hal == .hava) }
    var savunmasiz: Bool { hal != .olu && hal != .dinlen && kilit == 0 && dokunulmaz == 0 && !(hal == .hareket && (ad == .infaz || ad == .hasat)) }
    var son: Bool { ad == .infaz || ad == .hasat }
}

extension Dunya {
    // MARK: girdi
    func girdiIsle(_ g: Girdi) {
        let yeni = g.basili & ~o.onceki
        o.kullan = yeni & Girdi.kullan != 0 || (g.y > 0 && o.oncekiY <= 0 && g.basili == 0 && o.hal == .yer)
        o.onceki = g.basili; o.basili = g.basili; o.gx = g.x; o.gy = g.y; o.oncekiY = g.y
        if o.donma == 0 {      // duraksama boyunca saklanan düğme yaşlanmaz
            if o.saldiriN != nil { o.saldiriYas += 1; if o.saldiriYas > OyuncuVeri.saklama { o.saldiriN = nil } }
            if o.savunmaN != nil { o.savunmaYas += 1; if o.savunmaYas > OyuncuVeri.saklama { o.savunmaN = nil } }
        }
        func s(_ n: Niyet) { o.saldiriN = n; o.saldiriYas = 0; o.saldiriTempo = o.silah == .can && (o.ustaKare > 0 || tempoFark <= tempoPencere); o.saldiriParlama = o.parlamaSayac >= OyuncuVeri.parlamaBasla && o.parlamaSayac < OyuncuVeri.parlamaBasla + OyuncuVeri.parlamaPenceresi }
        if yeni & Girdi.iksir != 0 { s(.iksir) }
        if yeni & Girdi.zipla != 0 { s(.zipla) }
        if yeni & Girdi.saldir != 0 { s(g.y > 0 ? .kaldir : (g.y < 0 ? .cak : .hafif)); o.agirDugme = Girdi.saldir }
        if yeni & Girdi.agir != 0 { s(g.y > 0 ? .kaldir : (g.y < 0 || !o.yerde ? .cak : .agir)); o.agirDugme = Girdi.agir }
        if yeni & Girdi.degis != 0 { s(.degis) }
        if yeni & Girdi.yet1 != 0 { s(g.y != 0 ? .yet2 : .yet1) }
        if yeni & Girdi.yet2 != 0 { s(.yet2) }
        if yeni & Girdi.ruh != 0 { s(.ruh) }
        // kaydırma: henüz değmemiş hafif vuruşu kaldırma/çakmaya çevirir
        for (d, n) in [(Girdi.kaldir, Niyet.kaldir), (Girdi.cak, Niyet.cak)] where yeni & d != 0 {
            s(n)
            if o.hal == .hareket, o.ad.hafif || o.ad.hava || o.ad == .agir, o.kare < o.h.hazirlik { o.hal = o.yerde ? .yer : .hava; o.agirTut = false }
        }
        if yeni & Girdi.karsila != 0 { o.savunmaN = .karsila; o.savunmaYas = 0; if test != nil { olcerBasti(karsila: true) } }
        if yeni & Girdi.kacin != 0 { o.savunmaN = .kacin; o.savunmaYas = 0; if test != nil { olcerBasti(karsila: false) } }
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
        case .sersem, .olu, .dinlen: return false
        case .tutulu: return n == .degis || n == .yet1 && isi(o.silah, .yet1) == .kurtul || n == .yet2 && isi(o.silah, .yet2) == .kurtul      // kurtaran yetenek de çözer
        case .hareket:
            let h = o.h
            if o.son { return o.kare >= h.boy - 10 }
            if n == .ruh { return o.ruh >= 100 }
            let toparlanma = o.kare >= h.hazirlik + h.etkin
            if n == .kacin { return o.kare < h.hazirlik || toparlanma }
            if n == .karsila { return o.kare < h.hazirlik || (toparlanma && (o.isabet || nit.etki.contains(.karsilamaIptal))) || (nit.etki.contains(.karsilamaIptal) && o.kare > h.hazirlik + 1) }
            if n == .yet1 || n == .yet2 { return toparlanma }
            let surer = o.silah == .yumruk && o.nabiz > 0 && o.ad.hafif || o.silah == .can && o.tempoVurus && o.ad.hafif      // sıcak yumruk ve tempodaki çan: zincir bitmez
            guard toparlanma, o.isabet || surer || h.emir else { return false }
            let ek: Int
            switch o.ad {
            case .hafif3 where surer: ek = 2
            case .hafif3, .cakma, .agir2: ek = h.emir ? 3 : 8
            case .agir, .yet1, .yet2: ek = 10
            case .kosuv, .gecis: ek = 4
            case .hava3: ek = n == .zipla ? 2 : 10
            default: ek = SilahVeri.bilgi[o.silah.rawValue].saldiriAra
            }
            return o.kare >= h.hazirlik + h.etkin + (n == .degis ? min(ek, 3) : ek)
        }
    }

    func niyetleriUygula() {
        if let n = o.savunmaN, olur(n) {
            if n == .kacin {
                let bedava = !o.yerde && !o.havaKacin && nit.etki.contains(.havadaKacin)
                if o.hak > 0 || bedava { o.savunmaN = nil; o.saldiriN = nil; if bedava { o.havaKacin = true; o.hak += 1 }; kacinBasla(); return }
            } else if o.yerde { o.savunmaN = nil; karsilaBasla(); return }
        }
        guard let n = o.saldiriN else { return }
        if n == .ruh {
            if o.ruh >= OyuncuVeri.ruhEnCok, o.yerde, ![.yarali, .sersem, .olu, .tutulu].contains(o.hal), !(o.hal == .hareket && o.son) {
                o.saldiriN = nil; hasatYolu(); o.ruh = 0; hareketBasla(.hasat); return
            }
            if o.hal == .hareket, o.ruh >= 100, olur(.ruh) { o.saldiriN = nil; ruhIptal() }
            if o.hal == .yer, o.saldiriYas < 2, adakVar { o.saldiriN = nil; adakVer() }      // yalnız boştayken basılırsa: İptal için basılıp geç kalan can harcatmaz
            return
        }
        // fener: savunurken, kaçarken verilen emir hareketi kesmez
        if o.silah == .fener, n == .hafif || n == .agir || n == .kaldir, [.kacin, .karsila, .siper].contains(o.hal) { o.saldiriN = nil; hayaletEmir(n); return }
        guard olur(n) else { return }
        if o.silah == .zincir, n == .kaldir || n == .hafif && !o.yerde, halkaTut() { return }
        if o.silah == .tabut, o.hal == .siper, o.sakli > 0, n == .hafif || n == .agir { tabutSal(); return }
        switch n {
        case .zipla: ziplaDene()
        case .iksir:
            if o.yerde, o.iksir > 0, o.can < nit.can { o.saldiriN = nil; o.hal = .iksir; o.kare = 0; ses("iksir") } else { o.saldiriN = nil }
        case .kaldir:
            if o.yerde { o.saldiriN = nil; hareketBasla(.kaldir) } else { havaVur() }
        case .cak: o.saldiriN = nil; hareketBasla(.cakma)
        case .degis: o.saldiriN = nil; silahDegis()
        case .yet1, .yet2: yetenekDene(n == .yet1 ? .yet1 : .yet2)
        case .agir:
            if !o.yerde { o.saldiriN = nil; hareketBasla(.cakma); return }
            o.saldiriN = nil
            if let i = infazAdayi() { o.infazHedef = d[i].no; hareketBasla(.infaz); return }
            hareketBasla(o.zincir > 0 ? .agir2 : .agir)
        case .hafif:
            if !o.yerde { if !bagSavur() { havaVur() }; return }
            o.saldiriN = nil
            if let i = infazAdayi() { o.infazHedef = d[i].no; hareketBasla(.infaz); return }
            if bagSavur() { return }
            if o.hal == .siper, nit.etki.contains(.siperdenItme) { omuz(); return }
            if o.hal == .kacin || (o.kosuKare > 14 && o.zincirSayac == 0) { hareketBasla(.kosuv); return }
            let ad: HareketAd = [.hafif1, .hafif2, .hafif3][o.zincir]
            let parlamali = ad == .hafif3 && o.saldiriParlama && o.silah == .tirpan
            hareketBasla(ad)
            if parlamali { o.crit = true; o.parlakVurus = true }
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
        d.indices.filter { d[$0].hal == .sersem && d[$0].tur != .kukla && abs(d[$0].x - o.x) <= px(DusmanVeri.infazMenzil + (d[$0].v.boss ? 24 : 0)) && abs(d[$0].y - o.y) < px(26) }.min { abs(d[$0].x - o.x) < abs(d[$1].x - o.x) }
    }
    func yetenekDene(_ ad: HareketAd) {
        let s = o.silah, h = SilahVeri.tablo[s.rawValue][ad.rawValue]
        if ad == .yet2 && !nit.yet2[s.rawValue] { o.saldiriN = nil; ses("bos"); return }
        if !o.yerde && (s == .tokmak && ad == .yet1 || s == .mizrak && ad == .yet2) { return }      // yere basınca çıkar (saklanır)
        guard let kan = kanBedel(h.bedel) else { o.saldiriN = nil; if o.saldiriYas < 2 { ses("bos"); efekt("parilti", o.x, o.y + px(52), 1, 1); if sustu { soz("SUSKUN", o.x, o.y + px(58)) } }; return }
        o.saldiriN = nil; o.yemin = 0
        let is_ = isi(s, ad), tutsak = o.hal == .tutulu, bedava = nit.tilsim.contains(.yankiTasi) && rast.yuzde(nit.buyut(35, .biriktiren))
        let dogru = tutsak || is_ == .kurtul && kacilacakVar([.kac, .tut]) || s == .tokmak && ad == .yet2 && kacilacakVar([.zipla])
        let odenen = bedava ? 0 : min(o.ruh, h.bedel); if !bedava { o.ruh -= odenen; if kan > 0 { canVer(kan); ses("adak"); parcaSac(o.x, o.y + px(26), 10, .lila, 0, guc: 2) } }      // kanla ödenen kısım geri gelmez
        olcum.yetenek += 1; if tutsak { tutKurtul() }
        if s == .hancer, ad == .yet2, geli(.hancer, 1) { patlamaEkle(o.x, o.y + px(22), 60, 22, gecikme: 24, ruh: true, denge: 26, golge: oyuncuGorsel(), yon: o.yon) }
        if s == .fener, hayalet == nil { hayaletKur() }
        // Gölge Adımı: en yakın düşmanın arkasında belir
        if s == .hancer && ad == .yet2, let i = d.indices.filter({ d[$0].canli && !d[$0].gizli && abs(d[$0].x - o.x) < px(190) && abs(d[$0].y - o.y) < px(90) }).min(by: { abs(d[$0].x - o.x) < abs(d[$1].x - o.x) }) {
            golge(); parcaSac(o.x, o.y + px(24), 12, .lila, 0); let y = d[i].yon
            let hx = d[i].x - y * px(30 + d[i].v.govde.x1)
            if harita == nil || !harita!.carpar(hx, d[i].y + 256, px(7), px(40)) { o.x = sinirla(hx, px(solSinir + 12), px(sagSinir - 12)); if d[i].v.ucan == 0 { o.y = max(o.zem, d[i].y); o.zem = zeminAl(o.x, o.y + 256, px(7)) } }
            o.yon = y; parcaSac(o.x, o.y + px(24), 12, .ruh, 0); efekt("halka", o.x, o.y + px(24), 1, 2)
        }
        imz.sonYetenek = (s, ad); hareketBasla(ad); o.critHazir = 0; ses("yetenek"); titre(.orta); efekt("halka", o.x, o.y + px(26), 1, 2)
        o.odenen = odenen; if dogru { iadeEt(o.x, o.y + px(52)) }
        if is_ == .kurtul, tutsak { o.dokunulmaz = max(o.dokunulmaz, 16) }
        if !o.yerde { o.vy = max(o.vy, 120) }
    }
    /// Silah değiştir: kombo içinde Geçiş Vuruşu olur ve yeni silahın crit koşulunu hazırlar
    func silahDegis() {
        guard o.silahlar.count > 1 else { ses("bos"); return }
        let tutsak = o.hal == .tutulu; if tutsak { tutKurtul() }
        let eski = o.silah, komboda = tutsak || o.hal == .hareket && o.isabet || o.zincir > 0 || o.hal == .kacin || o.karsilik > 0
        o.elde = 1 - o.elde; kuralBirak(eski); ses("silah_degis"); ahenkEkle(komboda ? 12 : 0)
        parcaSac(o.x + o.yon * px(10), o.y + px(28), 6, .ruh, 0)
        guard komboda, o.gecisBekle == 0 || tutsak else { if o.hal == .hareket { serbest() }; o.havaZincir = min(o.havaZincir, 1); return }
        if hal(eski).yanki { yankiEkle(eski, o.yerde ? .hafif3 : .hava3, gecikme: 4, yuzde: KuralVeri.yankiYuzde) }
        olcum.gecis += 1; o.gecisBekle = OyuncuVeri.gecisBekle; o.gecisCrit = 50; o.zincir = 0
        if o.yerde { hareketBasla(.gecis) } else { o.havaZincir = 0; o.critHazir = 40; havaVur() }
        titre(.orta)
    }
    func omuz() {
        o.hal = .karsila; o.kare = 0; o.karsilaAni = 14; o.dogruKarsila = false; o.vx = o.yon * 900; ses("savur_orta", cesit: 2)
        for i in d.indices where d[i].canli && (d[i].x - o.x) * o.yon > 0 && abs(d[i].x - o.x) < px(56) && abs(d[i].y - o.y) < px(40) {
            alanVurusu(i, hasar: nit.buyut(6, .siperdenItme), denge: nit.buyut(30, .siperdenItme), sinif: .ucuncu, yone: o.yon); if d[i].canli, d[i].hal != .sersem, !d[i].v.boss { d[i].vx = o.yon * 1900; d[i].carpan = 26; d[i].sersemSure = 34; gec(i, .vuruldu) }
        }
    }

    // MARK: ⛓ tutulma
    /// Yakalandı: hasar tutuşun sonunda gelir, silah değiştirmek ikisinden de kurtarır
    func tutul(_ i: Int, _ hasar: Int) {
        izKopar(); o.hal = .tutulu; o.kare = 0; o.tutan = d[i].no; o.tutHasar = hasar; o.vx = 0; o.zincir = 0; o.zincirSayac = 0; o.cekKare = 0; o.karsilaAni = 0; o.yon = d[i].x >= o.x ? 1 : -1; o.parla = 2
        if o.saldiriN != .degis { o.saldiriN = nil }; o.savunmaN = nil; o.donma = ayar.his.dondur(4); olcum.tutulma += 1; ahenk = ahenk * 3 / 4
        efekt("kiv_engel", o.x + o.yon * px(8), o.y + px(26), o.yon, 3); sars(2, o.yon, 0); ses("tutuldu"); titre(.guclu); firsatVer(i)
    }
    func tutAdim() {
        o.kare += 1; o.kosuKare = 0
        guard let i = d.firstIndex(where: { $0.no == o.tutan && $0.hal == .saldiri }) else { serbest(); return }      // tutan öldü ya da kesildi
        o.vx = sinirla((d[i].x + d[i].yon * px(d[i].v.govde.x1 + 20) - o.x) / 9, -900, 900)
        guard o.kare >= d[i].tutSure else { return }
        let y = o.yon; o.hal = .yarali; o.kare = 0; o.vx = -y * 500; o.dokunulmaz = OyuncuVeri.dokunulmazYara; o.donma = ayar.his.dondur(6); o.parla = 2
        efekt("kiv_oyuncu", o.x + y * px(6), o.y + px(26), -y, 3); sars(2, -y, 0); ses("yaralan", cesit: 2); ses("bas", siddet: 60); titre(.orta); canAl(o.tutHasar); ruhEm(i); bossIsabet(i)
    }
    /// Silah değişti: zincir kopar, tutan sendeler
    func tutKurtul() {
        olcum.kurtulma += 1; o.hal = o.yerde ? .yer : .hava; o.kare = 0; o.dokunulmaz = max(o.dokunulmaz, 12); ruhEkle(DusmanVeri.tutRuh)
        efekt("kirik", o.x + o.yon * px(12), o.y + px(26), o.yon, 3); ses("tut_kop"); titre(.cift); sars(2, -o.yon, 0)
        guard let i = d.firstIndex(where: { $0.no == o.tutan && $0.hal == .saldiri }) else { return }
        d[i].denge += DusmanVeri.tutDenge; d[i].dengeSayac = 0; d[i].gorunCubuk = 200
        if d[i].denge >= d[i].v.dengeEnCok { dengeKir(i, o.yon) } else { d[i].sersemSure = DusmanVeri.tutSersem; d[i].poz = .yukari; d[i].vx = o.yon * 300; gec(i, .vuruldu) }
    }

    // MARK: başlatmalar
    func hareketBasla(_ ad: HareketAd) {
        izKopar(); if ad == .hasat { bs?.hasat = 300 } else if !ad.yetenek { bossOku(ad.hafif || ad == .kosuv || ad == .gecis ? 0 : ad.hava || ad == .cakma ? 2 : 1) }
        let hucum = o.hal == .kacin
        o.hal = .hareket; o.ad = ad; o.kare = 0; o.kosuKare = 0; o.isabet = false; o.vurulanlar = []; o.hareketNo += 1
        o.crit = false; o.agirDolu = false; o.agirSayac = 0; o.cakmaDus = false; o.nisanKalan = 0; o.karsilaAni = 0; o.parlamaSayac = -1; o.cekKare = 0; o.doluSayac = 0; o.zirhHak = true
        o.agirTut = (ad.hafif || ad == .agir) && o.basili & o.agirDugme != 0 && !(o.silah == .fener && ad == .agir)
        o.odenen = 0; o.parlakVurus = false; o.basX = o.x; o.kurTik = 0; o.kurulus = 0; o.yut = false; o.bagYon = 0; o.salinan = 0; o.tempoVurus = false; o.tempoArtik = 0; if ad == .agir, o.silah == .fener || o.silah == .testere { o.agirDolu = true }
        o.karsilikVurus = o.karsilik > 0; o.karsilik = 0
        if o.critHazir > 0 { o.crit = true; o.critHazir = 0 } else if o.gecisCrit > 0 && ad != .gecis && !ad.yetenek { o.crit = true; o.gecisCrit = 0 }
        if o.karsilikVurus && o.silah == .yumruk { o.crit = true }
        if o.silah == .can, !ad.yetenek, !o.son { tempoSay(o.saldiriTempo) }
        let h = o.h
        switch ad {
        case .hafif1: o.zincir = 1
        case .hafif2: o.zincir = 2
        case .hafif3, .agir, .infaz, .hasat, .cakma, .agir2, .yet1, .yet2: o.zincir = 0
        case .gecis: o.zincir = 1
        default: break
        }
        if ad == .infaz, let i = d.firstIndex(where: { $0.no == o.infazHedef }) {
            o.yon = d[i].x >= o.x ? 1 : -1; o.nisanKalan = max(0, abs(d[i].x - o.x) - px(h.ara)); sahneKare = 34
        } else if ayar.yumusakNisan { nisanAl(hucum: hucum) } else if o.gx != 0 { o.yon = o.gx }
        if h.dalis && o.yerde && h.kendiY == nil { o.vy = 980; o.y += 1 }
        if ad == .hasat { ses("hasat"); efekt("halka", o.x, o.y + px(24), 3, 5); sahneKare = 40 }
        if hucum && nit.etki.contains(.golgeVurus) { yankiEkle(o.silah, ad, gecikme: 12, yuzde: nit.buyut(50, .golgeVurus)) }
        if ad == .hafif3 && nit.etki.contains(.ikizGolge) && o.hak >= nit.kacinHak { yankiEkle(o.silah, ad, gecikme: 8, yuzde: nit.buyut(45, .ikizGolge)) }
        if ad == .hafif3 { safVur() }
        if ad == .kosuv || ad == .gecis { efekt("toz", o.x - o.yon * px(8), o.y, o.yon, 3) }
    }
    /// En yakın uygun düşmana dön, en çok 14 piksel yaklaş. Çubuk bir yön gösteriyorsa o yön kazanır.
    /// Kaçınmadan çıkan vuruş arkada kalan düşmana döner: karşı saldırı boşa gitmez.
    func nisanAl(hucum: Bool = false) {
        var en: Int? = nil, puan = Int.max
        let menzil = o.silah == .yay ? 240 : max(OyuncuVeri.nisanMenzil, min(130, o.h.kutu.x1 + 16)), dikey = o.silah == .yay ? 60 : 70
        for q in d where q.canli && !q.gizli && abs(q.y - o.y) < px(dikey) {
            let f = piksel(q.x - o.x), u = abs(f)
            guard u <= menzil + (hucum ? 34 : 0) else { continue }
            if o.gx != 0 && f * o.gx < -6 && !hucum { continue }
            let p = u + (f * o.yon < 0 && !hucum ? 22 : 0)
            if p < puan { puan = p; en = f }
        }
        guard let f = en else { if o.gx != 0 { o.yon = o.gx }; return }
        if abs(f) > 5 { o.yon = f > 0 ? 1 : -1 }
        let h = o.h
        if h.kutu.x1 == 0 { return }      // ok ve emir: yaklaşmaya gerek yok
        o.nisanKalan = h.havada ? 0 : px(sinirla(abs(f) - h.ara, h.gecer ? 0 : -OyuncuVeri.geriAdim, OyuncuVeri.nisanAdim))      // çok yakınsa hazırlıkta yarım adım geri çekilir
    }
    func kacinBasla() {
        izKopar()
        if o.gx != 0 { o.yon = o.gx } else if o.duvar != 0 && !o.yerde { o.yon = -o.duvar }
        bossOku(4); o.hal = .kacin; o.kare = 0; o.hak -= 1; o.kacinX = o.x; o.kilPayiVerildi = false; o.zincirSayac = 0; o.siperDenge = max(o.siperDenge, 20); o.kayY = 0
        ses("kacin", cesit: 2); if o.yerde { efekt("toz", o.x, o.y, o.yon, 3) }
    }
    func karsilaBasla() {
        izKopar(); bossOku(3)
        o.hal = .karsila; o.kare = 0; o.karsilaAni = 0
        // saldırmakta olan en yakına dön
        if let q = d.filter({ $0.saldiriyor && !$0.gizli && abs($0.x - o.x) < px(120) && abs($0.y - o.y) < px(80) }).min(by: { abs($0.x - o.x) < abs($1.x - o.x) }) { o.yon = q.x >= o.x ? 1 : -1 }
        else if let m = mermiler.first(where: { !$0.bizim && $0.v.isaret == .karsila && $0.bekle == 0 && abs($0.x - o.x) < px(160) && ($0.x - o.x) * $0.vx < 0 }) { o.yon = m.x >= o.x ? 1 : -1 }
        else if o.gx != 0 { o.yon = o.gx }
        ses("karsila_kalk")
    }
    /// Yer, köşe hakkı, duvar, çift sıçrama; aşağı basılıysa platformdan in
    func ziplaDene() {
        if o.yerde, o.gy < 0, platformda || harita?.altindaki(o.x, o.y, px(6)) == .tek { o.saldiriN = nil; o.gecZemin = 12; o.y -= 256; o.zem = zeminAl(o.x, o.y, px(7), tek: false); o.hal = .hava; o.kare = 0; o.vy = -300; return }
        if yuvaZipla() || sirikla() { return }
        if o.yerde || o.koseSayac > 0 { o.saldiriN = nil; zipla(); return }
        if o.duvarSayac > 0, nit.duvar {
            o.saldiriN = nil; let y = o.duvar != 0 ? -o.duvar : -o.yon; izKopar(); o.hal = .hava; o.kare = 0; o.vy = OyuncuVeri.duvarZipla; o.vx = y * OyuncuVeri.duvarItis; o.yon = y; o.duvarKilit = 9; o.duvarSayac = 0; o.duvar = 0; o.havaZincir = 0; o.ciftHak = true
            if nit.etki.contains(.havadaKacin) { o.critHazir = 60 }
            ses("zipla", cesit: 2); efekt("toz", o.x - y * px(7), o.y + px(12), y, 3); return
        }
        if nit.cift, o.ciftHak {
            o.saldiriN = nil; o.ciftHak = false; izKopar(); if o.hal == .hareket || o.hal == .kacin { o.vx = o.gx * 420 }; o.hal = .hava; o.kare = 0; o.vy = OyuncuVeri.ciftZipla; o.havaZincir = 0
            ses("zipla", cesit: 2, perde: 122); efekt("halka_yer", o.x, o.y, 1, 2); parcaSac(o.x, o.y, 8, .ruh, 0)
        }
    }
    func zipla() {
        izKopar()
        let kombo = o.hal == .hareket
        o.hal = .hava; o.kare = 0; o.vy = nit.ziplama; o.y = max(o.y, o.zem + 1); o.koseSayac = 0; o.havaZincir = 0; o.kayY = 0
        if kombo { o.vx = o.gx * 300 }
        ses("zipla", cesit: 2); efekt("toz", o.x, o.y, o.yon, 3)
    }
    func ruhIptal() {
        izKopar()
        if nit.etki.contains(.hayaletCagir) { hayaletKaldir(sonOlen, o.x - o.yon * px(18), o.y) }
        o.ruh -= 100; o.hal = o.yerde ? .yer : .hava; o.kare = 0; o.donma = 0; o.havaZincir = 0; o.sonHareketler = []
        if o.zincirSayac < 1 { o.zincirSayac = 20 }
        yavasDusman = max(yavasDusman, HisVeri.ruhIptalYavas * 3)
        efekt("halka", o.x, o.y + px(24), 1, 2); ses("ruh_iptal"); titre(.orta); parcaSac(o.x, o.y + px(24), 10, .ruh, 0)
    }

    // MARK: kare adımı
    func oyuncuAdim() {
        if o.hakDolum > 0 { o.hakDolum -= 1; if o.hakDolum == 0 { o.hak += 1; if o.hak < nit.kacinHak { o.hakDolum = nit.kacinDolum } } } else if o.hak < nit.kacinHak { o.hakDolum = nit.kacinDolum }
        for k in [\Oyuncu.dokunulmaz, \.critHazir, \.gecisCrit, \.gecisBekle, \.karsilik, \.koseSayac, \.konma, \.duvarSayac, \.duvarKilit, \.gecZemin, \.yavas, \.sus, \.borcSure, \.ardKarsila] where o[keyPath: k] > 0 { o[keyPath: k] -= 1 }
        if o.kayY != 0 { o.kayY = o.kayY > 0 ? max(0, o.kayY - 700) : min(0, o.kayY + 700) }
        if o.kilit > 0 { o.kilit -= 1; o.gx = o.kilitYon }
        if o.zincirSayac > 0 { o.zincirSayac -= 1; if o.zincirSayac == 0 { o.zincir = 0 } }
        if o.parlamaSayac >= 0 { o.parlamaSayac += 1; if o.parlamaSayac == OyuncuVeri.parlamaBasla { ses("parilti") }; if o.parlamaSayac > 40 { o.parlamaSayac = -1 } }
        if o.hal != .siper && o.hal != .sersem && kare % 2 == 0 && o.siperDenge < OyuncuVeri.siperDenge { o.siperDenge += 1 }
        if o.karsilaAni > 0 { o.karsilaAni -= 1 }
        if o.gy < 0 && o.hal == .yer && o.gx == 0 && harita != nil { o.bakis = min(60, o.bakis + 1) } else { o.bakis = o.bakis > 24 ? 24 : 0 }
        niyetleriUygula()
        switch o.hal {
        case .yer: yerAdim()
        case .hava: havaAdim()
        case .hareket: hareketHizli()
        case .kacin:
            let e = o.kare < 12 ? 100 : max(10, 100 - (o.kare - 11) * 11)
            o.vx = o.yon * OyuncuVeri.kacinHiz * e / 100
            if o.kare < 14 { o.vy = 0 }
            if o.kare == 2 || o.kare == 6 || o.kare == 10 { golge() }
            if o.kare % 4 == 2, o.kare < 16, o.yerde, nit.etki.contains(.izBirakma) { alanEkle(o.x, o.y, 11, .iz, nit.buyut(150, .izBirakma)) }
            if o.kare == 12, nit.etki.contains(.arkayaGecis) { for i in d.indices where d[i].canli && !d[i].v.boss && abs(d[i].y - o.y) < px(40) && (d[i].x > min(o.kacinX, o.x) && d[i].x < max(o.kacinX, o.x)) { d[i].sasirma = nit.buyut(40, .arkayaGecis); ses("parilti") } }
            o.kare += 1
            if o.kare >= OyuncuVeri.kacinKare { serbest() }
        case .karsila:
            o.vx = o.vx * 7 / 10; o.kare += 1
            if o.karsilaAni == 0 {
                let p = ayar.zorluk.karsilaPencere + nit.karsilaEk
                if o.kare >= p && o.basili & Girdi.karsila != 0 { o.hal = .siper; o.kare = 0 }
                else if o.kare >= p + OyuncuVeri.karsilaBosToparlanma { serbest() }
            } else if o.karsilaAni == 1 || o.gx != 0 && o.karsilaAni < 8 { o.karsilaAni = 0; serbest() }
        case .siper:
            o.vx = o.silah == .tabut && bicimi(.tabut, 1) && o.gx != 0 ? o.gx * OyuncuVeri.kosu * 55 / 100 : o.vx * 7 / 10; o.kare += 1      // Boş Tabut: siperde yürür
            if o.basili & Girdi.karsila == 0 && o.kare > 3 { if o.silah == .tabut, o.sakli > 0 { tabutSal() } else { serbest() } }
        case .yarali: o.vx = o.vx * 88 / 100; o.kare += 1; if o.kare >= OyuncuVeri.yarali { serbest() }
        case .sersem: o.vx = o.vx * 8 / 10; o.kare += 1; if o.kare >= OyuncuVeri.siperKirilma { o.siperDenge = 60; serbest() }
        case .iksir:
            o.vx = o.vx * 7 / 10; let once = o.kare; o.kare += nit.iksirHiz
            if once < OyuncuVeri.iksirAn && o.kare >= OyuncuVeri.iksirAn {
                o.iksir -= 1
                o.can = min(nit.can, o.can + OyuncuVeri.iksirCan * nit.can / 100); o.gecikenCan = o.can; ses("iyiles"); parcaSac(o.x, o.y + px(20), 12, .ruh, 0)
            }
            if o.kare >= OyuncuVeri.iksirKare { serbest() }
        case .olu: o.vx = o.vx * 9 / 10; o.kare += 1
        case .dinlen: o.vx = 0; o.kare += 1
        case .tutulu: tutAdim()
        }
        halkaAdim(); fizik()
        if o.canSayac > 0 { o.canSayac -= 1 } else if o.gecikenCan > o.can { o.gecikenCan = max(o.can, o.gecikenCan - 2) }
    }
    func fizik() {
        let yerdeydi = o.y <= o.zem, yar = px(7), boy = px(43)
        // yatay
        if let m = harita {
            let ruz = ruzgarHiz(havada: !yerdeydi)
            let r = m.yatay(o.x, o.y, o.vx + ruz, yar, boy, basamak: yerdeydi)
            if r.1 != o.y { o.kayY = o.y - r.1; o.y = r.1 }
            o.x = sinirla(r.0, px(solSinir + 12), px(sagSinir - 12)); if r.2 != 0 && o.vx * r.2 > 0 && !yerdeydi && o.duvarKilit == 0 { o.vx = 0 }
            o.zem = zeminAl(o.x, o.y, yar, tek: o.gecZemin == 0)
            // aşağı basamağa yapış: merdivenden sekerek inme
            if yerdeydi, o.vy <= 0, o.y > o.zem, o.y - o.zem <= px(16), o.hal != .kacin { o.kayY = o.y - o.zem; o.y = o.zem }
        } else { o.x = sinirla(o.x + o.vx, px(solSinir + 12), px(sagSinir - 12)); o.zem = zeminAl(o.x, o.y, yar, tek: o.gecZemin == 0) }
        // dikey
        if o.y > o.zem || o.vy > 0 {
            if yerdeydi && o.vy <= 0 { o.koseSayac = OyuncuVeri.koseHakki; if o.hal == .yer { o.hal = .hava; o.kare = 0 } }
            let asili = o.hal == .kacin && o.kare < 14 || o.hal == .hareket && o.ad.yetenek && !o.h.dalis && o.kare < o.h.hazirlik + o.h.etkin
            if !asili { o.vy = max(o.vy - (o.vy > 0 && o.hal == .hava && o.basili & Girdi.zipla == 0 && o.duvarKilit == 0 ? OyuncuVeri.cekimBirak : OyuncuVeri.cekim) * (suda ? BossKuralVeri.suCekim : 100) / 100, -(suda ? BossKuralVeri.suDusus : OyuncuVeri.enHizliDusus)) }
            if o.duvar != 0 && o.hal == .hava && o.vy < -OyuncuVeri.duvarKayma { o.vy = -OyuncuVeri.duvarKayma }
            if o.vy > 0, let m = harita, let t = m.tavan(o.x, o.y + o.vy, yar, boy) { o.y = max(o.y, t); o.vy = 0 } else { o.y += o.vy }
            if o.y <= o.zem && o.vy <= 0 { o.y = o.zem; let v = o.vy; o.vy = 0; kondu(v) }
        }
    }
    func serbest() { izKopar(); o.hal = o.yerde ? .yer : .hava; o.kare = 0 }
    func kondu(_ v: Int) {
        o.havaZincir = 0; o.ciftHak = true; o.havaKacin = false; o.duvar = 0
        if o.hal == .hava { o.hal = .yer; o.kare = 0; o.konma = v < -900 ? 6 : 3; ses("kon", siddet: 60); efekt("toz", o.x, o.y, o.yon, 3) }
        else if o.hal == .hareket {
            let h = o.h
            if h.dalis {
                if o.cakmaDus {
                    o.kare = h.hazirlik; o.cakmaDus = false; o.vx = 0; o.vurulanlar = []; let buyuk = h.sinif == .agir
                    efekt("dalga", o.x + o.yon * px(12), o.y, o.yon, 3); efekt("toz_buyuk", o.x + o.yon * px(8), o.y, o.yon, 4); sars(buyuk ? 4 : 2, 0, -1); ses("yer_vur"); titre(buyuk ? .guclu : .orta)
                    if o.ad == .yet2 { efekt("halka_yer", o.x, o.y, 1, 4); parcaSac(o.x, o.y + px(4), 20, .tas, 0, guc: 3, yukari: 2); if geli(.tokmak, 1) { patlamaEkle(o.x, o.y + px(14), 76, 26, gecikme: 28, ruh: true, denge: 40, tas: true) } }
                    if nit.etki.contains(.cifteCakma) { patlamaEkle(o.x, o.y + px(10), 62, nit.buyut(12, .cifteCakma), gecikme: 1, ruh: true, denge: nit.buyut(14, .cifteCakma)) }
                }
            } else if h.havada { serbest(); o.konma = 4 }
        }
    }
    func yerAdim() {
        let buz = harita != nil && harita!.altindaki(o.x, o.y, px(6)) == .buz, bol = buz ? 5 : 1
        let kosu = OyuncuVeri.kosu * (o.yavas > 0 ? 55 : 100) / 100
        if o.gx != 0 {
            o.yon = o.gx
            let hedef = o.gx * kosu, iv = OyuncuVeri.ivme / bol * (o.vx * o.gx < 0 ? 2 : 1)
            o.vx += sinirla(hedef - o.vx, -iv, iv)
            o.kosuKare += 1
            if o.kosuKare % 14 == 6 { ses(tema.adim, cesit: 4, siddet: 40) }
        } else { let f = OyuncuVeri.fren / (buz ? 9 : 1); o.vx -= sinirla(o.vx, -f, f); o.kosuKare = 0 }
        o.kare += 1
        if ayar.otoVurus, o.saldiriN == nil, d.contains(where: { $0.canli && $0.tur != .kukla && !$0.gizli && abs($0.x - o.x) < px(46) && abs($0.y - o.y) < px(30) }) { o.saldiriN = .hafif; o.saldiriYas = 0; o.saldiriParlama = false }
    }
    func havaAdim() {
        let kosu = OyuncuVeri.kosu * (o.yavas > 0 ? 65 : 100) / 100
        if o.duvarKilit > 0 { } else if o.gx != 0 { o.yon = o.gx; o.vx += sinirla(o.gx * kosu - o.vx, -OyuncuVeri.havaIvme, OyuncuVeri.havaIvme) } else { o.vx = o.vx * 94 / 100 }
        o.kare += 1; o.kosuKare = 0
        let once = o.duvar; o.duvar = 0
        if nit.duvar, o.gx != 0, o.duvarKilit == 0, o.vy < 300, let m = harita, m.carpar(o.x + o.gx * px(2), o.y + px(8), px(7), px(24)) {
            o.duvar = o.gx; o.duvarSayac = 7; o.ciftHak = true; if once == 0 { o.havaZincir = 0 }
            if kare % 9 == 0 && o.vy < 0 { efekt("toz", o.x + o.gx * px(7), o.y + px(30), -o.gx, 2) }
        }
    }
    /// Silahın kuralı hareketi hızlandırır ya da ağırlaştırır: yüzde 100'ü geçen her artık bir kare daha işler
    func hareketHizli() {
        let hz = hareketHiz; guard hz != 100 else { hareketAdim(); return }
        o.tempoArtik += hz; var n = 0, top = 0
        while o.tempoArtik >= 100 { o.tempoArtik -= 100; hareketAdim(); n += 1; top += o.vx; if o.hal != .hareket || o.donma > 0 { o.tempoArtik = 0; break } }
        guard o.hal == .hareket, !o.h.havada, o.y <= o.zem else { return }
        if n > 0 { o.sonHiz = top / n }; o.vx = o.sonHiz * hz / 100
    }
    func hareketAdim() {
        let h = o.h
        // hız
        var v = 0
        for (a, b, hiz) in h.ilerle where o.kare >= a && o.kare <= b { v = hiz * o.yon }
        if o.silah == .testere, o.ad == .yet1, geli(.testere, 0) { v = v * 140 / 100 }
        if h.emir || o.silah == .yay && o.ad.hafif && bicimi(.yay, 1) { v += o.gx * OyuncuVeri.kosu * (h.emir ? 80 : 60) / 100 }      // emir verirken ve avcı yayıyla yürünür
        if o.nisanKalan != 0 && o.kare < h.hazirlik { let k = max(1, h.hazirlik - o.kare), e = o.nisanKalan / k; v += e * o.yon; o.nisanKalan -= e }
        if o.cekKare > 0 { o.cekKare -= 1; v = o.cekHiz }
        let havada = o.y > o.zem
        if h.havada { o.vx = o.vx * 90 / 100 } else if !h.dalis || !havada { o.vx = v } else { o.vx = o.vx * 92 / 100 + (o.kare == 0 ? o.yon * 160 : 0) }
        // düşmanın içinden geçme: önünde duran varsa ilerleme kesilir
        if v * o.yon > 0, !h.gecer, d.contains(where: { $0.canli && !$0.gizli && ($0.x - o.x) * o.yon > 0 && abs($0.x - o.x) < px(h.ara) + abs(v) && $0.y < o.y + px(30) && $0.y > o.y - px(30) }) { o.vx = 0 }
        // koşarken kenardan düşme: yer hareketleri uçurumda durur
        if !havada, !h.havada, !h.dalis, v != 0, let m = harita, m.zemin(o.x + v * 2, o.y + 256, px(7)) < o.y - px(40) { o.vx = 0 }
        if let (k, hiz) = h.kendiY, o.kare == k { o.vy = hiz; o.y = max(o.y, o.zem + 1) }
        // basılı tutma: hafif -> ağır
        if o.agirTut {
            if o.basili & o.agirDugme == 0 { o.agirTut = false; if o.ad == .agir { if o.silah == .tokmak { kurBirak() } else if o.silah == .can, !o.tempoVurus, tempoFark <= tempoPencere { tempoSay(true) } } }
            o.agirSayac += 1
            if o.ad != .agir {
                let hizli = h.hazirlik < 5        // hızlı silah beklemez: önce vurur, tuş hâlâ basılıysa ağıra geçer
                if o.agirTut && o.agirSayac >= OyuncuVeri.agirEsik && (!hizli || o.kare >= h.hazirlik + h.etkin) {
                    let ilk = o.ad == .hafif1 || o.silah == .tirpan
                    if hizli || !ilk { let c = o.crit; hareketBasla(ilk ? .agir : .agir2); o.crit = o.crit || c; o.agirSayac = OyuncuVeri.agirEsik } else { o.ad = .agir; o.kare = min(OyuncuVeri.agirEsik, o.h.hazirlik - 6); o.zincir = 0; if ayar.yumusakNisan { nisanAl() } }
                    ses("agir_kur"); return
                } else if o.agirTut && !hizli && o.kare == h.hazirlik - 1 { return }
            } else if o.silah == .testere {
            } else if o.silah == .tokmak {      // üç tık (KURULUŞ)
                if o.agirTut { o.agirDolu = o.agirSayac >= KuralVeri.kurTik[0]; let bekle = kurAdim(); if o.kare == h.hazirlik - 4 { if bekle { return }; o.agirTut = false; o.kurTik = 0 } }
            } else if o.agirTut && o.kare == h.hazirlik - 4 {
                if !o.agirDolu { o.agirDolu = true; o.doluSayac = 0; ses("agir_dolu"); titre(.hafif); efekt("parilti", o.x - o.yon * px(o.silah == .yay ? -18 : 24), o.y + px(o.silah == .yay ? 32 : 14), o.yon, 1) }
                o.doluSayac += 1
                if o.agirSayac < OyuncuVeri.agirEnGec + (o.silah == .yay ? 40 : 0) { return }
                o.agirTut = false
            }
        }
        if h.dalis && havada {
            if o.kare >= h.hazirlik { o.cakmaDus = true; o.vy = -OyuncuVeri.enHizliDusus; o.vx = 0; if o.kare == h.hazirlik { ses("savur_agir", cesit: 2); if o.silah != .yay { iz = Iz(ad: izAdi(o.silah, SilahVeri.tablo[o.silah.rawValue][HareketAd.hava3.rawValue]), no: o.hareketNo) } }; o.kare = h.hazirlik + 1; cakmaHavada(); return }
            if h.kendiY == nil { o.vy = max(o.vy, -100) } else if o.kare > 14 { o.vy = o.vy * 8 / 10 }
            if o.silah == .tokmak, o.ad == .yet2, let q = d.filter({ $0.canli && !$0.gizli && abs($0.x - o.x) < px(210) && $0.y < o.y + px(20) }).min(by: { abs($0.x - o.x) < abs($1.x - o.x) }) { o.vx = sinirla((q.x - o.x) / max(3, h.hazirlik - o.kare), -2300, 2300) }      // meteor yaklaşır
        }
        let savur = max(0, h.hazirlik - 2)
        if o.kare == savur && !h.dalis {
            switch h.sinif { case .hafif: ses("savur", cesit: 4); case .ucuncu: ses("savur_orta", cesit: 2); default: ses("savur_agir", cesit: 2) }
        }
        for m in h.mermi where m.kare == o.kare { oyuncuMermisi(m); if m.tur == .hilal, geli(.tirpan, 0) { oyuncuMermisi(m, yon: -o.yon) } }
        if o.silah == .testere, o.ad == .agir { testereAdim(h); if o.hal != .hareket { return } }
        if o.silah == .tabut, o.ad == .yet2, o.kare < h.hazirlik + h.etkin { o.dokunulmaz = max(o.dokunulmaz, 3) }      // gömü
        if o.kare == h.hazirlik, imz.calinti > 0, !o.ad.yetenek, !o.son { bicakAt() }
        if o.kare == h.hazirlik { kuralTemas(h) } else if o.kare == h.hazirlik + h.etkin { kuralSon() }
        if o.kare == h.hazirlik {
            if h.kutu.x1 > h.kutu.x0 { iz = Iz(ad: izAdi(o.silah, h), no: o.hareketNo) }
            if h.sinif == .agir && h.yon == .asagi && !h.dalis { let u = min(56, h.kutu.x1 - 26); efekt("dalga", o.x + o.yon * px(u), o.y, o.yon, 3); efekt("toz_buyuk", o.x + o.yon * px(u - 6), o.y, o.yon, 4); sars(o.silah == .tokmak ? 2 : 1, 0, -1); ses("yer_vur", siddet: 70) }
            if o.ad == .hasat { sars(2, o.yon, 0) }
            if o.ad == .agir, o.agirDolu, nit.etki.contains(.mezarTasi) { patlamaEkle(o.x + o.yon * px(50), o.y + px(14), 58, nit.buyut(26, .mezarTasi), gecikme: 90, ruh: true, denge: nit.buyut(40, .mezarTasi), tas: true) }
        }
        if o.kare >= h.hazirlik && o.kare < h.hazirlik + h.etkin {
            if h.tekrar > 0, o.kare > h.hazirlik, (o.kare - h.hazirlik) % h.tekrar == 0 { o.vurulanlar = []; if h.kutu.x1 > h.kutu.x0 { iz = Iz(ad: izAdi(o.silah, h), no: o.hareketNo) }; ses(h.sinif == .hafif ? "savur" : "savur_orta", cesit: 2, siddet: 70) }
            vuruslariBul()
        }
        o.kare += 1
        if o.ad == .hafif2 && o.kare == h.hazirlik + h.etkin && o.isabet && o.silah == .tirpan { o.parlamaSayac = 0 }
        if o.kare >= h.boy {
            if o.ad == .hafif1 || o.ad == .hafif2 || o.ad == .gecis { o.zincirSayac = o.silah == .can ? 30 : 14 }
            if o.ad == .yet1, o.silah == .yumruk, o.isabet { o.zincir = 2; hareketBasla(.hafif3); return }      // yüz yumruğun son vuruşu
            serbest()
        }
    }
    func izAdi(_ s: SilahAd, _ h: Hareket) -> String { s == .tirpan ? (h.iz ?? h.gorsel) : s.on + "_" + (h.iz ?? h.gorsel) }
    /// Çakarken havadaki düşmanı da yere indirir; mızrakla düşmana değince yukarı seker.
    func cakmaHavada() {
        let h = o.h, k = (h.seker ? Kutu(-16, -14, 16, 30) : Kutu(-14, -18, 58, 58)).tasi(piksel(o.x), piksel(o.y), o.yon)
        for i in d.indices where d[i].canli && !d[i].gizli && (h.seker || d[i].y > d[i].zem + px(6)) && !o.vurulanlar.contains(d[i].no) && k.kesisir(d[i].govdeK) {
            o.vurulanlar.append(d[i].no); vur(i, kaynak(h, o.ad), asagi: true)
            if h.seker { o.hal = .hava; o.kare = 0; o.cakmaDus = false; o.vy = 1330; o.havaZincir = 0; o.ciftHak = true; o.zem = zeminAl(o.x, o.y, px(7)); izKopar(); efekt("halka_yer", o.x, o.y, 1, 2); return }
        }
        kirVurus(k)
    }
    var karsilaAcik: Bool { o.hal == .karsila && o.karsilaAni == 0 && o.kare < ayar.zorluk.karsilaPencere + nit.karsilaEk }
}
