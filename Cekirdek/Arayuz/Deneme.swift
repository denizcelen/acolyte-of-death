// Deneme sahneleri: kare aracı ve Mac çekimi aynı seçeneklerle aynı ekranı kurar. Oyunun akışı bunu kullanmaz.
extension Oyun {
    /// sahne: 0 test odası, 1… tur, 100+no bölüm. Seçenekler: kutu,ruh,sakin,vahsi,keskin,baslik,ekran=sunak/agac,kol,zengin,d=tazi@260/muhafiz@300,sal=saldırı,s=tokmak/yay,odak=n,yol=n,dugum=kod,tilsim=n,silah=n,ipucu=kod,gelen (kayıt aktarmada gelen kayıt),test (test odası kurallarıyla),sekme=n · bölümde kapi=n,sunak=n,x=karo,y=karo,usta
    static func deneme(sahne: Int, _ op: [String]) -> Oyun {
        func al(_ k: String) -> String? { op.first { $0.hasPrefix(k + "=") }.map { String($0.dropFirst(k.count + 1)) } }
        func n(_ k: String) -> Int? { al(k).flatMap { Int($0) } }
        var ay = Ayarlar(); if op.contains("vahsi") { ay.oyun.his.hazir = .vahsi }; if op.contains("keskin") { ay.oyun.his.hazir = .keskin }
        let O = Oyun(ayar: ay, tohum: 7, sahne: sahne)
        if O.w.bolum != nil {
            let W = Dunya(tohum: 7, sahne: sahne, ayar: ay.oyun, kah: op.contains("usta") ? .usta : nil); O.w = W; W.bolumKur(kapi: n("kapi") ?? 1, sunak: n("sunak"))
            if let x = n("x") { W.o.x = px(x * KARO + 8); W.o.y = px((n("y") ?? 0) * KARO); W.o.kilit = 0; W.o.zem = W.zeminAl(W.o.x, W.o.y + px(4), px(7)); W.o.guvenX = W.o.x; W.o.guvenY = W.o.y; for _ in 0..<200 { W.kamAdim() } }
        }
        if let k = n("kuyu") { if op.contains("usta") { O.ayar.kah = .usta }; O.kuyuyaGir(k)      // kuyu=derinlik: Dipsiz Kuyu'da iniş · lutuf=kaç güç toplanmış olsun
            if let m = n("lutuf") { for i in 0..<m { O.w.kuyu!.faz = .sec; O.w.kuyu!.secim = 1; O.w.kuyu!.secenek = O.w.lutufSecenek(buyuk: i % 5 == 4); O.w.lutufAl(i % 3); O.w.istek = nil }; O.w.kuyu!.faz = .bekle; O.w.kuyu!.kare = 0; O.w.kuyu!.bicilen = 9 * m; O.w.kuyu!.kul = 61 * m; O.w.kuyu!.kusursuz = m / 3; O.w.kuyu!.sure = 1300 * m } }
        if O.w.bolum != nil, let s = al("yan") {      // yan=tur@uzaklık/…: oyuncunun yanına düşman
            for q in s.split(separator: "/") { let z = q.split(separator: "@"); if z.count == 2, let u = Int(z[1]), let t = BolumVeri.turAd[String(z[0])] { let i = O.w.dusmanEkle(t, piksel(O.w.o.x) + u, y: piksel(O.w.o.y)); O.w.d[i].bekleme = 12 } }
        }
        O.kutular = op.contains("kutu")
        if let g = al("boss"), O.w.bolum != nil {      // boss=saldırı,uzak=piksel: arenaya girer, tanıtım biter bitmez boss o saldırıyı yapar
            let z = O.w, l = z.d.indices.filter { z.d[$0].v.boss }; let i = l.first { z.d[$0].v.saldirilar.contains { $0.gorsel == g } } ?? l[0], no = z.d[i].no
            z.o.x = z.d[i].x - px(n("uzak") ?? 90); z.o.y = z.d[i].y; z.o.zem = z.o.y; z.o.kilit = 0; z.o.yon = 1; z.o.guvenX = z.o.x; z.o.guvenY = z.o.y
            for _ in 0..<900 { z.o.can = max(z.o.can, 400); z.adim(Girdi()); if z.arena != nil, z.sahneKare == 0, let j = z.d.firstIndex(where: { $0.no == no }), z.d[j].hal == .dolan || z.d[j].hal == .yaklas { break } }
            if let j = z.d.firstIndex(where: { $0.no == no }), let k = z.d[j].v.saldirilar.firstIndex(where: { $0.gorsel == g }) { z.d[j].evre = 2; z.d[j].sIdx = k; z.o.x = z.d[j].x - px(n("uzak") ?? 90); z.saldiriBasla(j); z.bolum!.adKare = 0; z.bolum!.bossKare = 0; for _ in 0..<900 { z.kamAdim() } }
        }
        if let s = al("d") {
            O.w = Dunya(tohum: 7, sahne: sahne, ayar: ay.oyun, bos: true); O.w.disaridan = !op.contains("sakin")
            for q in s.split(separator: "/") { let z = q.split(separator: "@"); guard z.count == 2, let x = Int(z[1].split(separator: "*")[0]), let t = ["a": .ayaklanan, "k": .kalkanli, "o": .okcu, "m": .kukla][String(z[0])] ?? BolumVeri.turAd[String(z[0])] else { continue }; let i = O.w.dusmanEkle(t, x, huy: z[1].split(separator: "*").dropFirst().first.flatMap { Int($0) }.flatMap(SeckinHuy.init(rawValue:))); O.w.d[i].bekleme = 12 }      // tazi@260*3: üçüncü huylu seçkin
            if let g = al("sal") { for i in O.w.d.indices { if let k = O.w.d[i].v.saldirilar.firstIndex(where: { $0.gorsel == g }) { O.w.d[i].evre = 2; O.w.d[i].sIdx = k; O.w.saldiriBasla(i) } } }
        }
        O.surum = "SÜRÜM 0.3 · 000"; if let s = al("ipucu"), let q = IpucuVeri.hepsi.first(where: { $0.kod == s }) { O.ipucu = Ipucu(satir: q, kare: 12); O.w.bolum?.adKare = 0 }
        if let s = al("s") { let l = s.split(separator: "/").compactMap { a in SilahAd.allCases.first { "\($0)" == a } }; if !l.isEmpty { O.w.o.silahlar = l; O.w.o.elde = 0 } }
        if op.contains("ruh") { O.w.o.ruh = 500 }
        if op.contains("zengin") {
            var k = Kahraman.usta; k.basladi = true; k.kul = 4200; k.tas = 9; k.agacPuan = 3; k.sure = 7320; k.olum = 14; k.oldurme = 386; k.enIyiAhenk = 5
            k.gezilen = Dictionary(uniqueKeysWithValues: (0..<9).map { ("\($0)", Array(repeating: UInt64.max, count: 20)) }); k.sunaklar = ["0.0", "1.0", "1.1", "2.0", "2.1", "3.0", "5.0"]; k.bayrak += ["1:boss1", "2:boss1"]; O.ayar.kah = k; O.w.donat(k)
        }
        if op.contains("gelen") { var g = Ayarlar(); g.kah = .usta; g.kah.basladi = true; g.kah.seviye = 12; g.kah.sure = 12_300; g.kah.tur = 1; O.gelenKayit = g }
        if op.contains("test") { O.testBasla() }; if let q = n("sekme") { O.ayar.test.sekme = sinirla(q, 0, TestVeri.sekmeler.count - 1) }
        if let e = al("ekran") { O.yigin = [.oyun] + e.split(separator: "/").compactMap { a in Ekran.allCases.first { "\($0)" == a } } }
        if op.contains("baslik") { O.baslikKur() }; if op.contains("bagli") { O.kolBaglandi(true) }; if op.contains("kol") { O.kolda = true; O.kolu.once = KolDurum() }
        if let q = n("odak") { O.odak = q }; if let q = n("yol") { O.secYol = q }; if let q = al("dugum") { O.secDugum = q }; if let q = n("tilsim") { O.secTilsim = q }; if let q = n("silah") { O.secSilah = q }
        return O
    }
    /// Bu dünyada ekrana gelebilecek görsel atlasları: geçiş karanlığında yüklenir, gerisi bellekten atılır
    var atlaslar: Set<String> {
        var s: Set<String> = ["efekt", "izd", "ikon", "dugum", "simge", "yazi", "isik", "hava", "vinyet", "karanlik", "nesne", "mermi", "cevre", "acik", "oyuncu", "tirpan2"]
        if w.kuyu?.olaylar.contains(.karanlik) == true { s.insert("karanlik2") }
        for a in Set(w.o.silahlar + kah.takili.compactMap(SilahAd.init(rawValue:))) where a != .tirpan { s.insert("silah_" + a.on) }
        var t = Set(w.d.map(\.tur))
        if let b = w.bolum {
            s.formUnion(["bolum_\(b.v.no)", "\(w.tema.on)_gok", "\(w.tema.on)_uzak", "\(w.tema.on)_orta", "\(w.tema.on)_yakin"])
            if b.v.nesneler.contains(where: { [.engel, .halka, .yuva].contains($0.tur) }) { s.insert("gizli") }
            t.formUnion(b.v.dusmanlar.map(\.0)); t.formUnion(b.v.seckinler.map(\.tur)); for a in b.arenalar { for d in a.dalgalar { t.formUnion(d.map(\.0)) } }
        } else { s.formUnion(["bolge1_zemin", "bolge1_on", "\(w.tema.on)_gok", "\(w.tema.on)_uzak", "\(w.tema.on)_orta", "\(w.tema.on)_yakin"]); t.formUnion([.ayaklanan, .kalkanli, .okcu, .kukla]); t.formUnion(w.testTurler) }
        if t.contains(.yigincik) { t.insert(.yigin) }; t.remove(.yansima)      // kemikçikler yığına döner; yansıma senin görsellerinle görünür
        for q in t { let v = DusmanVeri.dizi[q.rawValue]; if let (b, _) = v.bolun { s.insert(DusmanVeri.dizi[b.rawValue].gorsel) }; if v.saldirilar.contains(where: { $0.ozel == .cagir }) { s.insert(DusmanVeri.dizi[DusmanTur.korKafa.rawValue].gorsel) }; s.insert(v.gorsel); if v.boss { s.formUnion(v.saldirilar.compactMap(\.on).filter { $0 != "oyuncu" && SilahAd.allCases.map(\.on).contains($0) == false }); s.insert("sahne"); if [.bekci, .golge, .kral, .ayna, .tacsiz].contains(q) { s.insert("karanlik2") } } }
        return s
    }
}
