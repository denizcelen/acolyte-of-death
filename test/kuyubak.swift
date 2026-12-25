// Dipsiz Kuyu: botlar üç ayrı gelişimle iner; ne kadar derine indikleri, dalga süreleri ve kül ölçülür.
import Foundation
struct KuyuSonuc { var derinlik = 0, kare = 0, kul = 0, kusursuz = 0, lutuf = 0, dalgaSure: [Int] = [], olduren = "", takildi = false }
/// Kabuğun yaptığı işi (lütuf ekranı, kat geçişi) bot yapar
func kuyuIn(_ kah: Kahraman, ilk: Int = 1, tohum: Int, dogru: Int, enCok: Int = 60 * 60 * 30, bak: ((Dunya) -> Void)? = nil) -> KuyuSonuc {
    var r = Rastgele(UInt64(tohum) &* 7919), s = Savasci(dogru: dogru, tohum: UInt64(tohum * 31 + 5)), son = KuyuSonuc(), sonGecis = 0
    func dunya(_ k: Kuyu, _ e: Dunya?) -> Dunya {
        let w = Dunya(tohum: UInt64(tohum * 977 + k.derinlik), sahne: 100 + KuyuVeri.bolum(k.derinlik), kah: e?.kah ?? kah); w.kuyu = k; w.nitKur(); w.o.can = w.nit.can; w.o.hak = w.nit.kacinHak
        if let e { w.o.can = max(1, min(e.o.can, w.nit.can)); w.o.ruh = e.o.ruh; w.o.iksir = e.o.iksir; w.o.silahlar = e.o.silahlar; w.o.elde = e.o.elde }
        w.o.gecikenCan = w.o.can; w.bolumKur(); w.hasarTut = true; return w
    }
    var w = dunya(Kuyu(ilk: ilk, rekor: 0), nil), yer = 0
    while son.kare < enCok, w.kuyu!.derinlik < 80 {
        son.kare += 1; yer = w.d.contains { $0.canli } ? yer + 1 : 0; if yer > 60 * 240 { son.takildi = true; son.olduren = "TAKILDI d\(w.kuyu!.derinlik) \(w.bolum!.v.no) oyuncu \(piksel(w.o.x)),\(piksel(w.o.y)) \(w.o.hal) \(w.o.silah): " + w.d.map { "\($0.tur) \($0.hal) \(piksel($0.x)),\(piksel($0.y)) zem \(piksel($0.zem)) can \($0.can * 100 / $0.enCok)% \($0.huy.map { "\($0)" } ?? "") bek \($0.bekleme)" }.joined(separator: " / "); break }
        if let i = w.istek {
            w.istek = nil
            if i == .lutuf { while w.kuyu!.faz == .sec { let l = w.kuyu!.secenek, c = l.firstIndex(of: .sayi(.nefes)) ?? r.arasi(0, l.count - 1); w.lutufAl(c); w.istek = nil; son.lutuf += 1 } }
            else if i == .kuyuKat { var k = w.kuyu!; k.derinlik += 1; k.gecildi = false; w = dunya(k, w) }
        }
        let onceki = w.kuyu!.faz
        var g = Girdi()
        if let q = s.savun(w) { g = q }
        else if let q = w.d.first(where: { $0.canli }), !w.d.contains(where: { $0.canli && abs($0.y - w.o.y) < px(44) }), q.y < w.o.y - px(30), w.o.yerde, w.o.zem > px(w.arena!.y0 + 20) { g.y = -1; g.basili = w.kare % 12 < 3 ? Girdi.zipla : 0 }      // hedef altta: platformdan in
        else if let i = w.d.indices.filter({ w.d[$0].canli && !w.d[$0].gorunmez }).min(by: { abs(w.d[$0].x - w.o.x) + abs(w.d[$0].y - w.o.y) * 2 < abs(w.d[$1].x - w.o.x) + abs(w.d[$1].y - w.o.y) * 2 }) { g = s.saldir(w, i) }
        if w.o.can * 100 < w.nit.can * 38, w.o.iksir > 0, w.o.hal == .yer, !w.d.contains(where: { $0.saldiriyor && abs($0.x - w.o.x) < px(90) }) { g.basili |= Girdi.iksir }
        w.adim(g); s.son = g.basili; bak?(w)
        if w.kuyu!.faz == .dovus, onceki == .bekle { sonGecis = son.kare }; if w.kuyu!.faz == .temiz, onceki == .dovus { son.dalgaSure.append(son.kare - sonGecis) }
        if w.o.hal == .olu { son.olduren = w.hasarKaydi.last.map { String($0.split(separator: "#")[0]) } ?? "?"; break }
    }
    son.derinlik = w.kuyu!.gecilen; son.kul = w.kuyu!.kul; son.kusursuz = w.kuyu!.kusursuz; return son
}
func kuyuDenetle(_ kez: Int = 12) {
    print("KUYU: üç gelişim × iki bot × \(kez) iniş")
    let ad = ["yeni başlayan", "yolun ortası", "son bölüm"], kah = [Kahraman(), beklenen(5, 1), beklenen(11, 2)]; var ort = [[Int]](repeating: [0, 0], count: 3), takilan = 0, takilanlar: [String] = []; let kilit = NSLock(); var satir = [String](repeating: "", count: 6)
    DispatchQueue.concurrentPerform(iterations: 6) { z in
        let l = (1...kez).map { kuyuIn(kah[z / 2], tohum: $0 + z * 50, dogru: z % 2 == 0 ? 74 : 100) }, d = l.map(\.derinlik).sorted(), n = d.reduce(0, +)
        var ol_: [String: Int] = [:]; for q in l { ol_[q.olduren, default: 0] += 1 }
        let ds = l.flatMap(\.dalgaSure)
        kilit.lock(); ort[z / 2][z % 2] = n * 10 / l.count; takilan += l.filter(\.takildi).count; takilanlar += l.filter(\.takildi).map(\.olduren)
        satir[z] = "   \(ad[z / 2]), \(z % 2 == 0 ? "orta" : "usta"): derinlik ort \(Double(n * 10 / l.count) / 10), en az \(d[0]), ortanca \(d[d.count / 2]), en çok \(d.last!) · iniş \(l.map(\.kare).reduce(0, +) / l.count / 60) sn, dalga \(ds.reduce(0, +) / max(1, ds.count) / 60) sn · kül \(l.map(\.kul).reduce(0, +) / l.count) · kusursuz \(l.map(\.kusursuz).reduce(0, +) * 10 / l.count)/10 · öldüren " + ol_.sorted { $0.value > $1.value }.prefix(4).map { "\($0.key) \($0.value)" }.joined(separator: ", ")
        kilit.unlock()
    }
    for s in satir { print(s) }; for s in takilanlar.prefix(12) { print("   ", s) }
    ol(takilan == 0, "hiçbir iniş takılıp kalmaz: \(takilan)")
    ol(ort[0][0] >= 30 && ort[0][0] <= 90, "yeni başlayan orta bot ilk bir iki kata iner: \(Double(ort[0][0]) / 10)")
    ol(ort[1][0] > ort[0][0] && ort[2][0] > ort[1][0], "gelişen daha derine iner")
    ol(ort[0][1] > ort[0][0] && ort[2][1] > ort[2][0], "iyi oynayan daha derine iner")
}
