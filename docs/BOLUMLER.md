# 🗺️ Bölümler, karşılaşmalar ve zorluk
Yan görünüm, elle çizilmiş, birbirine bağlı **12 bölüm** (Sığınak + 11), isteğe bağlı **iki alan** ve gerçek sonun arenası. Haritalar metindir: `Cekirdek/Veri/Haritalar.swift` (dili `BolumVeri.swift` başında), görseli `python3 arac/bolum.py [no…]` basar.

| No | Bölüm | Boss | Ödül | Dövüşü değiştiren şey |
|---|---|---|---|---|
| 0 | Sığınak | – | sunak, bütün yolların kavşağı | – |
| 1 | Açık Mezarlık | Mezar Bekçisi | Çift Hançer, Tokmak | temel: karşıla, kaldır, arkadan vur |
| 2 | Kontun Mahzeni | Ölmeyen Kont | Mızrak, **Duvar Tırnağı** | dar koridor, sallanan balta |
| 3 | Kemik Ocağı | Örs Kardeşler | Zincirli Tırpan, Kor Özü | alev bacası, duvara çarptırma |
| 4 | Kor Kuyusu | Ocak Anası | Kemik Yumruk, **Ruh Kanadı** | dikey tırmanış |
| 5 | Donuk Avlu | Zangoç | Yay, **Cenaze Çanı** (boss), Buz ve Çan Özü, mühür | kaygan buz, sarkıt |
| 6 | Batık Manastır | Boğulmuş Başrahip | mühür | halka saldırılar, zıplama zamanı |
| 7 | Darağacı Uçurumu | Celladın Gölgesi | **Tabut Kalkanı** (sandık), Kan Özü, mühür | yüksek hava dövüşü, düşme |
| 8 | Fırtına Sırtı | Fırtına Atlısı | mühür | rüzgâr |
| 9 | Saray Kapısı (3 mühür ister) | Eski Çırak | **Ruh Feneri** (sandık), yol puanı, taş | düello eden düşmanlar |
| 10 | Aynalı Salon | dört arena art arda, sonunda **Ayna** (kendi sunağı var) | Ölüm Yemini | bütün bölgelerin düşmanı karışık |
| 11 | Ölümsüz Taht | Ölümsüz Kral | son | öğrenilen her şey |
| 22 | **Kemiklik** (isteğe bağlı; Sığınak'ın altı, kapı 8) | – | tılsım **Yalan Dişi** | sandığa güven: kapağı kıpırdayan ısırır |
| 23 | **Sessiz Kule** (isteğe bağlı; Donuk Avlu'nun sonu, kapı 3) | – | tılsım **Sessizlik Yemini** | yeteneğin sustuğu halkalar |
| 24 | **Son Mühür** (Kral'ın ardı, dört mühür ister) | **Taçsız** | gerçek son | dört eski boss'un kuralı art arda |

Sıra: 0→1→2→3→4→0; Sığınak'tan 5–6 ve 7–8 kolları **istenen sırayla**; üç mühürle 9→10→11. Kestirmeler açık kalır. Beceriyle açılan yerler (duvardan sıçrama, çift zıplama) geri dönüşü ödüllendirir.

**Dört mühür:** Zangoç, Başrahip, Gölge ve Atlı birer mühür taşır. Herhangi üçü saray kapısını, dördü Kral'ın ardındaki kapıyı açar. Oradaki **Taçsız** yenilince gerçek son gelir (`Oyun.sonaGel(gercek:)`, kayıtta `*gercek`); dördüncüsü olmadan da oyun Kral'la biter.

**Numaralar:** 12–21 kuyunun haritalarıdır, 22–24 yolculuğun. Yolculuğun yerleri `BolumVeri.yolculuk`; ek yerlerin zorluğu `BolumVeri.derece` (22 → 5, 23 → 6, 24 → 12).

## Silah kapıları (`Veri/GizliVeri.swift`, `Dovus/Gizli.swift`; haritada `engel`, `halka`, `yuva` satırları)
Her yeni silah eski bölümlerde gizli bir yer açar; hiçbiri ana yol için gerekmez. Yanına gelince ne istediği yazar, yanlış silah yalnız tıkırdar, bir kez açılan açık kalır.
| Silah | Kapı | Nasıl | Yeri |
|---|---|---|---|
| Tokmak | çatlak zemin | ağır vuruş | 0, 1 |
| Çift Hançer | dikişli perde | dört kesik | 1 |
| Mızrak | derin yuva | yuvanın üstünde zıpla: sırık gibi atar | 2, 10 |
| Zincirli Tırpan | ruh halkası | yukarı + saldır (havada yalnız saldır): zincir çeker | 2, 8 |
| Kemik Yumruk | kemik duvar | beş yumruk | 3 |
| Yay | gözlü kapı | karşıdaki nişana ok | 4, 11 |
| Cenaze Çanı | titreşen kapı | dört vuruş, tempoda iki | 4, 5 |
| Ruh Feneri | gölge duvarı | hayalet vuracak | 6 |
| Kemik Testere | kemik parmaklık | altı diş | 7 |
| Tabut Kalkanı | boş mezar | önünde siper tut | 9 |

**Yalnız burada görülen düşman:** 2 Kan Uşağı · 3 Körükçü · 4 Asılı Madenci · 5 Donmuş Nöbetçi · 6 Dipteki · 7 İpteki · 8 Yıldırımcı · 9 Sancaktar · 10 Yansıma · 11 Soytarı. Her biri önce tek başına gezerken, sonra arenada (11'de yalnız gezer). Bölüm 4–11'de birer **adlı seçkin**, çoğu yan yolda ya da sandık önünde. `docs/DUSMANLAR.md`

## Kurallar
- Dövüş alanı ≥1,2 ekran geniş, tavanı hava kombosuna yeter. Arena kapanınca dalga gelir; en çok 3 dalga, ekranda en çok 5 düşman (boss dışında).
- **Sunak** Salt and Sanctuary'deki gibi: iyileştirir, iksiri doldurur, düşmanları geri getirir; seviye, yol ağacı, donanım, dövme ve sunaklar arası geçiş orada.
- Ölünce son sunak; kül düştüğün yerde kalır, geri alınır. Bir daha ölürsen gider.
- Yeni tür önce **tek başına**, sonra bildik türle, sonra zor zeminde. İyi karşılaşma iki farklı soru sorar.
- Her silah, tılsım, öz ve beceri dünyada **tam bir kez** bulunur (`test veri`); Kemik Testere kuyunun 15. derinlik ödülüdür. Yerini çoktan geçmiş eski kayıt yeni silahı açılışta alır (`Kahraman.sonradan`). İksir 3 → 6 şişe.
- **Ana yol (29 Ara):** 11 bölümün her biri uzadı; eklenen her parça bir karşılaşma, yerlinin öğretildiği oda, platform bölümü ya da gizli yer. Sunak ile boss arası uzamadı. `test harita` girişten boss'a en kısa süreyi yazar.
- Bir haritayı değiştirince: `python3 arac/bolum.py <no>` · `test/calistir.sh veri harita adil imza`.

## Dipsiz Kuyu (sonu olmayan kip; `Veri/KuyuVeri.swift`, `Dovus/Kuyu.swift`)
Sığınaktaki kuyudan ya da açılış ekranından girilir. Dalga → üç lütuftan biri → dalga; her 5. dalga boss çukuru, sonra yeni kat (Mahzen, Ocak, Boğulmuş, Rüzgarlı, Aynalı; sonra baştan, karışık düşman ve boss'larla).
- **Lütuf** (78 tane): yol ağacı davranışı, tılsım, öz, silah ya da güç. Yalnız o iniş boyunca sürer. Boss'tan sonra büyük güç. Kül verip üç seçeneği değiştirebilirsin.
- **Küme:** her güç ağacın dokuz sütunundan birine ya da öze bağlıdır (`KumeVeri`). Kümede ikinci güçten başlayarak her yenisi **bütün kümeyi %35 büyütür** ve kümenin kendi sayısını artırır (Hava: havadaki hasar, Kaçış: kaçınma dolumu…). Ağaçtan düğümü ya da takılı tılsımı olan küme bir önde başlar; seçenekler yarıdan biraz çok başlanmış kümeden gelir. Kart altta kümeyi ve kaçıncı olduğunu gösterir. Kaynağı olmayan üst güç (Son Görev, Ölüler Safı, Kan Borcu) kaynağını da getirir.
- **Olay dalgası:** her katın üçüncüsü, derinde bazen dördüncüsü de: **sürü** (çok ve ince; külü iki kat) · **düello** (tek ve sert; ödülü büyük güç) · **karanlık** (yalnız fenerin; ödülü iksir). Üstteki sayaçta altın renkli.
- **Seçkin** düşman 3. derinlikten sonra, beş huy (`docs/DUSMANLAR.md`). Bölgesel türler kendi katlarının havuzunda (uşak 3., körükçü 7., madenci 8., nöbetçi 12., dipteki 13., ipteki 17., yıldırımcı 18., sancaktar 22., yansıma ve soytarı 23. derinlikten sonra). Hiç yara almadan geçilen dalga bir Ruh ve çift kül verir.
- Düşünce sonuç ekranı gelir; **toplanan kül kalır**. İlk kez inilen 5, 10, 15, 20, 25, 30, 40 ve 50. derinlik kalıcı ödül verir; geçilen katın altından başlanabilir, atlanan kat başına iki lütuf.
- **Yarım kalan iniş kaybolmaz** (`Dovus/KuyuKayit.swift`): dalga başında, dalga bitince ve lütuf seçince yazılır; açılışta İNİŞE DEVAM ET. Dalganın ortasında çıkılırsa o dalga baştan, eksilen can ve iksirle gelir. Düşünce kayıt silinir.
- Botla ortalama derinlik (orta / usta): yeni başlayan 9 / 15 · yolun ortası 12 / 32 · son bölüm 21 / 48. Orta botta iniş 3–7 dk; hep kaçan bot işareti okuyanın yarısı kadar iner.
- Haritaları 12…21 numaralı bölümlerdir (kat, çukur, kat…): kapısız, tek arena. Yolculuk ve harita denetimi onları saymaz (`KuyuVeri.kuyuMu`).

## Zorluk: hafif zorlayıcı
Hedef duygu: "bir daha denersem olur". Varsayılan kip **Çırak**. Orta bot = 350 ms gecikme, doğru savunmayı %65 seçer.
| Ölçüt (Çırak) | Hedef |
|---|---|
| Boss, orta bot kazanma (beklenen gelişimle, 11 silahın ortalaması) | %60–90 (hedef 3–6 deneme); ilk iki boss öğretir, daha kolaydır (%95) |
| Boss, usta bot kazanma | %100: her saldırıdan kaçılabilir |
| Boss süresi | 60–110 sn (ilk boss ~48), Kral ve Taçsız en çok 140 |
| Bütün yolculuk, orta bot | hedef 60–75 dk, **ölçülen ~35** (önceden 32): bot durmaz, okumaz, gezmez. Can şişirmeden uzamadı |
| Silahlar arası süre farkı | ±%20 |
| Bütün oyunu bot bitirir | her silah ve yolla |
- **Sakin:** alınan hasar −%35, karşılama 18 kare. **Usta:** 2 yakın jeton, hasar +%15, karşılama 11 kare; hazırlık süreleri aynı.
- Aynı boss'ta 5 ölümden sonra bir kez Sakin önerilir. Gizlice kolaylaştırma yok.
- Bot yalnız ön elemedir; son söz telefondaki oyuncunun. Deniz'in takıldığı yer `DURUM.md`'ye yazılıp ayarlanır.
- **Yeni yolculuk:** kral yenilince eşyalarla baştan; düşman canı +%55, hasarı +%22, külü +%60 (`KahramanVeri`) ve **her boss'un yeni bir hareketi** (`docs/DUSMANLAR.md` "Yeni Yolculuk +"). Kuyuda 25. derinlikten sonra da gelirler.
