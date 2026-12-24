// Bölge taslağı: oda sırası, zemin ve dalgalar (docs/BOLUMLER.md). Oyuna aşama 2'de bağlanır; kurallarını test/main.swift denetler.
enum OdaTuru: String { case hareket, dovus, odul, nefes, kamp, araBoss, boss }
enum Tehdit: String, CaseIterable { case ayaklanan, kalkanli, okcu, tazi, kazmaci, agitci
    /// Oda bütçesindeki tehdit puanı (docs/DUSMANLAR.md)
    var puan: Int { switch self { case .ayaklanan, .tazi: return 1; case .kalkanli, .okcu: return 2; case .agitci: return 3; case .kazmaci: return 4 } }
}
/// Zemin parçası, piksel. Yükseklik zeminden ölçülür: zıplama en çok ~70, kaldırma için üstünde ≥90 boşluk gerekir.
enum ZeminParca { case sahanlik(x: Int, en: Int, y: Int), ucurum(x: Int, en: Int), sutun(x: Int), fener(x: Int), hac(x: Int) }
struct OdaTaslak {
    struct Yer { let tur: Tehdit, x: Int, y: Int; init(_ t: Tehdit, _ x: Int, _ y: Int = 0) { tur = t; self.x = x; self.y = y } }
    let no: Int, tur: OdaTuru, ad: String, en: Int, zemin: [ZeminParca], dalgalar: [[Yer]], butce: Int, not: String
    var puan: Int { dalgalar.joined().reduce(0) { $0 + $1.tur.puan } }
}
enum BolgeVeri {
    static let zipla = 70
    static let mezarlik: [OdaTaslak] = [
        .init(no: 1, tur: .hareket, ad: "AÇIK MEZAR", en: 900, zemin: [.hac(x: 180), .hac(x: 230), .sahanlik(x: 380, en: 90, y: 40), .ucurum(x: 520, en: 60), .hac(x: 660), .hac(x: 700), .hac(x: 740)], dalgalar: [], butce: 0, not: "Kırılan haçlar vuruşu ilk 10 saniyede tattırır; çukur zıplamayı, alçak kemer kaçınmayı öğretir."),
        .init(no: 2, tur: .dovus, ad: "İLK HASAT", en: 640, zemin: [.hac(x: 120)], dalgalar: [[.init(.ayaklanan, 430)], [.init(.ayaklanan, 500), .init(.ayaklanan, 90)]], butce: 3, not: "Kombo serbest; arkadan gelen görünerek doğar."),
        .init(no: 3, tur: .dovus, ad: "KAPALI TABUT", en: 560, zemin: [], dalgalar: [[.init(.kalkanli, 400)]], butce: 2, not: "Karşılama dersi: yavaş, tekrar eden itme."),
        .init(no: 4, tur: .kamp, ad: "KAMP", en: 700, zemin: [], dalgalar: [], butce: 0, not: "His odası, yeniden dağıtma; demirci kapalı."),
        .init(no: 5, tur: .dovus, ad: "İKİ YANLI", en: 660, zemin: [.fener(x: 330)], dalgalar: [[.init(.kalkanli, 440), .init(.ayaklanan, 90)], [.init(.ayaklanan, 560)]], butce: 4, not: "Kalkanlının arkası, Ayaklanan'ın hattı."),
        .init(no: 6, tur: .dovus, ad: "KULE DİBİ", en: 640, zemin: [.sahanlik(x: 480, en: 90, y: 52), .sutun(x: 470)], dalgalar: [[.init(.okcu, 530, 52)], [.init(.okcu, 70)]], butce: 4, not: "Sütun ağır vuruşla yıkılır, sahanlık çöker, okçu yere iner."),
        .init(no: 7, tur: .odul, ad: "GİZLİ MAHZEN", en: 460, zemin: [.hac(x: 200)], dalgalar: [], butce: 0, not: "Çift Hançer; silah değiştirme denemesi kukla üzerinde."),
        .init(no: 8, tur: .dovus, ad: "TAZI YOLU", en: 720, zemin: [], dalgalar: [[.init(.tazi, 520), .init(.tazi, 570)], [.init(.tazi, 80), .init(.tazi, 620)]], butce: 4, not: "Hız sınavı; ikinci çift iki yandan."),
        .init(no: 9, tur: .dovus, ad: "TÖREN ALANI", en: 700, zemin: [.fener(x: 350)], dalgalar: [[.init(.kalkanli, 440), .init(.okcu, 620)], [.init(.ayaklanan, 90)]], butce: 5, not: "İki soru birden: önce kim, nereden."),
        .init(no: 10, tur: .araBoss, ad: "MEZAR BEKÇİSİ", en: 620, zemin: [], dalgalar: [], butce: 0, not: "Demirci açılır, kampa kestirme: nefes yerine geçer."),
        .init(no: 11, tur: .dovus, ad: "AÇIK ÇUKUR", en: 640, zemin: [.ucurum(x: 0, en: 40), .ucurum(x: 600, en: 40)], dalgalar: [[.init(.kazmaci, 430)]], butce: 4, not: "İtince düşer; sen de düşersin."),
        .init(no: 12, tur: .dovus, ad: "AĞIT", en: 760, zemin: [.sahanlik(x: 590, en: 90, y: 52)], dalgalar: [[.init(.agitci, 560, 60), .init(.ayaklanan, 420), .init(.ayaklanan, 480)], [.init(.okcu, 640, 52), .init(.ayaklanan, 90)]], butce: 8, not: "Kalabalığın arkasındaki hedefe ulaş."),
        .init(no: 13, tur: .nefes, ad: "KAPI ÖNÜ", en: 480, zemin: [], dalgalar: [], butce: 0, not: "Mızrak, iksir dolumu, kayıt."),
        .init(no: 14, tur: .boss, ad: "ÖLMEYEN KONT", en: 620, zemin: [], dalgalar: [], butce: 0, not: "3 evre."),
    ]
}
