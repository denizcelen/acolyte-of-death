// Bölüm: harita üstündeki nesneler, kilitli dövüş alanları, tuzaklar, kapılar, ödüller. Harita verisi: Veri/BolumVeri.swift.
enum Istek: Equatable { case gecis(Int, Int), dinlen(Int), sonSahne, lutuf, kuyuKat }
/// Ekranın üstünde kısa süre duran yazı: bulunan eşya, açılan yol, yenilen boss
struct Bildirim { var ad: String, alt: String, ikon: String, kare = 0, buyuk = false }

final class Bolum {
    let v: BolumVeri, harita: Harita
    var nesneler: [Nesne], arenalar: [Arena]
    var yakin: Int? = nil                 // düğmeyle kullanılabilecek nesne
    var yazi = "", yaziKare = 0
    var bildirimler: [Bildirim] = []
    var adKare = 0                        // bölüm adının göründüğü süre
    var bossAd = "", bossKare = 0
    var kararma = 0                       // düşünce kısa karartma
    var can, hasar, kul: Int              // düşmanların yüzdeleri; Dipsiz Kuyu'da her dalgada değişir
    init(_ v: BolumVeri, tur: Int = 0) { can = v.can * (100 + Kahraman.turCan * tur) / 100; hasar = v.hasar * (100 + Kahraman.turHasar * tur) / 100; kul = v.kul * (100 + Kahraman.turKul * tur) / 100; self.v = v; harita = Harita(g: v.g, h: v.h, k: v.karo); nesneler = v.nesneler; arenalar = v.arenalar }
    func bayrak(_ t: String, _ n: Int) -> String { "\(v.no):\(t)\(n)" }
}

extension Dunya {
    /// Bölümü kurar: kalıcı bayrakları uygular, düşmanları uyutur, oyuncuyu kapıya ya da sunağa koyar.
    func bolumKur(kapi: Int? = nil, sunak: Int? = nil) {
        guard let b = bolum else { return }
        if kuyu != nil { kuyuKur(b); return }
        for n in b.nesneler.indices {
            let q = b.nesneler[n]
            switch q.tur {
            case .sandik: if kah.bayrak.contains(b.bayrak("sandik", q.no)) { b.nesneler[n].durum = 2 }
            case .kisayol: if kah.bayrak.contains(b.bayrak("kisayol", q.no)) { b.nesneler[n].durum = 2; for y in 0..<4 { b.harita.koy(q.g, q.h + y, .bos) } }
            case .kirik, .engel: if kah.bayrak.contains(b.bayrak(q.tur == .engel ? "engel" : "kirik", q.no)) { b.nesneler[n].durum = 2; for y in 0..<q.h { for x in 0..<q.g { b.harita.koy(q.sure + x, q.faz + y, .bos) } } }
            default: break
            }
        }
        for n in b.arenalar.indices where kah.bayrak.contains(b.bayrak(b.arenalar[n].boss ? "boss" : "arena", b.arenalar[n].no)) { b.arenalar[n].durum = 2 }
        for (t, x, y, yon) in b.v.dusmanlar { let i = dusmanEkle(t, x, y: y, uyku: true); d[i].yon = yon }
        for (n, q) in b.v.seckinler.enumerated() where !kah.bayrak.contains(b.bayrak("seckin", n + 1)) {
            let i = dusmanEkle(q.tur, q.x, y: q.y, uyku: true, huy: q.huy); d[i].yon = q.yon; d[i].adi = q.ad; d[i].odul = q.odul; d[i].seckinNo = n + 1
            d[i].enCok = d[i].enCok * ImzaVeri.seckinCan / 100; d[i].can = d[i].enCok; d[i].gecikenCan = d[i].enCok
        }
        for a in b.arenalar where a.boss && a.durum == 0 { for (t, x, y) in a.dalgalar[0] { let i = dusmanEkle(t, x, y: y, uyku: true); d[i].yon = -1 } }
        if kah.dusenBolum == b.v.no, kah.dusenKul > 0 { var n = Nesne(tur: .kul, x: kah.dusenX, y: kah.dusenY); n.deger = kah.dusenKul; if b.harita.carpar(px(n.x), px(n.y) + 1, px(7), px(20)) || b.harita.zemin(px(n.x), px(n.y) + px(4), px(6)) < px(n.y - 40), let s = b.nesneler.first(where: { $0.tur == .sunak }) { n.x = s.x + 40; n.y = s.y }; b.nesneler.append(n) }      // harita büyüdüyse eski yer taşın içinde kalabilir: girişe taşınır
        var yer = (48, 48, 1)
        if let s = sunak, let q = b.nesneler.first(where: { $0.tur == .sunak && $0.no == s }) ?? b.nesneler.first(where: { $0.tur == .sunak }) { yer = (q.x + 22, q.y, -1) }
        else if let q = b.nesneler.first(where: { $0.tur == .kapi && $0.no == kapi }) ?? b.nesneler.first(where: { $0.tur == .kapi }) { yer = (q.x - q.yon * 10, q.y, q.yon == 0 ? 1 : -q.yon); o.kilit = q.yon == 0 ? 8 : 20; o.kilitYon = -q.yon }
        o.x = px(yer.0); o.y = px(yer.1) + px(2); o.yon = yer.2; o.zem = zeminAl(o.x, o.y, px(7)); o.y = o.zem
        o.guvenX = o.x; o.guvenY = o.y; o.guvenYon = o.yon
        kamY = o.y; kamX = hedefKam(); for _ in 0..<40 { kamAdim() }
        b.adKare = kah.gezilen["\(b.v.no)"] == nil || kapi != nil ? 150 : 60
        gezildi()
    }
    /// Kaç mühür (boss) toplandı
    var muhurSay: Int { kah.bayrak.filter { $0.contains(":muhur") }.count }

    func bolumAdim() {
        guard let b = bolum else { return }
        if b.adKare > 0 { b.adKare -= 1 }; if b.bossKare > 0 { b.bossKare -= 1 }; if b.kararma > 0 { b.kararma -= 1 }
        if !b.bildirimler.isEmpty { b.bildirimler[0].kare += 1; if b.bildirimler[0].kare > (b.bildirimler[0].buyuk ? 190 : 130) { b.bildirimler.removeFirst() } }
        if o.hal == .olu { olumSayac += 1; if olumSayac == 1 { dustun() }; return }
        tehlike(b); nesneAdim(b)
        if kuyu != nil { kuyuAdim(b); return }
        arenaAdim(b)
        if kare % 30 == 0 { gezildi() }
    }
    /// Haritada görülen yer: 8 karoluk hücreler
    func gezildi() {
        guard let b = bolum else { return }
        let cx = piksel(o.x) / KARO / 8, cy = piksel(o.y) / KARO / 8, boy = b.v.h / 8 + 1, ad = "\(b.v.no)"
        var g = kah.gezilen[ad] ?? []; if g.count < boy { g += [UInt64](repeating: 0, count: boy - g.count) }
        let once = g
        for y in max(0, cy - 1)...min(boy - 1, cy + 1) { for x in max(0, cx - 1)...min(63, cx + 1) { g[y] |= 1 << UInt64(x) } }
        if g != once || kah.gezilen[ad] == nil { kah.gezilen[ad] = g }
    }

    // MARK: tehlike ve güvenli yer
    func tehlike(_ b: Bolum) {
        let m = b.harita
        if o.y < -px(24) { dustuGeri(b, OyuncuVeri.dususHasar); return }
        if o.dokunulmaz == 0 || o.y <= o.zem, o.hal != .kacin || o.kare > OyuncuVeri.dokunulmazSon, m.deger(.diken, o.x, o.y, px(4), px(9)) { parcaSac(o.x, o.y + px(8), 10, .kemik, 0, guc: 2); dustuGeri(b, OyuncuVeri.dikenHasar); return }
        if kare % 6 == 0, o.yerde, o.hal == .yer || o.hal == .hareket || o.hal == .siper {
            let a = m.altindaki(o.x, o.y, px(5)), h = px(20)
            if a == .dolu || a == .buz || a == .tek, m.zemin(o.x - h, o.y + px(2), px(2)) >= o.y - px(2), m.zemin(o.x + h, o.y + px(2), px(2)) >= o.y - px(2), !m.deger(.diken, o.x, o.y, px(26), px(8)), !tuzakAlti(b) { o.guvenX = o.x; o.guvenY = o.y; o.guvenYon = o.yon }
        }
    }
    /// Baltanın ya da alevin değdiği yer dönüş noktası olmaz
    func tuzakAlti(_ b: Bolum) -> Bool { b.nesneler.contains { q in q.tur == .balta && abs(px(q.x) - o.x) < px(64) && px(q.y) > o.y && px(q.y - q.h) < o.y + px(70) || q.tur == .alev && abs(px(q.x) - o.x) < px(24) && abs(px(q.y) - o.y) < px(50) } }
    /// Çukura ya da dikene düştün: biraz can, son sağlam yere dönüş
    func dustuGeri(_ b: Bolum, _ h: Int) {
        ses("dus"); ses("yaralan", cesit: 2); titre(.guclu); canAl(h * nit.can / 100); izKopar()
        o.x = o.guvenX; o.y = o.guvenY; o.yon = o.guvenYon; o.zem = zeminAl(o.x, o.y + px(2), px(7)); o.vx = 0; o.vy = 0; o.duvar = 0; o.kayY = 0
        if o.hal != .olu { o.hal = .yer; o.kare = 0; o.dokunulmaz = 70 }
        b.kararma = 20
    }
    var bossta: Bool { arena != nil && bolum?.arenalar.contains { $0.boss && $0.durum == 1 } == true }
    func dustun() {
        if test != nil { return }
        if kuyu != nil { let k = kuller.reduce(0) { $0 + $1.deger }; kah.kul += k; kuyu!.kul += k; kuller = []; kahDegisti = true; return }      // kuyuda kül düşmez
        kah.olum += 1; if bossta { kah.bossOlum[bolum!.v.no] += 1 }; kah.dusenBolum = bolum!.v.no; kah.dusenX = piksel(o.guvenX); kah.dusenY = piksel(o.guvenY); kah.dusenKul = kah.kul + kuller.reduce(0) { $0 + $1.deger }; kah.kul = 0; kahDegisti = true
    }
    func ruzgarHiz(havada: Bool) -> Int {
        guard let b = bolum, !b.v.ruzgarlar.isEmpty else { return 0 }
        let p = piksel(o.x), q = piksel(o.y)
        for (k, v) in b.v.ruzgarlar where p >= k.x0 && p < k.x1 && q >= k.y0 && q < k.y1 { let f = kare % 360; if f < 200 { return havada ? v : v / 3 } }
        return 0
    }
    /// Rüzgâr esiyor mu (çizim)
    var ruzgarVar: Int { guard let b = bolum, kare % 360 < 200 else { return 0 }; let p = piksel(o.x), q = piksel(o.y); for (k, v) in b.v.ruzgarlar where p >= k.x0 && p < k.x1 && q >= k.y0 && q < k.y1 { return v }; return 0 }

    // MARK: nesneler
    func nesneAdim(_ b: Bolum) {
        b.yakin = nil; var yazi = ""
        let ox = piksel(o.x), oy = piksel(o.y)
        for n in b.nesneler.indices {
            b.nesneler[n].kare += 1
            let q = b.nesneler[n], dx = abs(q.x - ox), dy = oy - q.y
            if dx > 460 && q.tur != .kapi { continue }
            switch q.tur {
            case .kapi:
                guard o.kilit == 0, istek == nil, dy > -6, dy < 60, arena == nil else { continue }
                if q.yon == 0 { if dx < 20, dy < 12, o.yerde { b.yakin = n }; continue }
                guard dx < 12 else { continue }
                if kapali(q) { if kare % 30 == 0 { kapaliYaz(b, q) }; o.x = px(q.x - q.yon * 13); continue }
                o.kilit = 40; o.kilitYon = q.yon; istek = .gecis(q.hedef, q.hedefKapi); ses("kapi")
            case .sunak, .kul: if dx < 24, abs(dy) < 20, o.yerde { if q.tur == .kul { kulAl(b, n) } else { b.yakin = n } }
            case .sandik: if q.durum == 0, dx < 22, abs(dy) < 20, o.yerde { b.yakin = n }
            case .kisayol: if q.durum == 0, dx < 26, abs(dy) < 20, o.yerde { if (ox - q.x) * q.yon < 0 { b.yakin = n } else if dx < 20 { yazi = "ÖTE YANDAN AÇILIR" } }
            case .yazi: if dx < 58, abs(dy) < 60 { yazi = q.metin }
            case .alev:
                let f = (kare + q.faz) % q.sure
                if f == 26 { ses("alev_at", siddet: 45, x: px(q.x)) }
                let ek = alevEki(q); if f >= 26 && f < 74 { tuzakVur(Kutu(q.x - 9 + min(0, ek), q.y, q.x + 9 + max(0, ek), q.y + 46), 14, .kac) }      // körük uzatır
            case .balta: let (bx, by) = baltaYeri(q); if (kare + q.faz) % (q.sure / 2) == q.sure / 4 { ses("savur_agir", cesit: 2, siddet: 45, x: px(q.x)) }; tuzakVur(Kutu(bx - 13, by - 10, bx + 13, by + 10), 18, .kac)
            case .sarkit:
                if q.durum == 0 { if dx < 20, dy < 0, dy > -240, o.hal != .kacin || dx < 8 { b.nesneler[n].durum = 1; b.nesneler[n].kare = 0; ses("catla", x: px(q.x)) } }
                else if q.durum == 1, q.kare > 22 {
                    b.nesneler[n].deger += min(1700, 300 + q.kare * 26); let y = px(q.y) - b.nesneler[n].deger
                    tuzakVur(Kutu(q.x - 7, piksel(y) - 20, q.x + 7, piksel(y)), 16, .kac)
                    if y - px(18) <= zeminAl(px(q.x), y, px(3)) || y < -px(40) { b.nesneler[n].durum = 2; b.nesneler[n].kare = 0; parcaSac(px(q.x), y - px(8), 12, .tas, 0, guc: 2, yukari: 2); ses("tas_kir", x: px(q.x)); sars(1, 0, -1) }
                }
            case .engel, .halka, .yuva: if let s = gizliAdim(b, n, q) { yazi = s }
            case .fener, .hac, .kirik, .mesale: break
            }
        }
        if yazi.isEmpty { b.yaziKare = max(0, b.yaziKare - 2) } else { if b.yazi != yazi { b.yazi = yazi; b.yaziKare = 0 }; b.yaziKare = min(12, b.yaziKare + 1) }
        if o.kullan, let n = b.yakin, o.hal == .yer, istek == nil { kullan(b, n) }
    }
    func kapali(_ q: Nesne) -> Bool { test != nil ? !BolumVeri.varMi(q.hedef) : q.muhur > muhurSay || q.bossNo > 0 && !kah.bayrak.contains("\(q.bossNo):boss1") }
    func kapaliYaz(_ b: Bolum, _ q: Nesne) {
        guard b.bildirimler.isEmpty else { return }
        b.bildirimler.append(Bildirim(ad: "KAPI KAPALI", alt: test != nil ? "Test odasından buraya geçilmez." : q.muhur > 0 ? "\(q.muhur) mühür ister, sende \(muhurSay) var." : "Bu yol öte yandan açılır.", ikon: q.muhur > 0 ? "muhur" : "")); ses("bos")
    }
    /// Tuzak hem oyuncuya hem düşmana işler
    func tuzakVur(_ k: Kutu, _ h: Int, _ i: Isaret) {
        _ = saldiriDeger(k, isaret: i, hasar: h, agir: false, x: px(k.ortaX), sahip: nil)
        if kare % 18 == 0 { for j in d.indices where d[j].canli && !d[j].uyku && !d[j].v.boss && d[j].v.ucan == 0 && k.kesisir(d[j].govdeK) { alanVurusu(j, hasar: h, denge: 25, sinif: .ucuncu, yone: px(k.ortaX) <= d[j].x ? 1 : -1) } }
    }
    static let sinus = [0, 25, 50, 74, 98, 121, 142, 162, 181, 198, 213, 226, 237, 245, 251, 255, 256]
    /// Sarkaç: tepeden sarkan baltanın ucu (piksel)
    func baltaYeri(_ q: Nesne) -> (Int, Int) {
        let f = (kare + q.faz) % q.sure, p = f * 64 / q.sure, c = p % 32, a = c <= 16 ? Dunya.sinus[c] : Dunya.sinus[32 - c], s = p < 32 ? a : -a      // −256…256
        let aci = s * 13 / 16, dx = q.h * aci / 256 * 7 / 8, dy = kok(q.h * q.h - dx * dx)
        return (q.x + dx, q.y - dy)
    }
    func kullan(_ b: Bolum, _ n: Int) {
        let q = b.nesneler[n]
        switch q.tur {
        case .kapi:
            if kapali(q) { kapaliYaz(b, q); return }
            o.kilit = 40; o.kilitYon = 0; istek = .gecis(q.hedef, q.hedefKapi); ses("kapi")
        case .sunak: o.hal = .dinlen; o.kare = 0; o.vx = 0; o.yon = q.x >= piksel(o.x) ? 1 : -1; istek = .dinlen(q.no); ses("sunak")
        case .sandik:
            b.nesneler[n].durum = 1; b.nesneler[n].kare = 0; ses("sandik"); titre(.orta); kah.bayrak.append(b.bayrak("sandik", q.no)); parcaSac(px(q.x), px(q.y + 14), 16, .ruh, 0, guc: 2, yukari: 3); efekt("halka", px(q.x), px(q.y + 14), 1, 3)
            for s in q.metin.split(separator: " ") { odulVer(String(s)) }
        case .kisayol:
            b.nesneler[n].durum = 1; b.nesneler[n].kare = 0; for y in 0..<4 { b.harita.koy(q.g, q.h + y, .bos) }
            kah.bayrak.append(b.bayrak("kisayol", q.no)); kahDegisti = true; ses("kisayol"); sars(2, 0, 1); titre(.guclu); b.bildirimler.append(Bildirim(ad: "KESTİRME AÇILDI", alt: "", ikon: "")); efekt("toz_buyuk", px(q.x), px(q.y), 1, 4)
        default: break
        }
    }
    func kulAl(_ b: Bolum, _ n: Int) {
        let k = b.nesneler[n].deger; kah.kul += k; kah.dusenKul = 0; kah.dusenBolum = -1; kahDegisti = true; kulParla = 40
        parcaSac(px(b.nesneler[n].x), px(b.nesneler[n].y + 10), 24, .ruh, 0, guc: 2, yukari: 3); efekt("halka", o.x, o.y + px(24), 1, 4); ses("iyiles"); ses("ruh"); titre(.cift)
        b.bildirimler.append(Bildirim(ad: "KÜLÜN GERİ GELDİ", alt: "+\(k)", ikon: "")); b.nesneler[n].tur = .yazi; b.nesneler[n].metin = ""; b.nesneler[n].y = -900
    }
    /// Ödül: "silah:hancer" "oz:kor" "tilsim:tuy" "tas:1" "kul:120" "iksir" "beceri:duvar" "muhur:1" "puan:1"
    func odulVer(_ s: String) {
        let q = s.split(separator: ":").map(String.init), a = q[0], v = q.count > 1 ? q[1] : "", say = Int(v) ?? 1
        // yeni yolculukta zaten elde olan eşya küle döner
        let elde = a == "silah" && kah.silahlar.contains { "\(SilahAd(rawValue: $0)!)" == v } || a == "oz" && kah.ozler.contains { "\(Oz(rawValue: $0)!)" == v } || a == "tilsim" && kah.tilsimlar.contains { "\(TilsimAd(rawValue: $0)!)" == v } || a == "beceri" && kah.beceri.contains(v)
        if elde || a == "iksir" && kah.iksir >= 6 { kulSac(o.x, o.y + px(20), 80 + 40 * BolumVeri.derece(bolum?.v.no ?? 0)); ses("odul"); return }
        var ad = "", alt = "", ikon = ""
        switch a {
        case "silah":
            guard let t = SilahAd.allCases.first(where: { "\($0)" == v }), !kah.silahlar.contains(t.rawValue) else { return }
            kah.silahlar.append(t.rawValue); if kah.takili.count < 2 { kah.takili.append(t.rawValue); o.silahlar.append(t) }
            ad = SilahVeri.bilgi[t.rawValue].ad; alt = SilahVeri.bilgi[t.rawValue].acik; ikon = "silah_\(t.rawValue)"
        case "oz": guard let t = Oz.allCases.first(where: { "\($0)" == v }), !kah.ozler.contains(t.rawValue) else { return }; kah.ozler.append(t.rawValue); ad = Oz.adlar[t.rawValue]; alt = Oz.aciklar[t.rawValue]; ikon = "oz_\(t.rawValue)"
        case "tilsim":
            guard let t = TilsimAd.allCases.first(where: { "\($0)" == v }), !kah.tilsimlar.contains(t.rawValue) else { return }
            kah.tilsimlar.append(t.rawValue); if kah.takiliTilsim.count < 2 { kah.takiliTilsim.append(t.rawValue) }; ad = TilsimAd.adlar[t.rawValue]; alt = TilsimAd.aciklar[t.rawValue]; ikon = "tilsim_\(t.rawValue)"
        case "tas": kah.tas += say; ad = say > 1 ? "\(say) DÖVME TAŞI" : "DÖVME TAŞI"; alt = "Sunakta silahını güçlendirir."; ikon = "tas"
        case "kul": kulSac(o.x, o.y + px(20), say); return
        case "iksir": kah.iksir = min(6, kah.iksir + 1); o.iksir += 1; ad = "İKSİR ŞİŞESİ"; alt = "Bir iksir daha taşırsın."; ikon = "iksir"
        case "beceri": guard !kah.beceri.contains(v) else { return }; kah.beceri.append(v); ad = v == "duvar" ? "DUVAR TIRNAĞI" : "RUH KANADI"; alt = v == "duvar" ? "Duvara tutun, zıplayınca duvardan sıçra." : "Havada bir kez daha zıpla."; ikon = "beceri_" + v
        case "muhur": let b = "\(bolum?.v.no ?? 0):muhur1"; if !kah.bayrak.contains(b) { kah.bayrak.append(b) }; ad = "MÜHÜR"; alt = muhurSay < 3 ? "Saray kapısı 3 mühür ister. Sende \(muhurSay) var." : (muhurSay == 3 ? "Saray kapısı açıldı. Bir mühür daha var." : "Dört mühür: tahtın ardındaki kapı da açılır."); ikon = "muhur"
        case "puan":      // yol puanı dolduysa taşa döner
            let t = kah.puanEkle(say); if t == say { ad = say > 1 ? "\(say) DÖVME TAŞI" : "DÖVME TAŞI"; alt = "Yol puanın tam: taşa döndü."; ikon = "tas" } else { ad = "YOL PUANI"; alt = "Sunakta yol ağacına harca."; ikon = "puan" }
        default: return
        }
        nitKur(); o.can = min(o.can, nit.can); kahDegisti = true
        bolum?.bildirimler.append(Bildirim(ad: ad, alt: alt, ikon: ikon, buyuk: ["silah", "beceri", "oz"].contains(a))); ses(["silah", "beceri", "oz", "muhur"].contains(a) ? "odul_buyuk" : "odul")
    }
    /// Kırılabilenler: fener, haç, çatlak duvar. Kutu değen her vuruştan gelir.
    func kirVurus(_ k: Kutu) {
        if bs != nil { canVurus(k) }; imzaKir(k)
        guard let b = bolum else { return }
        for n in b.nesneler.indices where b.nesneler[n].durum == 0 {
            let q = b.nesneler[n]
            switch q.tur {
            case .fener, .hac:
                guard abs(q.x - k.ortaX) < 200, Kutu(q.x - 8, q.y, q.x + 8, q.y + 34).kesisir(k) else { continue }
                b.nesneler[n].durum = 1; b.nesneler[n].kare = 0; let y = o.x <= px(q.x) ? 1 : -1; o.donma = max(o.donma, ayar.his.dondur(2)); titre(.hafif)
                if q.tur == .fener { parcaSac(px(q.x), px(q.y + 18), 9, .ruh, y, guc: 2); ses("fener_kir", x: px(q.x)); ruhEkle(25); if rast.yuzde(60) { kulSac(px(q.x), px(q.y + 14), 3 + BolumVeri.derece(b.v.no) * 2) } } else { parcaSac(px(q.x), px(q.y + 14), 10, .tas, y, guc: 2); ses("tas_kir", x: px(q.x)); if rast.yuzde(35) { kulSac(px(q.x), px(q.y + 14), 2 + BolumVeri.derece(b.v.no)) } }
                efekt("kiv_hafif", px(q.x), px(q.y + 16), y, 2)
            case .kirik:
                guard Kutu(q.sure * KARO, q.faz * KARO, (q.sure + q.g) * KARO, (q.faz + q.h) * KARO).kesisir(k), q.vuran != o.hareketNo else { continue }
                b.nesneler[n].vuran = o.hareketNo; b.nesneler[n].deger += o.hal == .hareket && o.h.sinif.rawValue >= 2 ? 2 : 1; parcaSac(px(q.x), px(q.y + q.h * 8), 9, .tas, o.x <= px(q.x) ? -1 : 1, guc: 2); ses("tas_kir", siddet: 70, x: px(q.x)); sars(1, 1, 0); titre(.orta); o.donma = max(o.donma, ayar.his.dondur(3))
                if b.nesneler[n].deger >= 3 {
                    b.nesneler[n].durum = 1; b.nesneler[n].kare = 0; for y in 0..<q.h { for x in 0..<q.g { b.harita.koy(q.sure + x, q.faz + y, .bos); parcaSac(px((q.sure + x) * KARO + 8), px((q.faz + y) * KARO + 8), 5, .tas, 0, guc: 3) } }
                    kah.bayrak.append(b.bayrak("kirik", q.no)); kahDegisti = true; ses("duvar"); ses("gizli"); sars(3, 1, 0); titre(.guclu)
                }
            case .engel: engelVurus(b, n, k)
            default: continue
            }
        }
    }

    // MARK: kilitli dövüş alanı
    func arenaAdim(_ b: Bolum) {
        for n in b.arenalar.indices {
            let a = b.arenalar[n]
            if a.durum == 0 {
                let x = piksel(o.x), y = piksel(o.y)
                guard arena == nil, o.kilit == 0, x > a.k.x0 + 26, x < a.k.x1 - 26, y >= a.k.y0 - 4, y < a.k.y1, a.boss || o.yerde else { continue }
                b.arenalar[n].durum = 1; b.arenalar[n].kare = 0; arena = a.k; arenaNo = n + 1; imz.yeni = nil; ses("arena_kapan")
                for i in d.indices where d[i].hal != .olu && piksel(d[i].x) > a.k.x0 && piksel(d[i].x) < a.k.x1 && piksel(d[i].y) >= a.k.y0 - 8 && piksel(d[i].y) < a.k.y1 { d[i].alan = n + 1; if !a.boss { d[i].uyku = false } }
                titre(.orta); sars(2, 0, -1)
                if a.boss {
                    for i in d.indices where d[i].uyku && d[i].v.boss { d[i].uyku = false; d[i].bekleme = 30; d[i].yon = o.x >= d[i].x ? 1 : -1; gec(i, .kukre); d[i].kare = kah.bossOlum[b.v.no] > 0 ? 4 : -20 }      // yeniden gelene kısa kükreme
                    b.bossAd = a.dalgalar[0].count > 1 ? "ÖRS KARDEŞLER" : DusmanVeri.dizi[a.dalgalar[0][0].0.rawValue].ad; b.bossKare = kah.bossOlum[b.v.no] > 0 ? 100 : 170
                } else { arenaDalga(b, n) }
            } else if a.durum == 1 {
                b.arenalar[n].kare += 1
                let canli = d.filter { $0.hal != .olu && $0.alan == n + 1 }.count
                if a.boss ? !d.contains(where: { $0.v.boss && $0.hal != .olu && $0.alan == n + 1 }) : false {
                    for i in d.indices where d[i].canli && !d[i].v.boss && d[i].alan == n + 1 { oldur(i, 1, .ucuncu, firlat: 400) }      // çağırdıkları da dağılır
                    if a.kare > 40, !d.contains(where: { $0.v.boss && $0.kare < 110 }) { arenaBitti(b, n) }
                } else if !a.boss, a.kare > 40 {
                    if a.dalga + 1 < a.dalgalar.count { if canli <= (a.dalgalar[a.dalga].count > 2 ? 1 : 0) { b.arenalar[n].dalga += 1; b.arenalar[n].kare = 0; arenaDalga(b, n) } }
                    else if canli == 0 { arenaBitti(b, n) }
                }
            }
        }
    }
    func arenaDalga(_ b: Bolum, _ n: Int) {
        let a = b.arenalar[n]
        for (t, x, y) in a.dalgalar[a.dalga] {
            var x = x
            if abs(x - piksel(o.x)) < 70 { let uz = x + (x > piksel(o.x) ? 80 : -80); x = uz > a.k.x0 + 30 && uz < a.k.x1 - 30 ? uz : x + (x > piksel(o.x) ? -150 : 150); x = sinirla(x, a.k.x0 + 24, a.k.x1 - 24) }      // dibinde doğmaz
            let i = dusmanEkle(t, x, y: y, dogus: true); efekt("toz_buyuk", d[i].x, d[i].zem, 1, 4); d[i].alan = n + 1
        }
        ses("dogus")
    }
    func arenaBitti(_ b: Bolum, _ n: Int) {
        let a = b.arenalar[n]; b.arenalar[n].durum = 2; imz.yeni = nil; arena = nil; arenaNo = 0; for i in d.indices { d[i].alan = 0 }
        kah.bayrak.append(b.bayrak(a.boss ? "boss" : "arena", a.no)); kahDegisti = true
        ses(a.boss ? "boss_bitti" : "arena_ac"); titre(.cift); efekt("halka", o.x, o.y + px(24), 1, 5)
        if a.boss { b.bildirimler.append(Bildirim(ad: "BİÇİLDİ", alt: b.bossAd, ikon: "", buyuk: true)); iyiles(nit.can / 2) } else { iyiles(nit.can / 8); kulSac(o.x, o.y + px(30), 14 * a.dalgalar.reduce(0) { $0 + $1.count } * b.kul / 100) }
        for s in a.odul { odulVer(s) }
    }
    /// Adlı düşman seni gördü: adı bir kez yazar, müzik değil ses değişir
    func seckinUyandi(_ i: Int) {
        guard d[i].seckinNo > 0, let b = bolum else { return }
        b.bildirimler.append(Bildirim(ad: d[i].adi, alt: SeckinHuy.adlar[d[i].huy?.rawValue ?? 0] + " " + d[i].v.ad, ikon: "")); ses("arena_kapan", perde: 80, siddet: 60); efekt("halka", d[i].x, d[i].y + px(24), 1, 4); titre(.orta)
    }
    /// Biçildi: ödülü verilir, bir daha gelmez
    private func seckinBitti(_ q: Dusman) {
        guard let b = bolum, !kah.bayrak.contains(b.bayrak("seckin", q.seckinNo)) else { return }
        kah.bayrak.append(b.bayrak("seckin", q.seckinNo)); kahDegisti = true; ses("odul"); titre(.guclu); efekt("patlama_ruh", q.x, q.y + px(20), 1, 3); for s in q.odul { odulVer(s) }
    }
    /// Körüğün üflediği tuzak alevi ne kadar uzar
    func alevEki(_ q: Nesne) -> Int { imz.ruzgar != 0 && (px(q.x) - imz.ruzgarX) * imz.ruzgar > 0 && abs(px(q.x) - imz.ruzgarX) < px(ImzaVeri.ufleUzak) ? imz.ruzgar * ImzaVeri.alevEk : 0 }
    func bolumBicildi(_ q: Dusman) { if q.seckinNo > 0 { seckinBitti(q) }; if q.v.boss { parcaSac(q.x, q.y + px(40), 40, .ruh, 0, guc: 3, yukari: 3) } }
}
