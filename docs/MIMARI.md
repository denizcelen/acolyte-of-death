# 🏗️ Mimari ve bütçe
## Üç katman
1. **`Cekirdek/`** saf Swift, hiçbir Apple kütüphanesi yok, tam sayı ya da sabit adımlı 60 Hz benzetim, tohumlu rastgelelik. Girdi: kare başına düğme durumu. Çıktı: durum + **çizim listesi** (görsel adı, x, y, yön, renk, katman) + ses/titreşim olayları.
2. **`App/`** çizim listesini SpriteKit'e basar, dokunuşu girdiye çevirir, ses ve titreşim çalar. Oyun kuralı içermez. Menüler SwiftUI ya da aynı piksel çizim; oyun içi HUD piksel.
3. **`arac/`** aynı çizim listesini burada PNG/GIF'e basar.

**Neden:** Bu makinede iPhone benzetimi yok, Mac derlemesi ~11 dk bekletir. Çizim listesi sayesinde dövüş burada kare kare **görülür**, botlar binlerce dövüş oynar, her dövüş girdi kaydından birebir tekrarlanır (hata = kayıt dosyası).
Fizik için SKPhysics kullanılmaz: kendi dikdörtgen çarpışman, belirlenimci.

## Çizim
- Sahne 1334/3 × 250 birim, görünüm tam 3 fiziksel piksele büyütür. Bütün dokular `.nearest`; her konum çizimden önce tam piksele yuvarlanır.
- `SKEmitterNode` kullanma: parçacık dokusunda `.nearest` etkisiz kalıyor (K). Kendi kare parçacık havuzun olsun.
- Vuruş kutusu ve durum açıkken çizen deneme kipi ilk günden bulunur.
- Yön: yalnız yatay (sol ve sağ). Başka telefonda oran bozulmaz, kenarda manzara genişler.

## Görsel üretim: 3D iskelet → piksel (denendi)
`arac/piksel.py` çalışan örnektir: parça gövde, eklem açılarıyla poz, kenar yumuşatmasız küçük basım, 3 ton, dış çizgi. Bu makinede **36 kare 0,7 sn**. Aynı pozlar tırpan, mızrak ve baltayla çalıştı (`docs/yontem-denemesi.png`). Dead Cells de 3D modeli küçük boyutta, kenar yumuşatmadan basar (K).
- Zırh ve düşman = aynı iskelete başka parça. Yeni hareket = yeni poz satırı.
- Eklem pozları ana kareler; ara kareler vuruşun hızına göre eklenir. Hazırlık ve bitiş uzun tutulur, etkin an 1–2 kare + çizilmiş silah izi.
- Bilinen sorunlar: ara karelerde **titreyen piksel** (kök ve başı tam piksele kilitle, kareleri 2–5 benzetim karesi tut, elle düzeltme haritası) · uzun silah yere bakan pozda kareden taşar: silaha kendi pozu gerekir · yüz çizilmezse boş durur.
- Zemin ve arka plan: karo + 3–4 paralaks katman; aynı palet betiğinden geçer.
- Hazır paket gerekirse yalnız lisansı sayfasında açıkça CC0 yazan, `KAYNAK.md`'ye bağlantısıyla. Öncelik özgün üretim.

## Bütçe (SE 3)
| Kalem | Sınır |
|---|---|
| Kare | 60 fps; en kalabalık odada benzetim + çizim ≤8 ms, 25 ms üstü kare dakikada ≤2 |
| Bellek | ≤250 MB; yalnız takılı donanımın ve o bölgenin dokuları yüklü |
| Düğüm / parçacık | ≤500 / ≤250 |
| IPA | ≤80 MB |
| Isınma | 20 dk oyunda telefon ısınmaz (yalnız Deniz ölçebilir) |

## Kayıt
Sürüm numaralı JSON, önce yeni dosyaya yazıp yer değiştirir, son 2 yedek durur. Bozuk kayıtta yedekten açılır.
## Ses
Kod ile üretilen ya da CC0. Karşılama çanı oyunun imzasıdır, en çok emek ona. Kullanıcının müziği çalıyorsa oyun müziği susar.
