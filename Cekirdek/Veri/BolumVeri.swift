// Bölüm dili: harita metni (Haritalar.swift) → karo, nesne, düşman, arena. Koordinat karo cinsinden, y yukarı, (0,0) sol alt.
/* Satırlar:
 boyut g h · ad … · tema t · carpan can hasar kül (yüzde)
 o x y g h  boşluk aç      b x y g h  doldur        p x y g  tek yönlü platform      d x y g  diken      z x y g  buz
 k x y g h no  kırılır duvar      engel no x y g h silah [hx hy]  yalnız o silahın açtığı engel (hx hy: yayın vuracağı nişan)      halka x y  zincirin tutunduğu ruh halkası      yuva x y  mızrağın saplandığı yuva
 kapi no x y yon hedefBölüm.kapı [muhur=n] [boss=n]  (yon 0: önden girilir, düğme ister; boss=n: o bölümün boss'u yenilince açılır)      sunak no x y      sandik no x y ödül      kisayol no x y yon
 dusman tür x y [yön]      seckin tür huy x y yön ödül… : AD (bölümün tek adlı düşmanı; bir kez biçilir)
 arena no x0 x1 y0 y1 : tür@x,y … | … > ödül      boss no x0 x1 y0 y1 : tür@x,y … > ödül
 fener x y · hac x y      yazi x y metin      alev x y periyot faz · balta x y boy periyot · sarkit x y      ruzgar x0 x1 y0 y1 hız
 mesale x y (duvar meşalesi)
 Yalnız çizim aracı okur (arac/bolum.py): i x y g h [n] arka duvar · s ad x y [yön] süs · isik x y yarıçap */
struct Nesne {
    enum Tur: Int { case kapi, sunak, sandik, kisayol, fener, hac, yazi, alev, balta, sarkit, kul, kirik, mesale, engel, halka, yuva }
    var tur: Tur, no = 0, x: Int, y: Int, yon = 1          // piksel; ayak ortası
    var g = 0, h = 0, metin = "", durum = 0, kare = 0
    var hedef = 0, hedefKapi = 0, muhur = 0, bossNo = 0, sure = 0, faz = 0, deger = 0, vuran = 0, silah = 0
}
struct Arena {
    var no: Int, k: Kutu, dalgalar: [[(DusmanTur, Int, Int)]], odul: [String], boss: Bool
    var durum = 0, dalga = 0, kare = 0                     // 0 bekler, 1 sürer, 2 bitti
}
struct Seckin { var tur: DusmanTur, huy: SeckinHuy, x: Int, y: Int, yon: Int, odul: [String], ad: String }
struct BolumVeri {
    var seckinler: [Seckin] = []
    var no = 0, ad = "", tema = "mezarlik", g = 0, h = 0
    var can = 100, hasar = 100, kul = 100
    var karo: [UInt8] = []
    var nesneler: [Nesne] = [], dusmanlar: [(DusmanTur, Int, Int, Int)] = [], arenalar: [Arena] = []
    var ruzgarlar: [(Kutu, Int)] = []
    var hatalar: [String] = []
    static let hepsi: [BolumVeri] = Haritalar.metin.enumerated().map { BolumVeri(no: $0.offset, metin: $0.element) }
    /// Kuyu dışındaki bütün yerler: ana yol (0…11) ve isteğe bağlı olanlar (22…)
    static let yolculuk = hepsi.filter { !KuyuVeri.kuyuMu($0.no) }
    static func varMi(_ no: Int) -> Bool { hepsi.indices.contains(no) && !KuyuVeri.kuyuMu(no) }
    /// Yolculuğun neresine denk: isteğe bağlı yerlerin külü ve beklenen gelişimi buradan okunur
    static func derece(_ no: Int) -> Int { [22: 5, 23: 6, 24: 12][no] ?? no }
    static let turAd: [String: DusmanTur] = { var s: [String: DusmanTur] = [:]; for t in DusmanTur.allCases { s["\(t)"] = t }; return s }()

    init(no: Int, metin: String) {
        self.no = no
        func px16(_ v: Int) -> Int { v * KARO }
        for satir in metin.split(separator: "\n") {
            let q = satir.split(separator: " ").map(String.init); guard let ilk = q.first, !ilk.hasPrefix("#") else { continue }
            let s = q.dropFirst().map { Int($0) ?? 0 }
            func doldur(_ v: Karo, _ x: Int, _ y: Int, _ gg: Int, _ hh: Int) { for b in y..<(y + max(1, hh)) { for a in x..<(x + max(1, gg)) where a >= 0 && b >= 0 && a < g && b < h { karo[b * g + a] = v.rawValue } } }
            func orta(_ x: Int) -> Int { x * KARO + KARO / 2 }
            func liste(_ m: Substring) -> [(DusmanTur, Int, Int)] {
                m.split(separator: " ").compactMap { p in
                    let a = p.split(separator: "@"), b = a.count == 2 ? a[1].split(separator: ",") : []
                    guard b.count == 2, let t = BolumVeri.turAd[String(a[0])], let x = Int(b[0]), let y = Int(b[1]) else { hatalar.append("okunamadı: \(p)"); return nil }
                    return (t, orta(x), y * KARO)
                }
            }
            switch ilk {
            case "boyut": g = s[0]; h = s[1]; karo = [UInt8](repeating: 1, count: g * h)
            case "ad": ad = q.dropFirst().joined(separator: " ")
            case "tema": tema = q[1]
            case "carpan": can = s[0]; hasar = s[1]; kul = s[2]
            case "o": doldur(.bos, s[0], s[1], s[2], s[3])
            case "b": doldur(.dolu, s[0], s[1], s[2], s[3])
            case "p": doldur(.tek, s[0], s[1], s[2], 1)
            case "d": doldur(.diken, s[0], s[1], s[2], 1)
            case "z": doldur(.buz, s[0], s[1], s[2], 1)
            case "k": doldur(.kirilir, s[0], s[1], s[2], s[3]); nesneler.append(Nesne(tur: .kirik, no: s[4], x: s[0] * KARO + s[2] * KARO / 2, y: s[1] * KARO, g: s[2], h: s[3], sure: s[0], faz: s[1]))
            case "engel":
                doldur(.kirilir, s[1], s[2], s[3], s[4]); var n = Nesne(tur: .engel, no: s[0], x: s[1] * KARO + s[3] * KARO / 2, y: s[2] * KARO, g: s[3], h: s[4], sure: s[1], faz: s[2])
                if let t = SilahAd.allCases.first(where: { "\($0)" == q[6] }), GizliVeri.kapi[t] != nil { n.silah = t.rawValue } else { hatalar.append("engelin silahı yok: \(satir)") }
                if s.count > 7 { n.hedef = orta(s[6]); n.hedefKapi = px16(s[7]) }; nesneler.append(n)
            case "halka", "yuva": nesneler.append(Nesne(tur: ilk == "halka" ? .halka : .yuva, no: nesneler.count, x: orta(s[0]), y: px16(s[1])))
            case "kapi":
                let hd = q[5].split(separator: ".").map { Int($0) ?? 0 }; var n = Nesne(tur: .kapi, no: s[0], x: orta(s[1]), y: px16(s[2]), yon: s[3]); n.hedef = hd[0]; n.hedefKapi = hd[1]
                for p in q.dropFirst(6) { if p.hasPrefix("muhur=") { n.muhur = Int(p.dropFirst(6)) ?? 0 } else if p.hasPrefix("boss=") { n.bossNo = Int(p.dropFirst(5)) ?? 0 } }; nesneler.append(n)
            case "sunak": nesneler.append(Nesne(tur: .sunak, no: s[0], x: orta(s[1]), y: px16(s[2])))
            case "sandik": nesneler.append(Nesne(tur: .sandik, no: s[0], x: orta(s[1]), y: px16(s[2]), metin: q.dropFirst(4).joined(separator: " ")))
            case "kisayol": var n = Nesne(tur: .kisayol, no: s[0], x: orta(s[1]), y: px16(s[2]), yon: s[3]); n.g = s[1]; n.h = s[2]; nesneler.append(n); doldur(.dolu, s[1], s[2], 1, 4)
            case "fener", "hac": nesneler.append(Nesne(tur: ilk == "hac" ? .hac : .fener, no: nesneler.count, x: orta(s[0]), y: px16(s[1])))
            case "yazi": nesneler.append(Nesne(tur: .yazi, x: orta(s[0]), y: px16(s[1]), metin: q.dropFirst(3).joined(separator: " ")))
            case "alev": var n = Nesne(tur: .alev, x: orta(s[0]), y: px16(s[1])); n.sure = max(80, s[2]); n.faz = s[3]; nesneler.append(n)
            case "balta": var n = Nesne(tur: .balta, x: orta(s[0]), y: px16(s[1])); n.h = s[2] * KARO; n.sure = max(90, s[3]); n.faz = nesneler.count * 23; nesneler.append(n)
            case "sarkit": nesneler.append(Nesne(tur: .sarkit, no: nesneler.count, x: orta(s[0]), y: px16(s[1])))
            case "ruzgar": ruzgarlar.append((Kutu(px16(s[0]), px16(s[2]), px16(s[1]), px16(s[3])), s[4]))
            case "dusman":
                if let t = BolumVeri.turAd[q[1]] { dusmanlar.append((t, orta(s[1]), px16(s[2]), s.count > 3 ? s[3] : -1)) } else { hatalar.append("tür yok: \(q[1])") }
            case "seckin":
                let ik = q.firstIndex(of: ":") ?? q.count, ad = q.dropFirst(ik + 1).joined(separator: " "), odul = q.prefix(ik).dropFirst(6)
                if let t = BolumVeri.turAd[q[1]], let h = SeckinHuy.allCases.first(where: { "\($0)" == q[2] }) { seckinler.append(Seckin(tur: t, huy: h, x: orta(s[2]), y: px16(s[3]), yon: s[4], odul: Array(odul), ad: ad)) } else { hatalar.append("seçkin okunamadı: \(satir)") }
            case "arena", "boss":
                let iki = satir.split(separator: ":", maxSplits: 1), par = iki[1].split(separator: ">", maxSplits: 1)
                arenalar.append(Arena(no: s[0], k: Kutu(px16(s[1]), px16(s[3]), px16(s[2]), px16(s[4])), dalgalar: par[0].split(separator: "|").map(liste), odul: par.count > 1 ? par[1].split(separator: " ").map(String.init) : [], boss: ilk == "boss"))
            case "i", "s", "isik": break
            case "mesale": nesneler.append(Nesne(tur: .mesale, x: orta(s[0]), y: px16(s[1])))
            default: hatalar.append("bilinmeyen satır: \(satir)")
            }
        }
    }
}
