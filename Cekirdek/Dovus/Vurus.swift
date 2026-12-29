// Vuruş: oyuncunun düşmana, düşmanın oyuncuya değmesi. Hissin bütün katmanları aynı karede, tek yerde (docs/DOVUS.md §8).
struct Kaynak {
    var h: Hareket, ad: HareketAd, silah: SilahAd
    var crit = false, yon = 1, x = 0, y = 0, yuzde = 100
    var dogrudan = true          // oyuncunun kendi eliyle: duraksama ve asılı kalma ona da işler
    var no = 0, dolu = true, karsilik = false, havadan = false
    var hayalet = false          // çağrılan hayalet: Ruh da öz de biriktirmez
    var alan = false, donus = false, ok = 0      // silah kuralı: alan vuruşu kuralı yeniden işletmez · dönen çark · saplanacak ok
    var etiket = ""
}
extension Dunya {
    func kaynak(_ h: Hareket, _ ad: HareketAd) -> Kaynak { Kaynak(h: h, ad: ad, silah: o.silah, crit: o.crit, yon: o.yon, x: o.x, y: o.y, no: o.hareketNo, dolu: ad != .agir || o.agirDolu, karsilik: o.karsilikVurus, havadan: o.y > o.zem) }

    // MARK: oyuncunun vuruşu
    func vuruslariBul() {
        let h = o.h
        guard h.kutu.x1 > h.kutu.x0 else { return }
        var kt = h.kutu; if let b = bicim(), !o.ad.yetenek, !o.son { kt.x1 += b.menzil }
        let k = kt.tasi(piksel(o.x), piksel(o.y), o.yon)
        let l = d.indices.filter { d[$0].canli && !d[$0].gizli && !o.vurulanlar.contains(d[$0].no) && k.kesisir(d[$0].govdeK) }
        for i in l {
            o.vurulanlar.append(d[i].no); var s = kaynak(h, o.ad)
            switch SilahVeri.bilgi[o.silah.rawValue].crit {
            case .arkadan: if d[i].yon == s.yon && !s.crit && !o.ad.hava && d[i].hal != .sersem && d[i].hal != .yerde { s.crit = true }
            case .uc: let g = d[i].govdeK, u = s.yon > 0 ? k.x1 - g.x0 : g.x1 - k.x0; if u <= 17 && !o.son { s.crit = true; ucDegdi() }
            case .cokluk: if l.count >= 2 { s.crit = true }
            default: break
            }
            vur(i, s)
        }
        if !h.havada || !l.isEmpty { kirVurus(k) } else { kirVurus(k) }
    }
    static func ust(_ s: VurusSinif) -> VurusSinif { s == .hafif ? .ucuncu : (s == .ucuncu ? .agir : s) }

    func vur(_ i: Int, _ k: Kaynak, asagi: Bool = false) {
        let h = k.h, ad = k.ad, q = d[i], v = q.v
        let yone = ad == .hasat || h.dalis ? (q.x >= k.x ? 1 : -1) : k.yon
        let onden = q.yon == -yone
        let degX = k.dogrudan ? (q.x * 3 + k.x) / 4 : q.x, degY = q.y + px(v.govde.y1 * (h.yon == .yukari ? 66 : h.yon == .orta ? 58 : 48) / 100)
        olcum.vurus += 1; if k.dogrudan { o.isabet = true }
        var crit = k.crit, etiket = k.etiket
        if q.uyku { d[i].uyku = false; d[i].bekleme = 24; crit = true; etiket = "PUSU"; seckinUyandi(i) }
        if q.im.kopya != 0 { dagil(i); soz("KOPYA", q.x, q.y + px(58)); ses("kaybol", siddet: 70, x: q.x); if k.dogrudan { o.donma = max(o.donma, ayar.his.dondur(2)) }; return }
        if q.im.selam > 0 { d[i].im.selam = 0; crit = true; etiket = "HİLE"; d[i].denge += ImzaVeri.hileDenge; hile(i) } else if imz.duello != 0 && imz.duello != q.no { hile(i) } else if q.tur != .kukla { imz.saldirdi = true }
        // uyum: aynı hareketi üst üste yiyen orta/ağır düşman beşincide siper alır
        let imza = ad.rawValue + k.silah.rawValue * 32
        if d[i].sonHareket == imza { if d[i].uyumNo != k.no { d[i].ayniSayi += 1 } } else { d[i].sonHareket = imza; d[i].ayniSayi = 1 }
        d[i].uyumNo = k.no
        if v.sinif == .orta && q.tur != .kukla && d[i].ayniSayi > DusmanVeri.uyumEsik && [.dolan, .yaklas, .vuruldu].contains(q.hal) { d[i].sersemSure = 34; d[i].ayniSayi = 0; gec(i, .siper); d[i].yon = -yone }
        // ◯: hazırlığı denge hasarı ya da bozan yetenek kırar, hafif vuruş kesmez
        let bozuyor = q.hal == .saldiri && q.s.isaret == .boz && q.kare < q.s.hazirlik, bozan = bozuyor && ad == SilahVeri.bilgi[k.silah.rawValue].bozan
        if q.im.pusu > 0, onden, !bozan, h.sinif != .sonVurus { karsiKoy(i, yone, degX, degY, dogrudan: k.dogrudan); return }      // muhafız ilk vuruşu karşılar
        // ağıtçının kalkanı: vuruşu yutar
        if q.koruma > 0 && h.sinif != .sonVurus && !bozan {
            d[i].koruma -= h.sinif == .hafif ? 1 : 2; if d[i].koruma <= 0 { d[i].koruma = 0; efekt("kirik", q.x, degY, yone, 3); ses("kalkan_ac", x: q.x) }
            engellendi(i, yone, degX, degY, dogrudan: k.dogrudan); return
        }
        // kalkan
        if d[i].kalkanli && onden && !bozan {
            if h.sinif != .sonVurus && q.im.es != 0 { if h.sinif == .agir { soz("DUVAR", q.x, q.y + px(60)) }; engellendi(i, yone, degX, degY, dogrudan: k.dogrudan); return }      // omuz omuza: önden açılmaz
            if h.sinif == .agir || h.sinif == .sonVurus {
                d[i].kalkan = DusmanVeri.kalkanAcik; d[i].sersemSure = DusmanVeri.kalkanAcik; ses("kalkan_ac", x: q.x); efekt("kirik", q.x - yone * px(8), q.y + px(24), yone, 3)
            } else { engellendi(i, yone, degX, degY, dogrudan: k.dogrudan); return }
        }
        // hasar: bütün yüzdeler bir arada, tek yuvarlama
        var yuz = nit.hasar * nit.silah[k.silah.rawValue] / 100 * SilahVeri.guc[k.silah.rawValue] * k.yuzde / 100, denge = h.denge * (k.dolu ? 100 : 70) / 100 * nit.denge / 100
        func kat(_ y: Int) { yuz = yuz * y / 100 }
        let (kh, kd) = kuralYuzde(k); kat(kh); denge = denge * kd / 100
        if !k.dolu { kat(70) }
        if h.sinif == .agir || ad == .agir2 { kat(nit.agir); if nit.tilsim.contains(.agirZincir) { denge = denge * 115 / 100 } }
        if k.havadan { kat(nit.hava) }
        if !onden && ad != .hasat { kat(nit.arka); if nit.etki.contains(.sessizAdim) { denge = denge * nit.buyut(200, .sessizAdim) / 100 } }
        if esikte { kat(100 + nit.buyut(RuhVeri.esikHasar, .esikte)) }
        if ad == .hasat { kat(o.hasatGuc) }
        if v.boss { let (a, b, c) = bossYuzde(i, k); kat(a); denge = denge * b / 100; if etiket.isEmpty { etiket = c } }
        if k.karsilik { kat(nit.karsilik); if etiket.isEmpty { etiket = "KARŞILIK" } }
        if ad.yetenek { kat(nit.yetenek); kat(KuralVeri.yetenekHasar * dengeDene.yet / 100); denge = denge * KuralVeri.yetenekDenge / 100 }
        if nit.tilsim.contains(.oluGoz) && o.can * 100 < nit.can * 35 { kat(100 + nit.buyut(30, Kume.adak)) }
        if nit.tilsim.contains(.sessizYemin) { kat(100 + nit.buyut(GizliVeri.yeminEn, .biriktiren) * o.yemin / GizliVeri.yeminSure) }
        if nit.tilsim.contains(.ilkKan) && q.can == q.enCok { kat(100 + nit.buyut(50, .sirt)) }
        if q.durum[2] > 0 { kat(100 + 7 * q.kanYigin) }
        var kirilma = false
        if q.durum[1] > 0 && (h.sinif == .agir || h.sinif == .sonVurus) { kat(150); kirilma = true; d[i].durum[1] = 0; etiket = "KIRILMA" }
        if q.durum[3] > 0 { denge = denge * 150 / 100 }
        if crit { kat(nit.crit); olcum.crit += 1; if etiket == "PUSU" && nit.etki.contains(.sessizAdim) { kat(300 * 100 / nit.crit) } }
        if q.uyku, q.tur == .yalan { kat(ImzaVeri.yalanPusu); etiket = "YALANI BİTTİ" }
        if v.kabuk > 0 && q.hal != .sersem && !q.im.silahsiz { kat(100 - v.kabuk) }
        if q.im.zirh > 0 && q.hal != .sersem { kat(100 - ImzaVeri.zirhKes) }
        if q.im.donuk { kat(100 - ImzaVeri.heykelHasar); denge = denge * ImzaVeri.heykelDenge / 100 }
        if q.huy == .zirhli && q.hal != .sersem { kat(100 - SeckinHuy.kabuk) }
        if koruyan(q) != nil { kat(100 - SeckinHuy.koruma); if etiket.isEmpty, q.canSayac == 0 { etiket = "KORUNUYOR" } }
        if q.hal == .yerde, !(nit.etki.contains(.yereMihla) && (q.kare < 0 || h.sinif == .agir)) { kat(50) }      // mıhlanan yerde de tam hasar yer
        var hasar = max(h.hasar > 0 ? 1 : 0, (h.hasar * yuz + 5000) / 10000)
        if ad == .infaz && q.no == o.infazHedef { olcum.infaz += 1; hasar = v.boss ? max(hasar, q.enCok * 12 / 100) : max(hasar, q.can); if nit.tilsim.contains(.kanTasi) { iyiles(nit.buyut(10, .cagiran)) } }
        if nit.tilsim.contains(.aclik), k.dogrudan { vurSayac += 1; if vurSayac % 12 == 0 { iyiles(nit.buyut(3, Kume.adak)) } }
        if k.dogrudan, o.adakSure > 0, o.adakBorc > 0 { let g = min(o.adakBorc, nit.buyut(RuhVeri.borcGeri, .kanBorcu)); o.adakBorc -= g; iyiles(g) }
        if ad == .hasat, q.durum[2] > 0 { iyiles(6); etiket = "HASAT" }
        if q.tur == .ayna { hasar = 0; etiket = "CAN DEĞİL, CEVAP" }
        if k.havadan && q.hal == .saldiri && q.kare < q.s.hazirlik && nit.etki.contains(.dususCiz) { denge += v.dengeEnCok / 2 }
        let esik = v.dengeEnCok
        d[i].can -= hasar; d[i].canSayac = HisVeri.canErimeKare; d[i].gorunCubuk = 200; olcum.verilen += hasar; if v.boss { canKilit(i) }
        if q.hal != .sersem { d[i].denge += denge; d[i].dengeSayac = 0 }
        let olur = d[i].can <= 0 && q.tur != .kukla
        if q.tur == .kukla { d[i].can = max(d[i].can, 1); d[i].salinim = 90 }
        if bozuyor { d[i].bozDenge += denge }
        let bozuldu = bozuyor && !olur && (bozan || d[i].bozDenge >= q.s.boz)
        let kirilir = bozuldu || !olur && d[i].denge >= esik && q.hal != .sersem && q.tur != .kukla
        let sinif = olur && h.sinif != .sonVurus ? Dunya.ust(h.sinif) : h.sinif
        hisUygula(i, sinif, crit: crit, yone: yone, x: degX, y: degY, yon: h.yon, malzeme: v.malzeme, agiz: SilahVeri.bilgi[k.silah.rawValue].agiz, dogrudan: k.dogrudan)
        if kirilma { parcaSac(degX, degY, 16, .buz, yone, guc: 3); ses("buz_kir", x: q.x); patlamaEkle(q.x, degY, 44, 8, gecikme: 1, ruh: false, denge: 20, buz: true) }
        sayiEkle(hasar, q.x + px(gorselRast.arasi(-5, 5)), q.y + px(v.govde.y1 + 4), crit: crit || h.sinif == .sonVurus, etiket)
        if !k.hayalet { ruhKazan(ad, h.sinif, silah: k.silah); ozEkle(i, k.silah, h.sinif) }
        if ad == .gecis, !k.alan { durumYay(i) }      // Geçiş Vuruşu özün etkisini yakındakilere taşır
        // tepki
        let itme = (h.itme ?? HisVeri.tablo[sinif]!.itme) * (crit ? HisVeri.critItmeYuzde : 100) / 100
        let vx = yone * itme * BIR / 5
        d[i].poz = h.yon; d[i].ardisik += 1
        if (k.silah == .tokmak && itme >= 12 || itme >= 30) && !v.boss && v.sinif != .agir { d[i].carpan = 34; d[i].carpHasar = k.silah == .tokmak ? 30 : 14 }
        if olur { oldur(i, yone, sinif, firlat: h.firlat, silah: k.silah); return }
        if h.cek, k.silah == .zincir, k.dogrudan { bagla(kanca: i) }
        if bozuldu { bozulduEtki(i); if bozan, k.silah == o.silah { iadeEt(q.x, q.y + px(v.govde.y1 + 18)) } }
        if kuralVurdu(i, k, arkadan: !onden) || !d[i].canli || d[i].hal != q.hal { return }      // kural düşmanı aldı (çekti, biçti)
        if kirilir { dengeKir(i, yone); return }
        if q.im.asili, q.tur == .madenci { ipKes(i, yone); return }
        if ad == .infaz, q.v.boss { d[i].denge = 0; d[i].dengeSayac = 0; if evreDene(i) { return }; d[i].sersemSure = 58; d[i].bekleme = 24; d[i].poz = .asagi; gec(i, .vuruldu); d[i].vx = yone * 1100; return }      // infaz boss'u savurur, denge baştan dolar
        if q.v.boss, evreDene(i) { return }
        let havadaMi = q.hal == .havada
        if h.cek, !havadaMi, !bozuyor { cek(i, yone, k.silah); return }
        switch q.hal {
        case .havada:
            d[i].havaVurus += 1
            let f = h.firlat * max(0, 100 - DusmanVeri.havadaKisalma * d[i].havaVurus) / 100
            d[i].vy = asagi || h.firlat < 0 ? -1900 : f; d[i].vx = asagi ? 0 : vx / 3 + yone * 60
            if k.dogrudan && !asagi && h.havada { o.vy = OyuncuVeri.havaAsili; if h.firlat < 0 { o.vy = 500 } }
            if h.itme.map({ $0 >= 60 }) ?? false { d[i].vx = yone * 2500; d[i].vy = 420 }
        case .sersem, .kukre: d[i].vx = vx / 3
        case .yerde: d[i].vx = vx; if nit.etki.contains(.yereMihla) && h.sinif == .agir { d[i].kare = -nit.buyut(60, .yereMihla) }
        default:
            // ağır sınıf: sarsılmaz, yalnız silkinir; dengesi kırılınca açılır
            if v.sinif == .agir || bozuyor || q.im.asili || q.im.donuk || q.im.zirh > 0 && h.sinif == .hafif || (q.hal == .saldiri && q.s.zirhli) { d[i].irkil = 6; cukuraIt(i, yone, h.sinif); if !q.saldiriyor && q.hal != .sicra { d[i].vx = vx / 4 }; if h.havada && k.dogrudan && !o.yerde { o.vy = max(o.vy, OyuncuVeri.havaAsili) }; break }
            if (h.itme.map { $0 >= 60 } ?? false) { d[i].vy = 620; d[i].y = max(q.y, q.zem + 1); d[i].vx = yone * 2500; d[i].havaVurus = 0; d[i].carpan = 40; gec(i, .havada); break }      // fırlatma
            if h.firlat > 0 && v.sinif == .hafif || h.firlat > 0 && v.sinif == .orta && q.tur != .kukla && !(v.onuKapali && onden && d[i].kalkan == 0) {
                if q.havaBagisik == 0 { d[i].vy = h.firlat; d[i].y = max(q.y, q.zem + 1); d[i].vx = yone * 90; d[i].havaVurus = 0; gec(i, .havada); break }
            }
            // ağır vuruş hafif düşmanı yerden keser
            if h.sinif == .agir && v.sinif == .hafif && k.dolu { d[i].vy = 820; d[i].y = max(q.y, q.zem + 1); d[i].vx = yone * 760; d[i].havaVurus = 1; gec(i, .havada); break }
            // kararlılık: orta sınıf bütün hazırlıkta, hafif sınıf son karelerde hafif vuruşla kesilmez (yine de tepki verir)
            if h.sinif == .hafif && q.saldiriyor && (v.sinif != .hafif || q.ofke || q.kare >= q.s.hazirlik - DusmanVeri.kararli) { d[i].vx = 0; break }
            if d[i].ardisik > 7 && q.tur != .kukla { d[i].ardisik = 0; if v.uzak && v.ucan == 0 { sicra(i) } else { d[i].sersemSure = 26; d[i].vx = yone * 700; gec(i, .siper) }; break }
            d[i].sersemSure = d[i].kalkan == DusmanVeri.kalkanAcik ? DusmanVeri.kalkanAcik : [16, 20, 32, 30, 40][sinif.rawValue]
            if d[i].ardisik >= 3 && h.sinif == .ucuncu && q.tur != .kukla { d[i].ofke = true; d[i].sersemSure = 12 }
            let acildi = d[i].kalkan == DusmanVeri.kalkanAcik      // açılan kalkan yakında kalır: ardından gelen kombo ödüldür
            d[i].vx = acildi ? vx * 2 / 5 : vx; gec(i, acildi ? .acik : .vuruldu)
            if h.havada && k.dogrudan && !o.yerde { o.vy = max(o.vy, OyuncuVeri.havaAsili) }
        }
    }
    /// Kanca ve tabut kapağı: hafifi önüne getirir. Ağır yerinden oynamaz (zincirde bağlı kalır; yön + saldır ona uçurur)
    func cek(_ i: Int, _ yone: Int, _ s: SilahAd) {
        let q = d[i]
        if q.im.asili { ipKes(i, -yone); return }
        if q.v.sinif == .agir || q.v.boss {
            d[i].irkil = 8
        } else {
            let hedef = o.x + yone * px(40); d[i].sersemSure = s == .zincir && bicimi(.zincir, 1) ? 110 : 46; d[i].poz = .orta; gec(i, .vuruldu); d[i].cekKare = 9; d[i].vx = (hedef - q.x) / 9; d[i].yon = -yone
            if q.v.ucan > 0 { d[i].vy = (o.y + px(20) - q.y) / 9 }
        }
        efekt("kiv_orta", q.x, q.y + px(26), -yone, 3); ses("zincir_cek", x: q.x)
    }
    /// Alan etkisi, patlama, çarpma: silah hareketi olmadan vuruş
    func alanVurusu(_ i: Int, hasar: Int, denge: Int, sinif: VurusSinif, yone: Int, firlat: Int = 0, etiket: String = "", silah: SilahAd? = nil) {
        guard d[i].canli, !d[i].gizli else { return }
        if d[i].uyku { d[i].uyku = false }
        let h = Hareket(gorsel: "", hazirlik: 0, etkin: 1, toparlanma: 0, tut: [], kutu: Kutu(0, 0, 0, 0), hasar: hasar, denge: denge, sinif: sinif, yon: .orta, firlat: firlat)
        var k = Kaynak(h: h, ad: .gecis, silah: silah ?? o.silah, yon: yone, x: d[i].x - yone * px(20), y: d[i].y, dogrudan: false, no: -kare); k.alan = true; k.etiket = etiket; vur(i, k)
    }
    func iyiles(_ v: Int) { guard o.hal != .olu, o.can < nit.can else { return }; o.can = min(nit.can, o.can + v); o.gecikenCan = max(o.gecikenCan, o.can); parcaSac(o.x, o.y + px(24), 5, .ruh, 0, yavas: true) }

    /// §8: bir vuruşun değdiği karede duraksama, sarsıntı, parlama, parçacık, ses ve titreşim hep birlikte.
    func hisUygula(_ i: Int, _ s: VurusSinif, crit: Bool, yone: Int, x: Int, y: Int, yon: VurusYon, malzeme: Malzeme, agiz: Agiz = .kes, dogrudan: Bool = true) {
        let r = HisVeri.tablo[s]!
        if dogrudan { o.donma = max(o.donma, ayar.his.dondur(r.vuran + (crit ? HisVeri.critVuran : 0))) }      // kalabalıkta toplanmaz
        d[i].donma = max(d[i].donma, ayar.his.dondur(r.vurulan + (crit ? HisVeri.critVurulan : 0)))
        d[i].parla = HisVeri.parlamaKare
        sars(r.sarsinti + (crit ? HisVeri.critSarsinti : 0), yone, yon == .yukari ? 1 : (yon == .asagi ? -1 : 0))
        efekt(r.kivilcim, x, y, yone, s == .hafif ? 2 : 3)
        if crit { efekt("kiv_crit", x, y, yone, 3); ses("crit", x: x) }
        let t: ParcaTur = [.kemik: .kemik, .et: .et, .zirh: .zirh, .tas: .tas, .ahsap: .ahsap][malzeme]!
        parcaSac(x, y, r.parca, t, yone, guc: s == .hafif ? 1 : (s == .ucuncu ? 2 : 3), yukari: yon == .yukari ? 2 : (yon == .asagi ? 0 : 1)); if crit { parcaSac(x, y, 5, .kor, yone, guc: 3) }
        if s == .sonVurus { olaylar.append(Olay(ses: "_sus", siddet: 6)); sonra(6, Olay(ses: "son_vurus")); sonra(6, Olay(ses: "vur_" + malzeme.rawValue, cesit: gorselRast.arasi(0, 3), perde: 82)) }
        else {
            ses(s == .hafif ? "temas" : "temas_agir", cesit: 4, x: x); ses("vur_" + malzeme.rawValue, cesit: 4, siddet: s == .hafif ? 80 : 100, x: x)
            if agiz != .kes { ses("agiz_" + agiz.rawValue, cesit: 3, siddet: s == .hafif ? 70 : 100, x: x) }
            if r.bas > 0 { ses("bas", siddet: r.bas, x: x) }
            if s == .agir { ses("cinlama", siddet: 60, x: x) }
        }
        titre(crit ? .cift : r.titresim)
        // denetim: katmanlardan biri eksikse say
        if dogrudan && o.donma == 0 || d[i].donma == 0 || efektler.last == nil || (r.sarsinti > 0 && sarsKare == 0 && ayar.his.sarsintiYuzde > 0) { olcum.eksikVurus += 1 }
    }
    func engellendi(_ i: Int, _ yone: Int, _ x: Int, _ y: Int, dogrudan: Bool = true) {
        if dogrudan { o.donma = max(o.donma, ayar.his.dondur(4)); oyuncuIt(-yone * px(3)) }
        d[i].donma = max(d[i].donma, ayar.his.dondur(3)); d[i].parla = 1
        d[i].denge += 7; d[i].dengeSayac = 0; d[i].gorunCubuk = 200; if d[i].hal == .dolan { d[i].vx = yone * 200; ite(i, yone * px(2)) }
        efekt("kiv_engel", d[i].x - yone * px(11), y, yone, 2); parcaSac(d[i].x - yone * px(11), y, 5, .kor, -yone, guc: 2); sars(1, -yone, 0)
        ses("kalkan", cesit: 4, x: x); titre(.hafif)
        let bozuyor = d[i].hal == .saldiri && d[i].s.isaret == .boz && d[i].kare < d[i].s.hazirlik; if bozuyor { d[i].bozDenge += 7 }
        if bozuyor, d[i].bozDenge >= d[i].s.boz { bozulduEtki(i); if d[i].hal != .sersem { dengeKir(i, yone) } } else if d[i].denge >= d[i].v.dengeEnCok { dengeKir(i, yone) }
    }
    /// ◯ kırıldı: halka dağılır, düşman açılır (ardından dengeKir)
    func bozulduEtki(_ i: Int) { olcum.bozma += 1; efekt("halka", d[i].x, d[i].y + px(d[i].v.govde.y1 + 14), 1, 3); parcaSac(d[i].x, d[i].y + px(d[i].v.govde.y1 + 14), 10, .kor, 0, guc: 2); ses("boz_kir", x: d[i].x); titre(.cift); if d[i].v.boss { bossBozuldu(i) } }
    func dengeKir(_ i: Int, _ yone: Int) {
        if d[i].tur == .ayna { d[i].denge = 0; return }
        if d[i].im.asili { d[i].denge = d[i].v.dengeEnCok; ipKes(i, yone); return }      // düşünce açılır
        if d[i].tur == .nobetci, !d[i].im.kirik { d[i].im.kirik = true; d[i].im.donuk = false; parcaSac(d[i].x, d[i].y + px(30), 22, .buz, yone, guc: 3); ses("buz_kir", x: d[i].x); soz("BUZU KIRILDI", d[i].x, d[i].y + px(66)) }
        d[i].im.pusu = 0; d[i].im.selam = 0; d[i].im.dalgic = false
        d[i].denge = d[i].v.dengeEnCok; d[i].kalkan = 0; d[i].vx = yone * (d[i].v.boss ? 300 : 700); d[i].havaVurus = 0; d[i].ardisik = 0; d[i].gorunmez = false
        if d[i].v.ucan == 0, d[i].y > d[i].zem { d[i].y = d[i].zem; d[i].vy = 0 }
        d[i].yon = -yone; gec(i, .sersem); efekt("kirik", d[i].x, d[i].y + px(28), 1, 3); ses("denge_kir", x: d[i].x); parcaSac(d[i].x, d[i].y + px(30), 8, .kor, 0, guc: 2)
        if d[i].v.boss { yavasHepsi = max(yavasHepsi, 24); sars(3, yone, 0); efekt("halka", d[i].x, d[i].y + px(40), 1, 4) }
        if nit.etki.contains(.kemikKalkan) { o.kalkan = true; efekt("halka", o.x, o.y + px(24), 1, 2) }
    }
    func oldur(_ i: Int, _ yone: Int, _ s: VurusSinif, firlat: Int, silah: SilahAd? = nil) {
        let boss = d[i].v.boss
        d[i].can = 0; d[i].infazla = s == .sonVurus || boss; d[i].gorunmez = false; let durum = d[i].durum; gec(i, .olu); d[i].denge = 0; d[i].im.asili = false; d[i].im.dalgic = false
        d[i].vx = yone * (boss ? 200 : s == .sonVurus ? 1000 : s == .agir ? 1150 : 620); d[i].vy = s == .hafif || boss ? 0 : max(500, firlat / 2); d[i].y = max(d[i].y, d[i].vy > 0 ? d[i].zem + 1 : d[i].zem); d[i].yon = -yone
        let zirh = d[i].v.malzeme == .zirh
        parcaSac(d[i].x, d[i].y + px(24), s == .sonVurus || boss ? 26 : 12, zirh ? .zirh : .kemik, yone, guc: 3); parcaSac(d[i].x, d[i].y + px(26), 8, .ruh, 0, yavas: true)
        ses(d[i].tur == .ayna ? "ayna_kir" : "olum_" + d[i].v.gorsel, x: d[i].x)
        kah.oldurme += 1; if kuyu != nil { kuyu!.bicilen += 1 }; ahenkEkle(boss ? 200 : 20)
        if !boss { imzaOldu(i, yone) }
        // ağaç
        if nit.guc10 { for j in d.indices where j != i && d[j].canli && abs(d[j].x - d[i].x) < px(90) && abs(d[j].y - d[i].y) < px(50) { d[j].denge = min(d[j].v.dengeEnCok - 1, d[j].denge + 15) } }
        if o.y > o.zem && nit.etki.contains(.ucurumDansi) { o.hak = nit.kacinHak; o.ciftHak = true; o.havaZincir = 0 }
        if esikte { iyiles(nit.buyut(RuhVeri.esikCan, .esikte)) }
        if !boss, d[i].tur != .kukla { sonOlen = d[i].tur }
        // özün son sözü: yanan ateşini sıçratır, kanayan kanını bırakır, sarsılan Ruh bırakır
        if durum[0] > 0 { for j in d.indices where j != i && d[j].canli && !d[j].uyku && abs(d[j].x - d[i].x) < px(EtkiVeri.sicrama) && abs(d[j].y - d[i].y) < px(50) { birik(j, .kor, EtkiVeri.sicrayan) } }
        if durum[2] > 0 { alanEkle(d[i].x, d[i].y, 26, .kan, 300) }
        if durum[3] > 0 { ruhEkle(EtkiVeri.canRuh) }
        if nit.tilsim.contains(.kemikZar) && rast.yuzde(nit.buyut(15, .cagiran)) { ruhEkle(100) }
        if s == .sonVurus && o.ad == .infaz {
            if nit.etki.contains(.sonVurusSarsar) { for j in d.indices where j != i && d[j].canli && abs(d[j].x - d[i].x) < px(100) && abs(d[j].y - d[i].y) < px(60) { let y = d[j].x >= d[i].x ? 1 : -1; alanVurusu(j, hasar: nit.buyut(6, .sonVurusSarsar), denge: nit.buyut(30, .sonVurusSarsar), sinif: .ucuncu, yone: y) }; efekt("halka_yer", d[i].x, d[i].y, 1, 3) }
            if hayaletVar, !boss { hayaletKaldir(d[i].tur, d[i].x, d[i].zem) }
            if nit.etki.contains(.geceYarisi), o.yon == -d[i].yon, let j = d.indices.filter({ $0 != i && d[$0].canli && !d[$0].uyku && abs(d[$0].x - o.x) < px(230) && abs(d[$0].y - o.y) < px(40) }).min(by: { abs(d[$0].x - o.x) < abs(d[$1].x - o.x) }) { golge(); o.x = sinirla(d[j].x - d[j].yon * px(32), px(solSinir + 12), px(sagSinir - 12)); o.yon = d[j].yon; o.critHazir = 60; ses("yetenek") }
        }
        if boss { yavasHepsi = 70; sahneKare = 70; patlamaGorsel(d[i].x, d[i].y + px(40)); titre(.son); mermiSustur() }
        else if sahne > 0 || disaridan, !d.contains(where: { $0.hal != .olu && !$0.uyku && abs($0.x - o.x) < px(330) }) { yavasHepsi = HisVeri.sonDusmanYavas * 2 }
    }
    func geriVur(_ i: Int, _ m: Mermi) {
        let hs = min(Mermi.geriHasar * (nit.etki.contains(.okuGeriYolla) ? nit.buyut(200, .okuGeriYolla) : 100) / 100, d[i].v.boss ? 60 : 999)
        d[i].can -= hs; if d[i].v.boss { canKilit(i) }; d[i].canSayac = HisVeri.canErimeKare; d[i].gorunCubuk = 200; d[i].poz = .yukari; if d[i].uyku { d[i].uyku = false }
        let y = m.vx > 0 ? 1 : -1, od = o.donma
        hisUygula(i, .ucuncu, crit: false, yone: y, x: d[i].x, y: m.y, yon: .yukari, malzeme: d[i].v.malzeme); o.donma = od
        sayiEkle(hs, d[i].x, d[i].y + px(d[i].v.govde.y1 + 4), crit: true, "GERİ")
        if d[i].can <= 0 { oldur(i, y, .agir, firlat: 900) } else if d[i].v.boss { d[i].denge += 60; if d[i].denge >= d[i].v.dengeEnCok { dengeKir(i, y) } } else { dengeKir(i, y) }
    }
    func ruhKazan(_ ad: HareketAd, _ s: VurusSinif, silah: SilahAd) {
        let im = ad.rawValue + silah.rawValue * 32, ayni = o.sonHareketler.filter { $0 == im }.count
        let baska = o.sonHareketler.last.map { $0 / 32 != silah.rawValue } ?? false
        o.sonHareketler.append(im); if o.sonHareketler.count > 5 { o.sonHareketler.removeFirst() }
        ahenkEkle([7, 12, 20, 0, 34][s.rawValue] * [100, 60, 30, 12, 6, 6][min(5, ayni)] / 100 * (baska ? 150 : 100) / 100)
        if ad == .hasat || ad.yetenek { return }
        let e = [14, 22, 32, 0, 40][s.rawValue] * [100, 55, 25, 10, 5, 5][min(5, ayni)] / 100
        ruhEkle(e * nit.ruh / 100)
    }
    func ruhEkle(_ e: Int) { if sustu { return }; let once = o.ruh / 100; tasir(o.ruh + e - OyuncuVeri.ruhEnCok); o.ruh = min(OyuncuVeri.ruhEnCok, o.ruh + e); if o.ruh / 100 > once { ses("ruh", perde: 90 + 6 * (o.ruh / 100)) } }

    // MARK: düşmanın vuruşu. true = sonuçlandı (değdi, karşılandı ya da kaçıldı)
    func saldiriDeger(_ k: Kutu, isaret: Isaret, hasar: Int, agir: Bool, x: Int, sahip: Int?, mermi: Int? = nil, ozel: OzelEtki? = nil) -> Bool {
        if o.hal == .olu || o.kilit > 0 || o.hal == .dinlen { return false }
        let yone = x >= o.x ? 1 : -1       // saldıranın yönü
        let hasar = max(1, hasar * hasarYuzde / 100 * bossGuc / 100 * (ogretiyor ? BossKuralVeri.ogretmeHasar : 100) / 100)
        if o.hal == .kacin && o.kare >= OyuncuVeri.dokunulmazBas && o.kare <= OyuncuVeri.dokunulmazSon + nit.dokunulmazEk {
            let eski = OyuncuVeri.govde.tasi(piksel(o.kacinX), piksel(o.y), o.yon)
            guard k.kesisir(o.govde) || k.kesisir(eski) else { return false }
            if o.kare <= OyuncuVeri.kilPayiSon && !o.kilPayiVerildi {
                if test != nil { olcerTuttu(karsila: false) }
                // ◆ karşılanabilirdi: kaçmak güvenli ama karşılığı az. ✖ ve ▼ tam ödül verir
                let kolay = isaret == .karsila; o.kilPayiVerildi = true; if !kolay || o.silah == .hancer { o.critHazir = 90 }; olcum.kilPayi += 1; yavasDusman = HisVeri.kilPayiYavas * (nit.etki.contains(.kusursuzKacin) ? nit.buyut(200, .kusursuzKacin) : 100) / (kolay ? 200 : 100); ruhEkle(kolay ? KuralVeri.kacRuh : 100); ahenkEkle(kolay ? 10 : 40); if bicimi(.yumruk, 1) { nabizVer(160) }
                efekt("halka", o.x, o.y + px(24), 1, 2); ses("kil_payi"); titre(.cift)
                if nit.etki.contains(.patlayanGolge) { patlamaEkle(o.kacinX, o.y + px(22), 60, nit.buyut(20, .patlayanGolge), gecikme: 22, ruh: true, denge: nit.buyut(24, .patlayanGolge), golge: oyuncuGorsel(), yon: o.yon) }
                if nit.tilsim.contains(.buzKalp) { for i in d.indices where d[i].canli && abs(d[i].x - o.x) < px(110) && abs(d[i].y - o.y) < px(60) { durumBaslat(i, .buz) } }
            }
            return true
        }
        guard k.kesisir(o.govde) else { return false }
        // karşıladıktan hemen sonra gelenler de çevrilir: yaylım ateşi tek basışla geri döner
        if o.hal == .karsila, o.karsilaAni > 0, o.dogruKarsila, isaret == .karsila, mermi != nil || o.yon == yone && o.savunmasiz { karsilandi(sahip, mermi, o.yon); return true }
        guard o.savunmasiz else { return false }
        if karsilaAcik && isaret == .karsila && o.yon == yone { karsilandi(sahip, mermi, yone); return true }
        if (o.hal == .siper || (o.hal == .karsila && o.karsilaAni == 0)) && o.yon == yone && (isaret == .karsila || isaret == .zipla) && !karsilaAcik {
            if test != nil { olcerYedi(isaret, ters: false, siper: true) }
            let tabut = o.silah == .tabut, dayandi = tabut && sakla(hasar), h = dayandi ? 0 : hasar * (100 - nit.siperKesme) / 100
            if !tabut { o.siperDenge -= hasar * 2 }; o.vx = nit.etki.contains(.siperdenItme) ? 0 : -yone * 700; o.donma = ayar.his.dondur(4); if let i = sahip { d[i].donma = ayar.his.dondur(4) }
            efekt("kiv_engel", o.x + yone * px(14), o.y + px(26), yone, 2); ses("siper", cesit: 2); titre(.hafif); sars(1, -yone, 0); if !dayandi { canAl(h) } else if isaret == .karsila, let i = sahip, d[i].v.boss { _ = bossKarsilandi(i, yone) }      // tabutun yuttuğu ◆ boss kuralında karşılama sayılır
            if o.hal != .olu && o.siperDenge <= 0 { o.siperDenge = 0; o.hal = .sersem; o.kare = 0; efekt("kirik", o.x, o.y + px(26), 1, 3); ses("denge_kir", perde: 80) } else if o.hal != .olu { o.hal = .siper; o.kare = 0 }
            return true
        }
        if o.kalkan { o.kalkan = false; o.dokunulmaz = 30; efekt("kirik", o.x, o.y + px(26), 1, 3); ses("kalkan_ac"); titre(.orta); parcaSac(o.x, o.y + px(26), 12, .kemik, -yone, guc: 2); return true }
        func kaydet() { if hasarTut { hasarKaydi.append((sahip.map { "\(d[$0].tur).\(d[$0].s.gorsel)#\(d[$0].kare)" } ?? mermi.map { "mermi.\(mermiler[$0].tur)#\(mermiler[$0].kare)@\(mermiler[$0].no)" } ?? "alan") + " \(isaret) | \(o.hal)\(o.hal == .hareket ? ".\(o.ad)" : "")#\(o.kare) hak\(o.hak) yön\(o.yon == yone ? "✓" : "✗")") } }
        if o.yut, o.hal == .hareket {      // tam tıkta kurulan tokmak bir vuruşu yutar
            o.yut = false; o.dokunulmaz = 10; o.donma = ayar.his.dondur(4); if let i = sahip { d[i].donma = ayar.his.dondur(7) }; olcum.yutma += 1
            efekt("kiv_engel", o.x + yone * px(12), o.y + px(28), yone, 3); efekt("halka", o.x, o.y + px(26), 1, 2); sayiEkle(0, o.x, o.y + px(56), crit: true, "YUTULDU"); ses("siper", perde: 70); ses("bas"); titre(.guclu); sars(2, -yone, 0); return true
        }
        if test != nil { olcerYedi(isaret, ters: o.yon != yone) }
        if isaret == .tut, let i = sahip { kaydet(); tutul(i, hasar); return true }
        // zırhlı hareket: acıtır ama bozmaz
        let zirhli = o.hal == .hareket && o.kare < o.h.hazirlik + o.h.etkin && !agir && (o.h.zirh || bicim()?.zirh == true && !o.ad.yetenek || (o.zirhHak && (o.ad == .agir || o.ad == .agir2) && nit.etki.contains(.zirhliAgir)))
        if let i = sahip { d[i].donma = ayar.his.dondur(5); if !d[i].ekranda { olcum.gorulmeden += 1 } }
        let tas = !zirhli && !agir && sarsilmaz      // dolu Ruh taş gibi tutar
        ahenk = ahenk / 2; o.parla = 2
        if zirhli || tas {
            if tas { o.ruh -= min(o.ruh, RuhVeri.sarsRuh * 100 / nit.buyut(100, .sarsilmaz)); parcaSac(o.x, o.y + px(26), 8, .ruh, -yone, guc: 2); ses("siper", perde: 80) } else if !o.h.zirh { o.zirhHak = false }
            o.dokunulmaz = 14; o.donma = ayar.his.dondur(3); efekt("kiv_oyuncu", o.x + yone * px(6), o.y + px(26), -yone, 2); ses("yaralan", cesit: 2, siddet: 70); titre(.orta); sars(1, -yone, 0); canAl(hasar); if let i = sahip { ruhEm(i); bossIsabet(i); imzaIsabet(i) } else if let m = mermi { bossIsabet(mermi: m) }; return true
        }
        kaydet()
        // yedin
        izKopar(); o.hal = .yarali; o.kare = 0; o.vx = -yone * (agir ? 1300 : 850); if o.y > o.zem { o.vy = 300 }
        o.donma = ayar.his.dondur(6)
        o.dokunulmaz = OyuncuVeri.dokunulmazYara; o.zincir = 0; o.zincirSayac = 0; o.yon = yone; o.ardKarsila = 0
        efekt("kiv_oyuncu", o.x + yone * px(6), o.y + px(26), -yone, 3); parcaSac(o.x, o.y + px(26), 8, .lila, -yone, guc: 2); sars(agir ? 3 : 2, -yone, 0)
        ses("yaralan", cesit: 2); ses("bas", siddet: 60); titre(agir ? .guclu : .orta); canAl(hasar); if let i = sahip { ruhEm(i); bossIsabet(i); imzaIsabet(i) } else if let m = mermi { bossIsabet(mermi: m) }
        switch ozel {
        case .cek: o.vx = yone * 1500; o.yarali_(26); ses("zincir_cek")
        case .yavaslat: o.yavas = 150
        default: break
        }
        return true
    }
    func canAl(_ h: Int) {
        let e = max(1, h * ayar.zorluk.hasarYuzde * (100 - kabukYuzde) / 10000); o.adakBorc = 0; o.adakSure = 0; o.can -= e; o.canSayac = HisVeri.canErimeKare; olcum.alinan += e; olcum.alinanVurus += 1
        o.borc = e; o.borcSure = 180
        if test?.olmez == true, o.can < 1 { o.can = 1 }
        if o.can <= 0, o.duzunVar, nit.etki.contains(.olumsuzDurus) { o.duzunVar = false; o.can = 1; o.dokunulmaz = 90; o.hal = .yer; efekt("halka", o.x, o.y + px(24), 1, 4); ses("can"); titre(.cinlama); yavasDusman = 60; return }
        if o.can <= 0 { o.can = 0; o.hal = .olu; o.kare = 0; olumSayac = 0; ses("oldun"); titre(.son); yavasHepsi = 30 }
    }
    func karsilandi(_ sahip: Int?, _ mermi: Int?, _ yone: Int) {
        let ilk = o.karsilaAni == 0      // peş peşe gelenlerin ilki tam ödül verir
        if ilk, test != nil { olcerTuttu(karsila: true) }
        olcum.karsilama += 1; o.karsilaAni = 16; o.dogruKarsila = true; o.kare = 0; o.siperDenge = OyuncuVeri.siperDenge; o.dokunulmaz = max(o.dokunulmaz, 6); ruhEkle(ilk ? 100 : 25); nabizVer(ilk ? KuralVeri.nabizVer : 40); o.vx = 0; o.karsilik = OyuncuVeri.karsilikSure; ahenkEkle(ilk ? 45 : 10)
        let r = HisVeri.tablo[.karsilama]!
        o.donma = ayar.his.dondur(r.vuran); sars(r.sarsinti, -yone, 0)
        let cx = o.x + yone * px(16), cy = o.y + px(30)
        efekt("halka", cx, cy, yone, 3); efekt("kiv_orta", cx, cy, yone, 3); parcaSac(cx, cy, r.parca, .kor, yone, guc: 2); ses("can"); ses("bas", siddet: r.bas); titre(.cinlama)
        if o.borcSure > 0 && nit.etki.contains(.borcuOde) { iyiles(nit.buyut(o.borc / 2, .borcuOde)); o.borcSure = 0 }
        if nit.etki.contains(.dalgaliKarsilama) { efekt("halka_yer", o.x, o.y, 1, 3); for j in d.indices where d[j].canli && j != sahip && abs(d[j].x - o.x) < px(95) && abs(d[j].y - o.y) < px(50) { alanVurusu(j, hasar: nit.buyut(4, .dalgaliKarsilama), denge: nit.buyut(30, .dalgaliKarsilama), sinif: .ucuncu, yone: d[j].x >= o.x ? 1 : -1) } }
        o.ardKarsila = 600; ardKarsilaSay += 1
        if ardKarsilaSay >= 3 && nit.etki.contains(.cenazeCani) { ardKarsilaSay = 0; efekt("halka", o.x, o.y + px(30), 1, 6); ses("denge_kir"); for j in d.indices where d[j].canli && j != sahip && ekrandaMi(d[j].x) && !d[j].v.boss && d[j].tur != .kukla { dengeKir(j, d[j].x >= o.x ? 1 : -1) } }
        if let m = mermi, !bicakCal(m) {
            if mermiler[m].v.donmez || mermiler[m].tur == .yerOku { mermiler[m].omur = 0 } else {
                mermiler[m].bizim = true; mermiler[m].vx = yone * Mermi.geriHiz; mermiler[m].vy = 0; mermiler[m].yon = yone; mermiler[m].omur = 200
                if let i = d.firstIndex(where: { $0.no == mermiler[m].sahip && $0.canli }) { mermiler[m].vy = (d[i].y + px(26) - mermiler[m].y) * Mermi.geriHiz / max(px(20), abs(d[i].x - mermiler[m].x)) }      // sahibine döner
            }
        }
        guard let i = sahip else { return }
        d[i].donma = ayar.his.dondur(r.vurulan); d[i].parla = 2; d[i].gorunCubuk = 200
        let v = d[i].v; if v.boss, bossKarsilandi(i, yone) { return }
        d[i].denge += v.boss ? v.dengeEnCok * DusmanVeri.bossDenge / 100 : (v.sinif == .agir ? 50 : 100)
        if d[i].denge >= v.dengeEnCok { dengeKir(i, yone); return }
        // boss serisini sürdürür; son vuruşu karşılarsan açılır
        if v.boss && d[i].hal == .saldiri && d[i].kare < d[i].s.sonTemas { d[i].degdi = true; return }
        d[i].sersemSure = 40; d[i].vx = yone * (v.boss ? 250 : 500); d[i].poz = .yukari; gec(i, .vuruldu)
    }
}
extension Oyuncu { mutating func yarali_(_ k: Int) { hal = .yarali; kare = max(0, OyuncuVeri.yarali - k) } }
