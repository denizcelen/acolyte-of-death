// İmza hareketler: her düşmanın tek numarası ve cevabı (docs/DUSMANLAR.md). Sayılar: Veri/ImzaVeri.swift · bölgeye özgü türler: Bolgesel.swift · çizim: Arayuz/ImzaCiz.swift
/// Düşmanın imzasıyla ilgili hâli; türüne göre başka anlam taşıyan iki sayaç
struct ImzaHal {
    var sayac = 0, alt = 0, hedef = 0, yon = 1              // hedef: ilgilendiği düşmanın ya da ölünün numarası
    var tanitti = false
    var zirh = 0, hiz = 0, sancak = 0, atilBekle = 0, atiliyor = false      // dostundan gelenler: çan zırhı, uluma, sancak
    var es = 0, silahsiz = false, bolundu = false, dirildi = false, kurdu = false
    var kopya = 0, calinan = 0, pusu = 0, selam = 0, selamVerdi = false
    var asili = false, capaX = 0, capaY = 0, sapma = 0, dustu = false        // tavan ve ip
    var dalgic = false, donuk = false, kirik = false, bicak = ImzaVeri.bicakSay, kos = 0
}
/// Ağıtçının diriltebileceği ölü
struct Olen { var no: Int, tur: DusmanTur, x: Int, y: Int, alan: Int, omur: Int }
struct ImzaDunya {
    var olenler: [Olen] = []
    var duello = 0, duelloKare = 0, saldirdi = false         // düellocunun numarası; selam sırasında birine vuruldu mu
    var sonYetenek: (silah: SilahAd, ad: HareketAd)? = nil
    var calinti = 0                                          // soytarıdan çalınan bıçaklar
    var yeni: DusmanTur? = nil, yeniKare = 0                 // bu alanda tanıtılan imza
    var ruzgar = 0, ruzgarKare = 0, ruzgarX = 0              // körüğün yönü, kalan süresi, çıktığı yer
}

extension Dunya {
    func yakinMi(_ i: Int, _ j: Int, _ u: Int, _ y: Int = 60) -> Bool { i != j && d[j].canli && !d[j].uyku && abs(d[i].x - d[j].x) < px(u) && abs(d[i].y - d[j].y) < px(y) }
    func soz(_ s: String, _ x: Int, _ y: Int) { sayiEkle(-1, x, y, crit: false, s) }      // yalnız söz, sayı yok

    // MARK: tanıtma. Aynı alanda en çok bir yeni imza
    func imzaOlur(_ t: DusmanTur) -> Bool { test != nil || bolum == nil || kah.imza.contains("\(t)") || imz.yeni == nil || imz.yeni == t }
    func imzaGoster(_ t: DusmanTur) {
        olcum.imza[t, default: 0] += 1
        guard test == nil, let b = bolum, !kah.imza.contains("\(t)"), let q = ImzaVeri.bilgi[t] else { return }
        kah.imza.append("\(t)"); kahDegisti = true; imz.yeni = t; imz.yeniKare = ImzaVeri.ogretAra
        b.bildirimler.append(Bildirim(ad: q.imza, alt: q.cevap, ikon: ""))
    }
    /// Oyuncu adımıyla birlikte, karede bir
    func imzaSahne() {
        if imz.yeni != nil, arena == nil { imz.yeniKare -= 1; if imz.yeniKare <= 0 { imz.yeni = nil } }
        if imz.ruzgarKare > 0 { imz.ruzgarKare -= 1; if imz.ruzgarKare == 0 { imz.ruzgar = 0 } }
        if !imz.olenler.isEmpty { for n in imz.olenler.indices { imz.olenler[n].omur -= 1 }; imz.olenler.removeAll { $0.omur <= 0 } }
        if imz.duello != 0 { imz.duelloKare -= 1; if imz.duelloKare <= 0 || !d.contains(where: { $0.no == imz.duello && $0.canli && abs($0.x - o.x) < px(420) }) { imz.duello = 0 } }
    }
    /// Doğarken: tavana asılanlar, suya dalanlar
    func imzaKur(_ i: Int) {
        d[i].im.yon = d[i].yon
        switch d[i].tur {
        case .dipteki: d[i].im.dalgic = true
        case .madenci: if let t = tavanBul(d[i].x, d[i].zem) { d[i].im.asili = true; d[i].im.capaY = t; d[i].y = t }
        case .ipteki: ipKur(i)
        default: break
        }
    }
    /// Seçilme koşulu: kural saldırıları yalnız kuralın kendisi başlatır
    func imzaUygun(_ i: Int, _ q: Int) -> Bool {
        let a = d[i], s = a.v.saldirilar[q]
        if s.kosul == .kural { return false }
        if a.im.kopya != 0 { return q == 0 }
        if a.tur == .ors, a.im.silahsiz { return s.gorsel == "tepme" }
        guard s.kosul == .imza else { return true }
        if a.tur == .ipteki { return (s.ozel == .salla) == a.im.asili }
        if a.tur == .soytari { return s.gorsel == "at" ? a.im.bicak > 0 : a.im.bicak == ImzaVeri.bicakSay }
        guard imzaOlur(a.tur) else { return false }
        switch a.tur {
        case .tazi: let l = d.indices.filter { $0 == i || d[$0].tur == .tazi && yakinMi(i, $0, ImzaVeri.uluUzak) }; return l.count > 1 && l.allSatisfy { d[$0].im.hiz == 0 } && l.map({ d[$0].no }).min() == a.no      // sürü başı: en eskisi
        case .kazmaci: return cukurYeri(i) != nil
        case .agitci: return olenAdayi(i) != nil
        case .canTas: return d.indices.contains { yakinMi(i, $0, 260, 90) && d[$0].im.zirh == 0 && !d[$0].v.boss }
        case .avci: return alanSay(.kapan, a.no) + mermiler.filter { $0.tur == .kapan && $0.sahip == a.no }.count < ImzaVeri.kapanSay
        case .cirak: guard let y = imz.sonYetenek else { return false }; return q - ImzaVeri.taklitBas == ImzaVeri.taklit[y.silah]![y.ad == .yet2 ? 1 : 0]
        case .usak: return kanAdayi(i) != nil
        case .yildirimci: return alanSay(.cubuk, a.no) < ImzaVeri.cubukSay
        case .suskun: return o.sus == 0 && o.ruh >= ImzaVeri.susRuh && abs(a.y - o.y) < px(70)
        case .sancaktar: return alanSay(.sancak, a.no) == 0 && d.indices.contains { yakinMi(i, $0, ImzaVeri.sancakUzak) }
        default: return true
        }
    }
    /// Test odasında seçilen imza koşulu beklemeden oynanır; kendi yeri ya da aleti gereken yine onu bekler
    func imzaZorla(_ i: Int, _ q: Int) -> Bool {
        let a = d[i], s = a.v.saldirilar[q]; return !a.v.boss && s.kosul != .yok && a.im.kopya == 0 && (s.isaret != .tut || o.silahlar.count > 1) && ![.ors, .ipteki, .soytari, .dipteki, .madenci, .buyucu].contains(a.tur)
    }
    func alanSay(_ t: Alan.Tur, _ no: Int) -> Int { alanlar.reduce(0) { $0 + ($1.tur == t && $1.sahip == no ? 1 : 0) } }
    /// Sıra beklerken saldırı hakkı alabilir mi
    func jetonUygun(_ i: Int) -> Bool {
        let q = d[i].im; if q.selam > 0 || q.calinan > 0 || q.donuk || q.alt > 0 && [.buyucu, .dipteki].contains(d[i].tur) { return false }
        if imz.duello != 0 { return d[i].no == imz.duello }
        return !d.contains { $0.im.selam > 0 }      // selam sürerken ötekiler durur
    }
    var yakinHakki: Bool { d.filter { !$0.v.uzak && !$0.v.boss && $0.jetonlu }.count < ayar.zorluk.yakinJeton && test?.saldirmaz != true && o.hal != .olu && o.kilit == 0 }

    // MARK: saldırı başı ve temas
    func imzaBasla(_ i: Int) {
        let s = d[i].s; d[i].im.yon = d[i].yon
        if s.kosul != .yok || s.ozel == .sapla { imzaGoster(d[i].tur) }
        switch s.ozel {
        case .dirilt: d[i].im.hedef = olenAdayi(i) ?? 0; if let n = imz.olenler.firstIndex(where: { $0.no == d[i].im.hedef }) { imz.olenler[n].omur = max(imz.olenler[n].omur, s.boy) }
        case .kanIc: d[i].im.hedef = kanAdayi(i).map { d[$0].no } ?? 0
        default: break
        }
    }
    /// Temas karesindeki kural etkisi
    func imzaEtki(_ i: Int, _ z: OzelEtki) {
        let q = d[i]
        switch z {
        case .ulu:
            for j in d.indices where d[j].tur == .tazi && (j == i || yakinMi(i, j, ImzaVeri.uluUzak)) { d[j].im.hiz = ImzaVeri.uluSure; d[j].bekleme = min(d[j].bekleme, 10); efekt("halka", d[j].x, d[j].y + px(18), 1, 3) }; ses("ulu", x: q.x)
        case .cukur: if let x = cukurYeri(i) { alanEkle(x, q.y, ImzaVeri.cukurYar, .cukur, ImzaVeri.cukurSure, sahip: q.no); parcaSac(x, q.y + px(4), 16, .tas, 0, guc: 3, yukari: 2); ses("tas_kir", x: x) }
        case .orsAt: d[i].im.silahsiz = true; d[i].im.sayac = 0
        case .dirilt:
            guard let n = imz.olenler.firstIndex(where: { $0.no == q.im.hedef }) else { return }
            let l = imz.olenler.remove(at: n), j = dusmanEkle(l.tur, piksel(l.x), y: piksel(l.y), dogus: true); d[j].alan = l.alan; d[j].im.dirildi = true; d[j].can = max(1, d[j].enCok * ImzaVeri.dirilCan / 100); d[j].gecikenCan = d[j].can
            efekt("patlama_ruh", l.x, l.y + px(20), 1, 3); parcaSac(l.x, l.y + px(10), 18, .ruh, 0, guc: 2, yukari: 3); ses("agit", x: l.x); ses("dogus")
        case .zirhla: for j in d.indices where yakinMi(i, j, 260, 90) && !d[j].v.boss { d[j].im.zirh = ImzaVeri.zirhSure; efekt("halka", d[j].x, d[j].y + px(24), 1, 3); parcaSac(d[j].x, d[j].y + px(26), 8, .zirh, 0, guc: 2) }; ses("can", perde: 70, x: q.x); sars(3, 0, 1)
        default: bolgeEtki(i, z)
        }
    }
    /// Saldırının her karesinde. true: olağan akış işlemez
    func imzaSaldiri(_ i: Int) -> Bool {
        switch d[i].s.ozel {
        case .dus: return dususAdim(i)
        case .ufle: let k = d[i].kare - d[i].s.hazirlik; if k >= 0, k < d[i].s.etkin { ufle(i, k) }
        default: break
        }
        if d[i].tur == .dipteki, d[i].im.dalgic, d[i].kare >= d[i].s.hazirlik - 10 { d[i].im.dalgic = false; d[i].im.sayac = 0; parcaSac(d[i].x, d[i].y + px(4), 14, .buz, 0, guc: 2, yukari: 3); ses("su_dalga", x: d[i].x) }
        return false
    }
    /// Vuruşu gerçekten değdi (karşılanmadı, kaçılmadı)
    func imzaIsabet(_ i: Int) {
        if nit.tilsim.contains(.yalanDisi), d[i].canli { canDus(i, max(1, o.borc * GizliVeri.disYuzde / 100), etiket: "DİŞ"); parcaSac(d[i].x, d[i].y + px(24), 6, .kemik, 0, guc: 2) }
        guard d[i].tur == .karga, d[i].im.calinan == 0, d[i].im.kopya == 0, imzaOlur(.karga) else { return }
        let v = min(kah.kul, max(ImzaVeri.kargaEnAz, kah.kul / 8), ImzaVeri.kargaEnCok * (BolumVeri.derece(bolum?.v.no ?? 0) + 1)); guard v > 0 || test != nil else { return }
        kah.kul -= v; kahDegisti = true; d[i].im.calinan = max(1, v); d[i].im.alt = 0; d[i].im.yon = d[i].x >= o.x ? 1 : -1; imzaGoster(.karga); soz("KÜLÜN GİTTİ", o.x, o.y + px(58)); ses("karga", x: d[i].x); ses("kul", perde: 70)
    }

    // MARK: her karede
    /// true: bu kare imzanın kuralıyla geçti
    func imzaAdim(_ i: Int) -> Bool {
        for k in [\Dusman.im.zirh, \.im.hiz, \.im.sancak, \.im.atilBekle] where d[i][keyPath: k] > 0 { d[i][keyPath: k] -= 1 }
        guard d[i].canli else { return false }
        if d[i].im.kopya != 0 { d[i].im.alt -= 1; if d[i].im.alt <= 0 || !d.contains(where: { $0.no == d[i].im.kopya && $0.canli }) { dagil(i); return true } }
        let q = d[i], dx = piksel(o.x - q.x), u = abs(dx), yone = dx >= 0 ? 1 : -1, bos = q.hal == .dolan || q.hal == .yaklas, seviye = abs(o.y - q.y) < px(44)
        if q.im.atiliyor {      // sancak atılışı: konar konmaz vurur
            if q.hal != .sicra { d[i].im.atiliyor = false } else if q.y <= q.zem, q.vy <= 0, q.kare > 6 { d[i].im.atiliyor = false; d[i].vx = 0; d[i].yon = yone; d[i].sIdx = saldiriSec(i, u) ?? 0; if d[i].s.kosul == .yok { saldiriBasla(i) } else { gec(i, .dolan) }; return true }
        }
        switch q.tur {
        case .ayaklanan:
            if q.im.sayac > 0 { d[i].im.sayac -= 1 }
            if q.hal == .yerde, ImzaVeri.tutunKare.contains(q.kare), q.im.sayac == 0, o.yerde, seviye, u < ImzaVeri.tutunUzak, o.silahlar.count > 1, yakinHakki, jetonUygun(i), imzaOlur(q.tur), rast.yuzde(ImzaVeri.tutunma), let k = q.v.saldirilar.firstIndex(where: { $0.kosul == .kural }) {
                d[i].im.sayac = ImzaVeri.tutunBekle; d[i].havaVurus = 0; d[i].ardisik = 0; d[i].yon = yone; d[i].sIdx = k; saldiriBasla(i); return true
            }
        case .kalkanli: return duvarAdim(i, u, yone)
        case .ors where q.im.silahsiz:
            d[i].im.sayac += 1
            guard bos else { return false }
            guard let n = alanlar.firstIndex(where: { $0.tur == .ors && $0.sahip == q.no }) else { if q.im.sayac > 90, !mermiler.contains(where: { $0.tur == .ors && $0.sahip == q.no }) { d[i].im.silahsiz = false }; return false }
            guard q.im.sayac > ImzaVeri.orsBekle else { return false }
            let f = alanlar[n].x - q.x; if q.hal != .dolan { gec(i, .dolan) }; d[i].yon = f >= 0 ? 1 : -1; yuru(i, d[i].yon, 120)
            if abs(f) < px(14) || d[i].engel != 0 && abs(f) < px(40) { alanlar.remove(at: n); d[i].im.silahsiz = false; d[i].im.sayac = 0; d[i].vx = 0; d[i].bekleme = 24; ses("yer_vur", siddet: 50, x: q.x); parcaSac(q.x, q.y + px(10), 6, .zirh, 0) }
            return true
        case .yigincik: return birlesAdim(i, bos)
        case .karga where q.im.calinan > 0 && bos:      // külle kaçar: duvara gelince üstünden döner
            d[i].im.alt += 1; if q.engel != 0 || q.x < px(solSinir + 24) && q.im.yon < 0 || q.x > px(sagSinir - 24) && q.im.yon > 0 { d[i].im.yon = -q.im.yon }
            d[i].yon = d[i].im.yon; d[i].vx = d[i].im.yon * q.v.hiz * 115 / 100; d[i].yururken = true; d[i].yuruKare += 1; if kare % 5 == 0 { parcaSac(q.x, q.y, 1, .ruh, 0, yavas: true) }
            if q.im.alt > ImzaVeri.kargaKacis { soz("KAÇTI", q.x, q.y + px(20)); ses("karga", x: q.x); dagil(i) }
            return true
        case .cellat: if !q.im.bolundu, q.can * 2 <= q.enCok, ![.havada, .yerde, .sersem].contains(q.hal) { ayril(i); return true }
        case .muhafiz: return durusAdim(i, u, yone, bos)
        case .duellocu: return selamAdim(i, u, yone, seviye)
        case .buyucu: return aynaAdim(i)
        default: if q.tur.rawValue >= DusmanTur.usak.rawValue, bolgeAdim(i, u, yone, bos, seviye) { return true }
        }
        // sancağın verdiği yeni hareket: uzaktan üstüne atılır
        if d[i].im.sancak > 0, d[i].hal == .yaklas, d[i].im.atilBekle == 0, !q.v.uzak, q.v.ucan == 0, !q.im.asili, !q.im.dalgic, q.y <= q.zem, o.yerde, abs(o.y - q.y) < px(24), ImzaVeri.atilYer.contains(u) {
            d[i].im.atilBekle = ImzaVeri.atilBekle; d[i].im.atiliyor = true; d[i].yon = yone; d[i].vx = sinirla((o.x - yone * px(36) - q.x) / 26, -1700, 1700); d[i].vy = 962; d[i].y += 1; gec(i, .sicra); efekt("toz_buyuk", q.x, q.y, yone, 3); ses("savur_agir", cesit: 2, x: q.x); return true
        }
        return false
    }
    /// Kül bırakmadan yok olur: kopya, kaçan karga, birleşen kemikçik
    func dagil(_ i: Int) { let v = d[i].v; parcaSac(d[i].x, d[i].y + px(v.govde.y1 / 2), 14, .lila, 0, guc: 2); d[i].can = 0; d[i].hal = .olu; d[i].kare = 60; d[i].sayildi = true; d[i].gorunmez = true; d[i].vx = 0; d[i].vy = 0 }

    // MARK: Kalkanlı duvarı
    private func duvarAdim(_ i: Int, _ u: Int, _ yone: Int) -> Bool {
        let q = d[i]; if q.im.sayac > 0 { d[i].im.sayac -= 1 }
        func boz() { if let j = d.firstIndex(where: { $0.no == q.im.es }) { d[j].im.es = 0; d[j].im.sayac = ImzaVeri.duvarBekle }; d[i].im.es = 0; d[i].im.sayac = ImzaVeri.duvarBekle }
        if q.im.es != 0 {
            guard let j = d.firstIndex(where: { $0.no == q.im.es && $0.canli }), [.dolan, .yaklas, .saldiri, .siper].contains(d[j].hal), [.dolan, .yaklas, .saldiri, .siper].contains(q.hal), q.kalkan == 0, d[j].kalkan == 0, abs(d[j].x - q.x) < px(ImzaVeri.duvarBoz), abs(d[j].y - q.y) < px(14) else { if q.im.es != 0 { boz(); ses("kalkan_ac", siddet: 60, x: q.x) }; return false }
            // duvar ağır döner: üstünden atlayan arkada kalır
            if yone != q.im.yon { d[i].im.alt += 1; if d[i].im.alt > ImzaVeri.duvarDonus { d[i].im.alt = 0; d[i].im.yon = yone } } else { d[i].im.alt = 0 }
            guard q.hal == .dolan || q.hal == .yaklas && yone != d[i].im.yon else { return false }
            if q.hal == .yaklas { gec(i, .dolan) }
            d[i].yon = d[i].im.yon; if yone == d[i].yon { if d[i].bekleme > 0 { d[i].bekleme -= 1 } } else { d[i].bekleme = max(8, d[i].bekleme) }
            let on = (q.x - d[j].x) * d[i].yon >= 0, hedef = on ? o.x - d[i].yon * px(54) : d[j].x - d[i].yon * px(ImzaVeri.duvarAra), f = hedef - q.x      // öndeki yürür, arkadaki yanında kalır
            yuru(i, abs(f) < px(4) ? 0 : isaretli(f), on ? ImzaVeri.duvarHiz : 110); return true
        }
        guard q.hal == .dolan, q.im.sayac == 0, u < 230, imzaOlur(q.tur), let j = d.indices.filter({ d[$0].tur == .kalkanli && yakinMi(i, $0, 190, 14) && d[$0].im.es == 0 && d[$0].im.sayac == 0 && d[$0].hal == .dolan && d[$0].kalkan == 0 && (d[$0].x - o.x) * (q.x - o.x) > 0 }).min(by: { abs(d[$0].x - q.x) < abs(d[$1].x - q.x) }) else { return false }
        let f = d[j].x - q.x
        if abs(f) < px(ImzaVeri.duvarKur) {
            for (a, b) in [(i, j), (j, i)] { d[a].im.es = d[b].no; d[a].im.yon = yone; d[a].im.alt = 0; d[a].yon = yone }; imzaGoster(q.tur); ses("kalkan", x: q.x); efekt("kirik", (q.x + d[j].x) / 2, q.y + px(26), yone, 2); return true
        }
        guard abs(q.x - o.x) > abs(d[j].x - o.x) || q.no > d[j].no else { return false }      // geride kalan yanına koşar
        d[i].yon = yone; if d[i].bekleme > 0 { d[i].bekleme -= 1 }; yuru(i, isaretli(f), 130); return true
    }

    // MARK: Kemikçikler birleşir
    private func birlesAdim(_ i: Int, _ bos: Bool) -> Bool {
        let q = d[i]
        guard !q.im.kurdu, bos else { d[i].im.alt = 0; return false }
        guard let j = d.indices.filter({ d[$0].tur == .yigincik && !d[$0].im.kurdu && yakinMi(i, $0, ImzaVeri.birlesUzak, 30) }).min(by: { abs(d[$0].x - q.x) < abs(d[$1].x - q.x) }) else { d[i].im.sayac = 0; d[i].im.alt = 0; return false }
        d[i].im.sayac += 1; d[i].im.hedef = d[j].no
        guard d[i].im.sayac > ImzaVeri.birlesBas, d[j].im.sayac > ImzaVeri.birlesBas, imzaOlur(.yigincik) else { return false }
        if d[i].im.sayac == ImzaVeri.birlesBas + 1 { imzaGoster(.yigincik) }
        let f = d[j].x - q.x; if q.hal != .dolan { gec(i, .dolan) }; d[i].yon = f >= 0 ? 1 : -1
        if abs(f) > px(16) { yuru(i, d[i].yon, 100); atlaBirles(i); return true }
        d[i].vx = 0; d[i].im.alt += 1; if kare % 4 == 0 { parcaSac(q.x, q.y + px(10), 1, .kemik, 0, yavas: true) }
        guard d[i].im.alt >= ImzaVeri.birlesSon, d[j].im.alt >= ImzaVeri.birlesSon - 2, q.no < d[j].no else { return true }
        let x = (q.x + d[j].x) / 2, y = dusmanEkle(.yigin, piksel(x), y: piksel(q.y), dogus: true); d[y].alan = q.alan; d[y].im.kurdu = true; d[y].can = max(1, d[y].enCok * ImzaVeri.birlesCan / 100); d[y].gecikenCan = d[y].can
        dagil(i); dagil(j); efekt("toz_buyuk", x, q.y, 1, 4); ses("dogus"); ses("vur_kemik", cesit: 4, x: x); return true
    }
    private func atlaBirles(_ i: Int) { if d[i].engel != 0, d[i].y <= d[i].zem { d[i].vy = 900; d[i].y += 1 } }

    // MARK: Cellat ikiye ayrılır
    private func ayril(_ i: Int) {
        let q = d[i], c = max(1, q.can * ImzaVeri.cellatPay / 100); var x = q.x
        for s in [q.yon, -q.yon] { let a = q.x - s * px(42); if a > px(solSinir + 16), a < px(sagSinir - 16), harita == nil || !harita!.carpar(a, q.y + 256, px(9), px(40)) && abs(harita!.zemin(a, q.y + px(4), px(6)) - q.y) < px(6) { x = a; break } }
        let j = dusmanEkle(.cellat, piksel(x), y: piksel(q.y)); d[j].alan = q.alan; imzaGoster(.cellat)
        for (a, b) in [(i, j), (j, i)] { d[a].can = c; d[a].enCok = max(c, q.enCok / 2); d[a].gecikenCan = c; d[a].im.bolundu = true; d[a].im.hedef = d[b].no; d[a].yon = q.yon; d[a].denge = 0; d[a].sersemSure = 34; d[a].bekleme = a == i ? 10 : 50; d[a].vx = 0; gec(a, .acik); parcaSac(d[a].x, d[a].y + px(28), 14, .lila, 0, guc: 3) }
        efekt("halka", q.x, q.y + px(28), 1, 4); ses("kaybol", perde: 80, x: q.x); sars(2, 1, 0)
    }

    // MARK: Muhafız ilk vuruşu karşılar
    private func durusAdim(_ i: Int, _ u: Int, _ yone: Int, _ bos: Bool) -> Bool {
        if d[i].im.sayac > 0 { d[i].im.sayac -= 1 }
        if d[i].im.pusu > 0 {
            guard d[i].hal == .siper else { d[i].im.pusu = 0; return false }
            d[i].im.pusu -= 1; d[i].vx = 0; if d[i].im.pusu == 0 { d[i].sersemSure = ImzaVeri.durusAcik; d[i].poz = .orta; gec(i, .acik); soz("BOŞA", d[i].x, d[i].y + px(d[i].v.govde.y1 + 8)); ses("bos", x: d[i].x) }
            return true
        }
        guard bos, d[i].im.sayac == 0, o.hal == .hareket, !o.son, o.kare <= 3, o.h.kutu.x1 > 0, (d[i].x - o.x) * o.yon > 0, u < o.h.kutu.x1 + ImzaVeri.durusPay, abs(o.y - d[i].y) < px(30), imzaOlur(.muhafiz), test?.saldirmaz != true, imz.duello == 0 else { return false }
        d[i].im.sayac = ImzaVeri.durusBekle; d[i].im.pusu = ImzaVeri.durusSure; d[i].yon = yone; d[i].vx = 0; d[i].sersemSure = 999; gec(i, .siper); imzaGoster(.muhafiz); ses("karsila_kalk", x: d[i].x); efekt("parilti", d[i].x + yone * px(14), d[i].y + px(34), yone, 2); return true
    }
    /// Duruşa vuruldu: seker, mızrak hemen karşılık verir
    func karsiKoy(_ i: Int, _ yone: Int, _ x: Int, _ y: Int, dogrudan: Bool) {
        d[i].im.pusu = 0; engellendi(i, yone, x, y, dogrudan: dogrudan); guard d[i].hal == .siper, let k = d[i].v.saldirilar.firstIndex(where: { $0.kosul == .kural }) else { return }
        d[i].yon = -yone; d[i].sIdx = k; saldiriBasla(i)
    }

    // MARK: Düellocu selam verir
    private func selamAdim(_ i: Int, _ u: Int, _ yone: Int, _ seviye: Bool) -> Bool {
        if d[i].im.selam > 0 {
            guard d[i].hal == .dolan else { d[i].im.selam = 0; return false }
            d[i].im.selam -= 1; d[i].yon = yone; d[i].vx = 0
            if d[i].im.selam == 0 { if !imz.saldirdi { imz.duello = d[i].no; imz.duelloKare = ImzaVeri.duelloSure; soz("DÜELLO", d[i].x, d[i].y + px(64)); ses("can", siddet: 70, x: d[i].x) }; d[i].bekleme = 12 }
            return true
        }
        guard !d[i].im.selamVerdi, d[i].hal == .dolan, seviye, u < ImzaVeri.selamUzak, imz.duello == 0, imzaOlur(.duellocu), test?.saldirmaz != true, !d.contains(where: { $0.im.selam > 0 }) else { return false }
        d[i].im.selamVerdi = true; d[i].im.selam = ImzaVeri.selam; imz.saldirdi = false; d[i].vx = 0; imzaGoster(.duellocu); ses("selam", x: d[i].x); return true
    }
    /// Selam verene ya da düello dışındakine vuruldu: anlaşma bozulur, bekleyenlerin hepsi gelir
    func hile(_ i: Int) {
        imz.duello = 0; imz.saldirdi = true; for j in d.indices where j != i && d[j].canli && !d[j].uyku { d[j].bekleme = min(d[j].bekleme, 4) }; jetonBekle = 0; ses("uyandi", x: d[i].x)
    }

    // MARK: Aynalı Büyücü
    private func aynaAdim(_ i: Int) -> Bool {
        guard d[i].im.kopya == 0 else { return false }
        let q = d[i]
        if q.im.alt > 0 {
            guard q.hal == .dolan else { d[i].im.alt = 0; d[i].gorunmez = false; return false }
            d[i].im.alt -= 1; d[i].vx = 0; guard d[i].im.alt == 0 else { return true }
            var yer: [Int] = []
            for a in ImzaVeri.aynaYer { let x = o.x + px(a); guard x > px(solSinir + 20), x < px(sagSinir - 20), yer.allSatisfy({ abs($0 - x) > px(46) }), harita == nil || !harita!.carpar(x, o.zem + 256, px(9), px(44)) && abs(harita!.zemin(x, o.zem + px(4), px(6)) - o.zem) < px(6) else { continue }; yer.append(x); if yer.count == 3 { break } }
            d[i].gorunmez = false; guard yer.count > 1 else { d[i].im.sayac = 60; return true }
            yer.swapAt(0, rast.arasi(0, yer.count - 1)); d[i].x = yer[0]; d[i].y = o.zem; d[i].zem = o.zem; d[i].bekleme = 24
            for x in yer.dropFirst() { let j = dusmanEkle(.buyucu, piksel(x), y: piksel(o.zem)); d[j].alan = q.alan; d[j].im.kopya = q.no; d[j].im.alt = ImzaVeri.aynaOmur; d[j].enCok = q.enCok; d[j].can = q.can; d[j].gecikenCan = q.can; d[j].bekleme = 20 + rast.arasi(0, 50) }
            for x in yer { parcaSac(x, o.zem + px(26), 12, .lila, 0, guc: 2); efekt("halka_yer", x, o.zem, 1, 3) }; ses("belir"); imzaGoster(.buyucu); return true
        }
        guard q.hal == .dolan, !d.contains(where: { $0.im.kopya == q.no && $0.canli }) else { return false }
        d[i].im.sayac += 1; guard d[i].im.sayac >= ImzaVeri.aynaAra, abs(o.x - q.x) < px(260), o.yerde, abs(o.y - q.y) < px(90), imzaOlur(.buyucu), test?.saldirmaz != true else { return false }
        d[i].im.sayac = 0; d[i].im.alt = ImzaVeri.aynaKayip; d[i].gorunmez = true; parcaSac(q.x, q.y + px(26), 18, .lila, 0, guc: 2); ses("kaybol", x: q.x); return true
    }

    // MARK: ölüm
    func imzaOldu(_ i: Int, _ yone: Int) {
        let q = d[i]
        if q.v.patlar { d[i].vx = yone * ImzaVeri.korSavur; d[i].vy = 520; d[i].y = max(q.y, q.zem + 1); imzaGoster(q.tur) }
        if q.no == imz.duello { imz.duello = 0; jetonBekle = 50 }
        if q.tur == .cellat, let j = d.firstIndex(where: { $0.no == q.im.hedef && $0.canli }), d[j].hal != .sersem { dengeKir(j, yone); soz("ŞAŞIRDI", d[j].x, d[j].y + px(66)) }
        for n in alanlar.indices where alanlar[n].sahip == q.no { if alanlar[n].tur == .sancak { alanlar[n].omur = min(alanlar[n].omur, 20); alanlar[n].can = 0 } else if alanlar[n].tur == .ors { alanlar[n].omur = min(alanlar[n].omur, 200) } }
        if !q.im.dirildi, !q.v.boss, q.v.tehdit > 0, !q.v.patlar, q.huy == nil, q.tur != .agitci, q.im.kopya == 0, q.y > -px(8), q.y - q.zem < px(140) { imz.olenler.append(Olen(no: q.no, tur: q.tur, x: q.x, y: q.zem, alan: q.alan, omur: ImzaVeri.oluSure)); if imz.olenler.count > 5 { imz.olenler.removeFirst() } }
    }
    /// Kor Kafa'nın fitili: savrulurken değdiğinde ya da süresi dolunca patlar, herkese işler
    func fitilAdim(_ i: Int) {
        guard !d[i].im.bolundu else { return }
        let q = d[i], k = Kutu(-13, -4, 13, 20).tasi(piksel(q.x), piksel(q.y), 1); if kare % 3 == 0 { parcaSac(q.x, q.y + px(14), 2, .kor, 0, guc: 2) }
        guard q.kare >= ImzaVeri.korFitil || q.kare > 3 && (q.engel != 0 || d.contains { $0.no != q.no && $0.canli && !$0.gizli && $0.govdeK.kesisir(k) }) else { return }
        d[i].im.bolundu = true; d[i].vx = 0; patlamaEkle(q.x, q.y + px(12), ImzaVeri.korYar, ImzaVeri.korHasar, gecikme: 1, ruh: false, denge: ImzaVeri.korDenge, dusmanca: true)
    }
    func olenAdayi(_ i: Int) -> Int? { imz.olenler.filter { abs($0.x - d[i].x) < px(ImzaVeri.dirilUzak) && abs($0.y - d[i].y) < px(150) && $0.omur > 100 }.min { abs($0.x - o.x) < abs($1.x - o.x) }?.no }

    // MARK: ⛓ başkası vurur
    /// Zincirci tuttu: en yakın dostu hemen yüklenir. Kimse yoksa tutuş kısa sürer
    func firsatVer(_ i: Int) {
        guard d[i].tur == .zincirci else { return }; d[i].im.alt = 0; imzaGoster(.zincirci)
        guard let j = d.indices.filter({ yakinMi(i, $0, ImzaVeri.firsatUzak + 60) && [.dolan, .yaklas].contains(d[$0].hal) && !d[$0].v.boss && d[$0].tur != .zincirci && !d[$0].gizli && abs(d[$0].x - o.x) < px(ImzaVeri.firsatUzak) }).min(by: { abs(d[$0].x - o.x) < abs(d[$1].x - o.x) }) else { return }
        let u = abs(piksel(d[j].x - o.x)), l = d[j].v.saldirilar.indices.filter { d[j].v.saldirilar[$0].isaret != .tut && d[j].v.saldirilar[$0].hasar > 0 && secilir(j, $0) }
        guard let k = l.first(where: { d[j].v.saldirilar[$0].menzil.contains(u) }) ?? l.first else { return }
        d[i].im.alt = 1; d[j].bekleme = 0; d[j].sIdx = k; gec(j, .yaklas); efekt("parilti", d[j].x, d[j].y + px(d[j].v.govde.y1 + 10), 1, 2)
    }

    // MARK: çukur
    /// Kazmacının önünde, düz ve sağlam bir yer
    func cukurYeri(_ i: Int) -> Int? {
        let q = d[i], x = q.x + q.yon * px(38); guard x > px(solSinir + 40), x < px(sagSinir - 40), !alanlar.contains(where: { $0.tur == .cukur && abs($0.x - x) < px(96) }) else { return nil }
        if let m = harita { for a in [-22, 0, 22] { guard abs(m.zemin(x + px(a), q.y + px(4), px(2)) - q.y) < px(2), m.altindaki(x + px(a), q.y, px(2)) == .dolu else { return nil } } }
        return x
    }
    /// Yürürken önündeki çukuru görür; savrulurken ve hamlede görmez
    func cukurda(_ x: Int, _ y: Int, pay: Int = 0) -> Bool { !alanlar.isEmpty && alanlar.contains { $0.tur == .cukur && abs($0.x - x) < px($0.yar + pay) && abs($0.y - y) < px(8) } }
    /// Ağır olan da çukurun kenarında itilir
    func cukuraIt(_ i: Int, _ yone: Int, _ s: VurusSinif) { if s != .hafif, cukurda(d[i].x + yone * px(18), d[i].y, pay: 20) { ite(i, yone * px(ImzaVeri.cukurIt)) } }

    // MARK: yerde kalanlar
    /// Oyuncu ayağıyla üstünde mi
    private func ustunde(_ a: Alan, _ pay: Int) -> Bool { o.yerde && abs(o.y - a.y) < px(8) && abs(o.x - a.x) < px(a.yar - pay) }
    /// Düşman bastı: ortak tehlikeler onlara da işler
    func ortakVur(_ i: Int, _ s: String, can c: Int = ImzaVeri.ortakCan, denge: Int = 0) {
        let y = d[i].x >= o.x ? 1 : -1; if d[i].uyku { d[i].uyku = false }
        canDus(i, max(6, min(120, d[i].enCok * c / 100)), etiket: s); guard d[i].canli else { return }
        d[i].parla = 2; d[i].donma = max(d[i].donma, ayar.his.dondur(5)); if denge > 0 { d[i].denge += denge; d[i].dengeSayac = 0 }
        if denge == 0 || d[i].denge >= d[i].v.dengeEnCok { if d[i].hal != .sersem { dengeKir(i, y) } } else if d[i].v.sinif != .agir, !d[i].im.asili, d[i].v.ucan == 0 { d[i].sersemSure = 30; d[i].poz = .orta; d[i].vx = y * 300; gec(i, .vuruldu) }
    }
    /// true: bu yer türü imzalardan
    func imzaAlan(_ n: Int) -> Bool {
        let a = alanlar[n]
        func basan(_ pay: Int) -> Int? { d.indices.first { d[$0].canli && !d[$0].gizli && !d[$0].im.asili && d[$0].v.ucan == 0 && d[$0].tur != .kukla && !d[$0].v.boss && d[$0].hal != .sersem && d[$0].y <= d[$0].zem + px(3) && abs(d[$0].y - a.y) < px(8) && abs(d[$0].x - a.x) < px(a.yar - pay) } }
        switch a.tur {
        case .cukur:
            guard a.kare > 8 else { return true }
            if ustunde(a, 6), o.savunmasiz, saldiriDeger(Kutu(-a.yar + 6, 0, a.yar - 6, 8).tasi(piksel(a.x), piksel(a.y), 1), isaret: .zipla, hasar: ImzaVeri.cukurHasar, agir: false, x: a.x, sahip: nil), o.hal == .yarali { o.vy = 620; o.y += 1 }
            if let i = basan(5) { d[i].x = a.x; d[i].vx = 0; alanlar[n].omur = 0; efekt("toz_buyuk", a.x, a.y, 1, 4); ses("dus", x: a.x); sars(2, 0, -1); ortakVur(i, "ÇUKUR", can: ImzaVeri.cukurCan) }      // düşenle birlikte dolar
        case .su: if ustunde(a, 2) { o.yavas = max(o.yavas, 4) }; if a.kare % 26 == 0 { parcaSac(a.x + px(gorselRast.arasi(-a.yar, a.yar)), a.y + px(2), 1, .buz, 0, yavas: true) }
        case .buzlu: if a.kare % 20 == 5 { for i in d.indices where d[i].canli && !d[i].uyku && d[i].v.ucan == 0 && abs(d[i].x - a.x) < px(a.yar + 6) && abs(d[i].y - a.y) < px(10) { birik(i, .buz, 34) } }
        case .kapan:
            guard a.can > 0, a.kare > ImzaVeri.kapanKur else { return true }
            var k = false
            if ustunde(a, 4), saldiriDeger(Kutu(-a.yar + 3, 0, a.yar - 3, 12).tasi(piksel(a.x), piksel(a.y), 1), isaret: .kac, hasar: ImzaVeri.kapanHasar, agir: false, x: a.x, sahip: nil) { k = true; if o.hal == .yarali { o.vx = 0; o.x = a.x } }
            if !k, let i = basan(3) { k = true; d[i].x = a.x; ortakVur(i, "KAPAN", denge: d[i].v.sinif == .agir ? 60 : 0) }
            if k { alanlar[n].can = 0; alanlar[n].omur = 40; ses("kapan", x: a.x); parcaSac(a.x, a.y + px(6), 8, .zirh, 0, guc: 2, yukari: 2); sars(2, 0, 1) }
        case .ors: break
        case .cubuk: if a.kare == 16 { ses("ok_saplan", x: a.x); efekt("toz", a.x, a.y, 1, 3) }
        case .sancak: if a.can > 0, a.kare % 4 == 0 { for i in d.indices where d[i].canli && !d[i].v.boss && abs(d[i].x - a.x) < px(ImzaVeri.sancakUzak) && abs(d[i].y - a.y) < px(80) { d[i].im.sancak = 6 } }
        default: return false
        }
        return true
    }
    /// Birikinti donar: üstündekini tutar
    func suDon(_ n: Int) {
        guard alanlar[n].tur == .su else { return }; let a = alanlar[n]
        alanlar[n].tur = .buzlu; alanlar[n].omur = ImzaVeri.buzSure; alanlar[n].kare = 0; ses("buz_don", x: a.x); parcaSac(a.x, a.y + px(4), 14, .buz, 0, guc: 2, yukari: 2)
        for i in d.indices where d[i].canli && !d[i].v.boss && d[i].v.ucan == 0 && !d[i].gizli && abs(d[i].x - a.x) < px(a.yar + 9) && abs(d[i].y - a.y) < px(12) { if d[i].durum[1] == 0 { durumBaslat(i, .buz) }; d[i].denge += ImzaVeri.buzDenge; if d[i].denge >= d[i].v.dengeEnCok, d[i].hal != .sersem { dengeKir(i, d[i].x >= o.x ? 1 : -1) } }
    }
    func suBul(_ x: Int, _ y: Int, _ pay: Int) -> Int? { alanlar.firstIndex { $0.tur == .su && abs($0.x - x) < px($0.yar + pay) && abs($0.y - y) < px(20) } }
    /// Oyuncunun vuruş kutusu: ip, sancak, birikinti
    func imzaKir(_ k: Kutu) {
        for i in d.indices where d[i].tur == .ipteki && d[i].im.asili && d[i].hal != .olu && !d[i].uyku { if ipKutu(i).kesisir(k) { ipKes(i, d[i].x >= o.x ? 1 : -1) } }
        guard !alanlar.isEmpty else { return }
        let buz = nit.oz[o.silah.rawValue] == .buz
        for n in alanlar.indices {
            let a = alanlar[n]
            if a.tur == .su, buz, Kutu(piksel(a.x) - a.yar, piksel(a.y) - 4, piksel(a.x) + a.yar, piksel(a.y) + 10).kesisir(k) { suDon(n) }
            guard a.tur == .sancak, a.can > 0, a.vuran != o.hareketNo, Kutu(piksel(a.x) - 9, piksel(a.y), piksel(a.x) + 9, piksel(a.y) + 62).kesisir(k) else { continue }
            alanlar[n].vuran = o.hareketNo; alanlar[n].can -= o.hal == .hareket && o.h.sinif.rawValue >= 2 ? 2 : 1; o.donma = max(o.donma, ayar.his.dondur(3)); parcaSac(a.x, a.y + px(40), 8, .ahsap, o.x <= a.x ? 1 : -1, guc: 2); ses("tas_kir", siddet: 70, x: a.x); titre(.orta)
            if alanlar[n].can <= 0 { alanlar[n].omur = 26; soz("DEVRİLDİ", a.x, a.y + px(66)); ses("sancak_dus", x: a.x); sars(2, 0, -1); if let i = d.firstIndex(where: { $0.no == a.sahip && $0.canli }) { ortakVur(i, "SANCAK", can: 6, denge: 60) } }
        }
    }

    // MARK: mermi
    /// Kalkanlı buz şövalyesi hafif mermiyi geri yollar
    func yansit(_ m: Int, _ i: Int) -> Bool {
        let q = mermiler[m], v = q.v; guard d[i].tur == .buzSov, d[i].kalkanli, v.sinif != .agir, v.etkin == 0, q.vx != 0, d[i].yon == -isaretli(q.vx), imzaOlur(.buzSov) else { return false }
        mermiler[m] = Mermi(tur: .ok, x: d[i].x + d[i].yon * px(20), y: q.y, vx: d[i].yon * 1000, vy: 0, yon: d[i].yon, hasar: 9, omur: 160, sahip: d[i].no)
        imzaGoster(.buzSov); d[i].parla = 1; efekt("kiv_engel", d[i].x + d[i].yon * px(14), q.y, -d[i].yon, 2); ses("kalkan", cesit: 4, x: d[i].x); soz("GERİ YOLLADI", d[i].x, d[i].y + px(62)); return true
    }
    /// Zıpkın duvara saplandı: üstüne basılan çıkıntı
    func zipkinSapla(_ q: Mermi) {
        guard q.ozel == .sapla, !q.bizim, abs(q.vx) > abs(q.vy) * 2 else { return }
        if let h = harita { guard Harita.dolu(h.al((q.x + q.yon * px(14)) >> 12, q.y >> 12)) else { return } }
        if zeminler.filter({ $0.tur == .zipkin }).count >= ImzaVeri.zipkinSay, let n = zeminler.firstIndex(where: { $0.tur == .zipkin }) { zeminler.remove(at: n) }
        let a = q.x - q.yon * px(ImzaVeri.zipkinBoy), b = q.x + q.yon * px(6); zeminler.append(CanliZemin(x0: min(a, b), x1: max(a, b), y: q.y, tur: .zipkin, omur: ImzaVeri.zipkinSure)); ses("ok_saplan", perde: 80, x: q.x)
    }
}
