# 📍 DURUM (en yeni üstte; kısa tut)
**Şimdi:** Aşama 0 kapısı geçildi, Aşama 1 (dövüş odası) Deniz'in denemesine hazır. **Sıradaki:** Deniz'in geri bildirimi; o gelene kadar ses, araç, görsel hattı, bölge taslakları, ağaç verisi. Yeni silah ve bölge "dövüş olmuş" sözünden sonra.

## Bekleyen
- [ ] Deniz: telefonda his ayarı, düğmeler, karşılama zamanı, tur 4–6 zorluğu, ses ve titreşim.

## Ne var
- Dövüş: tırpanın 12 hareketi, saklama ve iptal, karşılama, kaçınma, Son Vuruş, Büyük Hasat, Ruh, iksir, 3 zorluk. Düşman: Ayaklanan, Kalkanlı, Kemik Okçu, kukla. His odası + 6 tur, ölünce tur başı.
- Hazır bekleyen veri (oyuna bağlı değil): 3 yol ağacı (`Veri/AgacVeri`), 5 bölgenin 74 oda taslağı (`Veri/BolgeVeri`; yalnız kuralları denetlendi, hiçbiri oynanmadı; 2–5. bölge tehdit puanları benim önerim).
- `test/calistir.sh` (tekrar, 5 bot, zorluk, işkence, hız) · `arac/kare.sh` (PNG/GIF) · `arac/uret/` (görsel, ses, müzik).

## Denenen ve görülen (24 Ara)
- Burada: 30 kayıt × 3000 kare birebir aynı. Bot ölçütleri (§9) tırpanla geçti: usta karşılama %85, hasarı basanın %11'i, süresi %56'sı; tepkisiz vuruş 0, görülmeden hasar 0, sonsuz kombo 0/60. Orta bot tur 4/5/6 ölme %11/%9/%15; kipler Sakin %1 < Çırak %8 < Usta %13 (tur 4–6, dolu canla). Rastgele düğmeyle 216.000 karede sınır dışı durum 0; eski ve eksik kayıt açıldı.
- Tırpanın her vuruşuna ve üç düşmanın saldırılarına kare kare bakıldı; hafif ile ağır gri tonda ayrılıyor.
- Mac (2. derleme, yayımlanan IPA): SONUC PASS, çökme yok, benzetimde 60 fps, 870 karede uzun kare 0, kare başına 0,20 ms; 6 ekrana bakıldı, beyaz açılış ekranı düzeldi. IPA indirilip açıldı: kimlik, yatay yön ve 88 ses dosyası yerinde.
- Açılışta donma yok: 3. derlemede 960 ekran karesine 964 benzetim karesi düştü (tur 6, benzetim).

## Kararlar
- 24 Ara · Ad (Deniz): Acolyte of Death. Odak: dövüş, vuruş hissi, düşman, bölüm, hafif zorluk; hikâye sonra.
- 24 Ara · Yan görünüm, silah kuralları, bölge ve düşman listesi: Fletcher'ın önerisi, denge için serbestçe ayarlanır.
- 24 Ara · Görseller Blender yerine kendi numpy çizicimizle: kurulum yok, bütün set 7 sn.
- 24 Ara · Büyük Hasat için ayrı Ruh düğmesi: kaydırmayla karışmasın.
- 24 Ara · Ayaklanan 8, Kalkanlı 11, Okçu 5 HV; Ayaklanan'a çift pençe, Kalkanlı'ya çakma eklendi: yalnız Saldır'a basan bot fazla rahattı.
- 24 Ara · Usta bot süresi, düşman 80 piksel içindeyken geçen karelerle ölçülür (yürüme ve dalga bekleme sayılmaz). Ölçütün tanımını ben seçtim.
- 24 Ara · Müzik erken yapıldı (Aşama 2'deydi): beklerken izin verilen ses işi.
- 24 Ara · Dövüş ekranın biraz solunda; altında biri olan düğme solar: sağdaki düşman düğme altında kalıyordu.
- 24 Ara · Kaçınmadan çıkan vuruş, çubuk ileri basılı olsa da yakındaki düşmana döner: içinden geçtiğin düşmana karşı saldırı boşa gitmesin.

## Hiç denenmedi
- Gerçek telefon: dokunma hissi, titreşim, ısınma, pil, gerçek fps. Sesler ve müzik **kulakla dinlenmedi**, yalnız sayıyla bakıldı.
- Telefon araması ya da başka uygulamayla kesilince sesin geri gelmesi.

## Dersler (önceki oyundan)
- `swiftc -frontend -parse` ad çakışmasını görmez; aynı işlevde iki kez aynı ad 7 dakikalık derlemeyi düşürdü.
- SwiftUI: kapanırken solan pencere hemen açılırsa eski `@State` ile dirilir; `.id(numara)` ver.
- Ekran çekiminde "ilk açılış" gerçekten boş kayıtla ve en başta çekilir.
- Sonraki bölgenin görseli ve müziği önceden arka planda yüklenir.
- Pencere açıkken oyun sahnesi çizimi durur.

## Geçmiş
- 2026-12-24 · Aşama 0 ve 1 yazıldı: çekirdek, 3 düşman, görsel + ses + müzik üretimi, uygulama, botlar.
- 2026-12-24 · Araştırma, tasarım ve araçlar kondu. Denendi: `arac/piksel.py` (36 kare; başlıklı çırak, tırpan + mızrak + balta).
