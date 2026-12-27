import CJni
import FoundationEssentials

/// Android kabuğunun gördüğü yüz: App/OyunView.swift + App/Yonetici.swift'in karşılığı. Oyun kuralı içermez; çizim listesini hazır üçgenlere çevirir.
private struct Yer { let atlas: Int, x: Float, y: Float, g: Int, h: Int, px: Int, py: Int }
private final class Kabuk {
    let oyun: Oyun
    var yer: [String: Yer] = [:], atlasAd: [String] = [], atlasNo: [String: Int] = [:], sesAd: [String] = [], sesNo: [String: Int] = [:]
    var kol: KolDurum?, liste: [Cizim] = [], donanim = "", gereken: [Int] = [], metin: [Int32: UnsafeMutablePointer<CChar>] = [:]
    var denge = SesDengesi(), adimNo = 0, kirli = false
    // Olcu (App/OyunView.swift) ile aynı hesap: 250 satır görünür, dar ekranda genişlik belirler
    var birim: Float = 1, kayX = 0, kayY = 0
    init(_ g: String, _ surum: String, _ tohum: UInt64, _ klasor: String) {
        Depo.kok = URL(filePath: klasor, directoryHint: .isDirectory)
        for s in g.split(separator: "\n") {
            let q = s.split(separator: " "), v = q.dropFirst(2).compactMap { Int($0) }; guard q.count > 7, v.count >= 6 else { continue }
            let ad = String(q[0]), a = String(q[1])
            if atlasNo[a] == nil { atlasNo[a] = atlasAd.count; atlasAd.append(a) }
            yer[ad] = Yer(atlas: atlasNo[a]!, x: Float(v[0]), y: Float(v[1]), g: v[2], h: v[3], px: v[4], py: v[5])
            if ad.hasPrefix("ha_"), let h = UInt32(ad.dropFirst(3)) { Yazi.genislik[h] = v[2] }
        }
        oyun = Oyun(ayar: Depo.oku(), tohum: tohum); oyun.surum = surum
    }
    func kaydet(bekle: Bool) { let a = oyun.ayar; if bekle { Depo.sira.sync { Depo.yaz(a) } } else { Depo.sira.async { Depo.yaz(a) } } }
    func ses(_ s: String) -> Int { if let n = sesNo[s] { return n }; sesNo[s] = sesAd.count; sesAd.append(s); return sesAd.count - 1 }
}
nonisolated(unsafe) private var K: Kabuk!

/// tablet: bir çizim birimi yarım milimetreye yakınsa düğmeler ve parmak yolu küçülür (Duzen.swift). Kayıttan önce bilinmeli
@_cdecl("ac_baslat") func acBaslat(_ g: UnsafePointer<CChar>, _ s: UnsafePointer<CChar>, _ klasor: UnsafePointer<CChar>, _ tohum: Int64, _ tablet: Int32) { TABLET = tablet != 0; K = Kabuk(String(cString: g), String(cString: s), UInt64(bitPattern: tohum), String(cString: klasor)) }

/// cikti: birim (piksel), alan en, alan boy, kaydırma x, kaydırma y, görünen genişlik
@_cdecl("ac_olc") func acOlc(_ en: Int32, _ boy: Int32, _ kenar: Int32, _ c: UnsafeMutablePointer<Float>) {
    let b = min(Float(boy) / Float(EKRAN_Y), Float(en) / (Float(Yerlesim.tasarim) - 0.4)), g = Int((Float(en) / b - 0.05).rounded(.up)), h = Int((Float(boy) / b - 0.05).rounded(.up))
    EKRAN_G = min(Yerlesim.enCok, max(Yerlesim.tasarim, g)); KENAR = max(0, Int((Float(kenar) / b).rounded(.up)) - 8)
    K.birim = b; K.kayX = max(0, (g - EKRAN_G) / 2); K.kayY = max(0, (h - EKRAN_Y) / 2)
    c[0] = b; c[1] = Float(g); c[2] = Float(h); c[3] = Float(K.kayX); c[4] = Float(K.kayY); c[5] = Float(EKRAN_G)
}

/// Bir benzetim adımı (App/Yonetici.swift adim'in karşılığı). Olay başına 6 sayı: ses, çeşit, perde (yüzde), düzey (binde), yer, titreşim (0 yok). ses -1: ses yok, -2: sessizlik başlar.
/// Dönen: olay sayısı; +1000 paylaşma penceresi istendi, +2000 pano istendi
@_cdecl("ac_adim") func acAdim(_ o: UnsafeMutablePointer<Int32>, _ kap: Int32) -> Int32 {
    var n = 0; let q = K.oyun, olay = q.adim(kol: K.kol), ana = q.ayar.oyun.his.ses; K.adimNo += 1
    for e in olay where n + 6 <= Int(kap) {
        let sus = e.ses == "_sus"; if sus { K.denge.sustur(e.siddet) }
        o[n] = e.ses.isEmpty ? -1 : (sus ? -2 : Int32(K.ses(e.ses))); o[n + 1] = Int32(e.cesit); o[n + 2] = Int32(e.perde); o[n + 3] = Int32(SesDengesi.etki(e, ana: ana) * SesDengesi.toplam * 1000); o[n + 4] = Int32(e.x); o[n + 5] = Int32(e.titresim.rawValue); n += 6
    }
    if q.ayarDegisti, q.ekran != .duzen { q.ayarDegisti = false; K.kirli = true }
    if K.kirli, K.adimNo % 60 == 0 { K.kirli = false; K.kaydet(bekle: false) }
    let i = q.kabukIstek; q.kabukIstek = nil
    return Int32(n / 6) + (i == .kayitPaylas ? 1000 : (i == .panoOku ? 2000 : 0))
}
/// Adımdan sonra kabuğun bileceği sayılar: müzik düzeyi ×2, müzik hızı, ortam düzeyi, etkilerin genel düzeyi (sessizlikte kısık), titreşim yüzdesi, girdi koldan mı. Dönen: ortam döngüsü değiştiyse ses no, sustuysa -2, değişmediyse -1
@_cdecl("ac_ses") func acSes(_ c: UnsafeMutablePointer<Float>) -> Int32 {
    let q = K.oyun, h = q.ayar.oyun.his; _ = K.denge.susAdim()
    let y = K.denge.kare(muzik: h.muzik, etki: h.ses, parca: q.muzik, dovus: q.dovusSuruyor, ortam: q.ortam, kisik: q.muzikKisik), t = SesDengesi.toplam
    c[0] = K.denge.muzik[0] * t; c[1] = K.denge.muzik[1] * t; c[2] = K.denge.hiz; c[3] = K.denge.ortam * t; c[4] = K.denge.sus > 0 ? SesDengesi.susDuzey : 1; c[5] = Float(min(100, h.titresim)); c[6] = q.kolda ? 1 : 0
    guard y, let a = K.denge.ortamAd else { return -1 }; return a.isEmpty ? -2 : Int32(K.ses(a))
}
/// Kendine yollanacak mesaj (kayıt aktarma). Gösterge bir sonraki çağrıya dek geçerli
@_cdecl("ac_kayit_metni") func acKayitMetni() -> UnsafePointer<CChar> {
    let d = Depo.bayt(K.oyun.ayar) ?? Data(), u = Array(K.oyun.paylasMetni([UInt8](d)).utf8CString), p = UnsafeMutablePointer<CChar>.allocate(capacity: u.count)
    p.initialize(from: u, count: u.count); K.metin[-1]?.deallocate(); K.metin[-1] = p; return UnsafePointer(p)
}
/// Panodan ya da başka uygulamanın paylaşmasından gelen yazı; boşsa pano boş
@_cdecl("ac_kayit_geldi") func acKayitGeldi(_ s: UnsafePointer<CChar>) { K.oyun.kayitGeldi(String(cString: s)) { Depo.coz(Data($0)) } }

/// Köşe başına 9 sayı: x y · u v (atlas pikseli) · r g b saydamlık · kip. Kip: 0 görsel, 1 parlak, 2 siluet, 3 kutu; +4 ışık (altındakine eklenir).
/// Küme: atlas, ilk köşe, köşe sayısı. Kutu bulunduğu kümeye katılır, atlas değişince yeni küme açılır.
@_cdecl("ac_ciz") func acCiz(_ k: UnsafeMutablePointer<Float>, _ kap: Int32, _ m: UnsafeMutablePointer<Int32>, _ mKap: Int32) -> Int32 {
    var n = 0, kume = 0, son = -1
    let X = Float(K.kayX), Y = Float(K.kayY)
    for c in K.oyun.ciz() {
        var x0: Float, y0: Float, x1: Float, y1: Float, u0: Float = 0, v0: Float = 0, u1: Float = 0, v1: Float = 0, r: Float = 1, g: Float = 1, b: Float = 1, kip: Float = c.ekle ? 4 : 0, a = son
        func renk(_ q: UInt32, _ f: Float) { r = 1 - f + f * Float(q >> 16 & 255) / 255; g = 1 - f + f * Float(q >> 8 & 255) / 255; b = 1 - f + f * Float(q & 255) / 255 }
        if c.tur == .kutu {
            guard c.g > 0, c.h > 0 else { continue }
            x0 = Float(c.x); y0 = Float(c.y); x1 = x0 + Float(c.g); y1 = y0 + Float(c.h); renk(c.renk, 1); kip += 3; if a < 0 { a = 0 }
        } else {
            guard let q = K.yer[c.ad] else { continue }
            let o: Float = c.g > 0 && q.px > 0 ? Float(c.g) / Float(q.px) : 1, w = Float(q.g) * o      // yalnız dokunma düğmeleri ölçeklenir
            x0 = c.ters ? Float(c.x + q.px) - w : Float(c.x) - Float(q.px) * o; x1 = x0 + w; y0 = Float(c.y) - Float(q.py) * o; y1 = y0 + Float(q.h) * o
            u0 = q.x; u1 = q.x + Float(q.g); v0 = q.y; v1 = q.y + Float(q.h); if c.ters { swap(&u0, &u1) }
            if c.siluet { kip += 2; renk(c.ton, 1) } else { if c.parla { kip += 1 }; if c.tonGuc > 0 { renk(c.ton, Float(c.tonGuc) / 100) } }
            a = q.atlas
        }
        if n + 54 > Int(kap) { break }
        if a != son { if (kume + 1) * 3 > Int(mKap) { break }; m[kume * 3] = Int32(a); m[kume * 3 + 1] = Int32(n / 9); m[kume * 3 + 2] = 0; kume += 1; son = a }
        x0 += X; x1 += X; y0 += Y; y1 += Y; let s = Float(c.saydam) / 100
        for (x, y, u, v) in [(x0, y0, u0, v0), (x1, y0, u1, v0), (x0, y1, u0, v1), (x1, y0, u1, v0), (x1, y1, u1, v1), (x0, y1, u0, v1)] {
            k[n] = x; k[n + 1] = y; k[n + 2] = u; k[n + 3] = v; k[n + 4] = r; k[n + 5] = g; k[n + 6] = b; k[n + 7] = s; k[n + 8] = kip; n += 9
        }
        m[(kume - 1) * 3 + 2] += 6
    }
    return Int32(kume)
}

/// Bölüm ya da silah değişince gereken atlaslar; değişmediyse -1
@_cdecl("ac_atlaslar") func acAtlaslar(_ o: UnsafeMutablePointer<Int32>, _ kap: Int32) -> Int32 {
    let q = K.oyun, d = "\(q.w.sahne) \(q.tohum) \(q.kah.takili) \(q.w.o.silahlar)"; if d == K.donanim { return -1 }; K.donanim = d
    var n = 0; for a in q.atlaslar { if let i = K.atlasNo[a], n < Int(kap) { o[n] = Int32(i); n += 1 } }
    return Int32(n)
}
/// tur 0: atlas adı, 1: ses adı. Bellek bir kez ayrılır, uygulama boyunca durur.
@_cdecl("ac_ad") func acAd(_ tur: Int32, _ no: Int32) -> UnsafePointer<CChar> {
    let i = tur << 16 | no; if let p = K.metin[i] { return UnsafePointer(p) }
    let l = tur == 0 ? K.atlasAd : K.sesAd, s = Int(no) < l.count ? l[Int(no)] : "", u = Array(s.utf8CString), p = UnsafeMutablePointer<CChar>.allocate(capacity: u.count)
    p.initialize(from: u, count: u.count); K.metin[i] = p; return UnsafePointer(p)
}
/// tur 0 bastı, 1 sürdü, 2 kalktı; x y ekran pikseli
@_cdecl("ac_dokun") func acDokun(_ tur: Int32, _ id: Int32, _ x: Float, _ y: Float) {
    let a = Int((x / K.birim).rounded(.down)) - K.kayX, b = Int((y / K.birim).rounded(.down)) - K.kayY
    switch tur { case 0: K.oyun.basla(Int(id), a, b); case 1: K.oyun.sur(Int(id), a, b); default: K.oyun.bitir(Int(id)) }
}
/// tus: KolTus sırasıyla bit (a b x y lb rb lt rt l3 r3 menu harita)
@_cdecl("ac_kol") func acKol(_ bagli: Int32, _ x: Int32, _ y: Int32, _ yx: Int32, _ yy: Int32, _ tus: Int32) {
    if (bagli != 0) != (K.kol != nil) { K.oyun.kolBaglandi(bagli != 0, bildir: bagli == 0 || K.oyun.sayac > 120) }
    guard bagli != 0 else { K.kol = nil; return }
    var d = KolDurum(); d.x = Int(x); d.y = Int(y); d.yx = Int(yx); d.yy = Int(yy)
    for (i, t) in KolTus.allCases.enumerated() where tus >> Int32(i) & 1 != 0 { d.tus.insert(t) }
    K.kol = d
}
/// Açılış ekranının sol üstünde görünür: sürüm ve son ölçülen hız
@_cdecl("ac_surum") func acSurum(_ s: UnsafePointer<CChar>) { K.oyun.surum = String(cString: s) }
/// Uygulama arkaya gidiyor: oyun durur, kayıt diske yazılmadan dönmez
@_cdecl("ac_arka") func acArka() { K.oyun.arkaPlan(); K.kaydet(bekle: true); K.denge.basla() }
/// Android geri tuşu: menüde bir geri, oyunda duraklat. Açılışta 0: uygulama arkaya gider
@_cdecl("ac_geri") func acGeri() -> Int32 {
    let o = K.oyun; if o.yigin.count > 1 { o.geri(); return 1 }; if o.ekran == .oyun { o.duraklat(); return 1 }; return 0
}
