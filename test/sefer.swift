// Sefer: oyunu kabuğuyla baştan sona oynayan bot. Gezgin ağıyla dolaşır, savaşçı gibi dövüşür, sunakta gelişir, kapıdan geçer.
import Foundation
/// Ağlar pahalıdır (~10 sn): fizik ve harita değişmedikçe yapi/ag içinden okunur
enum AgDepo {
    static func ozet(_ s: String) -> UInt64 { var h: UInt64 = 0xcbf2_9ce4_8422_2325; for b in s.utf8 { h = (h ^ UInt64(b)) &* 0x100_0000_01b3 }; return h }
    static func fizik(_ kok: String) -> String { ["Cekirdek/Dovus/Harita.swift", "Cekirdek/Dovus/Oyuncu.swift", "Cekirdek/Veri/HareketVeri.swift", "test/gezgin.swift"].map { (try? String(contentsOfFile: kok + "/" + $0, encoding: .utf8)) ?? "" }.joined() }
    static func al(_ kok: String, _ no: Int, _ b: [String], _ fizik: String) -> Gezgin {
        let g = Gezgin(no, duvar: b.contains("duvar"), cift: b.contains("cift"), kapili: true), v = g.v, yol = kok + "/yapi/ag/\(no)_\(b.count).txt", an = "\(ozet(fizik + Haritalar.metin[no]))"
        if let s = try? String(contentsOfFile: yol, encoding: .utf8) {
            let q = s.split(separator: "\n", omittingEmptySubsequences: false)
            if q.count > 3, q[0] == an {
                g.acik = Set(q[1].split(separator: ",").map(String.init))
                for r in q[2...] where !r.isEmpty { let t = r.split(separator: " ").map { Int($0)! }; g.sira[Gezgin.anahtar(t[0], t[1])] = g.dugum.count; g.dugum.append(.init(x: t[0], y: t[1])); var k: [Gezgin.Kenar] = []; var i = 2; while i + 2 < t.count { k.append(.init(hedef: t[i], hamle: t[i + 1], sure: t[i + 2])); i += 3 }; g.kenar.append(k) }
                return g
            }
        }
        let k = v.nesneler.first { $0.tur == .kapi && $0.no == 1 }!; g.kur(beceri: b, bas: (px(k.x - k.yon * 10), px(k.y)))
        try? FileManager.default.createDirectory(atPath: kok + "/yapi/ag", withIntermediateDirectories: true)
        try? ([an, g.acik.sorted().joined(separator: ",")] + g.dugum.indices.map { i in "\(g.dugum[i].x) \(g.dugum[i].y)" + g.kenar[i].map { " \($0.hedef) \($0.hamle) \($0.sure)" }.joined() }).joined(separator: "\n").write(toFile: yol, atomically: true, encoding: .utf8)
        return g
    }
    /// Beklenmedik yer: ağ o anda kurulur
    static var kok = "", ekler: [String: Gezgin] = [:]; static let kilit = NSLock()
    static func ek(_ no: Int, _ b: [String]) -> Gezgin? { kilit.lock(); defer { kilit.unlock() }; let a = "\(no)_\(b.count)"; if let g = ekler[a] { return g }; let g = al(kok, no, b, fizik(kok)); ekler[a] = g; return g }
    /// Seferde gereken bütün ağlar, yan yana
    static func hepsi(_ kok: String) -> [String: Gezgin] {
        AgDepo.kok = kok
        let l: [(Int, [String])] = [(1, []), (2, []), (2, ["duvar"]), (3, ["duvar"]), (4, ["duvar"])] + [4, 0, 5, 6, 7, 8, 9, 10, 11].map { ($0, ["duvar", "cift"]) }, f = fizik(kok); var r = [Gezgin?](repeating: nil, count: l.count); let k = NSLock()
        DispatchQueue.concurrentPerform(iterations: l.count) { i in let g = al(kok, l[i].0, l[i].1, f); k.lock(); r[i] = g; k.unlock() }
        return Dictionary(uniqueKeysWithValues: l.indices.map { ("\(l[$0].0)_\(l[$0].1.count)", r[$0]!) })
    }
}
final class Seferci {
    struct Olcu { var kare = 0, olum = 0, boss = 0, arena = 0, geri = 0, ziyaret = 0, bossKare = 0, kim: [String: Int] = [:] }
    /// Tam rota isteğe bağlı üç yere de uğrar ve son mührün ardına geçer
    static let tamRota = [(1, 2), (2, 2), (3, 2), (4, 2), (0, 3), (5, 3), (23, 1), (5, 2), (6, 2), (0, 8), (22, 1), (0, 4), (7, 2), (8, 2), (0, 7), (9, 2), (10, 2), (11, 3), (24, 2)]
    static let rota = [(1, 2), (2, 2), (3, 2), (4, 2), (0, 3), (5, 2), (6, 2), (0, 4), (7, 2), (8, 2), (0, 7), (9, 2), (10, 2), (11, 2)]
    let O: Oyun, aglar: [String: Gezgin], tohum: Int, tam: Bool, gezi: [(Int, Int)], iz = ProcessInfo.processInfo.environment["IZ"] != nil
    var s: Savasci, r: Rastgele, ayak = 0, olcu: [Int: Olcu] = [:], bitti = false, takildi = "", toplam = 0, notlar: [String] = []
    var G: Gezgin!, gAd = "", yol: [(Int, Gezgin.Kenar)] = [], hamle: Hamle? = nil, hk = 0, havada = false, ceza: [Int: Int] = [:], yasak = Set<String>()
    var amac = "", amacKare = 0, bekledi = 0, oldu = false, bolumKare = 0, sonDunya: ObjectIdentifier? = nil, savrul = 0, bosArena = 0, yolsuz = 0
    init(_ aglar: [String: Gezgin], tohum: Int, dogru: Int, zorluk: Zorluk = .cirak, tam: Bool = false) {
        self.tam = tam; gezi = tam ? Seferci.tamRota : Seferci.rota; self.aglar = aglar; self.tohum = tohum; s = Savasci(dogru: dogru, tohum: UInt64(tohum)); r = Rastgele(UInt64(tohum) &* 7919 &+ 3)
        var a = Ayarlar(); a.oyun.zorluk = zorluk; O = Oyun(ayar: a, tohum: UInt64(tohum) &* 131 &+ 9); O.yeniYolculuk()
    }
    var no: Int { O.w.sahne - 100 }
    /// görsel → atlas (gorsel.txt); verilirse çizilen her şeyin önceden yüklendiği denetlenir
    nonisolated(unsafe) static var atlasi: [String: String]? = nil
    var atlasEksik = Set<String>()
    func oyna(enCok: Int = 60 * 60 * 120) { while !bitti, takildi.isEmpty, toplam < enCok { kare() }; if !bitti, takildi.isEmpty { takildi = "süre doldu (bölüm \(no), amaç \(amac))" } }
    @discardableResult func kare() -> [Olay] {
        let w = O.w; toplam += 1
        if O.gecis != nil { yol = []; hamle = nil; s.son = 0; return O.adim() }
        switch O.ekran { case .sunak: gelis(); O.kalk(); return O.adim(); case .son: bitti = true; return []; case .oyun: break; default: O.geri(); return O.adim() }
        if sonDunya != ObjectIdentifier(w) { sonDunya = ObjectIdentifier(w); yeniYer() }
        olcu[no, default: Olcu()].kare += 1; bolumKare += 1; if w.arena != nil, w.d.contains(where: { $0.v.boss && !$0.uyku }) { olcu[no]!.bossKare += 1 }
        if bolumKare > 60 * 60 * 25 { takildi = "bölüm \(no): 25 dakikada çıkamadı, amaç \(amac), yer \(piksel(w.o.x) / 16),\(piksel(w.o.y) / 16)"; return [] }
        if w.o.hal == .olu {
            if !oldu { oldu = true; olcu[no]!.olum += 1; if let a = w.bolum!.arenalar.first(where: { $0.durum == 1 }) { if a.boss { olcu[no]!.boss += 1 } else { olcu[no]!.arena += 1 } }; let k = w.d.filter { $0.canli && !$0.uyku }.min { abs($0.x - w.o.x) < abs($1.x - w.o.x) }.map { "\($0.tur)" } ?? "tuzak"; olcu[no]!.kim[k, default: 0] += 1 }
            hamle = nil; yol = []; return O.adim(w.olumSayac % 20 == 0 ? Girdi(Girdi.saldir) : Girdi())
        }
        oldu = false
        if toplam % 7 == 0, let y = Seferci.atlasi { let l = O.atlaslar; for c in O.ciz() where c.tur == .gorsel { if let a = y[c.ad] { if !l.contains(a) { atlasEksik.insert("\(no):\(a)") } } else { atlasEksik.insert("görsel yok: \(c.ad)") } } }
        let g = w.o.kilit > 0 ? Girdi() : karar(w); s.son = g.basili; if !iz { return O.adim(g) }
        let once = w.o, n = w.hasarKaydi.count; w.hasarTut = true; let r = O.adim(g)
        if w.o.can < once.can { print("      -\(once.can - w.o.can) karo \(piksel(once.x) / 16),\(piksel(once.y) / 16) \(once.hal)\(once.hal == .hareket ? ".\(once.ad)" : "")#\(once.kare) hamle \(hamle.map { "\($0.ad)\($0.yon)#\(hk)" } ?? "-") \(w.hasarKaydi.count > n ? w.hasarKaydi.last! : "diken/düşme")") }
        return r
    }
    func yeniYer() {
        if gezi[ayak].0 != no, ayak + 1 < gezi.count, gezi[ayak + 1].0 == no { ayak += 1 }
        if gAd.split(separator: "_").first.map({ Int($0)! }) != no { bolumKare = 0; yasak = []; olcu[no, default: Olcu()].ziyaret += 1 }
        gAd = ""; yol = []; hamle = nil; ceza = [:]; amac = ""
        // tam rotada iki ek alanın silah kapısı açılmış sayılır (açılmaları: engelDenetle)
        if tam, no == 0 || no == 5, let b = O.w.bolum { for (n, q) in b.nesneler.enumerated() where q.tur == .engel && q.durum == 0 { O.w.engelAc(b, n, GizliVeri.kapi[SilahAd(rawValue: q.silah)!]!) } }
    }
    /// Sunakta: seviye, ağaç, dövme, donanım (kabuğun kendi yollarıyla)
    func gelis() {
        let tercih = tohum % Kahraman.silahSayi
        O.kahYaz { k in
            if k.silahlar.contains(tercih), !k.takili.contains(tercih) { k.takili[0] = tercih }
            if k.takili.count < 2, let y = k.silahlar.first(where: { !k.takili.contains($0) }) { k.takili.append(y) }
            for i in k.tilsimlar where k.takiliTilsim.count < 2 && !k.takiliTilsim.contains(i) && i != TilsimAd.olumYemini.rawValue { k.takiliTilsim.append(i) }
            for i in k.takili where k.oz[i] < 0 { if let z = k.ozler.first { k.oz[i] = z } }
            while true {
                let s = k.takili[0], (kb, tb) = Kahraman.dovBedeli(k.silahSeviye[s]), b = Kahraman.bedel(k.seviye)
                if k.silahSeviye[s] < Kahraman.enCokSilah, k.tas >= tb, k.kul >= kb { k.dov(s); if k.silahSeviye[s] == 3 { k.bicim[s] = tohum % 2 }; if k.silahSeviye[s] == 4 { k.gelisim[s] = tohum / 2 % 2 } }
                else if k.kul >= b, k.seviye < Kahraman.enCokSeviye { k.seviyeAtla([0, 2, 0, 2, 1, 3][k.seviye % 6]) } else { break }
            }
            let y = Yol(rawValue: tohum % 3)!; for z in [y, Yol(rawValue: (tohum + 1) % 3)!] { while k.agacPuan > 0, let q = AgacVeri.agac[z]!.first(where: { AgacVeri.acilir(z, $0, Set(k.agac.filter { $0.hasPrefix("\(z.rawValue):") }.map { String($0.dropFirst(2)) })) }) { k.agac.append("\(z.rawValue):\(q.kod)"); k.agacPuan -= 1 } }
        }
    }
    // MARK: karar
    func karar(_ w: Dunya) -> Girdi {
        let o = w.o
        if hamle == nil || o.yerde && o.hal != .kacin, let g = s.savun(w) { if o.hal != .hava { hamle = nil }; return g }
        if hamle == nil, let i = hedef(w) { return s.saldir(w, i, yururken: { self.yerVar(w, $0) }) }
        if w.arena != nil, hamle == nil { bosArena += 1; if bosArena > 60 * 40 { takildi = "bölüm \(no): arena bitmiyor, \(w.d.filter { $0.alan == w.arenaNo }.map { "\($0.tur) \($0.hal) \(piksel($0.x) / 16),\(piksel($0.y) / 16)" })" }; return Girdi() }; bosArena = 0
        return yuru(w)
    }
    func yerVar(_ w: Dunya, _ y: Int) -> Bool { let o = w.o; for a in [12, 26] { let x = o.x + y * px(a), z = w.zeminAl(x, o.y + px(18), px(5)); if z < o.y - px(20) && w.arena == nil || z < o.y - px(150) || w.harita!.dikenMi(x, z) { return false } }; return true }
    /// Düz yürüyüşle varılan ya da yakında uçan düşman
    func hedef(_ w: Dunya) -> Int? {
        let o = w.o; var en: Int? = nil, p = Int.max
        for (i, q) in w.d.enumerated() where q.canli && !q.uyku && !q.gorunmez && q.tur != .kukla {
            let dx = abs(piksel(q.x - o.x)), dy = abs(piksel(q.y - o.y)); if w.arena == nil { guard dx < 170, dy < (q.ucuyor ? 90 : 30) else { continue }; if !q.ucuyor, !duz(w, q.x, q.y) { continue }; if q.ucuyor, !w.harita!.gorur(q.x, q.y + px(30), o.x, o.y + px(24)) { continue } }
            let u = dx + dy * 2 + (q.v.boss ? 0 : (q.hal == .sersem ? -60 : 0)); if u < p { p = u; en = i }
        }
        return en
    }
    func duz(_ w: Dunya, _ x: Int, _ y: Int) -> Bool { let o = w.o, m = w.harita!; var a = o.x, z = o.y; let y_ = x > a ? px(12) : -px(12); while abs(x - a) > px(16) { a += y_; let t = m.zemin(a, z + px(20), px(4)); if abs(t - z) > px(18) || m.dikenMi(a, t) || m.carpar(a, t + px(2), px(3), px(30)) { return false }; z = t }; return true }

    // MARK: yürüyüş
    func kenarNo(_ n: Int, _ h: Int) -> Int { n * 100_000 + h }
    func gecit(_ w: Dunya, _ a: Gezgin.Dugum, _ b: Gezgin.Dugum) -> Bool {      // kapalı kestirme ya da çatlak duvar arada mı
        for q in w.bolum!.nesneler where q.durum == 0 && (q.tur == .kisayol || q.tur == .kirik || q.tur == .engel) {
            let k = q.tur == .kisayol ? Kutu(q.g * 16, q.h * 16, q.g * 16 + 16, q.h * 16 + 64) : Kutu(q.sure * 16, q.faz * 16, (q.sure + q.g) * 16, (q.faz + q.h) * 16)
            let x0 = min(piksel(a.x), piksel(b.x)) - 7, x1 = max(piksel(a.x), piksel(b.x)) + 7, y0 = min(piksel(a.y), piksel(b.y)), y1 = max(piksel(a.y), piksel(b.y)) + 60
            if x0 < k.x1 && x1 > k.x0 && y0 < k.y1 && y1 > k.y0 { return true }
        }
        return false
    }
    /// Bütün duraklara uzaklık
    func uzakliklar(_ w: Dunya, _ a: Int) -> ([Int], [(Int, Gezgin.Kenar)?]) {
        var uz = [Int](repeating: Int.max, count: G.dugum.count), on = [(Int, Gezgin.Kenar)?](repeating: nil, count: G.dugum.count), kova = [Int: [Int]](), t = 0, en = 0; uz[a] = 0; kova[0] = [a]
        while t <= en { if let k = kova.removeValue(forKey: t) { for n in k where uz[n] == t { for e in G.kenar[n] { let c = ceza[kenarNo(n, e.hedef)] ?? 0; if c > 4 { continue }; let y = t + e.sure + 2 + c * 150; if y < uz[e.hedef], !gecit(w, G.dugum[n], G.dugum[e.hedef]) { uz[e.hedef] = y; on[e.hedef] = (n, e); kova[y, default: []].append(e.hedef); en = max(en, y) } } } }; t += 1 }
        return (uz, on)
    }
    func rota(_ on: [(Int, Gezgin.Kenar)?], _ a: Int, _ b: Int) -> [(Int, Gezgin.Kenar)] { var r: [(Int, Gezgin.Kenar)] = [], c = b; while c != a, let (p, e) = on[c] { r.append((p, e)); c = p }; return r.reversed() }
    /// Bu bölümde yapılacaklar: (ad, uygun duraklar, öncelik)
    func amaclar(_ w: Dunya) -> [(String, [Int], Bool)] {
        let b = w.bolum!, k = w.kah; var l: [(String, [Int], Bool)] = []
        func cevre(_ x: Int, _ y: Int, _ g: Int = 24) -> [Int] { G.dugum.indices.filter { abs(piksel(G.dugum[$0].x) - x) < g && abs(piksel(G.dugum[$0].y) - y) < 14 } }
        for a in b.arenalar where a.durum == 0 { l.append(("\(a.boss ? "boss" : "arena")\(a.no)", G.dugum.indices.filter { let x = piksel(G.dugum[$0].x), y = piksel(G.dugum[$0].y); return x > a.k.x0 + 30 && x < a.k.x1 - 30 && y >= a.k.y0 && y < a.k.y1 }, true)) }
        for (n, q) in b.nesneler.enumerated() {
            switch q.tur {
            case .sandik where q.durum == 0: l.append(("sandik\(n)", cevre(q.x, q.y), true))
            case .kisayol where q.durum == 0: l.append(("kisayol\(n)", cevre(q.x, q.y, 26).filter { (piksel(G.dugum[$0].x) - q.x) * q.yon < 0 }, true))
            case .kirik where q.durum == 0: l.append(("kirik\(n)", G.dugum.indices.filter { abs(piksel(G.dugum[$0].x) - q.x) < 34 + q.g * 8 && abs(piksel(G.dugum[$0].y) - q.y) < 18 }, true))
            case .sunak: if !k.sunaklar.contains("\(no).\(q.no)") || (w.o.iksir == 0 && w.o.can * 2 < w.nit.can) || (k.seviye < Kahraman.enCokSeviye && k.kul > Kahraman.bedel(k.seviye) * 2) { l.append(("sunak\(n)", cevre(q.x, q.y), true)) }
            case .kul: l.append(("kul\(n)", cevre(q.x, q.y, 20), true))
            case .kapi where gezi[ayak].0 == no ? q.no == gezi[ayak].1 : q.hedef == gezi[ayak].0: l.append(("kapi\(n)", cevre(q.x, q.y, 34), false))
            default: break
            }
        }
        return l.filter { !yasak.contains($0.0) }
    }
    func hizala(_ w: Dunya, _ x: Int, _ pay: Int = 3) -> Girdi? {      // frenleyerek tam yerine dur
        let o = w.o, f = x - o.x; if abs(f) <= px(pay) && abs(o.vx) < 70 { return nil }
        let dur = abs(o.vx) * abs(o.vx) / (2 * OyuncuVeri.fren); if abs(f) <= px(pay) { return Girdi() }
        return Girdi(x: (o.vx == 0 || (o.vx > 0) == (f > 0)) && dur >= abs(f) - 60 ? 0 : (f > 0 ? 1 : -1))
    }
    func yuru(_ w: Dunya) -> Girdi {
        let o = w.o
        if let h = hamle {
            let g = h.oyna(w, hk); hk += 1; if o.y > o.zem || o.hal == .kacin { havada = true }
            if hk > 7, o.yerde, o.hal == .yer, havada || hk >= 13 || hk >= h.enCok {
                hamle = nil; let (n, e) = yol[0], v = G.dugum[e.hedef]
                if abs(v.x - o.x) < px(20), abs(v.y - o.y) < px(10) { yol.removeFirst() } else { ceza[kenarNo(n, e.hedef), default: 0] += 1; yol = [] }
            } else if hk > h.enCok + 60 { hamle = nil; yol = [] }
            return g
        }
        guard o.yerde, o.hal == .yer else { return Girdi() }
        let ad = "\(no)_\(w.kah.beceri.count)"; if ad != gAd { guard let g = aglar[ad] ?? AgDepo.ek(no, w.kah.beceri) else { takildi = "ağ yok \(ad)"; return Girdi() }; G = g; gAd = ad; yol = []; ceza = [:] }
        guard let yer = G.yakinDugum(piksel(o.x), piksel(o.y), 18) ?? G.yakinDugum(piksel(o.x), piksel(o.y), 60) else {
            savrul += 1; if savrul % 200 == 0 { return Girdi(x: r.yuzde(50) ? 1 : -1, Girdi.zipla) }      // ağın dışında: en yakın durağa yürü, olmazsa zıpla
            if let i = G.dugum.indices.filter({ abs(G.dugum[$0].y - o.y) < px(14) }).min(by: { abs(G.dugum[$0].x - o.x) < abs(G.dugum[$1].x - o.x) }), let g = hizala(w, G.dugum[i].x) { return g }
            return Girdi(x: savrul / 90 % 2 == 0 ? 1 : -1, savrul % 45 < 20 ? Girdi.zipla : 0)
        }
        if amac.isEmpty || yol.isEmpty {
            let l = amaclar(w), (uz, on) = uzakliklar(w, yer); var sec: (String, Int, Int)? = nil
            for onc in [true, false] { for (a, d, o_) in l where o_ == onc { if let n = d.min(by: { uz[$0] < uz[$1] }), uz[n] < (sec?.2 ?? Int.max) { sec = (a, n, uz[n]) } }; if sec != nil { break } }
            guard let (a, n, _) = sec else { yolsuz += 1; if yolsuz < 600 { return Girdi() }; takildi = "bölüm \(no): yol yok, karo \(piksel(o.x) / 16),\(piksel(o.y) / 16), kalan \(l.map(\.0)) yasak \(yasak.sorted())"; return Girdi() }
            yolsuz = 0; if a != amac { amac = a; amacKare = w.kare }
            if iz { print("   \(toplam) b\(no) can \(o.can) karo \(piksel(o.x) / 16),\(piksel(o.y) / 16) durak \(yer) → \(a) \(n) uzaklık \(uz[n]) \(rota(on, yer, n).prefix(4).map { "\(G.hamleler[$0.1.hamle].ad)\(G.hamleler[$0.1.hamle].yon) \(piksel(G.dugum[$0.1.hedef].x) / 16),\(piksel(G.dugum[$0.1.hedef].y) / 16)" })") }
            yol = rota(on, yer, n)
            if yol.isEmpty { return uygula(w, n) }
        }
        if w.kare - amacKare > 60 * 100 { notlar.append("bölüm \(no): \(amac) 100 sn'de olmadı, karo \(piksel(o.x) / 16),\(piksel(o.y) / 16)"); if amac.hasPrefix("kapi") || amac.hasPrefix("boss") { ceza = [:]; amacKare = w.kare } else { yasak.insert(amac) }; amac = ""; yol = []; return Girdi() }
        if let i = yol.firstIndex(where: { $0.0 == yer }) { yol.removeFirst(i) } else if abs(G.dugum[yol[0].0].x - o.x) > px(26) || abs(G.dugum[yol[0].0].y - o.y) > px(14) { yol = []; return Girdi() }
        let (n, e) = yol[0]; if let g = hizala(w, G.dugum[n].x) { return g }
        if tuzak(w, G.dugum[n], G.dugum[e.hedef], e.sure, G.hamleler[e.hamle].ad), bekledi < 400 { bekledi += 1; return Girdi() }
        bekledi = 0; hamle = G.hamleler[e.hamle]; hk = 1; havada = false; return hamle!.oyna(w, 0)
    }
    /// Hamle sürerken yolun üstünde alev ya da balta var mı
    func tuzak(_ w: Dunya, _ a: Gezgin.Dugum, _ b: Gezgin.Dugum, _ sure: Int, _ ad: String) -> Bool {
        let yay = ad.contains("çift") ? 96 : ad.contains("zıpla") ? 60 : 0      // hamlenin ortasında ayak bu kadar yükselir
        let ax = piksel(a.x), bx = piksel(b.x), ay = piksel(a.y), by = piksel(b.y)
        for q in w.bolum!.nesneler where q.tur == .alev || q.tur == .balta {
            guard q.x > min(ax, bx) - 90, q.x < max(ax, bx) + 90 else { continue }
            for t in stride(from: 0, through: sure + 4, by: 3) {
                let x = ax + (bx - ax) * min(t, sure) / max(1, sure), f0 = min(t, sure) * 100 / max(1, sure), y = ay + (by - ay) * f0 / 100 + yay * 4 * f0 * (100 - f0) / 10000
                if q.tur == .alev { let f = (w.kare + t + q.faz) % q.sure; if f >= 24, f < 76, abs(q.x - x) < 20, y < q.y + 46, y + 44 > q.y { return true } }
                else { let f = (w.kare + t + q.faz) % q.sure, p = f * 64 / q.sure, c = p % 32, s = (c <= 16 ? Dunya.sinus[c] : Dunya.sinus[32 - c]) * (p < 32 ? 1 : -1), aci = s * 13 / 16, dx = q.h * aci / 256 * 7 / 8, dy = kok(q.h * q.h - dx * dx); if abs(q.x + dx - x) < 27, q.y - dy + 14 > y, q.y - dy - 14 < y + 48 { return true } }
            }
        }
        return false
    }
    /// Amacın başındayız: kullan, kır, yürü
    func uygula(_ w: Dunya, _ n: Int) -> Girdi {
        let o = w.o, b = w.bolum!
        if amac.hasPrefix("arena") || amac.hasPrefix("boss") { let a = b.arenalar.first { amac == "\($0.boss ? "boss" : "arena")\($0.no)" }!; if a.durum != 0 { amac = ""; return Girdi() }; return hizala(w, px(a.k.ortaX)) ?? Girdi() }
        guard let i = Int(amac.drop { !$0.isNumber }) else { amac = ""; return Girdi() }; let q = b.nesneler[i]
        switch q.tur {
        case .kapi: if q.yon != 0 { return Girdi(x: q.yon) }; return hizala(w, px(q.x), 8) ?? Girdi(s.son & Girdi.kullan == 0 ? Girdi.kullan : 0)
        case .kirik:
            if q.durum != 0 { amac = ""; return Girdi() }; let y = q.x > piksel(o.x) ? 1 : -1; if o.yon != y { return Girdi(x: y) }; if abs(q.x - piksel(o.x)) > 26 + q.g * 8 { return Girdi(x: y) }
            return Girdi(w.kare % 60 < 30 ? Girdi.agir : 0)
        case .kisayol: if q.durum != 0 { amac = ""; return Girdi() }; return hizala(w, px(q.x - q.yon * 12), 8) ?? Girdi(s.son & Girdi.kullan == 0 ? Girdi.kullan : 0)
        case .sandik, .sunak: if q.tur == .sandik && q.durum != 0 { amac = ""; return Girdi() }; return hizala(w, px(q.x), 12) ?? Girdi(s.son & Girdi.kullan == 0 ? Girdi.kullan : 0)
        default: let g = hizala(w, px(q.x), 8); if g == nil { amac = "" }; return g ?? Girdi()
        }
    }
}
extension Harita { func dikenMi(_ x: Int, _ y: Int) -> Bool { deger(.diken, x, y + px(1), px(3), px(8)) } }
func seferDenetle(_ kok: String, tohumlar: [Int], dogru: Int, ayrinti: Bool, tam: Bool = false) -> [Seferci] {
    if let m = try? String(contentsOfFile: kok + "/Kaynak/gorsel.txt", encoding: .utf8) { var y: [String: String] = [:]; for q in m.split(separator: "\n") { let p = q.split(separator: " "); if p.count > 1 { y[String(p[0])] = String(p[1]) } }; Seferci.atlasi = y }
    let t0 = Date(), A = AgDepo.hepsi(kok); print("   ağlar \(String(format: "%.1f", Date().timeIntervalSince(t0))) sn")
    var r = [Seferci?](repeating: nil, count: tohumlar.count); let k = NSLock()
    DispatchQueue.concurrentPerform(iterations: tohumlar.count) { i in let s = Seferci(A, tohum: tohumlar[i], dogru: dogru, tam: tam); s.oyna(); k.lock(); r[i] = s; k.unlock() }
    let l = r.map { $0! }
    for s in l { print("   tohum \(s.tohum): \(s.bitti ? "bitti" : "KALDI · " + s.takildi) · \(s.toplam / 3600) dk · seviye \(s.O.kah.seviye) · ölüm \(s.O.kah.olum) · silah \(s.O.kah.takili) +\(s.O.kah.silahSeviye[s.O.kah.takili[0]])"); if ayrinti { for n in s.notlar { print("      ", n) } } }
    for v in BolumVeri.hepsi { let m = l.compactMap { $0.olcu[v.no] }; if m.isEmpty { continue }; func ort(_ f: (Seferci.Olcu) -> Int) -> String { String(format: "%.1f", Double(m.map(f).reduce(0, +)) / Double(m.count)) }; var kim: [String: Int] = [:]; for q in m { for (a, b) in q.kim { kim[a, default: 0] += b } }
        print("   \(v.no) \(v.ad): \(m.count) sefer · \(String(format: "%.1f", Double(m.map(\.kare).reduce(0, +)) / Double(m.count) / 3600)) dk · ölüm \(ort { $0.olum }) (boss \(ort { $0.boss }), arena \(ort { $0.arena })) · boss dövüşü \(String(format: "%.0f", Double(m.map(\.bossKare).reduce(0, +)) / Double(max(1, m.map { $0.boss + 1 }.reduce(0, +))) / 60)) sn · \(kim.sorted { $0.value > $1.value }.prefix(4).map { "\($0.key) \($0.value)" }.joined(separator: ", "))") }
    return l
}
/// Yeni oynayan: düşük isabetli bot ilk bölümlerde kaç kez düşer, nerede takılır (test/calistir.sh acemi [zorluk])
func acemiBak(_ kok: String, zorluk: Zorluk) {
    print("ACEMİ: ilk iki bölüm, zorluk \(Zorluk.adlar[zorluk.rawValue])"); let aglar = AgDepo.hepsi(kok), oran = [20, 35, 50, 65], n = 8
    var s = [Seferci?](repeating: nil, count: oran.count * n); let k = NSLock()
    DispatchQueue.concurrentPerform(iterations: s.count) { i in
        let S = Seferci(aglar, tohum: i % n + 1, dogru: oran[i / n], zorluk: zorluk)
        while !S.bitti, S.takildi.isEmpty, S.toplam < 60 * 60 * 40, S.no <= 2 { S.kare() }
        k.lock(); s[i] = S; k.unlock()
    }
    for (j, d) in oran.enumerated() {
        let l = s[(j * n)..<((j + 1) * n)].map { $0! }
        for b in [1, 2] {
            let o = l.map { $0.olcu[b, default: .init()] }; var kim: [String: Int] = [:]; for q in o { for (a, x) in q.kim { kim[a, default: 0] += x } }
            print("   doğru %\(d) bölüm \(b): \(o.map(\.kare).reduce(0, +) / n / 3600) dk · ölüm \(Double(o.map(\.olum).reduce(0, +) * 10 / n) / 10) (boss \(Double(o.map(\.boss).reduce(0, +) * 10 / n) / 10), arena \(Double(o.map(\.arena).reduce(0, +) * 10 / n) / 10)) · öldüren \(kim.sorted { $0.value > $1.value }.prefix(4).map { "\($0.key) \($0.value)" }.joined(separator: ", "))")
        }
        let t = l.filter { !$0.takildi.isEmpty || $0.no <= 2 && !$0.bitti }; if !t.isEmpty { print("      geçemeyen \(t.count): \(t.map { "\($0.tohum): bölüm \($0.no) \($0.takildi)" }.prefix(3))") }
    }
}
