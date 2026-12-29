// Düşmanlar: her türün imzası oynanıyor mu, bölümlerin yerlileri ve seçkinleri kurala uyuyor mu (docs/DUSMANLAR.md)
import Foundation
func dusmanDenetle() {
    print("İMZA: düşmanların numaraları, bölümlerin yerlileri")
    let turler = DusmanTur.allCases.filter { !DusmanVeri.dizi[$0.rawValue].boss && $0 != .kukla }, bolge: [DusmanTur] = [.usak, .korukcu, .madenci, .nobetci, .dipteki, .ipteki, .yildirimci, .sancaktar, .yansima, .soytari], hepsi = BolumVeri.hepsi.filter { (1...11).contains($0.no) }, alan: [(DusmanTur, Int)] = [(.yalan, 22), (.suskun, 23)], ekler = alan.map { BolumVeri.hepsi[$0.1] }      // isteğe bağlı iki yer ve yerlileri
    func icinde(_ v: BolumVeri) -> [DusmanTur] { v.dusmanlar.map(\.0) + v.seckinler.map(\.tur) + v.arenalar.filter { !$0.boss }.flatMap { $0.dalgalar.flatMap { $0.map(\.0) } } }
    ol(turler.allSatisfy { ImzaVeri.bilgi[$0] != nil }, "\(turler.count) türün her birinin imzası ve cevabı yazılı \(turler.filter { ImzaVeri.bilgi[$0] == nil })")
    // yerliler
    ol(ImzaVeri.yerli.allSatisfy { $0.value.count <= 2 }, "bir tür en çok iki bölümün yerlisi")
    var az: [String] = [], oran: [String] = []
    for v in hepsi + ekler where v.no != 10 { let l = icinde(v), y = l.filter { ImzaVeri.yerli[$0]?.contains(v.no) == true }.count; oran.append("\(v.no):\(yuzde(y, l.count))"); if y * 3 < l.count { az.append("\(v.no)") } }
    ol(az.isEmpty, "her bölümün düşmanlarının en az üçte biri yerli \(oran.joined(separator: " ")) \(az)")
    var kotu: [String] = []
    for t in bolge { let b = hepsi.filter { icinde($0).contains(t) }; if b.map(\.no) != ImzaVeri.yerli[t]! { kotu.append("\(t) \(b.map(\.no))") }; if !b.allSatisfy({ v in v.dusmanlar.contains { $0.0 == t } && v.arenalar.contains { $0.dalgalar.contains { $0.contains { $0.0 == t } } } || t == .soytari }) { kotu.append("\(t) önce tek başına, sonra arenada değil") } }
    ol(kotu.isEmpty, "on yeni tür yalnız kendi bölümünde, önce gezerken sonra arenada \(kotu)")
    ol(alan.allSatisfy { t, no in BolumVeri.yolculuk.allSatisfy { icinde($0).contains(t) == ($0.no == no) } && ImzaVeri.yerli[t] == [no] && BolumVeri.hepsi[no].dusmanlar.contains { $0.0 == t } && BolumVeri.hepsi[no].arenalar.contains { $0.dalgalar.contains { $0.contains { $0.0 == t } } } }, "Kemiklik'in ve Sessiz Kule'nin düşmanı yalnız orada, önce gezerken sonra arenada")
    ol(hepsi.allSatisfy { v in v.arenalar.allSatisfy { a in Set(a.dalgalar.flatMap { $0.map(\.0) }).intersection(bolge).count <= 1 } }, "bir arenada en çok bir yeni tür")
    ol(bolge.allSatisfy { t in KuyuVeri.havuz.contains { $0.contains { $0.0 == t } } }, "yeni türlerin hepsi kuyu havuzlarında")
    // seçkinler: bölüm 4'ten başlayarak bölüm başına bir; bir kez biçilir, ödülü ve bayrağı kalır
    ol(hepsi.allSatisfy { $0.seckinler.count == ($0.no > 3 ? 1 : 0) && $0.seckinler.allSatisfy { !$0.ad.isEmpty && !$0.odul.isEmpty } } && Set(hepsi.flatMap { $0.seckinler.map(\.ad) }).count == 8 && ekler.allSatisfy { $0.seckinler.count == 1 }, "bölüm 4–11'de ve iki ek yerde birer adlı seçkin")
    kotu = []
    for v in hepsi + ekler where v.no > 3 {
        var k = Kahraman(); k.basladi = true; let w = Dunya(tohum: 5, sahne: 100 + v.no, kah: k); w.bolumKur(sunak: nil)
        guard let i = w.d.firstIndex(where: { $0.seckinNo == 1 }), let m = w.harita else { kotu.append("\(v.no) doğmadı"); continue }
        let q = w.d[i]; if m.carpar(q.x, q.y + px(1), px(8), px(44)) || w.zeminAl(q.x, q.y + px(4), px(6), canli: false) < q.y - px(4) { kotu.append("\(v.no) yeri") }
        let once = w.kah; w.d[i].uyku = false; w.oldur(i, 1, .agir, firlat: 0); for _ in 0..<90 { w.adim(Girdi()) }
        if w.kah.bayrak.count <= once.bayrak.count || w.kah.tas + w.kah.agacPuan <= once.tas + once.agacPuan { kotu.append("\(v.no) ödülü") }
        let y = Dunya(tohum: 6, sahne: 100 + v.no, kah: w.kah); y.bolumKur(sunak: nil); if y.d.contains(where: { $0.seckinNo > 0 }) { kotu.append("\(v.no) yeniden doğdu") }
    }
    ol(kotu.isEmpty, "seçkinler sağlam yerde doğar, ödülünü verir, bir daha gelmez \(kotu)")
    // her imza kendi koşulunda oynanır: acemi bot, iki aynı tür ve yanlarında üçüncü biri
    var r = [Int](repeating: 0, count: turler.count), takilan = [Int](repeating: 0, count: turler.count); let kilit = NSLock()
    DispatchQueue.concurrentPerform(iterations: turler.count) { z in
        let t = turler[z]; var say = 0, ask = 0; var k0 = Kahraman.beklenen(t == .ayaklanan ? 1 : 6, 1); k0.kul = 400      // Karga kül arar; Ayaklanan güçlü oyuncuda yere düşmeden biter
        for n in 1...6 {
            let w = Dunya(tohum: UInt64(n * 7 + z), sahne: 1, bos: true, kah: k0); w.disaridan = true; var s = Savasci(dogru: 45, tohum: UInt64(n + z)), dur = 0
            for k in 0..<3000 {
                if k % 60 == 0, w.d.filter(\.canli).count < 3 { let sira: DusmanTur = w.d.filter { $0.canli && $0.tur == t }.count < 2 ? t : [.ayaklanan, .kalkanli, .okcu][n % 3]; w.dusmanEkle(sira, piksel(w.o.x) + (k / 60 % 2 == 0 ? 130 : -130)) }
                for i in w.d.indices where t == .yigin && w.d[i].tur == t && w.d[i].hal == .olu && w.d[i].kare == 8 { w.bicildi(i) }      // dalgasız sahnede bölünme elle
                if w.o.can < 60 { w.o.can = 90 }; var g = Girdi()
                if let q = s.savun(w) { g = q } else if k / 300 % 3 != 1, let i = w.d.indices.filter({ w.d[$0].canli && !w.d[$0].gorunmez }).min(by: { abs(w.d[$0].x - w.o.x) < abs(w.d[$1].x - w.o.x) }) { g = s.saldir(w, i) }      // ara ara bekler: selam, kapan, zıpkın buna bağlı
                let once = w.olcum.vurus + w.olcum.alinanVurus + w.olcum.saldiri; w.adim(g); s.son = g.basili; dur = w.olcum.vurus + w.olcum.alinanVurus + w.olcum.saldiri == once ? dur + 1 : 0; if dur == 900 { ask += 1 }
            }
            say += w.olcum.imza[t] ?? 0
        }
        kilit.lock(); r[z] = say; takilan[z] = ask; kilit.unlock()
    }
    print("   " + turler.indices.map { "\(turler[$0]) \(r[$0])" }.joined(separator: " · "))
    ol(!r.contains(0), "her imza oynanır \(turler.indices.filter { r[$0] == 0 }.map { turler[$0] })"); ol(!takilan.contains { $0 > 0 }, "hiçbir tür dövüşü 15 saniye dondurmaz \(turler.indices.filter { takilan[$0] > 0 }.map { turler[$0] })")
    // eski kayıt: tanıtılan imzalar alanı yokken de açılır
    var j = try! JSONSerialization.jsonObject(with: JSONEncoder().encode(Kahraman())) as! [String: Any]; j["imza"] = nil
    ol((try? JSONDecoder().decode(Kahraman.self, from: JSONSerialization.data(withJSONObject: j)))?.imza.isEmpty == true, "imza alanı olmayan eski kayıt açılır")
}
