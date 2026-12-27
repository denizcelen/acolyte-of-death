// Işığın sahneye değdiği yerler: huzme, zemin kenarı, yansıma, hava parçacıkları, parlama, vinyet. Kural içermez; sayılar Veri/IsikVeri.swift.
extension Dunya {
    /// Fırtına Sırtı uçurumun görünüşünü paylaşır ama yağmurludur
    var isikHavasi: IsikHavasi { IsikHavasi.hepsi[bolum?.v.no == 8 ? "firtina" : (bolum?.v.tema ?? "mezarlik")] ?? IsikHavasi.hepsi["mezarlik"]! }
    /// Sabit ama dağınık sayı: parçacıkların yeri kayıt tutmadan her karede aynı çıkar
    static func dagit(_ i: Int, _ tuz: Int) -> Int { var z = UInt32(truncatingIfNeeded: i &* 7919 &+ tuz &* 104_729 &+ 13); z ^= z >> 15; z = z &* 0x2c1b_3c6d; z ^= z >> 12; z = z &* 0x297a_2d39; z ^= z >> 15; return Int(z & 0xffff) }
    static func sar(_ v: Int, _ n: Int) -> Int { let k = v % n; return k < 0 ? k + n : k }
    /// 0…2n…0 düzgün gidip gelen sayı: ışık ağır ağır soluklanır, titremez
    static func soluk(_ k: Int, _ n: Int) -> Int { let t = sar(k, n * 2); return t < n ? t : n * 2 - t }
    /// Karonun üstü gökyüzüne açık mı
    func gokAcik(_ h: Harita, _ tx: Int, _ ty: Int) -> Bool { for y in ty..<ty + IsikHavasi.gokKaro { if y >= h.h { return true }; if Harita.dolu(h.al(tx, y)) { return false } }; return true }

    /// Ayın ya da ufkun halesi: arka katmanların arasına girer, siluetler önünde açılır
    func gokHale(_ l: inout [Cizim], _ tm: Tema, _ pay: Int) {
        let v = isikHavasi; guard let a = tm.ay, v.gokGuc > 0 else { return }
        l.append(.isik("hale_0", a.x + Yerlesim.orta, a.y, saydam: v.gokGuc * pay / 100, ton: v.gok))
    }
    /// Tavandan ya da gökten eğik inen demetler: yeri haritaya bağlı, oyuncu zıplayınca oynamaz
    func huzmeCiz(_ l: inout [Cizim], _ kx: Int, _ zy: Int) {
        guard let h = bolum?.harita else { return }
        let v = isikHavasi, ara = IsikHavasi.huzmeAra, ay = tema.ay.map { $0.x + Yerlesim.orta } ?? 0
        for n in (kx / KARO / ara - 1)...((kx + EKRAN_G) / KARO / ara + 1) {
            let tx = n * ara + Dunya.dagit(n, 1) % 7; guard tx >= 0, tx < h.g else { continue }
            // görünen sütunda aşağıdan yukarı: yeterince yüksek her boşluğa bir demet
            var ty = max(0, (zy - EKRAN_Y) / KARO - 12); let son = min(h.h, zy / KARO + 12)
            while ty < son {
                if Harita.dolu(h.al(tx, ty)) { ty += 1; continue }
                let alt = ty; while ty < h.h, ty < alt + 12, !Harita.dolu(h.al(tx, ty)) { ty += 1 }
                if ty - alt >= IsikHavasi.huzmeBoy {
                    let g = v.huzmeGuc * (70 + Dunya.soluk(kare / 4 + n * 37, 30)) / 100
                    var c = Cizim.isik("huzme_\(Dunya.dagit(n, 2) % 2)", tx * KARO + 8 - kx, zy - ty * KARO, saydam: g, ton: v.huzme); c.ters = tema.ay != nil && tx * KARO - kx < ay; l.append(c)
                }
                while ty < h.h, !Harita.dolu(h.al(tx, ty)) { ty += 1 }
            }
        }
    }
    /// Bir noktaya düşen ışık: toplam güç ve en güçlü kaynağın rengi
    static func isikGucu(_ x: Int, _ y: Int, _ I: [IsikYeri]) -> (Int, UInt32) {
        var t = 0, en = 0, renk: UInt32 = 0
        for i in I { let R = IsikYeri.yaricap[i.boy] * 3 / 2, u = max(abs(i.x - x), abs(i.y - y)) + min(abs(i.x - x), abs(i.y - y)) / 2; if u < R { let g = i.guc * (R - u) / R; t += g; if g > en { en = g; renk = i.renk } } }
        return (t, renk)
    }
    /// Yürünen kenarların aldığı ışık: gökten düz bir çizgi, kaynakların yanında o kaynağın rengi. Cilalı zeminde altına yansıması uzar
    func zeminIsik(_ l: inout [Cizim], _ I: [IsikYeri], _ kx: Int, _ zy: Int) {
        let v = isikHavasi
        func parca(_ x: Int, _ Y: Int) { let (g, r) = Dunya.isikGucu(x + 4, Y - 4, I); if g > 3 { l.append(.isik("isikkenar_0", x, Y, saydam: min(78, g * 3 / 2), ton: r)) } }
        func yansi(_ i: IsikYeri, _ Y: Int) { let u = Y - i.y; if u >= 0, u < IsikYeri.yaricap[i.boy] { l.append(.isik("yansi_0", i.x, Y + 1, saydam: min(70, v.yansi * i.guc * (IsikYeri.yaricap[i.boy] - u) / IsikYeri.yaricap[i.boy] / 30), ton: i.renk)) } }
        guard let h = bolum?.harita else { for x in stride(from: 0, to: EKRAN_G, by: 8) { parca(x, zy) }; for i in I { yansi(i, zy) }; return }
        for tx in max(0, kx / KARO)...max(0, min(h.g - 1, (kx + EKRAN_G) / KARO)) {
            for ty in max(0, (zy - EKRAN_Y) / KARO)...max(0, min(h.h - 1, zy / KARO)) {
                let k = h.al(tx, ty); guard k != 0, k != Karo.diken.rawValue, !Harita.dolu(h.al(tx, ty + 1)) else { continue }
                let X = tx * KARO - kx, Y = zy - (ty + 1) * KARO
                if v.kenarGuc > 0, gokAcik(h, tx, ty + 1) { l.append(.isik("isikkenar_1", X, Y, saydam: v.kenarGuc, ton: v.kenar)) }
                parca(X, Y); parca(X + 8, Y)
            }
        }
        for i in I where i.x > 0 && i.x < EKRAN_G { let ty = (zy - i.y) / KARO, tx = (i.x + kx) / KARO; for y in stride(from: ty, through: max(0, ty - 6), by: -1) where Harita.dolu(h.al(tx, y)) { yansi(i, zy - (y + 1) * KARO); break } }
    }
    /// Havadakiler. on: karakterin önünde (seyrek), değilse arkasında. Kapalı yere yağmur ve kar girmez, hiçbiri taşın içinden geçmez
    func havaCiz(_ l: inout [Cizim], _ I: [IsikYeri], _ kx: Int, _ zy: Int, on: Bool) {
        let v = isikHavasi, h = bolum?.harita, W = EKRAN_G + 60, H = EKRAN_Y + 40, acikta = v.hava == .yagmur || v.hava == .kar
        for i in 0..<v.adet * EKRAN_G / Yerlesim.tasarim where (i % 4 == 0) == on {
            let a = Dunya.dagit(i, 3), b = Dunya.dagit(i, 4), hiz = 2 + a % 3; var dx = 0, dy = 0
            switch v.hava {
            case .yagmur: dx = -kare * (hiz + 1); dy = kare * (hiz + 1) * 3
            case .kar: dx = -kare * hiz / 3 + Dunya.soluk(kare / 3 + a, 14); dy = kare * hiz / 3
            case .kor: dx = Dunya.soluk(kare / 4 + a, 16); dy = -kare * hiz / 5
            case .damla: dy = kare * (hiz + 2)
            case .yaprak: dx = -kare * hiz / 2; dy = kare / 3 + Dunya.soluk(kare / 3 + a, 12)
            case .toz, .kul: dx = kare * (a % 2 * 2 - 1) / 9 + Dunya.soluk(kare / 9 + a, 10); dy = kare * (b % 3 - 1) / 12
            }
            let X = Dunya.sar(a + dx - kx, W) - 30, Y = Dunya.sar(b + dy + zy, H) - 20
            if let h {
                let tx = (X + kx) >> 4, ty = (zy - Y) >> 4; if Harita.dolu(h.al(tx, ty)) || acikta && !gokAcik(h, tx, max(0, ty)) { continue }
            } else if Y > zy { continue }
            // ışığın içinden geçen parlar, uzaktaki sönük kalır
            let (g, r) = Dunya.isikGucu(X, Y, I), renk = g > 10 ? r : v.havaRenk
            switch v.hava {
            case .yagmur: l.append(.isik("cizik_\(i % 3 == 0 ? 1 : 0)", X, Y, saydam: min(80, (on ? 34 : 26) + g * 2), ton: renk))
            case .damla: l.append(.isik("cizik_3", X, Y, saydam: min(80, 22 + g * 2), ton: renk))
            case .kar: if i % 5 == 0 { l.append(.isik("cizik_2", X, Y, saydam: min(90, 48 + g * 2), ton: renk)) } else { l.append(.kutu(X, Y, i % 3 == 0 ? 2 : 1, i % 3 == 0 ? 2 : 1, v.havaRenk, saydam: min(95, (i % 3 == 0 ? 50 : 66) + g * 2))) }
            case .kor: l.append(.kutu(X, Y, i % 6 == 0 ? 2 : 1, i % 6 == 0 ? 2 : 1, i % 3 == 0 ? 0xffd890 : v.havaRenk, saydam: 30 + Dunya.soluk(kare / 2 + a, 24) * 2))
            case .yaprak: l.append(.kutu(X, Y, (kare / 8 + i) % 3 == 0 ? 1 : 2, 1, v.havaRenk, saydam: min(85, 34 + g * 2)))
            case .toz, .kul: let s = (v.hava == .kul ? 20 : 8) + g * 2; l.append(.kutu(X, Y, 1, 1, renk, saydam: min(80, s))) }
        }
    }
    /// Karanlığın üstünde kalan parlama: kaynağın çekirdeği ve geniş yumuşak halesi. Kuyunun karanlık dalgasında söner
    /// Oyuncuya yakın kaynakta kısılır: dövüşün üstü ışıkla örtülmez. Vuruş ışıkları burada yoktur, onlar zaten bir an parlar
    func parlamaCiz(_ l: inout [Cizim], _ I: [IsikYeri], _ ox: Int) {
        guard karartma == 0 else { return }
        for i in I where !i.etki {
            let y = sinirla(30 + (abs(i.x - ox) - 40) * 7 / 10, 30, 100)
            l.append(.isik(["hale_2", "hale_1", "hale_0"][i.boy], i.x, i.y, saydam: min(60, i.guc * IsikHavasi.hale * (i.boy == 0 ? 2 : 1) * y / 10_000), ton: i.renk))
            if i.boy == 1 { l.append(.isik("hale_2", i.x, i.y, saydam: min(60, i.guc * IsikHavasi.parlama * y / 10_000), ton: i.renk)) }
        }
    }
    func vinyetCiz(_ l: inout [Cizim]) { let v = isikHavasi; l.append(.gorsel("vinyet_0", (EKRAN_G - Yerlesim.enCok) / 2, 0, saydam: v.golgeGuc).tonla(v.golge, 100)) }
}
