// İpuçlarının akışı: sıradaki uygun ipucu, süresi, kayda işlenmesi. Metin ve koşullar Veri/IpucuVeri.swift'te.
struct Ipucu { let satir: IpucuSatir, kare: Int }
extension Oyun {
    /// Her oyun karesinde: yapılanlar işaretlenir, gereken ipucu açılır. Tabela, bildirim ve bölüm adı önceliklidir.
    func ipucuAdim(_ g: Girdi) {
        guard w.test == nil, let b = w.bolum else { ipucu = nil; return }
        if g.x != 0 { yuruKare += 1 }
        asagiKare = g.y < 0 && w.o.yerde && w.harita?.altindaki(w.o.x, w.o.y, px(6)) == .tek ? asagiKare + 1 : 0
        for q in IpucuVeri.hepsi where ayar.ipucu[q.kod, default: 0] != IpucuVeri.bitti && q.oldu(self) { ayar.ipucu[q.kod] = IpucuVeri.bitti; ayarDegisti = true; if let i = ipucu, i.satir.kod == q.kod { ipucu = Ipucu(satir: i.satir, kare: max(i.kare, IpucuVeri.sure - 12)) } }
        if ipucuAra > 0 { ipucuAra -= 1 }
        guard b.yaziKare == 0, b.bildirimler.isEmpty, duyuru == nil, b.adKare < 20, b.bossKare == 0, w.o.hal != .olu else { return }
        if let i = ipucu { if i.kare + 1 >= IpucuVeri.sure { ipucu = nil; ipucuAra = IpucuVeri.ara } else { ipucu = Ipucu(satir: i.satir, kare: i.kare + 1) }; return }
        guard ipucuAra == 0, w.kare % 6 == 0, let q = IpucuVeri.hepsi.first(where: { ayar.ipucu[$0.kod, default: 0] < IpucuVeri.enCok && $0.gerek(self) }) else { return }
        ayar.ipucu[q.kod, default: 0] += 1; ayarDegisti = true; ipucu = Ipucu(satir: q, kare: 0)
    }
}
