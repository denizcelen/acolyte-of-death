// Gezgin: bölümü gerçek fizikle dolaşır. Duran her yerden küçük hareket dizileri denenir, konulan yerler bir ağ olur.
// Aynı ağ hem ulaşılabilirlik denetiminde (harita) hem bölümü baştan sona oynayan botta (sefer) kullanılır.
import Foundation
struct Hamle { var ad: String, yon: Int, oyna: (Dunya, Int) -> Girdi; var enCok = 110; var silah: SilahAd? = nil }
final class Gezgin {
    struct Dugum { var x: Int, y: Int }
    struct Kenar { var hedef: Int, hamle: Int, sure: Int }
    let no: Int, v: BolumVeri
    var dugum: [Dugum] = [], sira: [Int: Int] = [:], kenar: [[Kenar]] = []
    var acik = Set<String>()                              // açılan kestirme ve kırılan duvar
    let hamleler: [Hamle], silahli: Bool, kapili: Bool      // kapılı: silah kapılarını açar · silahlı: ayrıca zincirle halkaya, mızrakla yuvaya çıkar
    static func anahtar(_ x: Int, _ y: Int) -> Int { (piksel(y) / 8) * 100000 + piksel(x) / 12 }
    init(_ no: Int, duvar: Bool, cift: Bool, silahli: Bool = false, kapili: Bool = false) {
        self.no = no; self.silahli = silahli; self.kapili = silahli || kapili; v = BolumVeri.hepsi[no]
        var h: [Hamle] = []
        let Z = Girdi.zipla, K = Girdi.kacin
        for y in [1, -1] {
            h.append(Hamle(ad: "yürü", yon: y, oyna: { _, k in Girdi(x: k < 7 ? y : 0) }, enCok: 40))
            h.append(Hamle(ad: "in", yon: y, oyna: { _, k in Girdi(x: y) }, enCok: 70))
            h.append(Hamle(ad: "sek", yon: y, oyna: { _, k in Girdi(x: y, k < 5 ? Z : 0) }))
            h.append(Hamle(ad: "zıpla", yon: y, oyna: { _, k in Girdi(x: y, k < 24 ? Z : 0) }))
            h.append(Hamle(ad: "dik zıpla", yon: y, oyna: { w, k in Girdi(x: k > 13 ? y : 0, k < 24 ? Z : 0) }))
            h.append(Hamle(ad: "geç zıpla", yon: y, oyna: { w, k in Girdi(x: k > 21 ? y : 0, k < 24 ? Z : 0) }))
            h.append(Hamle(ad: "zıpla dur", yon: y, oyna: { w, k in Girdi(x: k < 20 ? y : 0, k < 24 ? Z : 0) }))
            h.append(Hamle(ad: "zıpla kaç", yon: y, oyna: { _, k in Girdi(x: y, (k < 18 ? Z : 0) | (k == 19 ? K : 0)) }))
            h.append(Hamle(ad: "koş kaç", yon: y, oyna: { _, k in Girdi(x: y, k == 1 ? K : 0) }, enCok: 60))
            if cift {
                h.append(Hamle(ad: "çift", yon: y, oyna: { _, k in Girdi(x: y, k < 20 || (k > 22 && k < 46) ? Z : 0) }, enCok: 150))
                h.append(Hamle(ad: "dik çift", yon: y, oyna: { _, k in Girdi(x: k > 34 ? y : 0, k < 20 || (k > 22 && k < 46) ? Z : 0) }, enCok: 150))
                h.append(Hamle(ad: "ters çift", yon: y, oyna: { _, k in Girdi(x: k < 14 ? -y : (k > 26 ? y : 0), k < 20 || (k > 22 && k < 46) ? Z : 0) }, enCok: 150))
                h.append(Hamle(ad: "çift kaç", yon: y, oyna: { _, k in Girdi(x: y, (k < 20 || (k > 22 && k < 40) ? Z : 0) | (k == 42 ? K : 0)) }, enCok: 150))
            }
            if duvar {
                // duvara yaslan, değince sıç, karşı duvara; en çok 5 sn
                h.append(Hamle(ad: "duvar", yon: y, oyna: { w, k in let o = w.o; let yon = o.duvarKilit > 0 || o.hal == .hava && o.yon != 0 ? (o.duvarKilit > 0 ? o.yon : (k < 3 ? y : o.yon)) : y; let bas = k < 14 || (o.duvarSayac > 0 && o.vy < 260 && k % 2 == 0) || o.duvarKilit > 0; return Girdi(x: yon, bas ? Z : 0) }, enCok: 300))
                h.append(Hamle(ad: "tek duvar", yon: y, oyna: { w, k in let o = w.o; return Girdi(x: y, k < 18 || (o.duvarSayac > 0 && o.vy < 0 && k % 2 == 0) || o.duvarKilit > 0 || o.vy > 200 ? Z : 0) }, enCok: 300))
                if cift { h.append(Hamle(ad: "duvar çift", yon: y, oyna: { w, k in let o = w.o; let duv = o.duvarSayac > 0 && o.vy < 0; return Girdi(x: y, k < 18 || (duv && k % 2 == 0) || o.duvarKilit > 0 || (!duv && o.ciftHak && o.vy < -120 && k % 2 == 0) || o.vy > 200 ? Z : 0) }, enCok: 300)) }
            }
        }
        h.append(Hamle(ad: "platformdan in", yon: 0, oyna: { _, k in Girdi(y: k < 4 ? -1 : 0, k == 2 ? Z : 0) }, enCok: 80))
        if silahli { for y in [1, -1] {
            h.append(Hamle(ad: "halka", yon: y, oyna: { _, k in Girdi(x: k > 4 ? y : 0, y: k < 3 ? 1 : 0, k == 1 ? Girdi.saldir : 0) }, enCok: 130, silah: .zincir))
            h.append(Hamle(ad: "yuva", yon: y, oyna: { _, k in Girdi(x: k > 24 ? y : 0, k == 1 ? Z : 0) }, enCok: 150, silah: .mizrak))
            h.append(Hamle(ad: "yuva çift", yon: y, oyna: { _, k in Girdi(x: k > 24 ? y : 0, k == 1 || (k > 50 && k < 74) ? Z : 0) }, enCok: 170, silah: .mizrak))
        } }
        hamleler = h
    }
    /// Boş bölüm: düşman, tuzak ve kilit yok; yalnız fizik
    func bosDunya(_ beceri: [String]) -> Dunya {
        var k = Kahraman(); k.beceri = beceri; k.basladi = true
        let w = Dunya(tohum: 5, sahne: 100 + no, kah: k); let b = w.bolum!
        for a in b.arenalar.indices { b.arenalar[a].durum = 2 }
        b.nesneler.removeAll { ![.kisayol, .kirik, .engel, .halka, .yuva].contains($0.tur) }
        for q in b.nesneler where acik.contains("\(q.tur)\(q.no)") { ac(b, q) }
        b.nesneler.removeAll { !silahli || $0.tur != .halka && $0.tur != .yuva }
        return w
    }
    func ac(_ b: Bolum, _ q: Nesne) { if q.tur == .kisayol { for y in 0..<4 { b.harita.koy(q.g, q.h + y, .bos) } } else { for y in 0..<q.h { for x in 0..<q.g { b.harita.koy(q.sure + x, q.faz + y, .bos) } } } }
    /// Silah hamlesi yalnız kendi yerinin dibinde denenir
    func yeri(_ h: Hamle, _ d: Dugum) -> Bool {
        guard let s = h.silah else { return true }; let x = piksel(d.x), y = piksel(d.y)
        return v.nesneler.contains { s == .zincir ? $0.tur == .halka && abs($0.x - x) < GizliVeri.halkaYan && $0.y - y > GizliVeri.halkaAlt && $0.y - y < GizliVeri.halkaUst : $0.tur == .yuva && abs($0.x - x) < GizliVeri.yuvaYan && abs($0.y - y) < 12 }
    }
    /// Kapalı geçit doğru yanından erişilir mi: kestirme, çatlak duvar, silah kapısı (yayın nişanı karşıdadır)
    func acilir(_ q: Nesne, _ x: Int, _ y: Int) -> Bool {
        switch q.tur {
        case .kisayol: return abs(y - q.y) < 20 && abs(x - q.x) < 26 && (x - q.x) * q.yon < 0
        case .kirik: return abs(y - q.y) < 20 && abs(x - q.x) < 50 + q.g * 8
        case .engel where kapili: return q.hedef > 0 ? abs(x - q.hedef) < 260 && y > q.hedefKapi - 70 && y < q.hedefKapi + 8 : x > q.sure * KARO - 40 && x < (q.sure + q.g) * KARO + 40 && y > q.faz * KARO - 40 && y < (q.faz + q.h) * KARO + 8
        default: return false
        }
    }
    func ekle(_ x: Int, _ y: Int) -> (Int, Bool) { let a = Gezgin.anahtar(x, y); if let i = sira[a] { return (i, false) }; sira[a] = dugum.count; dugum.append(Dugum(x: x, y: y)); kenar.append([]); return (dugum.count - 1, true) }
    /// Bir hamleyi dene: konduğu yer ya da boş (düştü, dikene değdi, süre bitti)
    func dene(_ w: Dunya, _ d: Dugum, _ h: Hamle) -> (Int, Int, Int)? {
        var o = Oyuncu(); o.x = d.x; o.y = d.y; o.zem = d.y; o.yon = h.yon == 0 ? 1 : h.yon; o.hak = 2; o.guvenX = d.x; o.guvenY = d.y; o.can = 9999; o.gecikenCan = 9999; if let s = h.silah { o.silahlar = [s] }; w.o = o; w.istek = nil; w.golgeler = []; w.efektler = []; w.parcalar = []
        var havada = false
        for k in 0..<h.enCok {
            let once = w.o.can; w.adim(h.oyna(w, k)); if w.o.can < once { return nil }
            if w.o.y > w.o.zem || w.o.hal == .kacin { havada = true }
            if k > 6, w.o.yerde, w.o.hal == .yer, havada || k >= 12 { return (w.o.x, w.o.y, k + 1) }
        }
        return w.o.yerde && w.o.hal == .yer ? (w.o.x, w.o.y, h.enCok) : nil
    }
    /// Ağı kurar. Kestirme ve çatlak duvar, doğru yanından ulaşılınca açılır ve arama sürer.
    func kur(beceri: [String], bas: (Int, Int)) {
        var w = bosDunya(beceri); let z = w.zeminAl(bas.0, bas.1 + px(4), px(7)); _ = ekle(bas.0, z); var kuyruk = Array(dugum.indices), i = 0
        while true {
            while i < kuyruk.count {
                let n = kuyruk[i]; i += 1
                for (hn, h) in hamleler.enumerated() where yeri(h, dugum[n]) { if let (x, y, s) = dene(w, dugum[n], h) { let (j, yeni) = ekle(x, y); if j != n, !kenar[n].contains(where: { $0.hedef == j }) { kenar[n].append(Kenar(hedef: j, hamle: hn, sure: s)) }; if yeni { kuyruk.append(j) } } }
            }
            var acildi = false
            for q in v.nesneler where !acik.contains("\(q.tur)\(q.no)") {
                if dugum.contains(where: { acilir(q, piksel($0.x), piksel($0.y)) }) { acik.insert("\(q.tur)\(q.no)"); acildi = true }
            }
            if !acildi { return }
            w = bosDunya(beceri); kenar = kenar.map { _ in [] }; i = 0; kuyruk = Array(dugum.indices)
        }
    }
    func yakinDugum(_ x: Int, _ y: Int, _ px_: Int = 22) -> Int? { var en: Int? = nil, p = Int.max; for (i, d) in dugum.enumerated() where abs(piksel(d.y) - y) < 14 { let u = abs(piksel(d.x) - x); if u < px_, u < p { p = u; en = i } }; return en }
    /// En kısa yol (süre). Dönen: her düğüm için bir önceki kenar
    func yol(_ a: Int, _ b: Int) -> [(Int, Kenar)]? {
        var uz = [Int](repeating: Int.max, count: dugum.count), on = [(Int, Kenar)?](repeating: nil, count: dugum.count), kova: [Int: [Int]] = [0: [a]], t = 0, en = 0; uz[a] = 0
        while t <= en { if let k = kova.removeValue(forKey: t) { for n in k where uz[n] == t { if n == b { var r: [(Int, Kenar)] = [], c = b; while c != a { let (p, e) = on[c]!; r.append((p, e)); c = p }; return r.reversed() }; for e in kenar[n] { let y = t + e.sure + 2; if y < uz[e.hedef] { uz[e.hedef] = y; on[e.hedef] = (n, e); kova[y, default: []].append(e.hedef); en = max(en, y) } } } }; t += 1 }
        return nil
    }
}
/// Bölüme ilk girildiğinde eldeki beceriler
func beceriler(_ no: Int) -> [String] { Kahraman.beceriler(no) }
func haritaDenetle() {
    print("HARİTA: her bölüm gerçek fizikle dolaşılır")
    // arena kamerası her telefon boyunda bölümün dışını, normal gezintiden fazla göstermez
    let eskiG = EKRAN_G, eskiK = KENAR; var tasan: [String] = []
    for (g, n) in [(445, 0), (541, 26), (544, 32), (Yerlesim.enCok, 60)] { EKRAN_G = g; KENAR = n; for v in BolumVeri.hepsi { for a in v.arenalar { let i = a.k.x0 - Sahneler.kamSol, j = a.k.x1 - g + Sahneler.kamSag, k = i > j ? (i + j) / 2 : i, m = i > j ? k : j; if k < -Sahneler.kamSol || m + g > v.g * KARO + Sahneler.kamSag { tasan.append("\(g): bölüm \(v.no) arena \(a.no) sol \(k) sağ \(m + g - v.g * KARO)") } } } }
    EKRAN_G = eskiG; KENAR = eskiK; ol(tasan.isEmpty, "arena kamerası 445–560 genişlikte bölüm kenarını aşmaz \(tasan)")
    // bölümler yan yana koşar
    let hepsi = BolumVeri.yolculuk; _ = (DusmanVeri.dizi, SilahVeri.tablo, AgacVeri.agac); let kilit = NSLock(); var satir = [(Bool, String)](repeating: (false, ""), count: hepsi.count)
    DispatchQueue.concurrentPerform(iterations: hepsi.count) { n in
        let v = hepsi[n]
        let giris = v.nesneler.first { $0.tur == .kapi && $0.no == 1 }!
        func bas(_ g: Gezgin, _ b: [String]) { g.kur(beceri: b, bas: (px(giris.x - giris.yon * 10), px(giris.y))) }
        let A = Gezgin(v.no, duvar: beceriler(v.no).contains("duvar"), cift: beceriler(v.no).contains("cift")); bas(A, beceriler(v.no))
        let B = Gezgin(v.no, duvar: true, cift: true); bas(B, ["duvar", "cift"])
        // C: her silahı olan. B'nin gördüğü yerlerden başlar; onun açtığı yerler gizli yerlerdir
        let kapili = v.nesneler.contains { [.engel, .halka, .yuva].contains($0.tur) }, C = Gezgin(v.no, duvar: true, cift: true, silahli: true); if kapili { C.dugum = B.dugum; C.sira = B.sira; C.kenar = B.kenar.map { _ in [] }; C.acik = B.acik; bas(C, ["duvar", "cift"]) }
        var yok: [String] = [], sonra: [String] = [], silahla: [String] = []
        /// gizli: silah kapısının ardında olabilir. Ana yolda hiçbir şey silah istemez
        func bak(_ ad: String, _ x: Int, _ y: Int, _ sart: Bool, gizli: Bool = false) {
            if A.yakinDugum(x, y) != nil { return }
            if B.yakinDugum(x, y) != nil { sonra.append(ad); if sart { yok.append(ad + " (sonraki beceri ister)") }; return }
            if kapili, C.yakinDugum(x, y) != nil { silahla.append(ad); if !gizli { yok.append(ad + " (silah ister)") } } else { yok.append(ad) }
        }
        for q in v.nesneler {
            switch q.tur {
            case .kapi: bak("kapı \(q.no)→\(q.hedef).\(q.hedefKapi)", q.x, q.y, v.no != 0 && v.no != 4 && BolumVeri.derece(q.hedef) == q.hedef, gizli: BolumVeri.derece(q.hedef) != q.hedef)
            case .sunak: bak("sunak \(q.no)", q.x, q.y, true)
            case .sandik: bak("sandık \(q.no)", q.x, q.y, false, gizli: true)
            case .kisayol: if !A.acik.contains("kisayol\(q.no)") { yok.append("kestirme \(q.no) açılamıyor") }
            case .kirik: if !B.acik.contains("kirik\(q.no)") { yok.append("çatlak duvar \(q.no)") }
            case .yazi: bak("yazı \(q.metin.prefix(12))", q.x, q.y, false, gizli: true)
            case .engel: if !C.acik.contains("engel\(q.no)") { yok.append("silah kapısı \(q.no)") }
            default: break
            }
        }
        for a in v.arenalar { if !A.dugum.contains(where: { piksel($0.x) > a.k.x0 + 26 && piksel($0.x) < a.k.x1 - 26 && piksel($0.y) >= a.k.y0 && piksel($0.y) < a.k.y1 }) { yok.append("\(a.boss ? "boss" : "arena") \(a.no)") } }
        if kapili, silahla.isEmpty { yok.append("silah kapısının ardı boş ya da silahsız da varılıyor") }
        // geri dönüşsüz çukur: başlangıca dönemeyen düğüm; gizli yerden silahsız çıkılır
        let S = kapili ? C : B
        var ters = [[Int]](repeating: [], count: S.dugum.count); for (i, k) in S.kenar.enumerated() { for e in k where S.hamleler[e.hamle].silah == nil { ters[e.hedef].append(i) } }
        func geri(_ s: [Int]) -> Set<Int> { var g = Set(s), y = s; while let n = y.popLast() { for m in ters[n] where g.insert(m).inserted { y.append(m) } }; return g }
        let cik = v.nesneler.filter { $0.tur == .kapi || $0.tur == .sunak }.compactMap { S.yakinDugum($0.x, $0.y) }, dondu = geri(cik), kapan = S.dugum.indices.filter { !dondu.contains($0) }
        if !kapan.isEmpty { let d = S.dugum[kapan[0]]; yok.append("çıkışsız \(kapan.count) yer, ilki karo \(piksel(d.x) / 16),\(piksel(d.y) / 16)") }
        // silahı olmayan da düştüğü yerden çıkar: kapalı kapının ardına üstten inilmez
        if kapili { var t = [[Int]](repeating: [], count: B.dugum.count); for (i, k) in B.kenar.enumerated() { for e in k { t[e.hedef].append(i) } }; var g = Set(v.nesneler.filter { $0.tur == .kapi || $0.tur == .sunak }.compactMap { B.yakinDugum($0.x, $0.y) }), y = Array(g); while let n = y.popLast() { for m in t[n] where g.insert(m).inserted { y.append(m) } }; if let n = B.dugum.indices.first(where: { !g.contains($0) }) { yok.append("silahsız çıkışsız yer: karo \(piksel(B.dugum[n].x) / 16),\(piksel(B.dugum[n].y) / 16)") } }
        // ana yol: girişten boss arenasına en kısa süre, dövüş ve tuzak sayılmaz (Aşama 6: eski haritadan %15–25 uzun)
        var boss = ""; if let a = v.arenalar.first(where: \.boss), let n = A.dugum.indices.filter({ piksel(A.dugum[$0].x) > a.k.x0 + 26 && piksel(A.dugum[$0].x) < a.k.x1 - 26 && piksel(A.dugum[$0].y) >= a.k.y0 && piksel(A.dugum[$0].y) < a.k.y1 }).compactMap({ A.yol(0, $0)?.reduce(0) { $0 + $1.1.sure } }).min() { boss = ", boss'a \(n / 60) sn" }
        let r = (yok.isEmpty && v.hatalar.isEmpty, "\(v.no) \(v.ad): \(A.dugum.count)/\(B.dugum.count) durak\(boss)\(sonra.isEmpty ? "" : ", sonraki beceriyle: \(sonra.joined(separator: ", "))")\(silahla.isEmpty ? "" : ", silahla: \(silahla.joined(separator: ", "))")\(yok.isEmpty ? "" : " · ULAŞILMAYAN: \(yok.joined(separator: ", "))")"); kilit.lock(); satir[n] = r; kilit.unlock()
    }
    for (iyi, s) in satir { ol(iyi, s) }
    // silah kapıları: tırpan dışında her silahın eski bölümlerde bir yeri var
    let kapilar = hepsi.flatMap { v in v.nesneler.compactMap { q in q.tur == .engel ? SilahAd(rawValue: q.silah) : q.tur == .halka ? .zincir : q.tur == .yuva ? .mizrak : nil } }, bos = SilahAd.allCases.filter { $0 != .tirpan && !kapilar.contains($0) }
    ol(bos.isEmpty, "\(kapilar.count) silah kapısı, her yeni silahın en az bir gizli yeri var \(bos)")
}
/// Silah kapıları gerçek düğmelerle açılır, yanlış silahla açılmaz; açılan kayıtta kalır
func engelDenetle() {
    print("KAPI: silah kapıları"); var kotu: [String] = [], say = 0
    for v in BolumVeri.yolculuk { for q in v.nesneler where q.tur == .engel {
        say += 1; let s = SilahAd(rawValue: q.silah)!
        func dene(_ s: SilahAd) -> (Bool, Int, Dunya) {
            var son: Dunya! = nil
            for yer in 0..<(q.hedef > 0 ? 24 : 3) {      // soldan, sağdan, üstünden; nişana aynı boydan, uzaktan
                var k = Kahraman.beklenen(9, s.rawValue); k.beceri = ["duvar", "cift"]; let w = Dunya(tohum: 3, sahne: 100 + v.no, kah: k), b = w.bolum!, m = b.harita, n = b.nesneler.firstIndex { $0.tur == .engel && $0.no == q.no }!; son = w
                for a in b.arenalar.indices { b.arenalar[a].durum = 2 }; w.d = []; w.o.kilit = 0; w.o.silahlar = [s]; w.o.can = 9999
                let x = q.hedef > 0 ? q.hedef + (yer % 2 == 0 ? -1 : 1) * (60 + yer / 2 * 30) : yer == 0 ? q.sure * KARO - 24 : yer == 1 ? (q.sure + q.g) * KARO + 24 : q.x, ust = q.hedef > 0 ? q.hedefKapi + 6 : yer == 2 ? (q.faz + q.h) * KARO + 8 : q.faz * KARO + 20, z = m.zemin(px(x), px(ust), px(7))
                guard z > px(ust - (q.hedef > 0 ? 24 : 60)), !m.carpar(px(x), z + 256, px(8), px(40)) else { continue }
                w.o.x = px(x); w.o.y = z; w.o.zem = z; w.o.guvenX = w.o.x; w.o.guvenY = z; let hx = q.hedef > 0 ? q.hedef : q.x
                for t in 0..<900 where b.nesneler[n].durum == 0 {
                    var g = Girdi(); w.o.can = max(w.o.can, 500); let y = px(hx) >= w.o.x ? 1 : -1, f = t % 60
                    if w.o.yon != y, w.o.hal == .yer, abs(px(hx) - w.o.x) > px(6) { g.x = y } else { switch s { case .tokmak: g.basili = f < 40 ? Girdi.agir : 0; case .tabut: g.basili = Girdi.karsila; case .yay: g.basili = f % 24 == 0 ? Girdi.saldir : 0; default: g.basili = f % 12 == 0 ? Girdi.saldir : 0 } }
                    w.adim(g)
                }
                if b.nesneler[n].durum != 0 { return (true, yer, w) }
            }
            return (false, 0, son)
        }
        let (acti, _, w) = dene(s); if !acti { kotu.append("\(v.no).\(q.no) \(s) açmıyor") }
        else { let y = Dunya(tohum: 4, sahne: 100 + v.no, kah: w.kah); y.bolumKur(kapi: 1); if y.bolum!.nesneler.first(where: { $0.tur == .engel && $0.no == q.no })!.durum == 0 { kotu.append("\(v.no).\(q.no) kayıtta kapandı") } }
        if dene(.tirpan).0 { kotu.append("\(v.no).\(q.no) tırpanla açıldı") }
    } }
    ol(kotu.isEmpty, "\(say) engel kendi silahıyla açılır, tırpanla açılmaz, açık kalır \(kotu)")
}
/// Dört mühür, isteğe bağlı üç yer ve iki son: kapılar çift yönlü, şartları doğru, eski kayıt da varır
func sonDenetle() {
    print("SON: kapılar, mühürler, iki son"); var kotu: [String] = []
    for v in BolumVeri.yolculuk { for q in v.nesneler where q.tur == .kapi && BolumVeri.varMi(q.hedef) { let y = BolumVeri.hepsi[q.hedef].nesneler.first { $0.tur == .kapi && $0.no == q.hedefKapi }; if y?.hedef != v.no || y?.hedefKapi != q.no { kotu.append("\(v.no).\(q.no)→\(q.hedef).\(q.hedefKapi)") } } }
    ol(kotu == ["6.2→0.3", "8.2→0.4"], "her kapı karşısındakine, o da geri açılır; yalnız iki kolun sonu Sığınak'a tek yönlü iner \(kotu)")
    let muhur = BolumVeri.yolculuk.filter { v in v.arenalar.contains { $0.odul.contains("muhur:1") } }.map(\.no); ol(muhur.count == 4 && muhur.allSatisfy { $0 < 9 }, "dört mühür dört boss'ta, hepsi saraydan önce: \(muhur)")
    func dunya(_ no: Int, _ m: Int) -> Dunya { var k = Kahraman.beklenen(no, 0); k.bayrak = (0..<m).map { "\(5 + $0):muhur1" }; return Dunya(tohum: 3, sahne: 100 + no, kah: k) }
    func kapi(_ w: Dunya, _ n: Int) -> Nesne { w.bolum!.nesneler.first { $0.tur == .kapi && $0.no == n }! }
    let s = [2, 3].map { let w = dunya(0, $0); return w.kapali(kapi(w, 7)) }, g = [3, 4].map { let w = dunya(11, $0); return w.kapali(kapi(w, 3)) }; ol(s == [true, false] && g == [true, false], "saray kapısı üç, son kapı dört mühürle açılır")
    for gercek in [false, true] { let O = Oyun(tohum: 4); O.sonaGel(gercek: gercek); for _ in 0..<90 { _ = O.adim() }; let y = try! JSONDecoder().decode(Kahraman.self, from: JSONEncoder().encode(O.ayar.kah)); ol(O.ekran == .son && O.gercekSon == gercek && y.bitti && y.bayrak.contains("*gercek") == gercek, gercek ? "dördüncü mührün ardı gerçek sondur, kayda geçer" : "Kral'ın ardı olağan sondur") }
    var j = try! JSONSerialization.jsonObject(with: JSONEncoder().encode(Kahraman.beklenen(5, 0))) as! [String: Any]; j["bossOlum"] = [Int](repeating: 2, count: 12)
    let e = try? JSONDecoder().decode(Kahraman.self, from: JSONSerialization.data(withJSONObject: j)); ol(e?.bossOlum.count == BolumVeri.hepsi.count && e?.bossOlum[11] == 2 && e?.bossOlum[24] == 0, "on iki bölümlük eski kayıt yeni yerlerle açılır")
}
