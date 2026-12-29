// İlk kez oynayanlar için ipuçları: gerektiği anda çıkar, oyuncu yapınca söner ve bir daha gelmez. Yürüme dışındaki temel hareketleri ilk bölümün tabelaları öğretir (Haritalar).
struct IpucuSatir { let kod: String, metin: String; var dugme: DugmeAd? = nil      // dugme: ipucu görünürken ekranda parlayan düğme
    let gerek: (Oyun) -> Bool, oldu: (Oyun) -> Bool }
enum IpucuVeri {
    /// Bir gösterimin süresi, yapılmazsa en çok kaç kez çıkacağı, iki ipucunun arası (kare)
    static let sure = 420, enCok = 2, ara = 260, bitti = 99
    static let hepsi: [IpucuSatir] = temel + zip(SilahAd.allCases, kural).map { s, m in .init(kod: "kural_\(s)", metin: m, gerek: { $0.w.o.silah == s && $0.kah.oldurme > 3 && $0.w.arena == nil && $0.w.yakindaki(220) { _ in true } }, oldu: { _ in false }) }
    /// Her silahın kuralı, o silah ele ilk alındığında bir iki kez hatırlatılır (SilahAd sırası)
    static let kural = ["PARLARKEN {vur}: İZ. {agir} HEPSİNİ BİÇER", "ARKADAN {vur}: DİKİŞ. {degis} SÖKER", "{agir} BASILI TUT, TIK DUYUNCA BIRAK", "UCUYLA {vur}: HER DEĞİŞTE HIZLAN", "BAĞLIYKEN YÖN + {vur}: SAVUR", "TAM GERİLEN {agir}: SAPLI OKLAR PATLAR", "{karsila}: YUMRUK ISINIR, ZİNCİR BİTMEZ", "ÇİZGİLER BULUŞUNCA {vur}: DALGA YAYAR", "{karsila} BASILI: HASARI SAKLA, SONRA SAL", "{vur}: HAYALET VURUR. {agir}: ARKASINA GEÇER", "{agir} BASILI TUT, TAM SICAKTA BIRAK"]
    private static let temel: [IpucuSatir] = [
        .init(kod: "yuru", metin: "EKRANIN SOL YARISINA BAS, KAYDIR: YÜRÜ", gerek: { !$0.kolda && $0.w.kare > 130 && $0.yuruKare < 20 }, oldu: { $0.yuruKare > 40 }),
        .init(kod: "iksir", metin: "{iksir}: CANINI DOLDURUR, SUNAKTA YENİLENİR", dugme: .iksir, gerek: { let o = $0.w.o; return o.can > 0 && o.can * 100 <= $0.w.nit.can * 45 && o.iksir > 0 && o.hal != .olu }, oldu: { $0.w.o.hal == .iksir }),
        .init(kod: "tut", metin: "{i_tut} YAKALAR: {degis} BAĞI KOPARIR", dugme: .degis, gerek: { O in O.w.o.silahlar.count > 1 && (O.w.o.hal == .tutulu || O.w.yakindaki(200) { $0.hal == .saldiri && $0.kare < $0.s.hazirlik && $0.s.isaret == .tut }) }, oldu: { $0.w.olcum.kurtulma > 0 }),
        .init(kod: "boz", metin: "{i_boz} DOLMADAN VUR: HAZIRLIĞI KIR", dugme: .saldir, gerek: { O in O.w.yakindaki(200) { $0.hal == .saldiri && $0.kare < $0.s.hazirlik && $0.s.isaret == .boz } }, oldu: { $0.w.olcum.bozma > 0 }),
        .init(kod: "isaret", metin: "{i_karsila} GÖRÜNCE {karsila} · {i_kac} GÖRÜNCE {kac}", dugme: .karsila, gerek: { O in O.w.yakindaki(130) { $0.hal == .saldiri && $0.kare < $0.s.hazirlik && $0.s.isaret != .boz && $0.s.isaret != .tut } }, oldu: { $0.w.olcum.karsilama > 0 }),
        .init(kod: "infaz", metin: "SERSEMLEYENE {vur}: İNFAZ", dugme: .saldir, gerek: { $0.w.infazAdayi() != nil }, oldu: { $0.w.olcum.infaz > 0 }),
        .init(kod: "kalkan", metin: "{agir} BASILI TUT: AĞIR VURUŞ KALKANI AÇAR", dugme: .saldir, gerek: { O in O.w.yakindaki(110) { $0.v.onuKapali && $0.kalkan == 0 } }, oldu: { $0.w.d.contains { $0.v.onuKapali && $0.kalkan > 0 } }),
        .init(kod: "hasat", metin: "{ruh}: RUHUN DOLU, HASAT ET", dugme: .ruh, gerek: { O in O.w.o.ruh >= 500 && O.w.yakindaki(150) { _ in true } }, oldu: { $0.w.o.hal == .hareket && $0.w.o.ad == .hasat }),
        .init(kod: "yetenek", metin: "{yetenek}: SİLAHININ GÜCÜ, RUH HARCAR", dugme: .yetenek, gerek: { O in O.w.o.ruh >= SilahVeri.tablo[O.w.o.silah.rawValue][HareketAd.yet1.rawValue].bedel && O.w.yakindaki(200) { _ in true } }, oldu: { $0.w.o.hal == .hareket && $0.w.o.ad.yetenek }),
        .init(kod: "adak", metin: "BOŞTAYKEN {ruh}: CAN VER, BİR RUH AL", dugme: .ruh, gerek: { O in O.w.adakVar && O.w.o.ruh < 200 && O.w.adakOlur && O.w.yakindaki(220) { _ in true } }, oldu: { $0.w.o.adakBekle > 0 }),
        .init(kod: "yanki", metin: "DÖVÜŞÜRKEN {degis}: +3 SİLAH SON KEZ VURUR", dugme: .degis, gerek: { O in O.w.o.silahlar.count > 1 && O.w.hal(O.w.o.silah).yanki && O.w.yakindaki(90) { _ in true } }, oldu: { !$0.w.yankilar.isEmpty }),
        .init(kod: "in", metin: "ÇUBUK AŞAĞI + {zipla}: PLATFORMDAN İN", dugme: .zipla, gerek: { $0.asagiKare > 24 }, oldu: { $0.w.o.gecZemin > 0 }),
        .init(kod: "kul", metin: "KÜLÜN YETİYOR: SUNAKTA SEVİYE ATLA", gerek: { O in O.w.kuyu == nil && O.w.arena == nil && O.kah.kul >= Kahraman.bedel(O.kah.seviye) && !O.w.yakindaki(240) { _ in true } }, oldu: { $0.kah.seviye > 1 }),
    ]
}
extension Dunya {
    /// Oyuncunun bu kadar piksel yakınında, uyanık ve koşula uyan bir düşman var mı
    func yakindaki(_ uz: Int, _ f: (Dusman) -> Bool) -> Bool { d.contains { $0.canli && !$0.uyku && !$0.gorunmez && $0.tur != .kukla && abs($0.x - o.x) < px(uz) && abs($0.y - o.y) < px(80) && f($0) } }
}
