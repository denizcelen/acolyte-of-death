// Vuruş hissi tablosu (docs/DOVUS.md §8). Bütün his sayıları burada.
enum VurusSinif: Int, CaseIterable { case hafif, ucuncu, agir, karsilama, sonVurus }

struct HisSatir {
    var vuran, vurulan: Int      // duraksama (kare)
    var sarsinti: Int            // piksel
    var itme: Int                // piksel
    var parca: Int
    var kivilcim: String
    var titresim: Olay.Titresim
    var bas: Int                 // alt frekans gövdesinin şiddeti (0 = yok)
}

enum HisVeri {
    static let tablo: [VurusSinif: HisSatir] = [
        .hafif: HisSatir(vuran: 3, vurulan: 4, sarsinti: 1, itme: 4, parca: 4, kivilcim: "kiv_hafif", titresim: .hafif, bas: 0),
        .ucuncu: HisSatir(vuran: 6, vurulan: 8, sarsinti: 2, itme: 12, parca: 8, kivilcim: "kiv_orta", titresim: .orta, bas: 70),
        .agir: HisSatir(vuran: 9, vurulan: 12, sarsinti: 3, itme: 26, parca: 14, kivilcim: "kiv_agir", titresim: .guclu, bas: 100),
        .karsilama: HisSatir(vuran: 8, vurulan: 14, sarsinti: 2, itme: 10, parca: 6, kivilcim: "halka", titresim: .cinlama, bas: 60),
        .sonVurus: HisSatir(vuran: 14, vurulan: 20, sarsinti: 4, itme: 40, parca: 22, kivilcim: "kiv_son", titresim: .son, bas: 100),
    ]
    static let critVuran = 3, critVurulan = 4, critSarsinti = 1, critItmeYuzde = 130
    static let enCokSarsinti = 4, sarsintiKare = 8
    static let parlamaKare = 2
    static let sonDusmanYavas = 20, kilPayiYavas = 24, ruhIptalYavas = 6
    static let canErimeKare = 20
    static let enCokParca = 180
}

/// Oyuncunun seçtiği his: üç hazır ayar + ayrı kısma.
struct HisAyar: Equatable, Codable {
    enum Hazir: Int, Codable, CaseIterable { case keskin, agir, vahsi }
    var hazir = Hazir.agir
    var duraksama = 100     // yüzde, hazır ayarın üstüne
    var sarsinti = 100
    var titresim = 100
    var ses = 100, muzik = 75
    init() {}
    init(from d: Decoder) throws { let c = try d.container(keyedBy: CodingKeys.self); hazir = c.al(.hazir, .agir); duraksama = c.al(.duraksama, 100); sarsinti = c.al(.sarsinti, 100); titresim = c.al(.titresim, 100); ses = c.al(.ses, 100); muzik = c.al(.muzik, 75) }
    var duraksamaYuzde: Int { [70, 100, 130][hazir.rawValue] * duraksama / 100 }
    var sarsintiYuzde: Int { [70, 100, 145][hazir.rawValue] * sarsinti / 100 }
    static let adlar = ["KESKİN", "AĞIR", "VAHŞİ"]
    func dondur(_ k: Int) -> Int { duraksamaYuzde == 0 ? 0 : max(1, (k * duraksamaYuzde + 50) / 100) }
}

enum Zorluk: Int, Codable, CaseIterable {
    case sakin, cirak, usta
    static let adlar = ["SAKİN", "ÇIRAK", "USTA"]
    var karsilaPencere: Int { [18, 15, 11][rawValue] }     // dokunma payı içinde
    var hasarYuzde: Int { [65, 100, 115][rawValue] }
    var yakinJeton: Int { self == .usta ? 2 : 1 }
}
