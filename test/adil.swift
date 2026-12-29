// Adillik: her saldırıya, işaretinin söylediği karşılık (karşıla, kaçın, zıpla) kaç kare erken basılırsa boşa çıkar?
// Pencere en az 7 kare değilse saldırı haksızdır. Seri vuruşların her birine aynı payla karşılık verilir.
// Zaman, saldırganın kendi karesiyle ölçülür: vuruş duraksaması iki tarafı da durdurur. Yere iz bırakan saldırıda yürüyerek çıkmak da sayılır.
import Foundation
struct Temas { var mermi: Int, kare: Int, isaret: String, dogdu: Int }
struct Pencere { var tur: DusmanTur, ad: String, uzak: Int, say: Int, ilk: Int, son: Int, temas: [Temas] }
private func kur(_ t: DusmanTur, _ s: Int, _ u: Int) -> Dunya {
    var k = Kahraman(); k.beceri = ["duvar", "cift"]; let w = Dunya(tohum: 3, sahne: 1, bos: true, kah: k); w.disaridan = true; w.o.silahlar = [.tirpan, .hancer]; w.o.can = 90_000; w.o.x = px(320); w.o.yon = 1; w.o.hak = 2; w.hasarTut = true
    let i = w.dusmanEkle(t, 320 + u); w.d[i].hal = .dolan; w.d[i].yon = -1; w.d[i].can = 90_000; w.d[i].enCok = 90_000; w.d[i].evre = DusmanVeri.dizi[t.rawValue].boss ? sinirla(DusmanVeri.dizi[t.rawValue].saldirilar[s].evre.lowerBound, 1, 3) : 3; for _ in 0..<3 { w.d[i].bekleme = 999; w.adim(Girdi()) }
    w.d[i].x = px(320 + u); w.d[i].yon = -1; w.d[i].vx = 0; w.d[i].bh.sak = false; w.d[i].sIdx = s; w.saldiriBasla(i); return w
}
private func ilerle(_ w: Dunya, _ g: Girdi, _ sn: Int, _ say: inout Int, _ dogum: inout [Int: Int]) {
    w.bs?.su = 0; w.bs?.bacaSay = 0; w.bs?.yangin = 0; w.adim(g)      // yalnız saldırı ölçülür: boss sahnesinin suyu, bacası, yangını durur
    if let q = w.d.first, q.hal == .saldiri, q.sIdx != sn, q.v.saldirilar[sn].ardil != nil { w.d[0].hal = .dolan; w.d[0].kare = 0 }      // ardından gelen hareket kendi başına ölçülür
    if let q = w.d.first, q.tur == .ayna, q.hal != .saldiri { w.d[0].bh.ara = 0; w.d[0].bh.soruda = false }      // Ayna sıradaki soruya geçmez
    for i in w.d.indices where w.d[i].hal != .saldiri || w.d[i].sIdx != sn { w.d[i].bekleme = 999 }
    for m in w.mermiler.indices where !w.mermiler[m].bizim && w.mermiler[m].no == 0 { say += 1; w.mermiler[m].no = 1000 + say; dogum[1000 + say] = w.d.first?.kare ?? 0 }
}
/// Karşılıksız dururken hangi vuruş ne zaman değiyor
private func temasBul(_ t: DusmanTur, _ sn: Int, _ u: Int, _ sure: Int) -> [Temas] {
    let w = kur(t, sn, u); var l: [Temas] = [], say = 0, dogum: [Int: Int] = [:], son = -99
    for f in 0..<sure {
        let once = w.hasarKaydi.count, dk = w.d.first?.kare ?? 0; w.o.dokunulmaz = 0; w.o.donma = 0; w.o.vx = 0; w.o.x = px(320); w.o.y = 0; w.o.vy = 0; if w.o.hal != .yer { w.o.hal = .yer; w.o.kare = 0 }
        ilerle(w, Girdi(), sn, &say, &dogum)
        guard w.hasarKaydi.count > once, let p = w.hasarKaydi.last?.split(separator: " "), p.count > 1 else { continue }
        if f - son > 12 {
            let ad = String(p[0]); var c = Temas(mermi: 0, kare: dk, isaret: String(p[1]), dogdu: 0)
            if ad.hasPrefix("mermi."), let a = ad.firstIndex(of: "@"), let b = ad.firstIndex(of: "#") { c.mermi = Int(ad[ad.index(after: a)...]) ?? 0; c.kare = Int(ad[ad.index(after: b)..<a]) ?? 0; c.dogdu = dogum[c.mermi] ?? 0 } else if ad.hasPrefix("alan") { continue }
            l.append(c)
        }
        son = f
    }
    return l
}
private func dene(_ t: DusmanTur, _ sn: Int, _ u: Int, _ sure: Int, _ temas: [Temas], pay d: Int, yon: Int, yuru: Int = 0) -> Bool {
    let w = kur(t, sn, u); var zip = 0, say = 0, dogum: [Int: Int] = [:], oldu = Set<Int>(), adim = 0, son: UInt16 = 0
    for _ in 0..<sure {
        var g = Girdi(); let q = w.d.first
        if zip > 0 { zip -= 1; g.basili = Girdi.zipla }
        if yuru > 0 { if w.mermiler.contains(where: { !$0.bizim && $0.kare >= d }) || adim > 0 { adim += 1; if adim <= yuru { g.x = yon } } }
        for (n, c) in temas.enumerated() where !oldu.contains(n) && yuru == 0 {
            let hedef = c.kare - d
            let simdi = c.mermi == 0 || hedef < 1 ? (q?.hal == .saldiri && q!.kare >= (c.mermi == 0 ? hedef : c.dogdu + hedef)) : w.mermiler.contains { $0.no == c.mermi && $0.kare >= hedef }
            guard simdi, n == 0 || oldu.contains(n - 1) else { continue }
            oldu.insert(n)
            switch c.isaret {
            case "karsila": g.basili = Girdi.karsila; if c.mermi == 0, let q { let y = q.x >= w.o.x ? 1 : -1; if w.o.yon != y { w.o.yon = y } }
            case "kac", "boz", "tut": g.basili = Girdi.kacin; g.x = yon
            default: zip = 18; g.basili = Girdi.zipla }
            if g.basili == son && zip != 18 { g.basili = 0; oldu.remove(n) }
            break
        }
        // vuruşun ardından yayılan yer dalgası/çan halkası: görülünce üstünden atlanır
        if yuru == 0, zip == 0, oldu.count == temas.count || !oldu.isEmpty && temas[oldu.count].mermi == 0 && (q?.kare ?? 999) < temas[oldu.count].kare - d - 30, w.o.yerde, w.o.hal != .kacin, let m = w.mermiler.first(where: { !$0.bizim && $0.v.yerde && $0.vx != 0 && !temas.map(\.mermi).contains($0.no) }), (w.o.x - m.x) * m.vx > 0, abs(w.o.x - m.x) < px(34) { zip = 18; g.basili = Girdi.zipla }
        son = g.basili; w.o.hak = 2; ilerle(w, g, sn, &say, &dogum)
        if w.olcum.alinanVurus > 0 || w.olcum.tutulma > 0 { return false }
    }
    return true
}
func adilDenetle(_ ayrinti: Bool = false, yalniz: [String] = []) {
    print("ADİL: işarete uyunca vuruş boşa çıkar mı (pencere: kaç ayrı karede basmak kurtarır)")
    var l: [(DusmanTur, Int)] = []; for t in DusmanTur.allCases where t != .kukla && (yalniz.isEmpty || yalniz.contains("\(t)")) { for s in DusmanVeri.dizi[t.rawValue].saldirilar.indices { l.append((t, s)) } }
    var r = [[Pencere]](repeating: [], count: l.count), bos = [Bool](repeating: false, count: l.count); let kilit = NSLock()
    DispatchQueue.concurrentPerform(iterations: l.count) { z in
        let (t, sn) = l[z], s = DusmanVeri.dizi[t.rawValue].saldirilar[sn]; if s.ozel == .cagir || s.ozel == .dirilt || s.ozel == .koru { return }; var c: [Pencere] = []
        let m = s.menzil, sure = s.boy + 150
        for u in Set([max(24, m.lowerBound + 8), max(30, (m.lowerBound + min(m.upperBound, 200)) / 2), min(m.upperBound - 6, 170)]).sorted() where u > 16 {
            let temas = temasBul(t, sn, u, sure); guard !temas.isEmpty else { continue }
            var iyi: [Int] = []; let iz = s.mermiler.contains { MermiSatir.dizi[$0.tur.rawValue].iz }, yonler = temas.contains { ["kac", "boz", "tut"].contains($0.isaret) } ? [1, -1] : [0]
            for d in 0...22 where yonler.contains(where: { dene(t, sn, u, sure, temas, pay: d, yon: $0) }) { iyi.append(d) }
            if iz && iyi.count < 7 { iyi = []; for d in stride(from: 12, through: 34, by: 2) where [1, -1].contains(where: { y in [10, 16, 22, 28, 34, 42].contains { dene(t, sn, u, sure, temas, pay: d, yon: y, yuru: $0) } }) { iyi.append(d) } }
            c.append(Pencere(tur: t, ad: s.gorsel, uzak: u, say: iyi.count, ilk: iyi.min() ?? -1, son: iyi.max() ?? -1, temas: temas))
        }
        kilit.lock(); r[z] = c; bos[z] = c.isEmpty; kilit.unlock()
    }
    let h = r.flatMap { $0 }, dar = h.filter { $0.say < 7 }
    func yaz(_ e: String, _ q: Pencere) { print("   \(e): \(q.tur).\(q.ad) uzaklık \(q.uzak) · pencere \(q.say) (\(q.ilk)…\(q.son)) · " + q.temas.map { ($0.mermi > 0 ? "mermi " : "") + "\($0.isaret)@\($0.kare)" }.joined(separator: ", ")) }
    if ayrinti { for q in h { yaz("·", q) } }
    for q in dar { yaz("dar", q) }
    print("   duran oyuncuya hiç değmeyen saldırılar: " + l.indices.filter { bos[$0] }.map { "\(l[$0].0).\(DusmanVeri.dizi[l[$0].0.rawValue].saldirilar[l[$0].1].gorsel)" }.joined(separator: " "))
    ol(dar.isEmpty, "\(h.count) saldırı ve uzaklık denendi, \(dar.count) tanesinde pencere 7 kareden dar; ortalama \(h.map(\.say).reduce(0, +) / max(1, h.count)) kare")
}
/// ◯ ve ⛓ kuralları: denge ya da bozan yetenek kırar, hafif vuruş kesmez, dolunca iş görür; silah değiştirmek kurtarır, tek silahlıya ⛓ gelmez
func isaretDenetle() {
    print("İŞARET: ◯ boz ve ⛓ tut")
    var l: [(DusmanTur, Int)] = []; for t in DusmanTur.allCases { for (n, s) in DusmanVeri.dizi[t.rawValue].saldirilar.enumerated() where s.isaret == .boz || s.isaret == .tut { l.append((t, n)) } }
    for (t, n) in l {
        let s = DusmanVeri.dizi[t.rawValue].saldirilar[n], u = min(max(40, s.menzil.lowerBound + 12), s.menzil.upperBound - 4)
        if s.isaret == .boz {
            let w = kur(t, n, u); var vurus = 0; while vurus < 40, w.olcum.bozma == 0 { w.d[0].kare = 6; w.alanVurusu(0, hasar: 1, denge: 5, sinif: .hafif, yone: 1); vurus += 1; if w.d[0].hal != .saldiri { break } }
            ol(w.olcum.bozma == 1 && w.d[0].hal == (t == .ayna ? .dolan : .sersem) && vurus > 1, "\(t).\(s.gorsel): \(vurus) hafif değişte kırılır, düşman açılır")
            for a in SilahAd.allCases { guard let b = SilahVeri.bilgi[a.rawValue].bozan else { continue }; let w = kur(t, n, u); w.o.silahlar = [a, .tirpan]; w.d[0].kare = 6; w.vur(0, w.kaynak(SilahVeri.tablo[a.rawValue][b.rawValue], b)); ol(w.olcum.bozma == 1, "\(t).\(s.gorsel): \(a) yeteneği tek değişte bozar") }
        } else {
            for kurtul in [true, false] {
                let w = kur(t, n, u); w.o.can = 500; for _ in 0..<(s.boy + 40) where w.o.hal != .tutulu { w.adim(Girdi()) }; ol(w.o.hal == .tutulu && w.o.can == 500, "\(t).\(s.gorsel): değince tutar, hasar hemen gelmez")
                var k = 0; while w.o.hal == .tutulu, k < 200 { k += 1; w.adim(Girdi(kurtul && k == 14 ? Girdi.degis : 0)) }
                ol(kurtul ? w.o.can == 500 && w.o.elde == 1 && w.olcum.kurtulma == 1 && w.d[0].hal != .saldiri : w.o.can < 500 && k <= s.tutSure + 12, "\(t).\(s.gorsel): \(kurtul ? "silah değiştirince kurtulur, tutan sendeler" : "kurtulmazsa \(k) karede bırakır, hasar yer")")
            }
            let w = kur(t, n, u); w.o.silahlar = [.tirpan]; ol(!w.secilir(0, n) && !w.evreSaldirilari(0).contains(n), "\(t).\(s.gorsel): tek silahlı oyuncuya gelmez")
        }
    }
    ol(l.contains { DusmanVeri.dizi[$0.0.rawValue].saldirilar[$0.1].isaret == .boz } && l.contains { DusmanVeri.dizi[$0.0.rawValue].saldirilar[$0.1].isaret == .tut }, "\(l.count) saldırı yeni işaretleri taşır")
}
/// Sallanan balta ve alev: tek bir hamleyle (koş, zıpla, çift zıpla, kaçın) kaç kare boyunca zarar görmeden geçilir?
func tuzakDenetle(_ ayrinti: Bool = false) {
    print("TUZAK: balta ve alevin altından geçiş penceresi (gerçek fizik, iki yön)")
    var l: [(Int, Int, Int)] = []; for b in BolumVeri.hepsi { for (n, q) in b.nesneler.enumerated() where q.tur == .balta || q.tur == .alev { l.append((b.no, n, 1)); l.append((b.no, n, -1)) } }
    var r = [(Int, String)](repeating: (-1, ""), count: l.count); let kilit = NSLock()
    DispatchQueue.concurrentPerform(iterations: l.count) { z in
        let (no, n, yon) = l[z]; var k = Kahraman(); k.basladi = true; k.beceri = beceriler(no); let w = Dunya(tohum: 1, sahne: 100 + no, kah: k), b = w.bolum!, q = b.nesneler[n]
        w.bolumKur(sunak: nil); w.d.removeAll(); for a in b.arenalar.indices { b.arenalar[a].durum = 2 }; w.o.kilit = 0; let cift = k.beceri.contains("cift")
        // iki yanda sağlam zemin: tuzağın 60–130 piksel ötesi
        func yer(_ y: Int) -> [(Int, Int)] { var l: [(Int, Int)] = []; for u in stride(from: 104, through: q.tur == .alev ? 28 : 40, by: -8) { let x = q.x + y * u; for h in stride(from: 0, through: 64, by: 16) { let ust = px(q.tur == .balta ? q.y - q.h + 40 - h : q.y + 40 - h), zm = w.zeminAl(px(x), ust, px(6)); if zm > 0, !w.harita!.carpar(px(x), zm + 256, px(7), px(40)), !w.harita!.deger(.diken, px(x), zm + 256, px(20), px(8)), q.tur != .alev || w.harita!.gorur(px(x), zm + px(20), px(q.x), zm + px(20)) { l.append((x, zm)) } } }; return l }
        let bitler = yer(yon); guard let (bas, bit) = yer(-yon).lazy.compactMap({ a in bitler.first { abs($0.1 - a.1) < px(60) }.map { (a, $0) } }).first else { kilit.lock(); r[z] = (-1, "yanında durulacak yer yok"); kilit.unlock(); return }
        let P = q.sure, faz = Array(stride(from: 0, to: P, by: 6)); var iyi = (0, "geçilemiyor")
        for zip in [-1, 0, 4, 8, 12, 16, 20, 24, 28, 34] { for ikinci in cift && zip >= 0 ? [-1, 16, 24, 32] : [-1] { for kac in [-1, 6, 14, 22, 30] {
            var ok = [Bool](repeating: false, count: faz.count)
            for (i, f) in faz.enumerated() {
                w.kare = P * 40 + f; let eski = w.o; w.o = Oyuncu(); w.o.silahlar = eski.silahlar; w.o.can = 9999; w.o.hak = 2; w.o.x = px(bas.0); w.o.y = bas.1; w.o.zem = bas.1; w.o.yon = yon; w.o.guvenX = w.o.x; w.o.guvenY = w.o.y; w.o.guvenYon = yon; w.o.kilit = 0; w.mermiler.removeAll()
                let c0 = w.o.can; var gecti = false
                for t in 0..<100 {
                    var g = Girdi(x: yon); if zip >= 0, t >= zip, t < zip + 14 || ikinci >= 0 && t >= zip + ikinci && t < zip + ikinci + 14 { g.basili |= Girdi.zipla }; if kac >= 0, t == max(0, zip) + kac { g.basili |= Girdi.kacin }
                    w.adim(g); if w.o.can < c0 { break }
                    if (w.o.x - px(bit.0)) * yon >= -px(8), w.o.yerde, abs(w.o.y - bit.1) < px(60) { gecti = true; break }
                }
                ok[i] = gecti
            }
            var en = 0, s = 0; for i in 0..<(ok.count * 2) { s = ok[i % ok.count] ? s + 1 : 0; en = max(en, min(s, ok.count)) }
            if en * 6 > iyi.0 { iyi = (en * 6, "zıpla \(zip) çift \(ikinci) kaçın \(kac)") }
        } } }
        kilit.lock(); r[z] = iyi; kilit.unlock()
    }
    for (i, q) in l.enumerated() where ayrinti || r[i].0 < 30 { let n = BolumVeri.hepsi[q.0].nesneler[q.1]; print("   bölüm \(q.0) \(n.tur) \(n.x / 16),\(n.y / 16) \(q.2 > 0 ? "→" : "←"): pencere \(r[i].0) / \(n.sure) kare (\(r[i].1))") }
    ol(!r.contains { $0.0 >= 0 && $0.0 < 30 }, "\(l.count / 2) tuzak: her birinden iki yöne de tek hamleyle en az yarım saniyelik pencerede geçilir")
}
/// Bütün ekranlar, bütün seçimlerle: çizilen her görsel ve harf dizinde var mı
func ekranDenetle(_ kok: String) {
    print("EKRANLAR: her ekran, her seçim çizilir")
    guard let m = try? String(contentsOfFile: kok + "/Kaynak/gorsel.txt", encoding: .utf8) else { ol(false, "gorsel.txt okunamadı"); return }
    let var_ = Set(m.split(separator: "\n").map { String($0.split(separator: " ")[0]) }); var yok = Set<String>(), n = 0, tasan = Set<String>()
    func bak(_ O: Oyun, _ ad: String) { for _ in 0..<3 { _ = O.adim() }; n += 1; for c in O.ciz() where c.tur == .gorsel { if !var_.contains(c.ad) { yok.insert("\(ad): \(c.ad)") } }; for b in O.bolgeler() where b.k.x0 < -2 || b.k.x1 > EKRAN_G + 2 || b.k.y0 < -2 || b.k.y1 > EKRAN_Y + 2 { tasan.insert("\(ad) \(b.k)") } }
    for kol in [false, true] { for e in Ekran.allCases {
        let k = kol ? ["kol"] : []; bak(.deneme(sahne: 101, ["zengin", "ekran=\(e)"] + k), "\(e)"); bak(.deneme(sahne: 101, ["ekran=\(e)"] + k), "\(e) boş")
        switch e {
        case .agac: for (y, z) in Yol.allCases.enumerated() { for d in AgacVeri.agac[z]! { bak(.deneme(sahne: 101, ["zengin", "ekran=sunak/agac", "yol=\(y)", "dugum=\(d.kod)"] + k), "ağaç \(d.kod)") } }
        case .donanim: for t in 0..<18 { bak(.deneme(sahne: 101, ["zengin", "ekran=sunak/donanim", "tilsim=\(t)"] + k), "tılsım \(t)") }
        case .dovme: for s in 0..<Kahraman.silahSayi { bak(.deneme(sahne: 101, ["zengin", "ekran=sunak/dovme", "silah=\(s)"] + k), "dövme \(s)") }
        case .test: for s in 0..<TestVeri.sekmeler.count { bak(.deneme(sahne: 0, ["test", "sekme=\(s)", "ekran=test"] + k), "test \(s)") }; bak(.deneme(sahne: 0, ["test"] + k), "test odası")
        default: break }
    } }
    // bölüm levhaları ve duyurular
    for b in BolumVeri.hepsi { for q in b.nesneler where q.tur == .yazi { var l: [Cizim] = []; for k in [["kol"], []] { let O = Oyun.deneme(sahne: 101, k); for s in Yazi.sar(q.metin, 236, O.sozIkon) { Yazi.yazSatir(s, 0, 0, &l) } }; for c in l where !var_.contains(c.ad) { yok.insert("bölüm \(b.no) yazı: \(c.ad)") } }; var l: [Cizim] = []; Yazi.yaz(Yazi.buyuk(b.ad), 0, 0, &l); for c in l where !var_.contains(c.ad) { yok.insert("bölüm \(b.no) ad: \(c.ad)") } }
    ol(yok.isEmpty, "\(n) ekran hâlinde eksik görsel ya da harf yok \(yok.sorted().prefix(8))"); ol(tasan.isEmpty, "hiçbir düğme ekran dışına taşmaz \(tasan.sorted().prefix(5))")
}
