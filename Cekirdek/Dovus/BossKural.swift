// Boss'ların tek fikirleri: her boss'un kuralı burada işler, saldırıları Veri/BossVeri.swift'te, sayıları Veri/BossKuralVeri.swift'te.
// Sahne kendiliğinden kurulur ve kalkar: bölüm arenası, Dipsiz Kuyu ve test odası aynı yoldan geçer.
/// Boss'un kendi hâli
struct BossHal {
    var hx = 0, gor = true, arama = 0, duydu = 0      // Bekçi: seni son gördüğü yer, görüyor mu, göremediği süre, sesini duyduğu süre
    var ard = 0                                        // bu saldırıda karşılanan vuruş
    var borc = 0                                       // Kont: senden çaldığı can
    var vurdu = false, miras = false                   // Örs Kardeşler: bu vuruş kardeşine değdi, kardeşinin silahını aldı
    var taraf = 0                                      // Kont ve Atlı: çıkacağı ya da koşacağı yan
    var tempo = 0                                      // Zangoç: vuruşun yaşı
    var yalan = 0                                      // Gölge: gövdesinin oynadığı saldırı
    var surus = 0                                      // Atlı: karşılanan sürüş
    var silah = SilahAd.tirpan, silahKare = 0, okunan = -1, okuKare = 0, yeni = 0, karsilik = 0, karsilikAra = 0      // Eski Çırak: elindeki silah, okuduğu alışkanlık
    var ani = -1, ara = 0, sak = false, soruda = false, yanlis = false, bozdu = false                // Ayna: süren anı ve sorunun sonucu
    var kilit = false, kukredi = false                 // Kral: canı eşikte, tacı koparılana dek inmez
}
/// Dövüş sürerken var olan platform: ayağın altına girer, düşmanı taşımaz
struct CanliZemin { enum Tur { case el, basamak, buz, raf, zipkin }
    var x0, x1, y: Int, tur: Tur, omur = -1           // eksi: dövüş bitene dek
}
struct Asili { var x: Int, y: Int, bekle = 0, salla = 0, yol = -1, tempoda = false }      // Zangoç'un çanı; yol: ses dalgasının boss'a kalan karesi
struct Baca { var x: Int, kare = -1, kapali = 0 }
struct Kabarcik { var x: Int, y: Int, kare = 0 }
struct BossSahne {
    var tur: DusmanTur, zem: Int, sol: Int, sag: Int   // zemin (1/256), arena sınırı (piksel)
    var sure = 0, asama = 0, ilkOldu = false, bitti = 0
    var yazi = "", yaziKare = 0
    var karanlik = 0
    var sira = 0, siraKare = 0, ikiz = false                         // Örs Kardeşler: son saldıran ve üstünden geçen süre
    var su = 0, nefes = BossKuralVeri.nefes, bogul = 0, kabarciklar: [Kabarcik] = []
    var canlar: [Asili] = []
    var bacalar: [Baca] = [], bacaSay = 0, yangin = 0, kalp = 0
    var kay = 0, kayHiz = 0                            // Atlı: akan ekranın yolu ve hızı
    var oyun: [Int] = []                               // Eski Çırak: senin son hareketlerin (BossKuralVeri.okuAd)
    var anilar: [Int] = [], cevap = [Int](repeating: 0, count: BossVeri.anilar.count), sonuc = 0, sonucIyi = false
    var hasat = 0, tacKare = 0, tacSay = 0
}

extension Dunya {
    var suda: Bool { (bs?.su ?? 0) > px(100) }
    /// Yeni Yolculuk +: her boss bir hareket daha bilir. Kuyuda derin dalgalarda, test odasında anahtarla
    var ileri: Bool { if let t = test { return t.ileri }; if let k = kuyu { return k.derinlik > BossKuralVeri.ileriKuyu }; return kah.tur > 0 }
    var aniSay: Int { BossVeri.anilar.count - (ileri ? 0 : 1) }
    /// Işığı söndüren evre: Gölge'nin sonu, Taçsız'ın üçüncü mührü
    func karanlikta(_ q: Dusman) -> Bool { q.tur == .golge && q.evre >= 3 || q.tur == .tacsiz && q.evre == 3 }
    /// Dövüşün ilk 15 saniyesi: vuruşlar az acıtır, ilk saldırı kuralı öğretir
    var ogretiyor: Bool { guard let b = bs else { return false }; return b.bitti == 0 && b.sure < BossKuralVeri.ogretme && b.asama <= 1 }
    var bossGuc: Int { bs.map { DusmanVeri.dizi[$0.tur.rawValue].guc * dengeDene.guc / 100 } ?? 100 }
    func bossYaz(_ s: String) { bs?.yazi = s; bs?.yaziKare = BossKuralVeri.yaziSure }

    // MARK: sahne
    func bossSahneAdim() {
        if !zeminler.isEmpty { for i in zeminler.indices where zeminler[i].omur > 0 { zeminler[i].omur -= 1 }; zeminler.removeAll { $0.omur == 0 } }
        let ana = d.indices.first { d[$0].v.boss && !d[$0].uyku && d[$0].canli }
        if kuyu == nil { karartma += sinirla((bs.map { $0.bitti > 0 ? 0 : $0.karanlik } ?? 0) - karartma, -1, 1) }
        guard let i = ana else {
            guard bs != nil else { return }      // dövüş bitti: su çekilir, akış durur, platformlar kalkar
            if bs!.bitti == 0 { zeminler = []; bs!.canlar = []; bs!.bacalar = []; bs!.yaziKare = 0; bs!.kabarciklar = []; bs!.yangin = 0 }
            bs!.bitti += 1; bs!.su = max(0, bs!.su - px(3)); bs!.kayHiz = bs!.kayHiz * 94 / 100; bs!.kay += bs!.kayHiz; if bs!.tacKare > 0 { bs!.tacKare -= 1 }
            if bs!.bitti > 160, bs!.su == 0, bs!.tur != .atli { bs = nil }      // akan arka plan durduğu yerde kalır
            return
        }
        if bs == nil || bs!.bitti > 0 { sahneKur(i) }
        if d[i].hal != .kukre || bs!.sure > 0 { bs!.sure += 1 }
        if bs!.yaziKare > 0, d[i].hal != .kukre || bs!.sure > 0 { bs!.yaziKare -= 1 }
        if bs!.siraKare < 999 { bs!.siraKare += 1 }
        for k in [\BossSahne.kalp, \.sonuc, \.hasat, \.tacKare] where bs![keyPath: k] > 0 { bs![keyPath: k] -= 1 }
        let a = asama(i); if a != bs!.asama { bs!.asama = a; asamaBasla(i, a) }
        switch bs!.tur {
        case .orsAbi, .orsKardes: mirasDene()
        case .ana: ocakAdim(i)
        case .zangoc: canAdim(i)
        case .basrahip, .tacsiz: suAdim(i)
        case .atli: bs!.kayHiz += (BossKuralVeri.akis[min(2, d[i].evre - 1)] - bs!.kayHiz) / 24; bs!.kay += bs!.kayHiz
        default: break
        }
    }
    /// Kuralın hangi satırı geçerli: çoğunda evre, ikizlerde kimin kaldığı
    func asama(_ i: Int) -> Int {
        guard d[i].tur == .orsAbi || d[i].tur == .orsKardes else { return min(BossKuralVeri.ogret(d[i].tur).evre.count, d[i].evre) }
        return d[i].bh.miras ? 3 : (d.contains { $0.v.boss && $0.evre > 1 } || bs!.sure > BossKuralVeri.ogretme ? 2 : 1)
    }
    func sahneKur(_ i: Int) {
        let t = d[i].tur, z = harita == nil ? 0 : zeminAl(d[i].x, d[i].y + px(4), px(6), canli: false)
        var b = BossSahne(tur: t, zem: z, sol: solSinir, sag: sagSinir); let en = b.sag - b.sol; zeminler = []
        func yer(_ yuzde: Int) -> Int { b.sol + en * yuzde / 100 }
        switch t {
        case .basrahip: basamakKur(b)
        case .zangoc: b.canlar = BossKuralVeri.canYer.map { Asili(x: px(yer($0)), y: z + px(BossKuralVeri.canYuksek)) }
        case .orsAbi: b.ikiz = d[i].evre > 2      // test odası üçüncü evreden açtı: miras hemen gelir
        case .ayna:
            b.anilar = [0] + anisira(); let hazir = [0, 2, 5][min(2, d[i].evre - 1)]      // test odası sonraki evreden açtıysa ilk anılar cevaplanmış gelir
            for n in b.anilar.prefix(hazir) { b.cevap[n] = BossKuralVeri.aniCevap }; b.anilar.removeFirst(hazir)
        default: break
        }
        for j in d.indices where d[j].v.boss { d[j].bh.hx = o.x; d[j].bh.silah = o.silahlar[0]; d[j].bh.sak = d[j].tur == .ayna }
        bs = b
    }
    /// Suyun üstünde kalan üç basamak
    private func basamakKur(_ b: BossSahne) { for y in BossKuralVeri.basamak { let g = BossKuralVeri.basamakGenis, x = b.sol + (b.sag - b.sol) * y / 100; zeminler.append(CanliZemin(x0: px(x - g), x1: px(x + g), y: b.zem + px(BossKuralVeri.basamakY), tur: .basamak)) } }
    private func anisira() -> [Int] { var a = Array(1..<aniSay); for i in stride(from: a.count - 1, to: 0, by: -1) { a.swapAt(i, rast.arasi(0, i)) }; return a }
    /// Yeni kural başladı: tek satır yazı ve sahnenin değişen yanı
    private func asamaBasla(_ i: Int, _ a: Int) {
        let o = BossKuralVeri.ogret(d[i].tur); bossYaz(o.evre[min(a, o.evre.count) - 1])
        switch d[i].tur {
        case .bekci: bs!.karanlik = a == 1 ? 0 : BossKuralVeri.bekciKaranlik; if a == 3 { parcaSac(d[i].x, d[i].y + px(76), 18, .kor, 0, guc: 3, yukari: 3); ses("fener_kir", perde: 70, x: d[i].x) }
        case .golge, .tacsiz:
            bs!.karanlik = karanlikta(d[i]) ? KuyuVeri.karanlik : 0; if a == 3 { ses("mum_son"); titre(.guclu) }
            guard d[i].tur == .tacsiz else { break }
            if a > 1 { ses("tac"); sayiEkle(0, d[i].x, d[i].y + px(108), crit: true, "MÜHÜR KIRILDI"); sahneKare = max(sahneKare, 24); efekt("halka", d[i].x, d[i].y + px(60), 1, 6) }
            zeminler.removeAll { $0.tur == .basamak || $0.tur == .buz }; if a == 2 || a == 4 && ileri { basamakKur(bs!); ses("su_yuksel") }
            if a == 4 { ses("simsek"); sars(4, 0, 1) }
        case .ana:
            let yan = d[i].x < px((bs!.sol + bs!.sag) / 2) ? 1 : -1
            if a >= 2, bs!.bacalar.isEmpty { for u in BossKuralVeri.baca { let x = piksel(d[i].x) + (u == BossKuralVeri.baca.last ? u * yan : u); if x > bs!.sol + 18, x < bs!.sag - 18 { bs!.bacalar.append(Baca(x: px(x))) } }; sars(4, 0, 1) }
            if a >= 3 { for (u, y) in BossKuralVeri.raf { let x = piksel(d[i].x) + u * yan, g = BossKuralVeri.rafGenis; if x - g > bs!.sol, x + g < bs!.sag { zeminler.append(CanliZemin(x0: px(x - g), x1: px(x + g), y: bs!.zem + px(y), tur: .raf)) } }; sars(4, 0, 1); ses("duvar") }
        case .atli where a == 3: bs!.kayHiz = min(bs!.kayHiz, 900)
        default: break
        }
    }

    // MARK: kancalar (Dusman.swift, Vurus.swift, Mermiler.swift, Oyuncu.swift çağırır)
    /// Boss'un nereye baktığı: Bekçi yalnız gördüğü yeri bilir
    func hedefX(_ i: Int) -> Int { d[i].tur == .bekci && bs != nil ? d[i].bh.hx : o.x }
    /// true: bu kare boss'un kendi kuralıyla geçti
    func bossAdim(_ i: Int) -> Bool {
        guard bs != nil, d[i].canli else { return false }
        switch d[i].tur {
        case .bekci: isikAdim(i)
        case .zangoc, .tacsiz: guard d[i].tur == .zangoc || d[i].evre == 1 else { break }; d[i].bh.tempo += 1; if d[i].bh.tempo % tempoBoyu(i) == 0, d[i].hal != .sersem { ses("can_tempo", perde: d[i].bh.tempo / tempoBoyu(i) % 4 == 0 ? 84 : 100, x: d[i].x) }
        case .atli: return surusAdim(i)
        case .eskiCirak: return cirakAdim(i)
        case .ayna: return aniAdim(i)
        default: break
        }
        return false
    }
    /// Zangoç (ve çanın mührü) vuruşa vuruşun başında başlar
    func bossHazir(_ i: Int) -> Bool { !(d[i].tur == .zangoc || d[i].tur == .tacsiz && d[i].evre == 1) || bs == nil || d[i].bh.tempo % tempoBoyu(i) == 0 }
    /// Bu saldırı şimdi seçilebilir mi
    func bossUygun(_ i: Int, _ q: Int) -> Bool {
        let s = d[i].v.saldirilar[q], b = d[i].bh; if s.kosul == .yeni, !ileri, testSaldiri(i) != q { return false }
        switch d[i].tur {
        case .orsAbi, .orsKardes: return s.kosul != .miras || b.miras
        case .eskiCirak: return s.silah == b.silah
        case .kral: return b.kilit && d[i].evre < 3 ? s.kosul == (d[i].evre == 1 ? .tac1 : .tac2) : s.kosul == .yok || s.kosul == .yeni
        default: return true
        }
    }
    /// Örs Kardeşler kesin sırayla vurur: son vuran, öteki ayaktayken bekler
    func bossSirasi(_ i: Int) -> Bool {
        guard let b = bs, b.tur == .orsAbi || b.tur == .orsKardes, let j = d.indices.first(where: { $0 != i && d[$0].v.boss && d[$0].canli }), d[j].hal != .sersem else { return true }
        return b.sira != d[i].no && !d[j].jetonlu || b.siraKare > BossKuralVeri.siraBekle && !d[j].jetonlu
    }
    /// Öğreten ilk saldırı, okunan alışkanlığa karşılık
    func bossSecimi(_ i: Int) -> Int? {
        guard let b = bs else { return nil }
        let l = d[i].v.saldirilar
        func ilk(_ k: (DusmanSaldiri) -> Bool) -> Int? { l.indices.first { l[$0].evre.contains(d[i].evre) && bossUygun(i, $0) && k(l[$0]) } }
        if !b.ilkOldu, d[i].evre == 1 { return ilk { $0.gorsel == BossKuralVeri.ogret(d[i].tur).ilk } }
        if d[i].tur == .eskiCirak, d[i].bh.karsilik > 0 { d[i].bh.karsilik = 0; let kac = d[i].bh.okunan != 1 && d[i].bh.okunan != 4; return ilk { ($0.isaret == .kac) == kac && $0.menzil.contains(abs(piksel(o.x - d[i].x))) } }      // zinciri ağırla, ağırı ve kaçanı hızla keser
        return nil
    }
    /// Saldırı başladı
    func bossBasla(_ i: Int) {
        guard bs != nil else { return }
        d[i].bh.ard = 0; d[i].bh.vurdu = false; d[i].bh.taraf = 0; bs!.ilkOldu = true; bs!.sira = d[i].no; bs!.siraKare = 0
        switch d[i].tur {
        case .bekci where d[i].evre >= 3 && d[i].bh.duydu == 0: d[i].bh.hx = d[i].x + px(rast.yuzde(50) ? 80 : -80)      // fenersiz: duymazsa rastgele yana vurur
        case .golge:
            let l = d[i].v.saldirilar, s = d[i].s, aday = l.indices.filter { l[$0].gorsel != s.gorsel && l[$0].isaret != s.isaret }, hepsi = l.indices.filter { l[$0].gorsel != s.gorsel }
            d[i].bh.yalan = aday.isEmpty ? hepsi[rast.arasi(0, hepsi.count - 1)] : aday[rast.arasi(0, aday.count - 1)]
        default: break
        }
    }
    /// Saldırının her karesi. true: saldırı bitti sayılır
    func bossSaldiriAdim(_ i: Int) -> Bool {
        guard bs != nil else { return false }
        let s = d[i].s, k = d[i].kare
        switch d[i].tur {
        case .orsAbi, .orsKardes: birbirine(i)
        case .ana where s.gorsel == "el" && k == s.hazirlik: elKondu(i)
        case .kont where s.isinla != nil:
            let (a, b) = s.isinla!
            if k == b - BossKuralVeri.sisSes {      // çıkacağı yandan ses gelir; duvara yakınsa öbür yandan çıkar
                var y = rast.yuzde(50) ? 1 : -1; let hx = piksel(o.x) + y * BossKuralVeri.sisUzak; if hx < solSinir + 20 || hx > sagSinir - 20 { y = -y }; d[i].bh.taraf = y; ses("sis_ses", x: o.x + y * px(150))
            }
            if k > a, k < b, d[i].bh.taraf != 0, k % 5 == 0 { parcaSac(o.x + d[i].bh.taraf * px(BossKuralVeri.sisUzak), o.y + px(3), 2, .lila, 0, yavas: true) }
        case .golge where d[i].evre >= 3, .tacsiz where d[i].evre == 3:      // karanlıkta adımı duyulur, vuruşu titreşimle gelir
            if k == s.hazirlik - 18 { titre(.orta); ses("karanlik_ses", x: d[i].x) } else if k == s.hazirlik - 40 { ses("karanlik_ses", siddet: 60, x: d[i].x) }
        case .atli where s.gorsel == "hucum": surusSaldiri(i)
        case .ayna: if s.gorsel == "hucum" { surusSaldiri(i) }
        default: break
        }
        return false
    }
    /// Oyuncunun vuruşu bu boss'a ne kadar işler: (hasar, denge, söz)
    func bossYuzde(_ i: Int, _ k: Kaynak) -> (Int, Int, String) {
        guard bs != nil else { return (100, 100, "") }
        switch d[i].tur {
        case .bekci where !d[i].bh.gor && d[i].hal != .sersem && d[i].hal != .kukre: return (BossKuralVeri.gormediHasar, BossKuralVeri.gormediDenge, "GÖRMEDİ")
        case .ana:
            let y = k.dogrudan ? o.y : k.y
            if y - d[i].y < px(BossKuralVeri.kalpYuksek) { return bs!.kalp > 0 ? (100, 100, "") : (BossKuralVeri.tasHasar, BossKuralVeri.tasDenge, k.dogrudan ? "TAŞ" : "") }
            return bs!.kalp > 0 || d[i].hal == .sersem ? (BossKuralVeri.kalpAcik, 150, "KALBİNE") : (BossKuralVeri.kalpHasar, 120, "KALBİNE")
        default: return (100, 100, "")
        }
    }
    /// Can düştü: Kral'ın canı tacın eşiğinde durur
    func canKilit(_ i: Int) {
        if d[i].tur == .bekci { d[i].bh.arama = max(d[i].bh.arama, BossKuralVeri.arama - BossKuralVeri.donme) }      // vurulan yana döner
        guard d[i].tur == .kral, bs != nil else { return }
        if d[i].evre < 3 { let e = max(1, d[i].enCok * d[i].v.evreler[d[i].evre - 1] / 100); if d[i].can <= e { d[i].can = e; if !d[i].bh.kilit { d[i].bh.kilit = true; bossYaz(d[i].evre == 1 ? "TACI PARLIYOR: {i_karsila} VURUŞUNU KARŞILA" : "TACI PARLIYOR: {i_boz} HAZIRLIĞINI BOZ"); ses("tac", siddet: 60) } } }
        else {
            if d[i].can < 1, bs!.hasat == 0 { d[i].can = 1; if !d[i].bh.kilit { d[i].bh.kilit = true; bossYaz("CANI BİTTİ, ÖLMEZ: {ruh} BASILI TUT, BÜYÜK HASAT"); ses("tac"); titre(.guclu) } }
            if d[i].bh.kilit { ruhEkle(BossKuralVeri.sonTacRuh) }
        }
    }
    /// Boss'un vuruşu (ya da mermisi) oyuncuya değdi
    func bossIsabet(_ i: Int) {
        guard bs != nil else { return }
        switch d[i].tur {
        case .kont where d[i].canli:
            let v = min(d[i].enCok * BossKuralVeri.borcCan / 100, d[i].enCok - d[i].can); d[i].bh.ard = -9; guard v > 0 else { return }
            d[i].can += v; d[i].gecikenCan = max(d[i].gecikenCan, d[i].can); d[i].bh.borc += v; parcaSac(o.x, o.y + px(26), 14, .lila, d[i].x > o.x ? 1 : -1, guc: 4, yukari: 1); ses("iyiles", perde: 74, siddet: 60, x: d[i].x)
        case .ayna: d[i].bh.yanlis = true
        default: break
        }
    }
    func bossIsabet(mermi m: Int) { if let i = d.firstIndex(where: { $0.no == mermiler[m].sahip && $0.v.boss }) { bossIsabet(i) } }
    /// Boss'un vuruşu karşılandı. true: olağan tepki işlemez
    func bossKarsilandi(_ i: Int, _ yone: Int) -> Bool {
        guard bs != nil else { return false }
        let s = d[i].s; d[i].bh.ard += 1
        switch d[i].tur {
        case .kont:
            if s.temaslar.count >= 3, d[i].bh.ard >= 3 {      // seri sonuna dek karşılandı: borç geri alınır
                let h = d[i].bh.borc + d[i].enCok * BossKuralVeri.borcEk / 100; d[i].bh.borc = 0; ses("denge_kir"); parcaSac(d[i].x, d[i].y + px(34), 24, .lila, -yone, guc: 4, yukari: 2); iyiles(nit.can / 12); canDus(i, h, etiket: "BORCUNU ÖDEDİ")
                if d[i].canli { dengeKir(i, yone) }; return true
            }
            let g = min(d[i].bh.borc, d[i].enCok * BossKuralVeri.borcCan / 100); if g > 0 { d[i].bh.borc -= g; canDus(i, g, etiket: "GERİ ALDIN") }
            return !d[i].canli
        case .atli where s.gorsel == "hucum":
            d[i].degdi = true; d[i].bh.surus += 1; let n = d[i].bh.surus; canDus(i, d[i].enCok * BossKuralVeri.surusCan / 100, etiket: "\(n)/\(BossKuralVeri.dusur)"); guard d[i].canli else { return true }
            if n >= BossKuralVeri.dusur { atDusur(i, yone) } else { d[i].denge += d[i].v.dengeEnCok * BossKuralVeri.surusDenge / 100; d[i].dengeSayac = 0; if d[i].denge >= d[i].v.dengeEnCok { dengeKir(i, yone) } }
            return true
        case .ayna: d[i].degdi = true; return true
        case .tacsiz where d[i].evre >= 4 && s.gorsel == "sahte":      // fırtına: atılışı karşılandı
            d[i].degdi = true; canDus(i, d[i].enCok * BossKuralVeri.atilisCan / 100, etiket: "DURDURDUN"); guard d[i].canli else { return true }
            d[i].denge += d[i].v.dengeEnCok * BossKuralVeri.atilisDenge / 100; d[i].dengeSayac = 0; if d[i].denge >= d[i].v.dengeEnCok { dengeKir(i, yone) }; return true
        case .kral where s.kosul == .tac1 && d[i].bh.kilit: tacKopar(i, yone); return true
        default: return false
        }
    }
    /// ◯ hazırlığı bozuldu
    func bossBozuldu(_ i: Int) {
        guard bs != nil else { return }
        switch d[i].tur {
        case .basrahip: zeminler.removeAll { $0.tur == .buz }; zeminler.append(CanliZemin(x0: px(bs!.sol), x1: px(bs!.sag), y: bs!.zem + max(bs!.su, px(BossKuralVeri.su)), tur: .buz, omur: BossKuralVeri.donSure)); ses("buz_don"); sars(3, 0, 1); patlamaGorsel(d[i].x, d[i].y + px(40), ad: "patlama_buz")
        case .kral where d[i].s.kosul == .tac2 && d[i].bh.kilit: tacKopar(i, d[i].x >= o.x ? 1 : -1)
        case .ayna: d[i].bh.bozdu = true; gec(i, .dolan)
        default: break
        }
    }
    /// Evre eşiği geçilmeden önce. nil: olağan yol
    func bossEvre(_ i: Int) -> Bool? {
        switch d[i].tur {
        case .kral:      // can eşikte: kükrer, taç hareketine geçer. Evreyi tacın kopması ilerletir
            guard d[i].bh.kilit, !d[i].bh.kukredi, d[i].hal != .sersem else { return false }
            d[i].bh.kukredi = true; if d[i].evre == 3 { return false }; d[i].denge = 0; d[i].durum = [0, 0, 0, 0]; gec(i, .kukre); mermiSustur(); return true
        case .atli where d[i].evre == 2 && d[i].can * 100 <= d[i].enCok * d[i].v.evreler[1] && d[i].hal != .sersem: atDusur(i, d[i].x >= o.x ? 1 : -1); return true
        case .ayna: return false
        default: return nil
        }
    }
    /// Oyuncunun hareketi: Eski Çırak bunları sayar. 0 hafif · 1 ağır · 2 hava · 3 karşılama · 4 kaçınma
    func bossOku(_ n: Int) {
        guard bs?.tur == .eskiCirak, let i = d.firstIndex(where: { $0.tur == .eskiCirak && $0.canli }) else { return }
        bs!.oyun.append(n); if bs!.oyun.count > BossKuralVeri.okuSay { bs!.oyun.removeFirst() }; d[i].bh.yeni += 1
        let b = d[i].bh; guard d[i].evre >= 2 else { return }
        if b.okunan >= 0 {
            let oran = bs!.oyun.suffix(b.yeni).filter { $0 == b.okunan }.count * 100 / max(1, min(b.yeni, bs!.oyun.count))
            if b.yeni >= BossKuralVeri.sasirSay, oran <= BossKuralVeri.sasirOran {      // oyununu değiştirdin
                d[i].bh.okunan = -1; d[i].bh.yeni = 0; bs!.oyun = []; sayiEkle(0, d[i].x, d[i].y + px(70), crit: true, "ŞAŞIRDI")
                if d[i].evre >= 3, d[i].hal != .sersem, d[i].hal != .kukre { dengeKir(i, d[i].x >= o.x ? 1 : -1) } else { d[i].denge += d[i].v.dengeEnCok * 3 / 10 }
            } else if n == b.okunan, d[i].bh.silahKare > 0, d[i].hal == .dolan, abs(d[i].x - o.x) < px(150), b.karsilikAra == 0 {
                d[i].bh.karsilik = 1; d[i].bh.karsilikAra = BossKuralVeri.karsilikAra; d[i].bekleme = 0; jetonBekle = 0
            }
        } else if bs!.oyun.count >= BossKuralVeri.okuSay || b.yeni >= BossKuralVeri.okuSay {
            var say = [0, 0, 0, 0, 0]; for q in bs!.oyun { say[q] += 1 }
            let en = say.indices.max { say[$0] < say[$1] }!; if say[en] >= BossKuralVeri.okuEnAz { d[i].bh.okunan = en; d[i].bh.okuKare = BossKuralVeri.okuKal; d[i].bh.yeni = 0; ses("uyandi", perde: 70, x: d[i].x); efekt("halka", d[i].x, d[i].y + px(60), 1, 3) }
        }
    }

    // MARK: 1 · ışık
    private func isikAdim(_ i: Int) {
        let dx = (o.x - d[i].x) * d[i].yon, boy = px(BossKuralVeri.isikBoy[min(2, d[i].evre - 1)])
        if d[i].bh.duydu > 0 { d[i].bh.duydu -= 1 }
        var gor = dx > -px(8) && dx < boy && abs(o.y - d[i].y) < px(BossKuralVeri.isikYuksek)
        if d[i].evre >= 3 {      // fener yok: koşanı ve saldıranı duyar
            if abs(o.x - d[i].x) < px(BossKuralVeri.duyma), abs(o.vx) > 420 && o.hal != .kacin || o.hal == .hareket && o.kare == o.h.hazirlik { d[i].bh.duydu = 40 }
            gor = d[i].bh.duydu > 0
        }
        if o.hal == .olu { gor = false }
        d[i].bh.gor = gor
        if gor { d[i].bh.hx = o.x; d[i].bh.arama = 0; return }
        guard d[i].hal != .saldiri, d[i].hal != .sersem, d[i].hal != .kukre else { return }
        d[i].bh.arama += 1
        if d[i].bh.arama >= BossKuralVeri.arama { d[i].bh.arama = 0; d[i].bh.hx = d[i].x - d[i].yon * px(90); ses("fener_don", siddet: 50, x: d[i].x) }      // göremedi: öbür yana döner
    }

    // MARK: 3 · birbirine vurdur, miras
    private func birbirine(_ i: Int) {
        let s = d[i].s; guard !d[i].bh.vurdu, s.etkinMi(d[i].kare), s.kutu.x1 > 0, d[i].tur == .orsAbi ? s.isaret == .kac : true, let j = d.indices.first(where: { $0 != i && d[$0].v.boss && d[$0].canli && d[$0].hal != .kukre }) else { return }
        guard s.kutu.tasi(piksel(d[i].x), piksel(d[i].y), d[i].yon).kesisir(d[j].govdeK) else { return }
        d[i].bh.vurdu = true; let y = d[j].x >= d[i].x ? 1 : -1
        d[j].donma = max(d[j].donma, ayar.his.dondur(9)); d[j].parla = 2; efekt("kiv_agir", d[j].x, d[j].y + px(34), y, 3); sars(4, y, 0); titre(.cift); ses("temas_agir", cesit: 4, x: d[j].x); ses("vur_zirh", cesit: 4, x: d[j].x)
        if d[i].tur == .orsAbi { canDus(j, d[j].enCok * BossKuralVeri.birbirineCan / 100, etiket: "BİRBİRİNE"); if d[j].canli { dengeKir(j, y) } }
        else { d[j].denge += d[j].v.dengeEnCok * BossKuralVeri.zincirDenge / 100; d[j].dengeSayac = 0; sayiEkle(0, d[j].x, d[j].y + px(82), crit: true, "BİRBİRİNE"); if d[j].denge >= d[j].v.dengeEnCok { dengeKir(j, y) } }
        ahenkEkle(30)
    }
    private func mirasDene() {
        let l = d.indices.filter { d[$0].v.boss && d[$0].canli }; if l.count > 1 { bs!.ikiz = true }
        guard l.count == 1, bs!.ikiz, let i = l.first, !d[i].bh.miras, d[i].hal != .sersem, d[i].hal != .saldiri else { return }
        d[i].bh.miras = true; d[i].evre = 2; d[i].denge = 0; gec(i, .kukre); mermiSustur()
    }

    // MARK: 4 · tırmanış, baca, yangın
    private func elKondu(_ i: Int) {
        let y = d[i].yon, z = d[i].zem
        for (a, b, h) in BossKuralVeri.el { let x0 = d[i].x + px(y > 0 ? a : -b), x1 = d[i].x + px(y > 0 ? b : -a); zeminler.append(CanliZemin(x0: x0, x1: x1, y: z + px(h), tur: .el, omur: BossKuralVeri.elSure)) }
        let ex = d[i].x + y * px((BossKuralVeri.el[0].0 + BossKuralVeri.el[0].1) / 2)
        guard let n = bs!.bacalar.indices.first(where: { bs!.bacalar[$0].kapali == 0 && abs(bs!.bacalar[$0].x - ex) < px(BossKuralVeri.bacaPay) }) else { return }
        // el bacanın üstünde: ateş geri teper, kalbi açılır
        bs!.bacalar[n].kapali = BossKuralVeri.bacaKapali; bs!.bacalar[n].kare = -1; bs!.kalp = BossKuralVeri.kalpSure; ses("alev_at"); ses("denge_kir"); patlamaGorsel(d[i].x + y * px(12), z + px(36), ad: "patlama"); titre(.guclu)
        canDus(i, d[i].enCok * BossKuralVeri.bacaCan / 100, etiket: "KALBİ AÇILDI"); mermiSustur()
    }
    private func ocakAdim(_ i: Int) {
        guard d[i].hal != .kukre else { return }
        for n in bs!.bacalar.indices {
            if bs!.bacalar[n].kapali > 0 { bs!.bacalar[n].kapali -= 1; continue }
            guard bs!.bacalar[n].kare >= 0 else { continue }
            bs!.bacalar[n].kare += 1; let q = bs!.bacalar[n], x = piksel(q.x), z = piksel(bs!.zem)
            if q.kare == BossKuralVeri.bacaUyari { ses("alev_at", x: q.x); sars(1, 0, 1) }
            if q.kare > BossKuralVeri.bacaUyari { _ = saldiriDeger(Kutu(x - 12, z, x + 12, z + 60), isaret: .kac, hasar: BossKuralVeri.bacaHasar, agir: false, x: q.x, sahip: nil) }
            if q.kare >= BossKuralVeri.bacaUyari + BossKuralVeri.bacaAlev { bs!.bacalar[n].kare = -1 }
        }
        if !bs!.bacalar.isEmpty { bs!.bacaSay += 1; if bs!.bacaSay >= BossKuralVeri.bacaSure { bs!.bacaSay = 0; if let n = bs!.bacalar.indices.filter({ bs!.bacalar[$0].kapali == 0 && bs!.bacalar[$0].kare < 0 }).min(by: { abs(bs!.bacalar[$0].x - o.x) < abs(bs!.bacalar[$1].x - o.x) }) { bs!.bacalar[n].kare = 0; ses("yer_isaret", x: bs!.bacalar[n].x) } } }
        guard bs!.asama >= 3 else { return }
        bs!.yangin += 1; let y = bs!.yangin - BossKuralVeri.yanginSure
        if y == -BossKuralVeri.yanginUyari { ses("uyari_zipla") } else if y == 0 { ses("alev_at"); sars(3, 0, 1); titre(.orta) }
        if y >= 0, y < BossKuralVeri.yanginAlev { _ = saldiriDeger(Kutu(bs!.sol, piksel(bs!.zem), bs!.sag, piksel(bs!.zem) + 14), isaret: .zipla, hasar: BossKuralVeri.yanginHasar, agir: false, x: d[i].x, sahip: nil) }
        if y >= 24 { bs!.yangin = 0 }
    }

    // MARK: 5 · tempo ve çanlar
    func tempoBoyu(_ i: Int) -> Int { tempoBoyu(d[i]) }
    func tempoBoyu(_ q: Dusman) -> Int { q.tur == .tacsiz ? BossKuralVeri.muhurTempo : BossKuralVeri.tempo[min(2, q.evre - 1)] }
    /// Oyuncunun vuruşu asılı çana değdi mi
    func canVurus(_ k: Kutu) {
        guard bs?.tur == .zangoc, let i = d.firstIndex(where: { $0.tur == .zangoc && $0.canli }) else { return }
        for n in bs!.canlar.indices where bs!.canlar[n].bekle == 0 && Kutu(-12, -4, 12, 26).tasi(piksel(bs!.canlar[n].x), piksel(bs!.canlar[n].y), 1).kesisir(k) {
            let t = tempoBoyu(i), f = d[i].bh.tempo % t, tut = min(f, t - f) <= BossKuralVeri.canPay
            bs!.canlar[n].bekle = BossKuralVeri.canBekle; bs!.canlar[n].salla = 60; bs!.canlar[n].yol = max(2, abs(piksel(d[i].x - bs!.canlar[n].x)) / BossKuralVeri.canYol); bs!.canlar[n].tempoda = tut
            o.donma = max(o.donma, ayar.his.dondur(4)); ses("arena_can", perde: tut ? 112 : 92, x: bs!.canlar[n].x); titre(.cinlama); efekt("halka", bs!.canlar[n].x, bs!.canlar[n].y + px(10), 1, 4); if tut { sayiEkle(0, bs!.canlar[n].x, bs!.canlar[n].y + px(26), crit: true, "TEMPODA") }
        }
    }
    private func canAdim(_ i: Int) {
        for n in bs!.canlar.indices {
            if bs!.canlar[n].bekle > 0 { bs!.canlar[n].bekle -= 1 }; if bs!.canlar[n].salla > 0 { bs!.canlar[n].salla -= 1 }
            guard bs!.canlar[n].yol >= 0 else { continue }
            bs!.canlar[n].yol -= 1; guard bs!.canlar[n].yol < 0, d[i].canli, d[i].hal != .kukre else { continue }
            let yone = d[i].x >= bs!.canlar[n].x ? 1 : -1; d[i].donma = max(d[i].donma, ayar.his.dondur(8)); d[i].parla = 2; d[i].gorunCubuk = 200; efekt("halka", d[i].x, d[i].y + px(44), 1, 4); efekt("kiv_agir", d[i].x, d[i].y + px(50), yone, 3); sars(3, yone, 0)
            if d[i].hal != .sersem { d[i].denge += d[i].v.dengeEnCok * (bs!.canlar[n].tempoda ? BossKuralVeri.canTempoDenge : BossKuralVeri.canDenge) / 100; d[i].dengeSayac = 0; if d[i].denge >= d[i].v.dengeEnCok { dengeKir(i, yone) } else if d[i].hal == .saldiri, d[i].kare < d[i].s.hazirlik { d[i].bekleme = 20; gec(i, .dolan) } }      // çınlama hazırlığını da böler
        }
    }

    // MARK: 6 · su
    private func suAdim(_ i: Int) {
        // Taçsız'da su yalnız ikinci mühürle gelir (Yeni Yolculuk +'da son mühürde dalgalanır). e: 0 yok · 1 dalgalanır · 2 durur · 3 her yer
        let m = d[i].tur == .tacsiz, e = m ? (d[i].evre == 2 ? 2 : (d[i].evre >= 4 && ileri ? 1 : 0)) : min(3, d[i].evre), f = bs!.sure % BossKuralVeri.suDonem
        let hedef = px([0, f >= BossKuralVeri.suBas && f < BossKuralVeri.suSon ? BossKuralVeri.su : 0, BossKuralVeri.su, BossKuralVeri.suTam][e])
        if e == 1, f == BossKuralVeri.suBas { ses("su_yuksel") }; if bs!.su == 0, hedef > 0 { efekt("toz_buyuk", o.x, bs!.zem, 1, 3) }
        bs!.su += sinirla(hedef - bs!.su, -px(1), e == 3 ? px(1) : 110)
        let derin = bs!.zem + bs!.su - o.y
        guard o.hal != .olu else { return }
        if suda {      // su altı: nefes
            zeminler.removeAll { $0.tur == .buz }
            if derin > px(40) { bs!.nefes = max(0, bs!.nefes - 1) } else { bs!.nefes = min(BossKuralVeri.nefes, bs!.nefes + 8) }
            if bs!.sure % BossKuralVeri.kabarcikAra == 0, bs!.kabarciklar.count < 3 { bs!.kabarciklar.append(Kabarcik(x: px(rast.arasi(bs!.sol + 40, bs!.sag - 40)), y: bs!.zem)); ses("kabarcik", siddet: 60, x: bs!.kabarciklar.last!.x) }
            for n in bs!.kabarciklar.indices { bs!.kabarciklar[n].kare += 1; bs!.kabarciklar[n].y += 170 }
            if let n = bs!.kabarciklar.firstIndex(where: { abs($0.x - o.x) < px(20) && $0.y > o.y - px(12) && $0.y < o.y + px(56) }) { bs!.kabarciklar.remove(at: n); bs!.nefes = min(BossKuralVeri.nefes, bs!.nefes + BossKuralVeri.kabarcikHava); ses("iyiles", perde: 120); parcaSac(o.x, o.y + px(36), 12, .buz, 0, yavas: true) }
            bs!.kabarciklar.removeAll { [su = bs!.su, z = bs!.zem] in $0.y > z + su }
            if bs!.nefes == 0 { bs!.bogul += 1; if bs!.bogul % BossKuralVeri.bogulAra == 1 { canAl(BossKuralVeri.bogulHasar); o.parla = 2; ses("yaralan", cesit: 2, siddet: 60); titre(.orta) } } else { bs!.bogul = 0 }
        } else if derin > px(8), bs!.su > px(12) {      // soğuk su: ağırlaştırır, ağır ağır yakar
            o.yavas = max(o.yavas, 3); bs!.bogul += 1
            if bs!.bogul % BossKuralVeri.suAra == 0 { canAl(BossKuralVeri.suHasar); o.parla = 1; parcaSac(o.x, bs!.zem + bs!.su, 5, .buz, 0, guc: 1) }
        } else { bs!.bogul = 0 }
    }
    /// Düşen buz suya değdi: çevresini dondurur
    func suDondur(_ m: Int) -> Bool {
        guard bs != nil, !suda, bs!.su > px(20), mermiler[m].y <= bs!.zem + bs!.su + px(8) else { return false }
        let x = mermiler[m].x, y = bs!.zem + bs!.su, g = px(BossKuralVeri.buzYar); mermiler[m].omur = 0; parcaSac(x, y, 8, .buz, 0, guc: 2, yukari: 2); ses("buz_kir", siddet: 60, x: x)
        if let n = zeminler.firstIndex(where: { $0.tur == .buz && x + g >= $0.x0 && x - g <= $0.x1 }) { zeminler[n].x0 = min(zeminler[n].x0, max(px(bs!.sol), x - g)); zeminler[n].x1 = max(zeminler[n].x1, min(px(bs!.sag), x + g)); zeminler[n].omur = max(zeminler[n].omur, BossKuralVeri.buzSure) }
        else { zeminler.append(CanliZemin(x0: max(px(bs!.sol), x - g), x1: min(px(bs!.sag), x + g), y: y, tur: .buz, omur: BossKuralVeri.buzSure)); ses("buz_don", siddet: 60, x: x) }
        return true
    }

    // MARK: 8 · sürüş
    /// At üstünde: duvara sürer, döner, bekler. Saldırı olağan yoldan gelir
    private func surusAdim(_ i: Int) -> Bool {
        guard d[i].evre < 3, d[i].hal == .dolan else { return false }
        if let q = testSaldiri(i), d[i].v.saldirilar[q].menzil.upperBound < BossKuralVeri.yakinDur { return false }      // test odası: yakın saldırıyı seçtiysen yanına gelir
        let pay = px(BossKuralVeri.duvarPay), sol = px(solSinir) + pay, sag = px(sagSinir) - pay
        if d[i].bh.taraf == 0 { d[i].bh.taraf = d[i].x - sol < sag - d[i].x ? -1 : 1; if abs((d[i].bh.taraf < 0 ? sol : sag) - o.x) < px(110) { d[i].bh.taraf = -d[i].bh.taraf } }      // sırtını oyuncusuz duvara verir
        let h = (d[i].bh.taraf < 0 ? sol : sag) - d[i].x
        if abs(h) > px(8) { d[i].yon = isaretli(h); d[i].vx = isaretli(h) * min(abs(h), BossKuralVeri.kosu); d[i].yururken = true; d[i].yuruKare += 2 }
        else { d[i].vx = 0; d[i].yon = o.x >= d[i].x ? 1 : -1; if d[i].bekleme > 0 { d[i].bekleme -= 1 } }
        return true
    }
    /// Karşı duvara varınca sürüş biter
    private func surusSaldiri(_ i: Int) {
        let s = d[i].s, k = d[i].kare; guard k > s.hazirlik + 6, k < s.hazirlik + s.etkin else { return }
        if k % 6 == 0 { ses("nal", cesit: 2, siddet: 70, x: d[i].x); efekt("toz", d[i].x - d[i].yon * px(20), d[i].y, d[i].yon, 3) }
        let x = piksel(d[i].x) + d[i].yon * 30; if d[i].engel != 0 || x < solSinir + 14 || x > sagSinir - 14 { d[i].kare = s.hazirlik + s.etkin; d[i].bh.taraf = 0 }
    }
    private func atDusur(_ i: Int, _ yone: Int) {
        d[i].evre = 3; d[i].can = min(d[i].can, d[i].enCok * BossKuralVeri.dususCan / 100); d[i].durum = [0, 0, 0, 0]
        parcaSac(d[i].x, d[i].y + px(26), 40, .kemik, yone, guc: 4, yukari: 3); patlamaGorsel(d[i].x, d[i].y + px(30)); ses("at_dus", x: d[i].x); titre(.cift); mermiSustur(); sayiEkle(0, d[i].x, d[i].y + px(90), crit: true, "ATTAN DÜŞTÜ"); dengeKir(i, yone)
    }

    // MARK: 9 · senin silahların
    private func cirakAdim(_ i: Int) -> Bool {
        d[i].bh.silahKare += 1; if d[i].bh.karsilikAra > 0 { d[i].bh.karsilikAra -= 1 }
        if let q = testSaldiri(i), let s = d[i].v.saldirilar[q].silah, d[i].hal == .dolan { d[i].bh.silah = s; return false }      // test odası: seçilen hareketin silahını alır
        if d[i].bh.okuKare > 0 { d[i].bh.okuKare -= 1; if d[i].bh.okuKare == 0 { d[i].bh.okunan = -1; d[i].bh.yeni = 0; bs!.oyun = [] } }
        guard d[i].hal == .dolan, o.silahlar.count > 1 || d[i].bh.silah != o.silahlar[0] else { return false }
        if d[i].bh.silahKare > (ileri ? BossKuralVeri.ileriSilahAra : BossKuralVeri.silahAra) || !o.silahlar.contains(d[i].bh.silah) {
            d[i].bh.silahKare = 0; d[i].bh.silah = o.silahlar.first { $0 != d[i].bh.silah } ?? o.silahlar[0]; ses("silah_degis", perde: 84, x: d[i].x); parcaSac(d[i].x, d[i].y + px(30), 12, .lila, 0, guc: 2)
            // Yeni Yolculuk +: silahı değiştiği anda koşarak vurur (senin değişim vuruşun)
            if ileri, bs!.ilkOldu, o.hal != .olu, test?.saldirmaz != true, testSaldiri(i) == nil, abs(d[i].x - o.x) < px(260), let n = d[i].v.saldirilar.firstIndex(where: { $0.silah == d[i].bh.silah && $0.hareket == .kosuv }) { d[i].yon = o.x >= d[i].x ? 1 : -1; d[i].sIdx = n; saldiriBasla(i); return true }
        }
        return false
    }

    // MARK: 10 · anılar
    private func aniAdim(_ i: Int) -> Bool {
        d[i].bekleme = 99; d[i].denge = 0; d[i].durum = [0, 0, 0, 0]; if d[i].hal == .saldiri { return false }
        d[i].vx = 0; if d[i].hal == .kukre { d[i].bh.sak = true; d[i].bh.ara = 0; if d[i].kare >= 40 { gec(i, .dolan) }; return true }
        if d[i].hal != .dolan { gec(i, .dolan) }
        if d[i].bh.soruda { d[i].bh.soruda = false; aniSonuc(i); return true }
        d[i].bh.ara += 1; let a = d[i].bh.ara - BossKuralVeri.aniAra
        if a < 0 { if a == -BossKuralVeri.aniAra + 14 { d[i].bh.sak = true }; return true }
        if a == 0 {      // sıradaki anı belirir
            let n = bs!.anilar.first ?? 0, q = BossVeri.anilar[n]; d[i].bh.ani = n; var s = testSaldiri(i) ?? q.soru[bs!.cevap[n] % q.soru.count]; if o.silahlar.count < 2, let y = BossVeri.tutYerine[s] { s = y }; d[i].sIdx = s
            let u = d[i].s.gorsel == "hucum" ? 210 : BossKuralVeri.aniUzak, y = o.x < px((bs!.sol + bs!.sag) / 2) ? 1 : -1; d[i].x = sinirla(o.x + y * px(u), px(bs!.sol + 40), px(bs!.sag - 40)); d[i].y = bs!.zem; d[i].zem = bs!.zem; d[i].yon = -y; d[i].bh.sak = false
            ses("belir", x: d[i].x); parcaSac(d[i].x, d[i].y + px(36), 18, .buz, 0, guc: 2); if bs!.cevap[n] == 0 { bossYaz("ANI: " + q.ad) }
        }
        d[i].yon = o.x >= d[i].x ? 1 : -1
        if a >= BossKuralVeri.aniBak, o.hal != .olu, test?.saldirmaz != true { d[i].bh.yanlis = false; d[i].bh.bozdu = false; d[i].bh.soruda = true; saldiriBasla(i) }
        return true
    }
    /// Soru bitti: doğru cevap aynayı çatlatır, yanlışta anı sıranın sonuna geçer
    private func aniSonuc(_ i: Int) {
        let s = d[i].s, gerek = s.kutu.x1 > 0 ? s.temaslar.filter { s.isaretAl($0) == .karsila }.count : 0, n = d[i].bh.ani
        let dogru = s.isaret == .boz ? d[i].bh.bozdu : !d[i].bh.yanlis && d[i].bh.ard >= gerek
        d[i].bh.ara = 0; bs!.sonuc = 50; bs!.sonucIyi = dogru
        if dogru {
            bs!.cevap[n] += 1; if bs!.cevap[n] >= BossKuralVeri.aniCevap { bs!.anilar.removeFirst() }
            let top = bs!.cevap.reduce(0, +), hep = aniSay * BossKuralVeri.aniCevap
            d[i].can = max(0, d[i].enCok * (hep - top) / hep); d[i].canSayac = HisVeri.canErimeKare; ses("ayna_catla"); titre(.cift); sars(3, 0, 1); parcaSac(d[i].x, d[i].y + px(40), 20, .buz, 0, guc: 3); sayiEkle(0, d[i].x, d[i].y + px(80), crit: true, "DOĞRU")
            if top >= hep { ses("ayna_kir"); d[i].bh.sak = true; oldur(i, d[i].x >= o.x ? 1 : -1, .agir, firlat: 0); return }
            while d[i].evre <= d[i].v.evreler.count, d[i].can * 100 <= d[i].enCok * d[i].v.evreler[d[i].evre - 1] { d[i].evre += 1 }
        } else { sayiEkle(0, d[i].x, d[i].y + px(80), crit: false, "YİNE SORAR"); ses("bos"); if bs!.anilar.count > 1 { bs!.anilar.append(bs!.anilar.removeFirst()) } }
    }

    // MARK: 11 · taçlar
    private func tacKopar(_ i: Int, _ yone: Int) {
        d[i].evre = min(3, d[i].evre + 1); d[i].bh.kilit = false; d[i].bh.kukredi = false; bs!.tacKare = 90; bs!.tacSay += 1
        ses("tac"); ses("denge_kir"); titre(.son); sahneKare = 40; yavasHepsi = max(yavasHepsi, 40); efekt("halka", d[i].x, d[i].y + px(96), 1, 6); parcaSac(d[i].x, d[i].y + px(98), 30, .zirh, yone, guc: 4, yukari: 3); sayiEkle(0, d[i].x, d[i].y + px(112), crit: true, "TAÇ KOPTU"); mermiSustur(); ruhEkle(100)
        dengeKir(i, yone)
    }
}
