/// Çekirdeğin çıktısı. Uygulama SpriteKit'e, araç PNG'ye basar; ikisi de aynı listeyi görür.
/// Ekran koordinatı: sol üst (0,0), y aşağı, 445×250 birim.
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
let EKRAN_G = 445, EKRAN_Y = 250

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

/// Piksel yazı: harf adı "h<ton>_<unicode>". Genişlik tablosu görsel dizininden gelir.
enum Yazi {
    static var genislik: [UInt32: Int] = [:]
    static func en(_ s: String) -> Int { s.unicodeScalars.reduce(0) { $0 + ($1 == " " ? 4 : (genislik[$1.value] ?? 7) - 1) } }
    static func yaz(_ s: String, _ x: Int, _ y: Int, ton: Character = "a", orta: Bool = false, saydam: Int = 100, _ l: inout [Cizim]) {
        var x = orta ? x - en(s) / 2 : x
        for h in s.unicodeScalars {
            if h != " " { l.append(.gorsel("h\(ton)_\(h.value)", x, y, saydam: saydam)) }
            x += h == " " ? 4 : (genislik[h.value] ?? 7) - 1
        }
    }
}
