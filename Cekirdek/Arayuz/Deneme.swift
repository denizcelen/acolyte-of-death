// Deneme sahneleri: kare aracı ve Mac çekimi aynı seçeneklerle aynı ekranı kurar. Oyunun akışı bunu kullanmaz.
extension Oyun {
    /// sahne: 0 his odası, 1… tur, 100+no bölüm. Seçenekler: kutu,ruh,sakin,vahsi,keskin,baslik,ekran=sunak/agac,kol,zengin,d=tazi@260/muhafiz@300,s=tokmak/yay,odak=n,yol=n,dugum=kod,tilsim=n,silah=n · bölümde kapi=n,sunak=n,x=karo,y=karo,usta
    static func deneme(sahne: Int, _ op: [String]) -> Oyun {
        func al(_ k: String) -> String? { op.first { $0.hasPrefix(k + "=") }.map { String($0.dropFirst(k.count + 1)) } }
        func n(_ k: String) -> Int? { al(k).flatMap { Int($0) } }
        var ay = Ayarlar(); if op.contains("vahsi") { ay.oyun.his.hazir = .vahsi }; if op.contains("keskin") { ay.oyun.his.hazir = .keskin }
        let O = Oyun(ayar: ay, tohum: 7, sahne: sahne)
        if O.w.bolum != nil {
            let W = Dunya(tohum: 7, sahne: sahne, ayar: ay.oyun, kah: op.contains("usta") ? .usta : nil); O.w = W; W.bolumKur(kapi: n("kapi") ?? 1, sunak: n("sunak"))
            if let x = n("x") { W.o.x = px(x * KARO + 8); W.o.y = px((n("y") ?? 0) * KARO); W.o.kilit = 0; W.o.zem = W.zeminAl(W.o.x, W.o.y + px(4), px(7)); W.o.guvenX = W.o.x; W.o.guvenY = W.o.y; for _ in 0..<200 { W.kamAdim() } }
        }
        O.kutular = op.contains("kutu")
        if let s = al("d") {
            O.w = Dunya(tohum: 7, sahne: sahne, ayar: ay.oyun, bos: true); O.w.disaridan = !op.contains("sakin")
            for q in s.split(separator: "/") { let z = q.split(separator: "@"); guard z.count == 2, let x = Int(z[1]), let t = ["a": .ayaklanan, "k": .kalkanli, "o": .okcu, "m": .kukla][String(z[0])] ?? BolumVeri.turAd[String(z[0])] else { continue }; let i = O.w.dusmanEkle(t, x); O.w.d[i].bekleme = 12 }
        }
        if let s = al("s") { let l = s.split(separator: "/").compactMap { a in SilahAd.allCases.first { "\($0)" == a } }; if !l.isEmpty { O.w.o.silahlar = l; O.w.o.elde = 0 } }
        if op.contains("ruh") { O.w.o.ruh = 500 }
        if op.contains("zengin") {
            var k = Kahraman.usta; k.basladi = true; k.kul = 4200; k.tas = 9; k.agacPuan = 3; k.sure = 7320; k.olum = 14; k.oldurme = 386; k.enIyiAhenk = 5
            k.gezilen = Dictionary(uniqueKeysWithValues: (0..<9).map { ("\($0)", Array(repeating: UInt64.max, count: 20)) }); k.sunaklar = ["0.0", "1.0", "1.1", "2.0", "2.1", "3.0", "5.0"]; k.bayrak += ["1:boss1", "2:boss1"]; O.ayar.kah = k; O.w.donat(k)
        }
        if let e = al("ekran") { O.yigin = [.oyun] + e.split(separator: "/").compactMap { a in Ekran.allCases.first { "\($0)" == a } } }
        if op.contains("baslik") { O.baslikKur() }; if op.contains("kol") { O.kolda = true; O.kolu.once = KolDurum() }
        if let q = n("odak") { O.odak = q }; if let q = n("yol") { O.secYol = q }; if let q = al("dugum") { O.secDugum = q }; if let q = n("tilsim") { O.secTilsim = q }; if let q = n("silah") { O.secSilah = q }
        return O
    }
    /// Bu dünyada ekrana gelebilecek görsel atlasları: geçiş karanlığında yüklenir, gerisi bellekten atılır
    var atlaslar: Set<String> {
        var s: Set<String> = ["efekt", "ikon", "simge", "yazi", "isik", "karanlik", "nesne", "mermi", "cevre", "acik", "oyuncu", "tirpan2"]
        for a in Set(w.o.silahlar + kah.takili.compactMap(SilahAd.init(rawValue:))) where a != .tirpan { s.insert("silah_" + a.on) }
        var t = Set(w.d.map(\.tur))
        if let b = w.bolum {
            s.formUnion(["bolum_\(b.v.no)", "\(w.tema.on)_gok", "\(w.tema.on)_uzak", "\(w.tema.on)_orta", "\(w.tema.on)_yakin"])
            t.formUnion(b.v.dusmanlar.map(\.0)); for a in b.v.arenalar { for d in a.dalgalar { t.formUnion(d.map(\.0)) } }
        } else { s.formUnion(["bolge1_zemin", "bolge1_on", "\(w.tema.on)_gok", "\(w.tema.on)_uzak", "\(w.tema.on)_orta", "\(w.tema.on)_yakin"]); t.formUnion([.ayaklanan, .kalkanli, .okcu, .kukla]) }
        for q in t { let v = DusmanVeri.dizi[q.rawValue]; if let (b, _) = v.bolun { s.insert(DusmanVeri.dizi[b.rawValue].gorsel) }; if v.saldirilar.contains(where: { $0.ozel == .cagir }) { s.insert(DusmanVeri.dizi[DusmanTur.korKafa.rawValue].gorsel) }; s.insert(v.gorsel) }
        return s
    }
}
