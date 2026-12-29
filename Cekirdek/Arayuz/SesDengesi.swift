/// Karışım dengesi ve müziğin akışı: iPhone ve Android kabuğu aynı sayıları kullanır, kabuk yalnız çalar.
struct SesDengesi {
    /// Kulakta öne çıkması gereken imzalar tam, ayrıntılar kısık. Burada olmayan 0,8
    static let duzey: [String: Float] = ["temas": 0.75, "temas_agir": 0.95, "bas": 1, "can": 1, "crit": 0.7, "son_vurus": 1, "savur": 0.55, "savur_orta": 0.6, "savur_agir": 0.7, "adim": 0.35, "adim_kar": 0.38, "adim_su": 0.36, "adim_tahta": 0.32, "adim_tas": 0.34, "kon": 0.5, "parilti": 0.5, "uyari_karsila": 0.75, "uyari_kac": 0.7, "uyari_zipla": 0.75, "uyari_boz": 0.75, "uyari_tut": 0.75, "boz_kir": 0.9, "tutuldu": 0.85, "tut_kop": 0.9, "cinlama": 0.45, "yer_vur": 0.8, "denge_kir": 0.9,
        "kul": 0.45, "tak": 0.45, "menu": 0.7, "geri": 0.7, "bos": 0.7, "kukre": 0.95, "boss_bitti": 1, "oldun": 0.95, "seviye": 0.85, "odul_buyuk": 0.85, "kan_patla": 0.7, "patlama": 0.85, "can_halka": 0.7, "simsek": 0.8, "yan": 0.55, "kana": 0.55, "don": 0.7, "cark": 0.6, "ayna_kir": 1, "tac": 0.95, "at_dus": 1, "arena_can": 0.95, "sis_ses": 1, "karanlik_ses": 1, "can_tempo": 0.75, "nal": 0.6, "kabarcik": 0.6, "ulu": 0.85, "koruk": 0.75, "kapan": 0.9, "ip_kop": 0.95, "selam": 0.8, "sancak": 0.9, "adak": 0.8, "tasma": 0.8, "yangin": 0.9, "hayalet_kalk": 0.7, "saf": 0.75, "sancak_dus": 0.85, "karga": 0.75, "sus": 0.9]
    /// Eldeki tek parça bölgeye göre başka hızda (perdede) çalar; boss'ta iki katman birden açılır
    static let bolgeHiz: [String: Float] = ["giris": 0.8409, "siginak": 0.9439, "mezarlik": 1, "mahzen": 0.8909, "ocak": 1.0595, "avlu": 0.9439, "manastir": 0.8409, "ucurum": 1.1225, "saray": 0.8909, "boss1": 1.1225, "boss2": 1.0595]
    static let toplam: Float = 0.8, susDuzey: Float = 0.12      // bütün karışım · son vuruştan önceki sessizlikte etkiler
    private(set) var muzik: [Float] = [0, 0], hiz: Float = 1, ortam: Float = 0, ortamAd: String? = nil, sus = 0
    static func etki(_ o: Olay, ana: Int) -> Float { min(1, (duzey[o.ses] ?? 0.8) * Float(o.siddet) / 100 * Float(ana) / 100) }
    mutating func sustur(_ kare: Int) { sus = kare }
    /// Sessizlik bu adımda bitti mi
    mutating func susAdim() -> Bool { if sus > 0 { sus -= 1; return sus == 0 }; return false }
    /// Ses yeniden açıldı: ortam döngüsü baştan kurulur
    mutating func basla() { ortamAd = nil }
    /// Her benzetim adımında: kısma, müzik katmanları (dövüş ~0,5 sn'de açılır, ~2 sn'de çekilir), bölge değişince yumuşak geçiş. true: ortam döngüsü değişti (ortamAd)
    mutating func kare(muzik yuzde: Int, etki: Int, parca: (String, String?), dovus: Bool, ortam yer: String?, kisik: Bool) -> Bool {
        let bolge = String(parca.0.split(separator: "_")[0]), h = Self.bolgeHiz[bolge] ?? 1, degisiyor = abs(hiz - h) > 0.001
        let kis: Float = (kisik ? 0.4 : 1) * (sus > 0 ? 0.15 : 1), ana = Float(yuzde) / 100 * kis
        for i in 0..<2 {
            let hedef: Float = degisiyor ? 0 : (i == 0 ? ana * 0.5 : (dovus && parca.1 != nil || bolge.hasPrefix("boss") ? ana * 0.55 : 0)), fark = hedef - muzik[i]
            muzik[i] += fark * (sus > 0 ? 0.5 : (degisiyor ? 0.12 : (fark > 0 ? 0.09 : 0.025)))
        }
        if degisiyor, muzik.allSatisfy({ $0 < 0.02 }) { hiz = h }
        // ortam: rüzgâr, damla, kor çıtırtısı… bölgenin kendi döngüsü
        let ad = yer ?? "", hedef: Float = ortamAd == ad && !ad.isEmpty ? Float(etki) / 100 * 0.55 * kis : 0
        ortam += (hedef - ortam) * 0.05; if ortamAd != ad, ortam < 0.02 { ortamAd = ad; return true }
        return false
    }
}
extension Oyun {
    /// Müziğin kısıldığı yerler: menüler
    var muzikKisik: Bool { ![.oyun, .baslik, .son, .lutuf, .kuyuSon].contains(ekran) }
}
