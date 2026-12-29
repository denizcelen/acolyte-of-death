// Ruh yolunun üç biçimi (Dovus/RuhYolu.swift) ve kuyudaki kümelerin sayıları.
enum RuhVeri {
    // adak: can verip Ruh al, eşikte yaşa
    static let adakCan = 10, adakBekle = 22                 // canın yüzdesi · iki adak arası (kare)
    static let kanBedel = 8                                 // yetenekte eksik her Ruh gözü için canın yüzdesi
    static let esikHasar = 20, esikCan = 5                  // canı yarının altındayken: hasar yüzdesi, biçtiğinden gelen can
    static let borcSure = 360, borcGeri = 3                 // borcun ömrü (kare), her değen vuruşta dönen can
    // çağıran: Ruh'u hayalete çevir
    static let enCok = 3, safEnCok = 5, omur = 600          // aynı anda hayalet · ÖLÜLER SAFI ile · ömür (kare)
    static let hayHasar = 5, hayDenge = 7, safHasar = 4, hayAra = 84, hayHiz = 7, hayUzak = 230      // vuruş · iki vuruş arası (kare) · hız (piksel) · hedef uzağı
    static let vedaHasar = 24, vedaDenge = 30, vedaYar = 60
    // biriktiren: harcama, taş gibi ol
    static let kabuk = 6, kabukEnCok = 60                   // dolu göz başına yumuşama (yüzde)
    static let sarsEsik = 400, sarsRuh = 25                 // sendelememek için gereken Ruh · her seferinde giden
    static let tasma = 100, tasmaHasar = 14, tasmaDenge = 24, tasmaYar = 86      // dalga için birikmesi gereken fazla Ruh
    static let yangin = 1080, yanginEk = 100                // Hasat'ın iki katına çıkması için tutulan süre (kare), ek yüzde
}
enum KumeVeri {
    /// Kümede ikinci güçten başlayarak her yenisi, kümenin bütün güçlerini bu kadar büyütür (yüzde)
    static let artis = 35
    /// Seçenekler, başlanmış bir kümeden bu olasılıkla gelir (yüzde)
    static let cekim = 55
    static let tilsim: [TilsimAd: Kume] = [.catlakCan: .karsilama, .kulKesesi: .biriktiren, .kanTasi: .cagiran, .tuy: .hava, .pasliHalka: .siper, .korTanesi: .oz, .ayKirigi: .sirt, .oluGoz: .adak, .ruzgarDugumu: .kacis, .agirZincir: .agir, .sisSisesi: .siper, .aclik: .adak, .yankiTasi: .biriktiren, .kemikZar: .cagiran, .buzKalp: .kacis, .ilkKan: .sirt, .golgePelerin: .kacis, .olumYemini: .adak, .yalanDisi: .adak, .sessizYemin: .biriktiren]
    static let guc: [Lutuf.Guc: Kume] = [.agiz: .agir, .kemik: .siper, .ruh: .biriktiren, .goz: .sirt, .ayak: .kacis, .ayin: .adak, .tokat: .karsilama]
    /// Kuyuya inerken: ağacında o sütundan düğümü ya da takılı tılsımı olan küme bir önde başlar
    static func basla(_ k: Kahraman) -> [Int] {
        var s = [Int](repeating: 0, count: Kume.allCases.count)
        for q in k.agac { if let d = AgacVeri.bul(q) { s[d.kume.rawValue] = 1 } }
        for t in k.takiliTilsim { if let t = TilsimAd(rawValue: t), let q = tilsim[t] { s[q.rawValue] = 1 } }
        return s
    }
}
extension Lutuf {
    var kume: Kume? { switch self { case .yol(let e): return AgacVeri.davranis[e]!.kume; case .tilsim(let t): return KumeVeri.tilsim[t]; case .oz: return .oz; case .sayi(let g): return KumeVeri.guc[g]; case .silah: return nil } }
}
extension Nitelikler {
    /// Kümenin büyüttüğü sayı; yolculukta hep taban
    func buyut(_ v: Int, _ k: Kume) -> Int { v * kume[k.rawValue] / 100 }
    func buyut(_ v: Int, _ e: DavranisEtki) -> Int { buyut(v, AgacVeri.davranis[e]!.kume) }
    /// Kümeye bir güç daha geldi: hepsi büyür, küme kendi sayısını da artırır
    mutating func kumeBuyu(_ k: Kume) {
        kume[k.rawValue] += KumeVeri.artis
        switch k {
        case .karsilama: karsilik += 20
        case .siper: can += 10; siperKesme = min(92, siperKesme + 4)
        case .agir: agir += 12
        case .kacis: kacinDolum = kacinDolum * 85 / 100
        case .hava: hava += 15
        case .sirt: arka += 15
        case .adak: hasar += 6
        case .cagiran, .biriktiren: ruh += 12
        case .oz: durumSure += 30
        }
    }
}
