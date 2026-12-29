// Savaşçı: işaretlere bakarak savunan, her silahı kullanan bot. 41 türün hepsine ve boss'lara karşı aynı kurallarla oynar.
// Gördüğünü "gecikme" kare sonra bilir; "dogru" yüzdesi işareti kaç kez doğru okuduğudur.
struct Tehlike { var no: Int, kalan: Int, isaret: Isaret, yon: Int, yerden = false, uzak = 0 }
struct Savasci {
    var r: Rastgele, dogru: Int, gecikme: Int, sapma: Int, tempo: Int
    var karar: [Int: (Bool, Int)] = [:], sayac: [Int: (kare: Int, s: Int, say: Int)] = [:]
    var son: UInt16 = 0, tut = 0, tutTus: UInt16 = 0, bekle = 0, sonHedef = 0
    var okunan = 0, yanlis = 0
    var yakinTehdit = 999                  // görülen en yakın vuruşa kalan kare: yetenek arada biter mi
    var ziplaX = 9                          // zıplarken gidilecek yan; 9: hedefe
    var yetenek = true, hepKac = false       // ölçüm için: yetenek kapalı · işarete bakmadan her vuruştan kaçan
    init(dogru: Int, tohum: UInt64) { r = Rastgele(tohum &* 91 &+ 7); self.dogru = dogru; gecikme = dogru >= 100 ? 12 : 19; sapma = dogru >= 100 ? 0 : 2; tempo = dogru >= 100 ? 1 : 6 }

    /// Oyuncuya değecek vuruşlar, en yakını önce
    mutating func tehditler(_ w: Dunya) -> [Tehlike] {
        let o = w.o; var l: [Tehlike] = []; let ben = o.govde
        func genis(_ k: Kutu, _ x: Int, _ y: Int) -> Kutu { Kutu(k.x0 - x, k.y0 - y, k.x1 + x, k.y1 + y) }
        for (i, q) in w.d.enumerated() where q.canli && !q.uyku && q.tur != .kukla && w.yakin(i) {
            let e = sayac[q.no] ?? (999, -1, 0); let yeni = q.hal == .saldiri && (q.kare < e.kare || q.sIdx != e.s); sayac[q.no] = (q.hal == .saldiri ? q.kare : 999, q.sIdx, e.say + (yeni ? 1 : 0))
            guard q.saldiriyor, q.kare >= gecikme else { continue }
            let s = q.s, kalan = q.temasaKalan; guard s.kutu.x1 > s.kutu.x0 else { continue }
            var x = piksel(q.x); let y = piksel(q.y); var pay = 12
            for (a, b, v) in s.ilerle { let i = max(q.kare, a), j = min(q.kare + max(0, kalan) + s.etkin, b); if j > i { x += q.yon * v * (j - i) / 256 } }
            if s.sicra != nil || s.isinla != nil || s.dalis != nil { x = piksel(o.x); pay = 30 }
            // yol boyunca süpürülen alan
            let k0 = s.kutu.tasi(piksel(q.x), y, q.yon), k1 = s.kutu.tasi(x, y, q.yon), k = genis(Kutu(min(k0.x0, k1.x0), min(k0.y0, k1.y0) - (s.sicra != nil || s.dalis != nil ? 60 : 0), max(k0.x1, k1.x1), max(k0.y1, k1.y1)), pay, 10)
            guard k.kesisir(ben) else { continue }
            let say = s.temaslar.filter { q.kare >= $0 + s.etkin }.count
            // ilerleyen saldırı gövdeye daha geç varır
            var kal = kalan; if !s.kutu.tasi(piksel(q.x), y, q.yon).kesisir(ben), let i = s.ilerle.last, i.2 > 0, kalan <= 2 || s.ilerle.count == 1, s.sicra == nil { let uz = max(0, abs(piksel(o.x - q.x)) - s.kutu.x1 - 7); kal = max(kalan, max(0, i.0 - q.kare) + uz * 256 / i.2) }
            l.append(Tehlike(no: q.no * 4096 + sayac[q.no]!.say * 8 + say, kalan: kal, isaret: s.isaretAl(q.kare), yon: q.x >= o.x ? 1 : -1, uzak: piksel(q.x - o.x)))
        }
        for m in w.mermiler where !m.bizim {
            let v = MermiSatir.dizi[m.tur.rawValue], dx = piksel(m.x - o.x), g = v.kutu.x1 + 9; var t = -1, yerden = false
            if m.tur == .yerOku { if abs(dx) < 36 { t = m.omur - Mermi.yerEtkin; yerden = true } }
            else if m.bekle > 0 || v.etkin > 0 && m.kare < 100 && m.vx == 0 { if abs(dx) < g + 8 { t = m.bekle + (v.cekim > 0 ? kok(max(0, m.y - o.y - px(40)) * 2 / max(1, v.cekim)) : 0); yerden = true } }
            else if m.vx == 0, m.vy <= 0, abs(dx) < g + 4 { let h = m.y - o.y - px(44); if h > -px(50) { t = kok(max(0, h) * 2 / max(1, v.cekim)) - m.kare / 2; t = max(0, t); yerden = true } }
            else if m.vx != 0 { let bag = m.vx - o.vx, uz = max(0, abs(dx) - v.kutu.x1 - 7); if dx * bag < 0 || abs(dx) < v.kutu.x1 + 7 { t = uz * 256 / max(120, abs(bag)); let y = piksel(m.y + m.vy * t - v.cekim * t * t / 2) - piksel(o.y); if !v.yerde && v.gudum == 0 && (y + v.kutu.y1 < -4 || y + v.kutu.y0 > 50) { t = -1 }; if v.yerde && abs(piksel(m.y - o.y)) > 26 { t = -1 } } }
            if t >= 0 { l.append(Tehlike(no: -(m.sahip * 4096 + (w.kare + m.omur) / 3 % 4096), kalan: t, isaret: v.isaret, yon: dx >= 0 ? 1 : -1, yerden: yerden)) }
        }
        for p in w.patlamalar where p.dusmanca && abs(p.x - o.x) < px(p.r + 8) && abs(p.y - o.y) < px(p.r + 30) { l.append(Tehlike(no: -(p.x / 512 * 64 + 9), kalan: p.bekle, isaret: .kac, yon: p.x >= o.x ? 1 : -1, yerden: true)) }
        // Ocak Anası'nın sahnesi: tutuşan yer ve alev atan baca
        if let b = w.bs, b.tur == .ana, b.bitti == 0 {
            let y = BossKuralVeri.yanginSure - b.yangin; if b.asama >= 3, y > -BossKuralVeri.yanginAlev, y < 40, o.y - b.zem < px(16) { l.append(Tehlike(no: -(1 << 40) - w.kare / 240, kalan: y, isaret: .zipla, yon: 1)) }
            for (n, q) in b.bacalar.enumerated() where q.kare >= 0 && q.kapali == 0 && abs(q.x - o.x) < px(24) { l.append(Tehlike(no: -(1 << 41) - n * 4096 - w.kare / 240, kalan: max(0, BossKuralVeri.bacaUyari - q.kare), isaret: .kac, yon: q.x >= o.x ? 1 : -1, yerden: true)) }
        }
        // tuzaklar: bıçağın ya da alevin gövdeye değeceği ilk kare
        if let b = w.bolum { for (n, q) in b.nesneler.enumerated() where q.tur == .balta || q.tur == .alev || q.tur == .sarkit && q.durum == 1 {
            let dx = q.x - piksel(o.x); guard abs(dx) < 90, abs(q.y - piksel(o.y)) < 260 else { continue }
            if q.tur == .sarkit { if abs(dx) < 18 { l.append(Tehlike(no: -(n + 1) * 64, kalan: max(0, 30 - q.kare), isaret: .kac, yon: dx >= 0 ? 1 : -1, yerden: true)) }; continue }
            for t in stride(from: 0, through: 16, by: 2) {
                let f = (w.kare + t + q.faz) % q.sure; var k = Kutu(q.x - 9, q.y, q.x + 9, q.y + 46), yon = dx >= 0 ? 1 : -1
                if q.tur == .alev { if f < 26 || f >= 74 { continue } } else { let p = f * 64 / q.sure, c = p % 32, s = (c <= 16 ? Dunya.sinus[c] : Dunya.sinus[32 - c]) * (p < 32 ? 1 : -1), ax = q.h * (s * 13 / 16) / 256 * 7 / 8, ay = kok(q.h * q.h - ax * ax); k = Kutu(q.x + ax - 13, q.y - ay - 10, q.x + ax + 13, q.y - ay + 10); yon = q.x + ax >= piksel(o.x) ? 1 : -1 }
                if k.kesisir(ben) { l.append(Tehlike(no: -(n + 1) * 4096 - (w.kare + t) / q.sure, kalan: t, isaret: .kac, yon: yon)); break }
            }
        } }
        return l.sorted { $0.kalan < $1.kalan }
    }
    /// Kaçılacak yön: altı dolu, tehditten uzak
    func kacYon(_ w: Dunya, _ e: Tehlike) -> Int {
        let o = w.o
        func iyi(_ y: Int) -> Bool { guard w.harita != nil else { return true }; let x = o.x + y * px(92); if x < px(w.solSinir + 14) || x > px(w.sagSinir - 14) { return false }; for a in [40, 92] { let z = w.zeminAl(o.x + y * px(a), o.y + px(4), px(5)); if z < o.y - px(34) || (w.harita!.dikenMi(o.x + y * px(a), z)) { return false } }; return true }
        let tercih = e.yerden ? -e.yon : e.yon      // önden gelene doğru yuvarlan, yerden çıkandan uzaklaş
        return iyi(tercih) ? tercih : (iyi(-tercih) ? -tercih : 0)
    }
    /// nil: tehlike yok, istediğini yap
    mutating func savun(_ w: Dunya) -> Girdi? {
        let o = w.o; let l = tehditler(w); yakinTehdit = l.first?.kalan ?? 999
        func bas(_ g: inout Girdi, _ d: UInt16) { if son & d == 0 { g.basili |= d } }
        if o.hal == .tutulu { var g = Girdi(); if o.kare >= gecikme, dogru >= 100 || r.yuzde(12) { bas(&g, Girdi.degis) }; return g }      // ⛓: silah değiştirip kurtulur
        // yerdeki kordan çık
        if o.yerde, o.hal == .yer, let a = w.alanlar.first(where: { $0.tur == .kor && abs($0.x - o.x) < px($0.yar + 9) && abs($0.y - o.y) < px(12) }) { let y = kacYon(w, Tehlike(no: 0, kalan: 0, isaret: .kac, yon: a.x >= o.x ? 1 : -1, yerden: true)); if y != 0, l.first(where: { $0.kalan < 12 }) == nil { return Girdi(x: y) } }
        for e in l where e.kalan > -2 && e.kalan < (dogru >= 100 ? 32 : 24) {
            if karar.count > 600 { karar = [:] }
            if karar[e.no] == nil { let i = r.yuzde(dogru); karar[e.no] = (i, sapma == 0 ? 0 : r.arasi(-sapma, sapma)); okunan += 1; if !i { yanlis += 1 } }
            let (iyi, kay) = karar[e.no]!; var g = Girdi()
            if hepKac { if e.kalan <= 6, o.hak > 0, w.olur(.kacin) { g.x = kacYon(w, e); bas(&g, Girdi.kacin); return g }; if e.kalan < 8 { return g }; continue }
            if !iyi { if e.kalan < 14 { if e.no % 3 == 0, e.kalan > 9, w.olur(.karsila), o.hal != .karsila { bas(&g, Girdi.karsila) }; return g }; continue }
            switch e.isaret {
            case .karsila:
                if o.yon != e.yon, e.kalan <= 11 { g.x = e.yon }
                if o.silah == .tabut, e.kalan <= 16, o.yon == e.yon, [.yer, .karsila, .siper].contains(o.hal) { g.basili |= Girdi.karsila; return g }      // tabut: siperde yer, saklar
                if e.kalan <= 5 + kay {
                    if o.hal == .karsila || o.hal == .siper { return g }
                    if w.olur(.karsila) { g.x = 0; bas(&g, Girdi.karsila) } else if o.hak > 0, w.olur(.kacin) { g.x = kacYon(w, e); bas(&g, Girdi.kacin) }
                    return g
                }
            case .boz: if let b = SilahVeri.bilgi[o.silah.rawValue].bozan, let h = yetTus(w, b), e.kalan > h.hazirlik + 1, abs(e.uzak) < 90, w.olur(b == .yet1 ? .yet1 : .yet2) { g.x = o.yon == e.yon ? 0 : e.yon; bas(&g, b == .yet1 ? Girdi.yet1 : Girdi.yet2); return g }; if e.kalan > 6 + kay { continue }; if o.hak > 0, w.olur(.kacin) { g.x = kacYon(w, e); bas(&g, Girdi.kacin) }; return g      // ◯: vurmayı sürdür, dolmasına az kala kaç
            case .kac, .tut:
                if e.yerden, e.kalan > 8 { let y = kacYon(w, Tehlike(no: 0, kalan: 0, isaret: .kac, yon: e.yon, yerden: true)); g.x = y; if y != 0 { return g } }      // yavaş geleni yürüyerek terk et
                if e.kalan <= 6 + kay { if o.hak > 0, w.olur(.kacin) { g.x = kacYon(w, e); bas(&g, Girdi.kacin) } else if let b = kurtaran(w), w.olur(b == .yet1 ? .yet1 : .yet2) { bas(&g, b == .yet1 ? Girdi.yet1 : Girdi.yet2) }; return g }
            case .zipla:
                if !o.yerde, e.kalan <= 12 { g.basili |= o.vy > 0 ? Girdi.zipla : 0; if o.vx != 0 { g.x = o.vx > 0 ? -1 : 1 }; return g }
                if e.kalan <= 9 + kay { if w.olur(.zipla), o.yerde { g.x = abs(o.vx) > 200 ? (o.vx > 0 ? -1 : 1) : 0; bas(&g, Girdi.zipla); return g }; if o.hak > 0, e.kalan <= 5, w.olur(.kacin) { g.x = kacYon(w, e); bas(&g, Girdi.kacin) }; return g }
            }
            if e.kalan < (dogru >= 100 ? 24 : 13) { return g }      // vuruşa girme, bekle
        }
        return nil
    }
    static let uzaklik: [Int] = [46, 30, 42, 66, 70, 130, 28, 46, 36, 120, 50]
    /// Yeteneğin hareketi: açık, Ruh'u yetiyor ve bot yetenek kullanıyorsa
    func yetTus(_ w: Dunya, _ ad: HareketAd) -> Hareket? { let h = SilahVeri.tablo[w.o.silah.rawValue][ad.rawValue]; return yetenek && w.o.ruh >= h.bedel && (ad == .yet1 || w.nit.yet2[w.o.silah.rawValue]) ? h : nil }
    /// Kaçırmadan kurtaran yetenek
    func kurtaran(_ w: Dunya) -> HareketAd? { [HareketAd.yet1, .yet2].first { w.isi(w.o.silah, $0) == .kurtul && yetTus(w, $0) != nil } }
    /// Eldeki silahın kuralı: bot her silahı kendi diliyle oynar. nil: olağan vuruş sürsün
    mutating func kural(_ w: Dunya, _ i: Int, _ u: Int, _ yone: Int) -> Girdi? {
        var g = Girdi(); let o = w.o, q = w.d[i], iyi = dogru >= 100
        func bas(_ d: UInt16) { if son & d == 0 { g.basili |= d } }
        func tutBas(_ n: Int) { tutTus = Girdi.agir; tut = max(1, n + (sapma == 0 ? 0 : r.arasi(-sapma, sapma))); g.basili |= Girdi.agir; bekle = 4 }
        switch o.silah {
        case .tirpan:
            if o.hal == .hareket, o.ad == .hafif2, o.parlamaSayac >= 0 { if o.parlamaSayac >= OyuncuVeri.parlamaBasla + (iyi ? 0 : r.arasi(0, 3)) { bas(Girdi.saldir) }; return g }      // parlamayı bekle
            if o.hal == .yer, w.d.reduce(0, { $0 + ($1.canli ? $1.iz : 0) }) >= 3 { tutBas(26); return g }
        case .hancer: if q.dikis >= (iyi ? 6 : 4), o.silahlar.count > 1, o.gecisBekle == 0, w.olur(.degis) { bas(Girdi.degis); return g }
        case .tokmak: if o.hal == .yer, q.hal == .sersem || !q.saldiriyor, r.yuzde(iyi ? 40 : 22) { tutBas(KuralVeri.kurTik[q.hal == .sersem ? 2 : (r.yuzde(50) ? 1 : 0)] + 2); return g }
        case .zincir: if o.bagSayac > 0, !o.baglar.isEmpty, o.hal == .yer || o.hal == .hareket { g.x = yone; bas(Girdi.saldir); return g }
        case .yay: if o.hal == .yer, q.ok >= (iyi ? 5 : 4) { tutBas(SilahVeri.tablo[SilahAd.yay.rawValue][HareketAd.agir.rawValue].hazirlik + 3); return g }
        case .can: if o.agit == 0, w.tempoFark > (iyi ? 2 : 3 + r.arasi(0, 4)) { return g }      // tempoyu bekle
        case .tabut: if o.sakli * 100 >= w.depo * 40, u < 100, o.hal == .siper || o.hal == .karsila { return g }      // bırakınca salınır
        case .testere:
            if o.hal == .hareket, o.ad == .agir { if o.isi < KuralVeri.isiDolu + (iyi ? 12 : r.arasi(-60, 150)) { g.basili |= Girdi.agir }; return g }
            if o.hal == .yer, !q.saldiriyor, r.yuzde(iyi ? 45 : 28) { g.basili |= Girdi.agir; return g }
        case .fener: if o.hal == .yer || o.hal == .hareket, !q.saldiriyor, r.yuzde(20) { bas(Girdi.saldir); return g }
        default: break
        }
        return nil
    }
    /// Boss'un kendi oyunu: tırman, hava al, bekle, Ayna'ya vurma, son tacı hasatla kopar. nil: olağan dövüş
    mutating func bossOyun(_ w: Dunya, _ i: Int, _ u: Int, _ yone: Int, _ men: Int) -> Girdi? {
        guard let b = w.bs else { return nil }
        var g = Girdi(); let o = w.o, q = w.d[i]
        func bas(_ d: UInt16) { if son & d == 0 { g.basili |= d } }
        func sicra(_ n: Int) { if o.hal == .yer { bas(Girdi.zipla); tutTus = Girdi.zipla; tut = n; ziplaX = 0 } }
        switch q.tur {
        case .ayna:      // vurmak boşa: yalnız ◯ hazırlığına vurulur
            if q.saldiriyor, q.s.isaret == .boz { return nil }
            if o.yon != yone, !q.gizli { g.x = yone }; return g
        case .ana:
            guard q.hal != .sersem, u < men + 40, o.y - q.y < px(BossKuralVeri.kalpYuksek) || !o.yerde else { return nil }
            if !o.yerde { if o.y - q.y > px(BossKuralVeri.kalpYuksek - 6), w.kare % 5 == 0 { bas(Girdi.saldir) }; return g }      // havadan kalbine
            if let p = w.zeminler.filter({ $0.tur != .buz && $0.y - o.y > px(8) && $0.y - o.y < px(54) && abs(($0.x0 + $0.x1) / 2 - o.x) < px(80) }).min(by: { abs(($0.x0 + $0.x1) / 2 - o.x) < abs(($1.x0 + $1.x1) / 2 - o.x) }) { let h = (p.x0 + p.x1) / 2 - o.x; if abs(h) > (p.x1 - p.x0) / 2 - px(4) { g.x = h > 0 ? 1 : -1; return g }; sicra(18); return g }
            if u > men { return nil }; if !q.saldiriyor || q.temasaKalan > 40 { sicra(14) }; return g
        case .zangoc:
            guard q.hal != .sersem, !q.saldiriyor, let c = b.canlar.filter({ $0.bekle == 0 && abs($0.x - o.x) < px(70) }).min(by: { abs($0.x - o.x) < abs($1.x - o.x) }) else { return nil }
            if !o.yerde { if w.kare % 4 == 0 { bas(Girdi.saldir) }; return g }
            if abs(c.x - o.x) > px(16) { g.x = c.x > o.x ? 1 : -1 } else { sicra(12) }; return g
        case .basrahip, .tacsiz:      // Taçsız'ın su mührü de böyle geçilir
            if w.suda { guard b.nefes < BossKuralVeri.nefes / 2, let k = b.kabarciklar.min(by: { abs($0.x - o.x) < abs($1.x - o.x) }) else { return nil }; if abs(k.x - o.x) > px(10) { g.x = k.x > o.x ? 1 : -1 } else if o.yerde, k.y > o.y + px(50) { sicra(16) }; return g }
            guard b.su > px(12), o.yerde, o.y - b.zem < px(8), let p = w.zeminler.filter({ $0.y > o.y + px(4) }).min(by: { abs(sinirla(o.x, $0.x0, $0.x1) - o.x) < abs(sinirla(o.x, $1.x0, $1.x1) - o.x) }) else { return nil }
            if o.x < p.x0 + px(6) || o.x > p.x1 - px(6) { g.x = (p.x0 + p.x1) / 2 > o.x ? 1 : -1 } else { sicra(18) }; return g      // sudan çık: basamak ya da buz
        case .atli where q.evre < 3: if u > men + 16 { if o.yon != yone { g.x = yone }; return g }; return nil      // sürerken kovalanmaz, beklenir
        case .kral where q.evre >= 3 && q.bh.kilit:
            guard o.ruh >= OyuncuVeri.ruhEnCok, u < 100, o.yerde else { return nil }; if o.yon != yone { g.x = yone } else { bas(Girdi.ruh) }; return g
        default: return nil
        }
    }
    mutating func saldir(_ w: Dunya, _ i: Int, yururken: (Int) -> Bool = { _ in true }) -> Girdi {
        var g = Girdi(); let o = w.o, q = w.d[i], f = piksel(q.x - o.x), u = abs(f), yone = f >= 0 ? 1 : -1, dy = piksel(q.y - o.y), men = Savasci.uzaklik[o.silah.rawValue]
        func bas(_ d: UInt16) { if son & d == 0 { g.basili |= d } }
        if tut > 0 { tut -= 1; g.basili |= tutTus; if tutTus == Girdi.zipla { g.x = ziplaX == 9 ? (u > men ? yone : 0) : ziplaX }; if tut == 0 { ziplaX = 9 }; return g }
        // iksir: canı azalınca açılır, uzaksa içer
        if o.can * 100 < w.nit.can * 48, o.iksir > 0, o.yerde {
            if u > 78 || q.hal == .sersem || q.hal == .yerde || w.d.filter({ $0.canli && !$0.uyku }).allSatisfy({ !$0.saldiriyor && abs($0.x - o.x) > px(52) }) { if o.hal == .yer { bas(Girdi.iksir); return g } }
            else if o.hal == .yer, o.hak > 0, yururken(-yone) { g.x = -yone; bas(Girdi.kacin); return g }
        }
        if o.hal == .iksir { return g }
        if q.v.boss, let k = bossOyun(w, i, u, yone, men) { return k }
        let sakla = q.tur == .kral && q.evre >= 3 && q.bh.kilit      // son taç: Ruh Büyük Hasat'a
        if u > men { if yururken(yone) { g.x = yone } } else if o.yon != yone, o.hal == .yer || o.hal == .hava { g.x = yone; return g }
        // yukarıdaki hedef: zıpla, havada vur
        if dy > 34, u < men + 26 { if o.yerde { if dy < 70, u < 34, r.yuzde(30) { g.y = 1; bas(Girdi.saldir); return g }; if o.hal == .yer { bas(Girdi.zipla); tutTus = Girdi.zipla; tut = dy > 60 ? 20 : 10 } } else if w.kare % 4 == 0 { bas(Girdi.saldir) }; return g }
        if !o.yerde { if u < men + 10, w.kare % 5 == 0 { bas(Girdi.saldir) }; return g }
        guard u <= men + (o.silah == .yay ? 90 : 8) else { if u > 130, o.hak == w.nit.kacinHak, o.hal == .yer, abs(dy) < 20, yururken(yone), dogru >= 100 || r.yuzde(4) { bas(Girdi.kacin) }; return g }
        if bekle > 0 { bekle -= 1; if tempo > 1, bekle > 20, q.v.boss, o.hal == .yer, yururken(-yone) { g.x = -yone }; return g }
        if q.hal == .sersem, w.infazAdayi() != nil { bas(Girdi.saldir); return g }
        if let k = kural(w, i, u, yone) { return k }
        let ruhVar = o.ruh / 100
        if ruhVar >= 5, !sakla, r.yuzde(12) { bas(Girdi.ruh); return g }
        if yetenek, !sakla, ruhVar >= 1, r.yuzde(q.hal == .sersem || q.hal == .acik || q.hal == .saldiri && !q.saldiriyor ? 90 : yakinTehdit < 40 || q.saldiriyor && q.temasaKalan < 40 ? 0 : 60) { let ik = w.nit.yet2[o.silah.rawValue] && ruhVar >= 2 && r.yuzde(50); bas(ik ? Girdi.yet2 : Girdi.yet1); bekle = 6; return g }
        if o.silahlar.count > 1, o.gecisBekle == 0, o.hal == .hareket, o.isabet, r.yuzde(5) { bas(Girdi.degis); return g }
        if q.kalkanli || r.yuzde(2) { tutTus = Girdi.agir; tut = 26; g.basili |= Girdi.agir; bekle = 8; return g }
        if son & Girdi.saldir == 0 { bas(Girdi.saldir); bekle = tempo == 1 ? 1 : (r.yuzde(26) ? r.arasi(24, 60) : r.arasi(3, 5 + tempo)) }      // insan zincirin ardından soluklanır
        return g
    }
}
