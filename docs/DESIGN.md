# 🎨 DESIGN.md: Deniz'in gözü
Deniz'in söylediği ya da onayladığı şey burada; çelişirse son sözü geçerli.

## Deniz'in sözü (24 Ara 2026)
"Yan tutulan, biraz daha piksel art sanat tasarımına sahip bir rol yapma oyunu… dövüş mekaniklerinin çok iyi olmasını istiyorum… telefondaki olabilecek en iyi dövüş mekaniklerine sahip… karakterimizi ayrı ayrı geliştirebildiğimiz… telefonda da rahat rahat oynansın… grafik olarak telefona çok yük bindirmeyecek… İnanılmaz mekanikleri olmalı. Oyun bir derinliği olmalı."

"Oyunun adı Acolyte of Death… Şimdilik hikâyeyi çok sallama; mekaniklere, bölümlere, düşman tiplerine, hafif zorlayıcı olmasına ve özellikle de dövüş mekanikleri ve vuruş hissine odaklan."

## Kesin (önceki oyundan da bilinen)
- **Telefon:** Deniz'inki iPhone SE 3 (yatay 667×375 nokta, 1334×750 piksel, 60 Hz, çentiksiz, iOS 26.5). Kullanıcı testi için bütün iPhone boyları, iOS 16 ve üstü: çentik, ada ve yuvarlak köşe altına gösterge ya da düğme girmez.
- **Erişilebilirlik:** kırmızı-yeşil ayrımına dayanma. Tehlike, tür, eşya, durum etkisi yalnız renkle ayrılmaz: **şekil + parlaklık + ses** de söyler.
- **Işık:** göz almasın. Büyük beyaz parlama ve titreşen ışık yok; vuruş parlaması yalnız vurulanın üstünde ve en çok 3 kare.
- **Yok:** böcek/akrep/örümcek, kil ya da Wallace-Gromit görünümü, her yaratıkta aynı göz, boncuk göz.
- **His:** saatlerce başından kalkılmayan oyun; ne çok zor ne çok kolay.

## Piksel dili (Fletcher'ın önerisi; ilk IPA'da Deniz bakar)
- İç çözünürlük **445×250**, SE'de tam **3 kat**. Uzun ekranda 250 satır aynı kalır, genişlik 541–544 olur (`docs/MIMARI.md` "Telefon boyları"). Ara değerli büyütme, döndürülmüş piksel, karışık piksel boyu yok; kamera tam piksele oturur.
- Karakter ~50 piksel (ekran yüksekliğinin beşte biri). Boss 90–160 piksel.
- Her malzeme 3 ton + koyu dış çizgi. Arka plan karakterden düşük karşıtlıkta; oyuncu ve düşman her zemin üstünde ilk bakışta seçilir.
- Bölge başına tek ana renk ailesi. Canlı ama yormayan; gece tonları mor-lacivert.
- Türkçe harfli (ğ ü ş ı ö ç İ) piksel yazı; telefonda en az 11 nokta yükseklik.
- Yöntem denemesi: `docs/yontem-denemesi.png` (aynı hareket, üç silah). Bu kalite **taban**, hedef değil: yüz, pelerin, silah izi, ikinci hareket daha iyi olmalı.
- **Karakter:** başlıklı, tırpanlı ölüm çırağı; yüz karanlık, iki göz ışığı. Silüetinden tanınır (sivri başlık + kavisli ağız). Ton: karanlık ama kasvetli değil; soluk kemik, mor gece, camgöbeği ruh ışığı.
- Kan yerine kemik kıymığı, kül ve ruh ışığı.
