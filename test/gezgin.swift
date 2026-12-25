// Gezgin: bölümü gerçek fizikle dolaşır. Duran her yerden küçük hareket dizileri denenir, konulan yerler bir ağ olur.
// Aynı ağ hem ulaşılabilirlik denetiminde (harita) hem bölümü baştan sona oynayan botta (sefer) kullanılır.
import Foundation
struct Hamle { var ad: String, yon: Int, oyna: (Dunya, Int) -> Girdi; var enCok = 110 }
final class Gezgin {
    struct Dugum { var x: Int, y: Int }
    struct Kenar { var hedef: Int, hamle: Int, sure: Int }
    let no: Int, v: BolumVeri
    var dugum: [Dugum] = [], sira: [Int: Int] = [:], kenar: [[Kenar]] = []
    var acik = Set<String>()                              // açılan kestirme ve kırılan duvar
    let hamleler: [Hamle]
    static func anahtar(_ x: Int, _ y: Int) -> Int { (piksel(y) / 8) * 100000 + piksel(x) / 12 }
    init(_ no: Int, duvar: Bool, cift: Bool) {
        self.no = no; v = BolumVeri.hepsi[no]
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
        hamleler = h
    }
    /// Boş bölüm: düşman, tuzak ve kilit yok; yalnız fizik
    func bosDunya(_ beceri: [String]) -> Dunya {
        var k = Kahraman(); k.beceri = beceri; k.basladi = true
        let w = Dunya(tohum: 5, sahne: 100 + no, kah: k); let b = w.bolum!
        for a in b.arenalar.indices { b.arenalar[a].durum = 2 }
        b.nesneler.removeAll { ![.kisayol, .kirik].contains($0.tur) }
        for q in b.nesneler where acik.contains("\(q.tur)\(q.no)") { ac(b, q) }
        b.nesneler = []
        return w
    }
    func ac(_ b: Bolum, _ q: Nesne) { if q.tur == .kisayol { for y in 0..<4 { b.harita.koy(q.g, q.h + y, .bos) } } else { for y in 0..<q.h { for x in 0..<q.g { b.harita.koy(q.sure + x, q.faz + y, .bos) } } } }
    func ekle(_ x: Int, _ y: Int) -> (Int, Bool) { let a = Gezgin.anahtar(x, y); if let i = sira[a] { return (i, false) }; sira[a] = dugum.count; dugum.append(Dugum(x: x, y: y)); kenar.append([]); return (dugum.count - 1, true) }
    /// Bir hamleyi dene: konduğu yer ya da boş (düştü, dikene değdi, süre bitti)
    func dene(_ w: Dunya, _ d: Dugum, _ h: Hamle) -> (Int, Int, Int)? {
        var o = Oyuncu(); o.x = d.x; o.y = d.y; o.zem = d.y; o.yon = h.yon == 0 ? 1 : h.yon; o.hak = 2; o.guvenX = d.x; o.guvenY = d.y; o.can = 9999; o.gecikenCan = 9999; w.o = o; w.istek = nil; w.golgeler = []; w.efektler = []; w.parcalar = []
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
        var w = bosDunya(beceri); let z = w.zeminAl(bas.0, bas.1 + px(4), px(7)); _ = ekle(bas.0, z); var kuyruk = [0], i = 0
        while true {
            while i < kuyruk.count {
                let n = kuyruk[i]; i += 1
                for (hn, h) in hamleler.enumerated() { if let (x, y, s) = dene(w, dugum[n], h) { let (j, yeni) = ekle(x, y); if j != n, !kenar[n].contains(where: { $0.hedef == j }) { kenar[n].append(Kenar(hedef: j, hamle: hn, sure: s)) }; if yeni { kuyruk.append(j) } } }
            }
            var acildi = false
            for q in v.nesneler where (q.tur == .kisayol || q.tur == .kirik) && !acik.contains("\(q.tur)\(q.no)") {
                if dugum.contains(where: { abs(piksel($0.y) - q.y) < 20 && abs(piksel($0.x) - q.x) < (q.tur == .kirik ? 50 + q.g * 8 : 26) && (q.tur == .kirik || (piksel($0.x) - q.x) * q.yon < 0) }) { acik.insert("\(q.tur)\(q.no)"); acildi = true }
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
func beceriler(_ no: Int) -> [String] { no >= 5 ? ["duvar", "cift"] : (no >= 3 ? ["duvar"] : []) }
func haritaDenetle() {
    print("HARİTA: her bölüm gerçek fizikle dolaşılır")
    // arena kamerası her telefon boyunda bölümün dışını, normal gezintiden fazla göstermez
    let eskiG = EKRAN_G, eskiK = KENAR; var tasan: [String] = []
    for (g, n) in [(445, 0), (541, 26), (544, 32), (Yerlesim.enCok, 60)] { EKRAN_G = g; KENAR = n; for v in BolumVeri.hepsi { for a in v.arenalar { let i = a.k.x0 - Sahneler.kamSol, j = a.k.x1 - g + Sahneler.kamSag, k = i > j ? (i + j) / 2 : i, m = i > j ? k : j; if k < -Sahneler.kamSol || m + g > v.g * KARO + Sahneler.kamSag { tasan.append("\(g): bölüm \(v.no) arena \(a.no) sol \(k) sağ \(m + g - v.g * KARO)") } } } }
    EKRAN_G = eskiG; KENAR = eskiK; ol(tasan.isEmpty, "arena kamerası 445–560 genişlikte bölüm kenarını aşmaz \(tasan)")
    // bölümler yan yana koşar
    let hepsi = BolumVeri.hepsi.filter { $0.no < KuyuVeri.ilkBolum }; _ = (DusmanVeri.dizi, SilahVeri.tablo, AgacVeri.agac); let kilit = NSLock(); var satir = [(Bool, String)](repeating: (false, ""), count: hepsi.count)
    DispatchQueue.concurrentPerform(iterations: hepsi.count) { n in
        let v = hepsi[n]
        let giris = v.nesneler.first { $0.tur == .kapi && $0.no == 1 }!
        func bas(_ g: Gezgin, _ b: [String]) { g.kur(beceri: b, bas: (px(giris.x - giris.yon * 10), px(giris.y))) }
        let A = Gezgin(v.no, duvar: beceriler(v.no).contains("duvar"), cift: beceriler(v.no).contains("cift")); bas(A, beceriler(v.no))
        let B = Gezgin(v.no, duvar: true, cift: true); bas(B, ["duvar", "cift"])
        var yok: [String] = [], sonra: [String] = []
        func bak(_ ad: String, _ x: Int, _ y: Int, _ sart: Bool) { if A.yakinDugum(x, y) == nil { if B.yakinDugum(x, y) != nil { sonra.append(ad); if sart { yok.append(ad + " (sonraki beceri ister)") } } else { yok.append(ad) } } }
        for q in v.nesneler {
            switch q.tur {
            case .kapi: bak("kapı \(q.no)→\(q.hedef).\(q.hedefKapi)", q.x, q.y, v.no != 0 && v.no != 4)
            case .sunak: bak("sunak \(q.no)", q.x, q.y, true)
            case .sandik: bak("sandık \(q.no)", q.x, q.y, false)
            case .kisayol: if !A.acik.contains("kisayol\(q.no)") { yok.append("kestirme \(q.no) açılamıyor") }
            case .kirik: if !B.acik.contains("kirik\(q.no)") { yok.append("çatlak duvar \(q.no)") }
            case .yazi: bak("yazı \(q.metin.prefix(12))", q.x, q.y, false)
            default: break
            }
        }
        for a in v.arenalar { if !A.dugum.contains(where: { piksel($0.x) > a.k.x0 + 26 && piksel($0.x) < a.k.x1 - 26 && piksel($0.y) >= a.k.y0 && piksel($0.y) < a.k.y1 }) { yok.append("\(a.boss ? "boss" : "arena") \(a.no)") } }
        // geri dönüşsüz çukur: başlangıca dönemeyen düğüm
        var ters = [[Int]](repeating: [], count: B.dugum.count); for (i, k) in B.kenar.enumerated() { for e in k { ters[e.hedef].append(i) } }
        func geri(_ s: [Int]) -> Set<Int> { var g = Set(s), y = s; while let n = y.popLast() { for m in ters[n] where g.insert(m).inserted { y.append(m) } }; return g }
        let cik = v.nesneler.filter { $0.tur == .kapi || $0.tur == .sunak }.compactMap { B.yakinDugum($0.x, $0.y) }, dondu = geri(cik), kapan = B.dugum.indices.filter { !dondu.contains($0) }
        if !kapan.isEmpty { let d = B.dugum[kapan[0]]; yok.append("çıkışsız \(kapan.count) yer, ilki karo \(piksel(d.x) / 16),\(piksel(d.y) / 16)") }
        let r = (yok.isEmpty && v.hatalar.isEmpty, "\(v.no) \(v.ad): \(A.dugum.count)/\(B.dugum.count) durak\(sonra.isEmpty ? "" : ", sonraki beceriyle: \(sonra.joined(separator: ", "))")\(yok.isEmpty ? "" : " · ULAŞILMAYAN: \(yok.joined(separator: ", "))")"); kilit.lock(); satir[n] = r; kilit.unlock()
    }
    for (iyi, s) in satir { ol(iyi, s) }
}
