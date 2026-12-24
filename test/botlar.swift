// Botlar: oyuncunun yerine geçer. Gördüğünü "gecikme" kare sonra bilir; hile yapmaz.
enum BotTur: String { case basan, orta, usta, sonsuz, deli }
struct Bot {
    var tur: BotTur, r: Rastgele, gecikme: Int, dogru: Int, sapma: Int
    var plan: [Int: (Int, UInt16)] = [:]      // düşman no -> (basma karesi, düğme)
    var karar: [Int: Bool] = [:]
    var son: UInt16 = 0, tut = 0, tutulan: UInt16 = 0, basma = 0, karsilaBasti = 0
    var dizi = 0, ara = 0
    init(_ t: BotTur, _ tohum: UInt64) {
        tur = t; r = Rastgele(tohum &* 77 &+ 5)
        switch t { case .usta: gecikme = 18; dogru = 100; sapma = 2; case .orta: gecikme = 21; dogru = 65; sapma = 4; default: gecikme = 0; dogru = 0; sapma = 0 }
    }
    mutating func oyna(_ w: Dunya) -> Girdi {
        var g = Girdi(); let o = w.o
        if tur == .deli { if tut <= 0 { tut = r.arasi(1, 14); tutulan = UInt16(r.arasi(0, 255)) & UInt16(r.arasi(0, 255)); dizi = r.arasi(-1, 1); ara = r.arasi(-1, 1) }; tut -= 1; g.basili = tutulan; g.x = dizi; g.y = ara; return g }
        func bas(_ d: UInt16) { if son & d == 0 { g.basili |= d } }
        defer { son = g.basili }
        guard let hedef = w.d.filter({ $0.canli }).min(by: { abs($0.x - o.x) < abs($1.x - o.x) }) else { return g }
        let f = piksel(hedef.x - o.x), u = abs(f), yone = f >= 0 ? 1 : -1
        // savunma
        if tur == .usta || tur == .orta {
            for q in w.d where q.saldiriyor && q.s.mermi == nil && q.s.kutu.x1 > 0 {
                let anahtar = q.no &* 100000 &+ (w.kare - q.kare) / 4 &* 4 &+ q.s.temaslar.filter { q.kare >= $0 + q.s.etkin }.count
                guard q.kare >= gecikme else { continue }
                let uz = abs(piksel(q.x - o.x)), yol = max(0, uz - 34) * 256 / max(1, q.s.ilerle.first?.2 ?? 1)
                let kalan = q.temasaKalan + (q.s.gorsel == "atilma" ? yol : 0)
                if karar[anahtar] == nil { karar[anahtar] = r.yuzde(dogru); if karar.count > 400 { karar = [:] } }
                guard uz < 90 else { continue }
                if !karar[anahtar]! {       // yanlış seçim: ya erken karşılar ya donup kalır; ikisi de yenir
                    if q.no % 2 == 0 && kalan == 24 && w.olur(.karsila) { bas(Girdi.karsila); karsilaBasti += 1 }
                    if kalan < 26 { return g }
                    continue
                }
                if kalan <= 6 + r.arasi(-sapma, sapma) && kalan > -2 {
                    if o.hal == .karsila && o.karsilaAni == 0 { return g }
                    if q.s.isaretAl(q.kare) == .karsila && w.olur(.karsila) { if o.hal != .karsila { bas(Girdi.karsila); if g.basili & Girdi.karsila != 0 { karsilaBasti += 1 } }; return g }
                    if o.hak > 0 { bas(Girdi.kacin); return g }
                }
                if kalan < (tur == .usta ? 11 : 14) { return g }     // vuruşa girme, bekle
            }
            for m in w.mermiler where !m.bizim {
                if m.tur == .ok, (m.x - o.x) * m.vx < 0, abs(m.x - o.x) < px(26 + 4 * 6), w.olur(.karsila), o.donma == 0 { if o.hal == .karsila && o.karsilaAni == 0 { return g }; if r.yuzde(dogru) || dogru == 100 { bas(Girdi.karsila); if g.basili != 0 { karsilaBasti += 1 }; return g } }
                if m.tur == .yerOku, abs(piksel(m.x - o.x)) < 40, m.omur < 14, o.yerde { if r.yuzde(max(10, dogru / 3)) || dogru == 100 { bas(Girdi.zipla); return g } }
            }
            if o.can < 40 && o.iksir > 0 && u > 90 { bas(Girdi.iksir); return g }
        }
        // saldırı
        let hizli = tur == .basan ? 9 : (tur == .orta ? 13 : 9)
        if tur == .sonsuz {
            if !o.yerde { if u > 40 { g.x = yone }; if w.kare % 7 == 0 { bas(Girdi.saldir) }; return g }
            if hedef.hal == .havada && o.hal == .hareket { bas(Girdi.zipla); g.basili |= Girdi.zipla; return g }
            if u > 38 { g.x = yone; return g }
            if w.kare % 5 == 0 { bas(Girdi.kaldir) }
            return g
        }
        if u > 50 { g.x = yone }
        if tur == .usta {
            if u > 130 && o.hak == 2 && o.hal == .yer { bas(Girdi.kacin); return g }
            if o.hal == .hareket && o.ad == .hafif2 && o.isabet && u < 60 { if o.parlamaSayac >= OyuncuVeri.parlamaBasla + 1 { bas(Girdi.saldir) }; return g }      // parlamayı bekler
        }
        // zıplayıp yukarıda kalana dokunma; kalkanlıya usta bot arkadan ya da ağırla gelir
        if u <= 60 && w.kare % hizli == 0 {
            if tur == .usta && hedef.kalkanli && hedef.hal != .sersem { tutulan = Girdi.saldir; tut = 20 } else { bas(Girdi.saldir) }
        }
        if tut > 0 { tut -= 1; g.basili |= Girdi.saldir }
        if tur == .usta && o.ruh >= 500 && u < 70 { bas(Girdi.ruh) }
        return g
    }
}
