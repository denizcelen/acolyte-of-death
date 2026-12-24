# 📍 DURUM (en yeni üstte; kısa tut)
**Şimdi:** tasarım, kurallar ve araçlar hazır; oyun kodu yok. **Sıradaki: Aşama 0** (`docs/YOL.md`).

## Bekleyen
- [ ] Aşama 0: Xcode projesi, çekirdek, çizim listesi, `arac/kare`, `test/calistir.sh`, `cekim.sh`, ilk `[ipa]` derlemesi.

## Kararlar
- 24 Ara · Ad (Deniz): Acolyte of Death. Odak: dövüş, vuruş hissi, düşman, bölüm, hafif zorluk; hikâye sonra.
- 24 Ara · Yan görünüm, silah kuralları, bölge ve düşman listesi: Fletcher'ın önerisi, denge için serbestçe ayarlanır.

## Hiç denenmedi
- `derle.sh`, `bekle.sh`, `.github/workflows/ipa.yml`: önceki oyunda çalışan hâlinden adları değiştirilerek alındı, bu repoda hiç çalışmadı. `cekim.sh` ve Xcode projesi yok; aşama 0'da yazılacak.
- Gerçek telefon: hiçbir şey.

## Dersler (önceki oyundan)
- `swiftc -frontend -parse` ad çakışmasını görmez; aynı işlevde iki kez aynı ad 7 dakikalık derlemeyi düşürdü.
- SwiftUI: kapanırken solan pencere hemen açılırsa eski `@State` ile dirilir; `.id(numara)` ver.
- Ekran çekiminde "ilk açılış" gerçekten boş kayıtla ve en başta çekilir.
- Sonraki bölgenin görseli ve müziği önceden arka planda yüklenir.
- Pencere açıkken oyun sahnesi çizimi durur.

## Geçmiş
- 2026-12-24 · Araştırma, tasarım ve araçlar kondu. Denendi: `arac/piksel.py` (36 kare; başlıklı çırak, tırpan + mızrak + balta).
