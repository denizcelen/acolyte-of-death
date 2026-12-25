/// Çekirdeğin çıktısı. Uygulama SpriteKit'e, araç PNG'ye basar; ikisi de aynı listeyi görür.
/// Ekran koordinatı: sol üst (0,0), y aşağı, EKRAN_G×250 birim.
struct Cizim {
    enum Tur { case gorsel, kutu }
    var tur: Tur
    var ad = ""
    var x: Int, y: Int
    var g = 0, h = 0          // yalnız kutu
    var ters = false          // yatay ayna
    var renk: UInt32 = 0      // kutuda RGB
    var parla = false         // vurulan tonu
    var saydam = 100          // yüzde
    var ekle = false          // ışık: altındakine eklenir
    var ton: UInt32 = 0xffffff, tonGuc = 0      // görselin rengini bu tonla çarpar (yüzde)
    var siluet = false       // yalnız biçimi, düz `ton` renginde (kenar ışığı)
    static func gorsel(_ ad: String, _ x: Int, _ y: Int, ters: Bool = false, parla: Bool = false, saydam: Int = 100) -> Cizim {
        Cizim(tur: .gorsel, ad: ad, x: x, y: y, ters: ters, parla: parla, saydam: saydam)
    }
    static func isik(_ ad: String, _ x: Int, _ y: Int, saydam: Int = 100, ton: UInt32 = 0xffffff) -> Cizim {
        var c = Cizim(tur: .gorsel, ad: ad, x: x, y: y, saydam: saydam); c.ekle = true; c.ton = ton; c.tonGuc = ton == 0xffffff ? 0 : 100; return c
    }
    func tonla(_ r: UInt32, _ g: Int) -> Cizim { var c = self; c.ton = r; c.tonGuc = g; return c }
    static func kutu(_ x: Int, _ y: Int, _ g: Int, _ h: Int, _ renk: UInt32, saydam: Int = 100) -> Cizim {
        Cizim(tur: .kutu, x: x, y: y, g: g, h: h, renk: renk, saydam: saydam)
    }
}
let EKRAN_Y = 250
/// Görünen genişlik: 16:9 telefonda 445, uzun ekranlarda 541–544. Uygulama açılırken yazar (App/OyunView); araçlar ve denetim GENIS ile dener.
nonisolated(unsafe) var EKRAN_G = 445
/// Çentik, ada ve yuvarlak köşe payı (birim): kenara yaslı göstergeler ve düğmeler bu kadar içeride durur
nonisolated(unsafe) var KENAR = 0
/// Göstergeler ve menüler 445 birimlik tasarımda yazılır, gerçek ekrana buradan taşınır. Dünya hep bütün genişliği doldurur.
enum Yerlesim {
    static let tasarim = 445, enCok = 560
    static var orta: Int { (EKRAN_G - tasarim) / 2 }
    static var sol: Int { min(KENAR, orta) }
    static var sag: Int { EKRAN_G - tasarim - min(KENAR, orta) }
    /// f'nin eklediklerini kaydırır
    static func kaydir(_ kay: Int, _ l: inout [Cizim], _ f: (inout [Cizim]) -> Void) { let n = l.count; f(&l); if kay != 0 { for i in n..<l.count { l[i].x += kay } } }
}

/// Ses ve titreşim olayı; o karede çalınır.
struct Olay: Equatable {
    enum Titresim: Int { case yok, hafif, orta, guclu, cift, cinlama, son }
    var ses = ""
    var cesit = 0          // ses dosyası çeşidi
    var perde = 100        // yüzde
    var siddet = 100       // yüzde
    var x = 0              // ekrandaki yeri (-100 sol, 100 sağ)
    var titresim = Titresim.yok
}

/// Piksel yazı: harf adı "h<ton>_<unicode>". Genişlik tablosu görsel dizininden gelir. Yazı takımında yalnız büyük harf vardır.
enum Yazi {
    static var genislik: [UInt32: Int] = [:]
    static let SATIR = 12
    static func en(_ s: String) -> Int { s.unicodeScalars.reduce(0) { $0 + ($1 == " " ? 4 : (genislik[$1.value] ?? 7) - 1) } }
    static func yaz(_ s: String, _ x: Int, _ y: Int, ton: Character = "a", orta: Bool = false, saydam: Int = 100, _ l: inout [Cizim]) {
        var x = orta ? x - en(s) / 2 : x
        for h in s.unicodeScalars {
            if h != " " { l.append(.gorsel("h\(ton)_\(h.value)", x, y, saydam: saydam)) }
            x += h == " " ? 4 : (genislik[h.value] ?? 7) - 1
        }
    }
    /// Türkçe büyük harf: i → İ, ı → I
    static func buyuk(_ s: String) -> String { var r = ""; for h in s { switch h { case "i": r += "İ"; case "ı": r += "I"; case "’": r += "'"; case "−": r += "-"; default: r += h.uppercased() } }; return r }
    /// Yazı ve düğme resmi karışık satırlar. {vur} gibi sözler o düğmenin resmine döner; ikon: söz → görsel adı
    enum Parca { case soz(String), resim(String, Int) }
    static func parcala(_ s: String, _ ikon: (String) -> (String, Int)?) -> [Parca] {
        s.split(separator: " ").map { k in if k.hasPrefix("{"), let b = k.firstIndex(of: "}"), let (ad, g) = ikon(String(k[k.index(after: k.startIndex)..<b])) { let son = k[k.index(after: b)...]; return son.isEmpty ? .resim(ad, g) : .resim(ad + "|" + son, g + en(String(son)) + 1) }; return .soz(String(k)) }
    }
    static func sar(_ s: String, _ genis: Int, _ ikon: (String) -> (String, Int)? = { _ in nil }) -> [[(Parca, Int)]] {
        var r: [[(Parca, Int)]] = [[]], x = 0
        for p in parcala(s, ikon) { let g: Int; switch p { case .soz(let t): g = en(t); case .resim(_, let e): g = e + 1 }; if x > 0 && x + g > genis { r.append([]); x = 0 }; r[r.count - 1].append((p, x)); x += g + 4 }
        return r
    }
    static func satirEn(_ s: [(Parca, Int)]) -> Int { guard let (p, x) = s.last else { return 0 }; switch p { case .soz(let t): return x + en(t); case .resim(_, let e): return x + e } }
    static func yazSatir(_ s: [(Parca, Int)], _ x: Int, _ y: Int, ton: Character = "a", orta: Bool = false, saydam: Int = 100, _ l: inout [Cizim]) {
        let b = orta ? x - satirEn(s) / 2 : x
        for (p, dx) in s {
            switch p {
            case .soz(let t): yaz(t, b + dx, y, ton: ton, saydam: saydam, &l)
            case .resim(let ad, let e):
                let q = ad.split(separator: "|"), ek = q.count > 1 ? String(q[1]) : "", isaret = q[0].hasPrefix("isaret_")
                l.append(.gorsel(String(q[0]), b + dx + (isaret ? 9 : 0), y + (isaret ? 7 : (q[0].hasPrefix("yet_") ? -4 : 1)), saydam: saydam)); if !ek.isEmpty { yaz(ek, b + dx + e - en(ek), y, ton: ton, saydam: saydam, &l) }
            }
        }
    }
}
