// Yarım kalan kuyu inişi. Dalga başında, dalga bitince ve güç seçiminden sonra yazılır; düşünce o an silinir: yarıda kapatmak ölümü geri almaz.
struct KuyuKayit: Codable, Equatable {
    var derinlik = 1, ilk = 1, lutuflar: [String] = [], secenek: [String] = []
    var secim = 0, buyuk = false, gecildi = false
    var bicilen = 0, kul = 0, sure = 0, yenile = 0, kusursuz = 0, eskiRekor = 0
    var can = 1, ruh = 0, iksir = 0, silahlar = [0], elde = 0
    var tohum = 0                        // aynı kat aynı dalgalarla sürer; 0: yeni kata geçiliyor
    init(_ w: Dunya, _ k: Kuyu, tohum t: UInt64) {
        // son seçim yapılmış, kat bitmişse sıradaki dalgadan sürer
        let insin = k.gecildi && k.secim == 0
        derinlik = k.derinlik + (insin ? 1 : 0); ilk = k.ilk; lutuflar = k.lutuflar.map(\.kod); secenek = k.secenek.map(\.kod); secim = k.secim; buyuk = k.buyuk; gecildi = k.gecildi && !insin
        bicilen = k.bicilen; kul = k.kul; sure = k.sure; yenile = k.yenile; kusursuz = k.kusursuz; eskiRekor = k.eskiRekor
        can = max(1, w.o.can); ruh = w.o.ruh; iksir = w.o.iksir; silahlar = w.o.silahlar.map(\.rawValue); elde = w.o.elde; tohum = insin ? 0 : Int(truncatingIfNeeded: t)
    }
    init(from d: Decoder) throws {
        let c = try d.container(keyedBy: CodingKeys.self); func s(_ k: CodingKeys, _ o: Int, _ a: Int, _ b: Int) -> Int { sinirla(c.al(k, o), a, b) }; let cok = 1_000_000_000
        derinlik = s(.derinlik, 1, 1, 999); ilk = s(.ilk, 1, 1, 999); lutuflar = c.al(.lutuflar, [String]()).filter { Lutuf(kod: $0) != nil }; secenek = c.al(.secenek, [String]()); if secenek.contains(where: { Lutuf(kod: $0) == nil || Lutuf.eski[$0] != nil }) { secenek = [] }; secim = s(.secim, 0, 0, 99); buyuk = c.al(.buyuk, false); gecildi = c.al(.gecildi, false) && secim > 0
        bicilen = s(.bicilen, 0, 0, cok); kul = s(.kul, 0, 0, cok); sure = s(.sure, 0, 0, cok); yenile = s(.yenile, 0, 0, 99); kusursuz = s(.kusursuz, 0, 0, cok); eskiRekor = s(.eskiRekor, 0, 0, 9999)
        can = s(.can, 1, 1, 9999); ruh = s(.ruh, 0, 0, OyuncuVeri.ruhEnCok); iksir = s(.iksir, 0, 0, 9); var g: [Int] = []; for x in c.al(.silahlar, [0]) where SilahAd(rawValue: x) != nil && !g.contains(x) { g.append(x) }
        silahlar = g.isEmpty ? [0] : Array(g.prefix(2)); elde = s(.elde, 0, 0, silahlar.count - 1); tohum = c.al(.tohum, 0)
    }
    var kuyu: Kuyu {
        var k = Kuyu(ilk: ilk, rekor: eskiRekor); k.derinlik = derinlik; k.lutuflar = lutuflar.compactMap(Lutuf.init(kod:)); k.secenek = secenek.compactMap(Lutuf.init(kod:)); k.secim = secim; k.buyuk = buyuk; k.gecildi = gecildi
        k.bicilen = bicilen; k.kul = kul; k.sure = sure; k.yenile = yenile; k.kusursuz = kusursuz; return k
    }
}
extension Lutuf {
    /// Kayıttaki adı: davranış kendi koduyla, ötekiler sıra numarasıyla (yeni gelen sona eklenir)
    var kod: String { switch self { case .yol(let e): return "yol:" + e.rawValue; case .tilsim(let t): return "tilsim:\(t.rawValue)"; case .oz(let o): return "oz:\(o.rawValue)"; case .silah(let s): return "silah:\(s.rawValue)"; case .sayi(let g): return "sayi:\(g.rawValue)" } }
    init?(kod: String) {
        let p = (Lutuf.eski[kod] ?? kod).split(separator: ":").map(String.init); guard p.count == 2 else { return nil }; let n = Int(p[1]) ?? -1
        switch p[0] {
        case "yol": guard let e = DavranisEtki(rawValue: p[1]), AgacVeri.davranis[e] != nil else { return nil }; self = .yol(e)
        case "tilsim": guard let t = TilsimAd(rawValue: n) else { return nil }; self = .tilsim(t)
        case "oz": guard let o = Oz(rawValue: n) else { return nil }; self = .oz(o)
        case "silah": guard let s = SilahAd(rawValue: n) else { return nil }; self = .silah(s)
        case "sayi": guard let g = Guc(rawValue: n) else { return nil }; self = .sayi(g)
        default: return nil
        }
    }
}
extension Oyun {
    /// Kuyunun durağı: iniş buradan sürdürülebilir
    func kuyuYaz() { w.kuyuDurak = false; guard deneme == nil, let k = w.kuyu, w.o.hal != .olu else { return }; ayar.kuyu = KuyuKayit(w, k, tohum: tohum); ayarDegisti = true }
    /// Dalganın ortasında çıkılınca durak aynı kalır, yalnız eksilenler işlenir: kapatıp açmak canı geri vermez
    func kuyuAra() {
        guard deneme == nil, var q = ayar.kuyu, let k = w.kuyu, w.o.hal != .olu else { return }
        if k.faz == .dovus { q.can = max(1, min(q.can, w.o.can)); q.ruh = min(q.ruh, w.o.ruh); q.iksir = min(q.iksir, w.o.iksir); q.sure = max(q.sure, k.sure) }
        if q != ayar.kuyu { ayar.kuyu = q; ayarDegisti = true }
    }
    func kuyuSil() { if deneme == nil, ayar.kuyu != nil { ayar.kuyu = nil; ayarDegisti = true } }
    func kuyuSurdur() { guard let q = ayar.kuyu else { return }; kuyuBasliktan = yigin.first == .baslik; cal("basla", .orta); karart { [self] in kuyuDunya(q.kuyu, nil, kayit: q) } }
}
