// Maymun: ekrana rastgele dokunur, kolun tuşlarına rastgele basar, oyunu yarıda kapatıp açar. Oyun düşmemeli, sayılar sınırda kalmalı, hiçbir ekranda takılmamalı.
import Foundation
func maymunDenetle(_ kok: String, _ kez: Int = 24, _ dakika: Int = 6) {
    print("MAYMUN: \(kez) oyun × \(dakika) dk rastgele dokunuş ve kol")
    var y: [String: String] = [:]; for q in ((try? String(contentsOfFile: kok + "/Kaynak/gorsel.txt", encoding: .utf8)) ?? "").split(separator: "\n") { let p = q.split(separator: " "); if p.count > 1 { y[String(p[0])] = String(p[1]) } }
    let kilit = NSLock(), atlas = y, iz = ProcessInfo.processInfo.environment["IZ"] != nil; var kotu: [String: Int] = [:], gezilen: [Ekran: Int] = [:], sahneler = Set<Int>(), enCizim = 0, enYer = ""
    DispatchQueue.concurrentPerform(iterations: kez) { z in
        var r = Rastgele(UInt64(z * 101 + 7)), a = Ayarlar(), hata: [String: Int] = [:], gez: [Ekran: Int] = [:], sh = Set<Int>(), enC = 0, enS = ""
        if z % 4 != 0 { a.kah = beklenen(1 + z % 11, z % Kahraman.silahSayi); a.kah.basladi = true; a.kah.bolum = 1 + z % 11; a.kah.sunak = 0; a.kah.kul = 5000; a.kah.kuyuRekor = [0, 12, 27][z % 3] }
        a.kolDuzen = z % 2; a.oyun.zorluk = Zorluk.allCases[z % Zorluk.allCases.count]
        var O = Oyun(ayar: a, tohum: UInt64(z + 1)); if z % 4 == 2 { O.kuyuyaGir(KuyuVeri.baslar(27)[z % 5]) }; if z % 4 == 3 { O.git(0) }
        var kol = KolDurum(), parmak: [Int: (Int, Int)] = [:], ayni = 0, once: [Ekran] = [], kipKol = z % 3 == 1
        for kare in 0..<(60 * 60 * dakika) {
            if iz, z == Int(ProcessInfo.processInfo.environment["IZ"]!) { print(kare, O.yigin, O.w.sahne, O.w.o.hal); fflush(stdout) }
            if kipKol {
                if r.yuzde(12) { kol.tus = Set(KolTus.allCases.filter { _ in r.yuzde(12) }) }; if r.yuzde(6) { kol.x = [0, 0, 100, -100, 60][r.arasi(0, 4)]; kol.y = [0, 0, 100, -100][r.arasi(0, 3)]; kol.yx = r.arasi(-1, 1); kol.yy = r.arasi(-1, 1) }
            } else {
                if r.yuzde(9) {      // düğmelere daha sık, bazen boşluğa
                    let b = O.bolgeler(), id = r.arasi(0, 4); var p = (r.arasi(-5, EKRAN_G + 5), r.arasi(-5, EKRAN_Y + 5))
                    if !b.isEmpty, r.yuzde(70) { let q = b[r.arasi(0, b.count - 1)].k; p = (q.ortaX, q.ortaY) } else if O.ekran == .oyun, r.yuzde(80) { let d = DugmeAd.allCases[r.arasi(0, DugmeAd.allCases.count - 1)]; if d != .dur || r.yuzde(4) { let q = O.ayar.duzen.al(d); p = (q.x, q.y) } }
                    if O.ekran == .oyun, parmak.isEmpty, r.yuzde(50) { p = (r.arasi(20, 110), r.arasi(170, 230)) }
                    if let e = parmak[id] { _ = e; O.bitir(id) }; O.basla(id, p.0, p.1); parmak[id] = p
                }
                for (i, p) in parmak { if r.yuzde(20) { let q = (p.0 + r.arasi(-14, 14), p.1 + r.arasi(-14, 14)); parmak[i] = q; O.sur(i, q.0, q.1) } else if r.yuzde(5) { O.bitir(i); parmak[i] = nil } }
            }
            _ = O.adim(kol: kipKol ? kol : nil)
            if r.arasi(0, 4000) == 0 { O.kolBaglandi(!kipKol); kipKol.toggle(); kol = KolDurum(); for i in parmak.keys { O.bitir(i) }; parmak = [:] }
            if r.arasi(0, 6000) == 0 { O.duraklat() }
            if r.arasi(0, 9000) == 0 {      // uygulama kapandı, yeniden açıldı
                guard let d = try? JSONEncoder().encode(O.ayar), let k = try? JSONDecoder().decode(Ayarlar.self, from: d) else { hata["kayıt yazılmadı", default: 0] += 1; break }
                if k != O.ayar { func soz(_ a: Ayarlar) -> [String: String] { let j = (try? JSONSerialization.jsonObject(with: (try? JSONEncoder().encode(a)) ?? Data())) as? [String: Any] ?? [:]; var r: [String: String] = [:]; for (x, y) in j { if let z = y as? [String: Any] { for (p, q) in z { r[x + "." + p] = "\(q)" } } else { r[x] = "\(y)" } }; return r }; let a = soz(O.ayar), b = soz(k); hata["kayıt değişti \(a.filter { b[$0.key] != $0.value }.map { "\($0.key): \($0.value.prefix(60)) → \((b[$0.key] ?? "yok").prefix(60))" })", default: 0] += 1 }; O = Oyun(ayar: k, tohum: UInt64(kare)); parmak = [:]
            }
            let w = O.w, o = w.o; gez[O.ekran, default: 0] += 1; sh.insert(w.sahne)
            func bak(_ v: Bool, _ s: @autoclosure () -> String) { if !v { hata[s(), default: 0] += 1 } }
            bak(o.can >= 0 && o.can <= w.nit.can, "can \(o.can)/\(w.nit.can)"); bak(o.ruh >= 0 && o.ruh <= 500, "ruh \(o.ruh)"); bak(o.iksir >= 0 && o.iksir <= 9, "iksir \(o.iksir)"); bak(w.kah.kul >= 0 && O.ayar.kah.kul >= 0, "kül eksiye düştü")
            bak(o.silahlar.count >= 1 && o.silahlar.count <= 2 && o.elde < o.silahlar.count && o.elde >= 0, "silah \(o.silahlar) \(o.elde)"); bak(O.yigin.count >= 1 && O.yigin.count < 6, "yığın \(O.yigin)")
            if let b = w.bolum { bak(o.x > 0 && o.x < px(b.v.g * 16) && o.y > -px(80) && o.y < px(b.v.h * 16 + 60), "bölüm \(b.v.no) dışında \(piksel(o.x) / 16),\(piksel(o.y) / 16)") }
            ayni = O.yigin == once && O.ekran != .oyun ? ayni + 1 : 0; once = O.yigin; if ayni == 60 * 90 { hata["takıldı \(O.yigin)", default: 0] += 1 }
            if kare % 11 == 0 { let l = O.atlaslar, c = O.ciz(); if c.count > enC { enC = c.count; enS = "\(w.sahne) \(O.ekran) düşman \(w.d.count) parça \(w.parcalar.count) efekt \(w.efektler.count) mermi \(w.mermiler.count) alan \(w.alanlar.count) " + Dictionary(grouping: c, by: { $0.tur == .kutu ? "kutu" : String($0.ad.prefix(3)) }).mapValues(\.count).sorted { $0.value > $1.value }.prefix(9).map { "\($0.key) \($0.value)" }.joined(separator: " ") }; for q in c where q.tur == .gorsel { if let t = atlas[q.ad] { if !l.contains(t), t != "haritalar", !t.hasPrefix("silah_") {      // harita ekranı ve bırakılan silahın yankısı kendi görselini o an yükler
                 hata["\(w.sahne): atlas \(t)", default: 0] += 1 } } else { hata["görsel yok \(q.ad)", default: 0] += 1 } }; for b in O.bolgeler() where b.acik { bak(b.k.x0 >= -2 && b.k.x1 <= EKRAN_G + 2 && b.k.y0 >= -2 && b.k.y1 <= EKRAN_Y + 2, "\(O.ekran) düğmesi dışarıda") } }
        }
        kilit.lock(); for (k, v) in hata { kotu["\(z): " + k, default: 0] += v }; for (k, v) in gez { gezilen[k, default: 0] += v }; sahneler.formUnion(sh); if enC > enCizim { enCizim = enC; enYer = enS }; kilit.unlock()
    }
    ol(kotu.isEmpty, "sayılar sınırda, görseller yüklü, hiçbir ekranda takılma yok; \(sahneler.count) sahne, en çok \(enCizim) çizim (\(enYer)) \(kotu.sorted { $0.value > $1.value }.prefix(10).map { "\($0.key) ×\($0.value)" })")
    ol(Ekran.allCases.allSatisfy { [.son, .iade].contains($0) || gezilen[$0] != nil }, "her ekrana girildi (son ve iade kendi denetiminde), girilmeyen: \(Ekran.allCases.filter { gezilen[$0] == nil })")
}
