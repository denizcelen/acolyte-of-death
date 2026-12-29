// Yol ağacı denetimi: test/calistir.sh agac. Düğümler ve simgeleri, yol puanı bütçesi, eski kaydın iadesi, kuyu kümeleri ve Ruh yolunun üç biçimi (Cekirdek/Dovus/RuhYolu.swift).
import Foundation
func agacDenetle(_ kok: String) {
    print("YOL AĞACI")
    // ağaç: üç yol × on iki düğüm, hepsi davranış, her biri kendi adı, sözü ve simgesiyle
    let g = Set(((try? String(contentsOfFile: kok + "/Kaynak/gorsel.txt", encoding: .utf8)) ?? "").split(separator: "\n").map { String($0.split(separator: " ")[0]) }), hepsi = Yol.allCases.flatMap { AgacVeri.agac[$0]! }
    ol(hepsi.count == 36 && Set(hepsi.map(\.etki)).count == DavranisEtki.allCases.count && DavranisEtki.allCases.count == 36, "\(hepsi.count) düğüm, her biri ayrı bir davranış")
    ol(Set(hepsi.map(\.ad)).count == 36 && Set(hepsi.map(\.ikon)).count == 36 && hepsi.allSatisfy { g.contains($0.ikon) && !$0.kisa.isEmpty && !$0.acik.isEmpty }, "her düğümün adı, sözü ve simgesi var \(hepsi.filter { !g.contains($0.ikon) }.map(\.ikon))")
    let tasan = hepsi.filter { Yazi.sar(Yazi.buyuk($0.kisa), 103).count > 2 || Yazi.sar(Yazi.buyuk($0.acik), 414).count > 2 || Yazi.en($0.ad) > 103 }; ol(tasan.isEmpty, "sözler hücresine sığar \(tasan.map(\.ad))")
    for y in Yol.allCases {
        let l = AgacVeri.agac[y]!; var acik = Set<String>(); while let q = l.first(where: { AgacVeri.acilir(y, $0, acik) }) { acik.insert(q.kod) }
        ol(l.count == 12 && Set(l.map(\.kod)).count == 12 && l.filter(\.buyuk).count == 3 && acik.count == 10 && Set(l.map(\.kume)).count == 3, "\(Yol.adlar[y.rawValue]): 12 düğüm, 3 küme, 3 büyük; sırayla en çok \(acik.count) açılır")
    }
    // puan: seviye 40'ta 24, hepsi alınamaz
    var odul = 0; for b in BolumVeri.hepsi where b.no < KuyuVeri.ilkBolum { for p in b.nesneler.filter({ $0.tur == .sandik }).flatMap({ $0.metin.split(separator: " ").map(String.init) }) + b.arenalar.flatMap(\.odul) where p.hasPrefix("puan:") { odul += Int(p.dropFirst(5))! } }
    var k = Kahraman(); k.kul = 1_000_000; while k.seviye < Kahraman.enCokSeviye { k.seviyeAtla(k.seviye % 4) }
    ol(k.agacPuan + odul == Kahraman.enCokPuan, "seviye \(k.seviye): \(k.agacPuan) puan seviyeden, \(odul) boss'tan; açılabilen 30 düğüme \(k.agacPuan + odul) puan")
    let t0 = k.tas; k.puanEkle(odul); let artan = k.puanEkle(2); ol(k.agacPuan == Kahraman.enCokPuan && artan == 2 && k.tas == t0 + 2, "sınırı aşan puan dövme taşına döner")

    // eski kayıt: harcanan her şey eksiksiz ve bir kez geri gelir
    func sozluk(_ k: Kahraman) -> [String: Any] { try! JSONSerialization.jsonObject(with: JSONEncoder().encode(k)) as! [String: Any] }
    func ac(_ j: [String: Any]) -> Kahraman? { try? JSONDecoder().decode(Kahraman.self, from: JSONSerialization.data(withJSONObject: j)) }
    var e = Kahraman(); e.seviye = 22; e.agacPuan = 3; e.tas = 2; e.kul = 50; e.silahlar = [0, 1, 2]; e.silahSeviye[0] = 5; e.silahSeviye[2] = 3; e.bicim[0] = 1; e.gelisim[0] = 1; e.bicim[2] = 0
    var j = sozluk(e); j["duzen"] = nil; j["iadeSoz"] = nil; j["agac"] = ["0:00", "0:10", "0:20", "0:01", "0:11", "0:21", "0:50", "1:00", "1:10", "2:42"]
    let kul = (0..<5).reduce(0) { $0 + Kahraman.dovBedeli($1).0 } + (0..<3).reduce(0) { $0 + Kahraman.dovBedeli($1).0 }, tas = (0..<5).reduce(0) { $0 + Kahraman.dovBedeli($1).1 } + (0..<3).reduce(0) { $0 + Kahraman.dovBedeli($1).1 }
    if let y = ac(j) {
        ol(y.agacPuan == 13 && y.agac.isEmpty && y.iadeSoz == [10, tas], "eski ağaçta harcanan 10 puan geri geldi: \(y.agacPuan)")
        ol(y.tas == 2 + tas && y.kul == 50 + kul && y.silahSeviye.allSatisfy { $0 == 0 } && y.bicim.allSatisfy { $0 == -1 } && y.gelisim.allSatisfy { $0 == -1 } && y.seviye == 22 && y.silahlar.prefix(3) == [0, 1, 2], "\(tas) dövme taşı ve \(kul) kül geri geldi, seviye ve silahlar yerinde")
        ol(ac(sozluk(y)) == y, "yeniden açınca ikinci kez verilmez")
        var a = Ayarlar(); a.kah = y; a.kah.basladi = true; let O = Oyun(ayar: a, tohum: 5, sahne: 100 + a.kah.bolum); var kac = 0; O.w.bolumKur()
        for _ in 0..<900 { _ = O.adim(); if O.ekran == .iade { kac += 1; O.iadeKapat() } }
        ol(kac == 1 && O.w.kah.iadeSoz.isEmpty && O.ayar.kah.iadeSoz.isEmpty, "oyuncuya bir kez söylenir: \(kac)")
    } else { ol(false, "eski kayıt açılmadı") }
    ol(ac(sozluk(Kahraman()))?.iadeSoz == [], "yeni kayda iade ekranı çıkmaz")

    // kuyu: eski güçler karşılığına döner, kümenin ikincisi birinciyi büyütür
    let kopuk = Lutuf.eski.filter { Lutuf(kod: $0.value) == nil || Lutuf(kod: $0.key) != Lutuf(kod: $0.value) }; ol(kopuk.isEmpty, "\(Lutuf.eski.count) eski gücün yeni karşılığı var \(kopuk.keys.sorted())")
    let w = Dunya(tohum: 3, sahne: 100 + KuyuVeri.ilkBolum, kah: Kahraman()); w.kuyu = Kuyu(ilk: 1, rekor: 0); w.nitKur()
    var bozuk: [String] = []; for q in Kume.allCases {
        let l = (DavranisEtki.allCases.map(Lutuf.yol) + TilsimAd.allCases.map(Lutuf.tilsim) + Oz.allCases.map(Lutuf.oz) + Lutuf.Guc.allCases.map(Lutuf.sayi)).filter { $0.kume == q }; if l.count < 4 { bozuk.append("\(q.ad): \(l.count) güç") }
        for n in 1...3 { w.kuyu!.lutuflar = Array(l.prefix(n)); w.nitKur(); if w.nit.kume[q.rawValue] != 100 + (n - 1) * KumeVeri.artis || w.kumeSay(q) != n { bozuk.append("\(q.ad) \(n)") } }
    }
    ol(bozuk.isEmpty, "\(Kume.allCases.count) kümenin her birinde en az dört güç; ikincisi ve üçüncüsü %\(KumeVeri.artis) büyütür \(bozuk)")

    // Ruh yolu: üç biçim, kuklanın önünde
    func kur(_ l: [DavranisEtki], ruh: Int = 0) -> Dunya { let w = Dunya(tohum: 1, sahne: 0, kah: Kahraman()); w.nit.etki.formUnion(l); w.o.x = px(Sahneler.kuklaX - 40); w.o.yon = 1; for _ in 0..<8 { w.adim(Girdi()) }; w.o.ruh = ruh; return w }
    func bas(_ w: Dunya, _ b: UInt16, _ n: Int = 1) { w.adim(Girdi(b)); for _ in 1..<max(2, n) { w.adim(Girdi()) } }
    var v = kur([.adak]); var can = v.o.can; bas(v, Girdi.ruh, 6); ol(v.o.ruh == 100 && v.o.can == can - v.adakBedel, "ADAK: \(can) candan \(can - v.o.can) gitti, bir Ruh geldi")
    v = kur([]); can = v.o.can; bas(v, Girdi.ruh, 6); ol(v.o.ruh == 0 && v.o.can == can, "adağı olmayanın Ruh düğmesi can harcamaz")
    v = kur([.adak]); v.o.can = v.adakBedel; bas(v, Girdi.ruh, 6); ol(v.o.can == v.adakBedel && v.o.hal != .olu, "adak öldürmez")
    v = kur([.adak, .kanBorcu]); can = v.o.can; bas(v, Girdi.ruh, 30); let az = v.o.can; for _ in 0..<12 { bas(v, Girdi.saldir, 16) }; ol(az < can && v.o.can > az, "KAN BORCU: vurdukça \(v.o.can - az) can döndü")
    v = kur([.kanlaOde]); ol(v.kanBedel(200) != nil && kur([]).kanBedel(200) == nil, "KANLA ÖDE: iki Ruh'luk yetenek \(v.kanBedel(200) ?? 0) cana çıkar")
    v = kur([.hayaletKalkar]); v.hayaletKaldir(.ayaklanan, v.o.x, v.o.y); for _ in 0..<300 { v.adim(Girdi()) }; ol(v.yoldaslar.count == 1 && v.olcum.vurus > 0, "KALK: hayalet beş saniyede \(v.olcum.vurus) kez vurdu"); for _ in 0..<320 { v.adim(Girdi()) }; ol(v.yoldaslar.isEmpty, "on saniyede dağılır")
    v = kur([.hayaletKalkar, .hayaletPatlar], ruh: OyuncuVeri.ruhEnCok); for _ in 0..<4 { v.hayaletKaldir(.kalkanli, v.o.x, v.o.y) }; let kac = v.yoldaslar.count; bas(v, Girdi.ruh, 2); ol(kac == RuhVeri.enCok && v.yoldaslar.isEmpty && v.patlamalar.count >= kac, "SON GÖREV: Hasat \(kac) hayaleti patlatır")
    func yara(_ l: [DavranisEtki], _ ruh: Int) -> Int { let w = kur(l, ruh: ruh), c = w.o.can; w.canAl(40); return c - w.o.can }
    ol(yara([.tasKabuk], 500) < yara([], 500) && yara([.tasKabuk], 0) == yara([], 0), "TAŞ KABUK: dolu Ruh'la \(yara([], 500)) yerine \(yara([.tasKabuk], 500)) can")
    v = kur([.tasanRuh], ruh: OyuncuVeri.ruhEnCok); v.ruhEkle(60); let bir = v.patlamalar.count; v.ruhEkle(60); ol(bir == 0 && v.patlamalar.count == 1, "TAŞAN RUH: biriken fazlası dalga olur")
    v = kur([.buyukYangin], ruh: OyuncuVeri.ruhEnCok); v.o.yangin = RuhVeri.yangin; v.hasatYolu(); ol(v.o.hasatGuc == 100 + RuhVeri.yanginEk && v.o.yangin == 0, "BÜYÜK YANGIN: tutulan Ruh Hasat'ı %\(v.o.hasatGuc) yapar")
}
