# 🗺️ Bölümler, karşılaşmalar ve zorluk
Yan görünüm, elle tasarlanmış birbirine bağlı odalar. Her oda ya **dövüş**, ya **hareket**, ya **ödül**, ya **nefes**; ikisini birden yarım yapan oda yok.

## Oda kuralları
- Dövüş alanı ≥1,2 ekran geniş, tavanı kaldırma ve hava kombosuna yeter. Kamera dövüşte kilitlenir ya da çok yavaş kayar.
- **Zemin dövüşün parçası:** itince çarpan duvar, düşüren kenar, kırılan sütun, sallanan fener. Bölge başına 2 etkileşim; oyuncuya da düşmana da işler.
- Oda 60–120 sn. Girişte her düşman görünür ya da sesi duyulur; arkadan doğan yok.
- Dalga en çok 3; yenisi, öncekinin son düşmanı kalınca gelir (boş bekleme yok).
- Oyuncu her zaman bir sonraki kapıyı ya da ışığını görür. Harita kestirmeyle kampa döner.
- Ölünce odanın başı, yükleme ≤1 sn. Her odada otomatik kayıt, arkaya atınca kaldığı yerden.

## Karşılaşma bütçesi
Tehdit puanı `DUSMANLAR.md`'de. Oda bütçesi: bölge 1'de 3 → 9, her bölgede +2 başlar. Aynı anda ekranda en çok 5 düşman (boss dışında).
- Yeni tür: önce **tek başına** (tanıt) → bildik türle (birleştir) → zor zeminde (sına). Üçü de olmadan başka yeni tür gelmez.
- İyi karşılaşma iki farklı soruyu aynı anda sorar (Kalkanlı + Kemik Okçu). Aynı türden 4'lü yığın tasarım değildir.
- Her 3 dövüş odasından sonra 1 nefes odası. Zorluk testere dişi gider: yüksel, bırak, daha yükseğe.

## Bölge 1: Ayaklanan Mezarlık (14 oda)
| # | Tür | İçerik | Bütçe |
|---|---|---|---|
| 1 | hareket | Yürü, zıpla, kaçın; kırılan haçlar vuruş hissini ilk 10 saniyede verir | 0 |
| 2 | dövüş | 1 Ayaklanan, sonra 2 | 3 |
| 3 | dövüş | Kalkanlı tek; karşılama öğretilir (yavaş, tekrar eden) | 2 |
| 4 | **kamp** | his odası, demirci kapalı | – |
| 5 | dövüş | 2 Ayaklanan + Kalkanlı | 4 |
| 6 | dövüş | Kemik Okçu yüksekte; kırılan sütun | 4 |
| 7 | ödül | sır: ikinci silah (Çift Hançer) + silah değiştirme denemesi | – |
| 8 | dövüş | 2 çift Mezar Tazısı, 2 dalga | 4 |
| 9 | dövüş | Kalkanlı + Okçu + Ayaklanan | 5 |
| 10 | **ara boss** | Mezar Bekçisi → demirci açılır, kampa kestirme | – |
| 11 | dövüş | Kazmacı tek, düşüren kenarlı zemin | 4 |
| 12 | dövüş | Ağıtçı + 3 Ayaklanan + Okçu | 8 |
| 13 | nefes | Mızrak, iksir, boss kapısı önünde kayıt | – |
| 14 | **boss** | Ölmeyen Kont | – |

## Bölge 2–5 (her biri 12–16 oda, aynı ritim)
| Bölge | Zemin kuralı | Dövüşü nasıl değiştirir |
|---|---|---|
| 2 Kemik Ocağı | dar koridor, kor ızgara, sallanan zincir | itme ve duvara çarpma öne çıkar |
| 3 Batık Manastır | kaygan buz, yükselen su | kayarken vurmak, zıplama zamanı |
| 4 Darağacı Uçurumu | dikey odalar, rüzgâr, ip | hava dövüşü |
| 5 Ölümsüzler Sarayı | aynalı salon, eski bölgelerin kuralları birlikte | düzen ve silah çiftinin sınavı |

## Zorluk: hafif zorlayıcı
Hedef duygu: "bir daha denersem olur". Varsayılan kip **Çırak**. Orta bot = 350 ms gecikme, doğru savunmayı %65 seçer (gerçek oyuncunun kaba vekili).
| Ölçüt (Çırak, orta bot, 200 deneme) | Hedef |
|---|---|
| Sıradan odada ölme | %8–15, bölge sonunda ≤%25 |
| Ara boss, geçene kadar deneme (ortanca) | 2–3 |
| Boss, geçene kadar deneme (ortanca) | 3–5; hiçbiri >8 değil |
| Oyuncunun kaldırdığı vuruş | sıradan 6–7, ağır 3–4 |
| İksir | 3, kampta ve boss kapısında dolar |
| Art arda iki oda arası zorluk sıçraması | ölme oranında ≤12 puan |

- **Sakin:** alınan hasar −%35, karşılama 18 kare. **Usta:** 2 yakın jeton, yeni saldırı dizilimleri; hazırlık süreleri aynı.
- Aynı boss'ta 5 ölümden sonra bir kez, küçük yazıyla Sakin önerilir. Gizlice kolaylaştırma yok.
- Zorluk **can şişirerek** artırılmaz: yeni birleşim, yeni zemin, yeni soru.
- Bot oranı yalnız ön elemedir; son söz telefondaki oyuncunun. Deniz'in takıldığı oda ve boss `DURUM.md`'ye yazılıp ayarlanır.
