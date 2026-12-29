# 👹 Düşmanlar ve boss'lar
Sayılar başlangıç değeridir. **Her tür oyuncuya tek bir soru sorar**; sorusu olmayan ya da başka türle aynı olan tür yapılmaz. Böcek, akrep, örümcek yok. Her türün kendi silüeti ve kendi gözü var.

## Ortak kurallar
- Can, tırpanın 1. hafif vuruşu cinsinden yazılır (HV). Sınıf: hafif / orta / ağır (tepki farkı `DOVUS.md` §8).
- Her türün: 2–4 saldırısı (en az biri ◆ karşılanır), 3 yönlü vuruş tepkisi, denge kırılma, havada, ölüm (son vuruşa göre 2 çeşit), bekleme tehdidi.
- Davranış üç durumlu: yaklaş/dolan → jeton al, saldır → açık ver (toparlanma ≥30 kare). Açık vermeyen saldırı yok.
- **Uyum:** aynı hareketi 4 kez üst üste yiyen orta/ağır düşman beşincide siper alır ya da geri çekilir. Çeşitlilik ödüllenir, ezber değil.
- **Seçkin hâl** (bölge 2'den sonra, oda başına en çok 1): *Kabuklu* (önce denge kırılmalı) · *Öfkeli* (canı azalınca hızlanır) · *Bağlı* (yanındakini korur, önce o) · *Patlayan* (ölünce 40 kare sonra patlar; düşmanlara da zarar).

## Düşmanlar (22 tür + kukla; sayılar `Veri/DusmanVeri.swift`, `YeniDusmanVeri.swift`)
Hazırlık karesi ve işaret: ◆ karşılanır · ✖ kaç · ▼ zıpla · ◯ hazırlığını boz · ⛓ tutar (kaç ya da silah değiştir). Düşmanın silah izi aynı dili konuşur: kemik beyazı ◆, turuncu ✖, lila ▼.
| Yurdu | Düşman · can (HV) | Sorusu | Saldırılar |
|---|---|---|---|
| Mezarlık | **Ayaklanan** 8 | Kombo yapabiliyor musun? | pençe 28◆ · çift pençe 30◆ · atılma 34◆ |
| | **Kalkanlı** 11, önü kapalı | Önden vurmak yerine ne yapıyorsun? | itme 30◆ · kılıç 32◆ · çakma 46✖ |
| | **Kemik Okçu** 5 | Önce kimi öldüreceksin? | düz ok 36◆ · yerden ok 44▼ |
| | **Mezar Tazısı** 4, çift gelir | Tepkin hızlı mı? | atılma 26◆ · ısırma 26◆ |
| | **Kazmacı** 15, ağır | Ne zaman vurmaman gerektiğini biliyor musun? | indirme 48✖ · savurma 42◆ |
| | **Ağıtçı** 6, uçar | Kalabalıkta hedefe ulaşabiliyor musun? | ruh topu 40◆ · üç dostuna kalkan ve can 72◯ |
| Ocak | **Kor Kafa** 3, uçar | Yukarı bakıyor musun? | dalış 30◆ |
| | **Örs Taşıyan** 15, ağır | Denge kırabiliyor musun? | indirme 46✖ · savurma 40◆ · tepme 30◆ |
| | **Zincirci** 9 | Çekilince ne yapıyorsun? | yakalama 40⛓ · kesme 28◆ |
| | **Kemik Yığını** 9, ikiye bölünür | Alan silahın hazır mı? | yuvarlanma 32◆ · kusma 38◆ |
| Manastır | **Boğulmuş Rahip** 8 | Zıplama zamanın doğru mu? | dalga 42▼ · dua 44✖ |
| | **Buz Şövalyesi** 13, donuk kalkan | Kalkanı ağırla kırıyor musun? | kılıç 32◆ · saplama 36◆ · çakma 46✖ |
| | **Zıpkıncı** 7 | Uzağı susturabiliyor musun? | zıpkın 40◆ · dürtme 28◆ |
| | **Çan Taşıyan** 16, ağır | Halkanın üstünden atlıyor musun? | çan 50▼ · savurma 42◆ |
| Uçurum | **Karga** 2, sürü | Hava kombon var mı? | dalış 28◆ |
| | **İkiz Cellat** 13 | İki ritmi birlikte okuyor musun? | balta 38◆ · ikili 34◆ · indirme 48✖ |
| | **Avcı** 7 | Nişan çizgisini görüyor musun? | nişan 52◆ · tepme 28◆ |
| Saray | **Saray Muhafızı** 15 | Sabırlı mısın? | saplama 34◆ · süpürme 40▼ · ikili 34◆ |
| | **Düellocu** 11 | Kaçmadan karşılayabiliyor musun? | üçlü 28◆ · hamle 36◆ |
| | **Aynalı Büyücü** 8 | Kaybolanı bekliyor musun? | ruh topu 38◆ · kaybolma 54◆ |
| | **Çürümüş Çırak** 14 | Kendi silahını okuyabiliyor musun? | üçlü 28◆ · koşu 30◆ · ağır 46✖ |

**Seçkin** (yalnız Dipsiz Kuyu; adı ve renkli dış çizgisi görünür): **zırhlı** dengesi kırılana dek hasarın %45'ini keser · **öfkeli** daha hızlı yürür, yarı süre bekler · **lanetli** ölürken patlar, uzaklaş · **ruh emen** (6. derinlik) isabet ederse iyileşir ve Ruh'unu alır · **koruyan** (8.) yakınındakilerin aldığı hasarı %55 keser, altın ışığını izle ve önce onu biç. Ağır, uçan ve patlayan türden seçkin çıkmaz.

## Boss'lar: her birinin tek fikri
Saldırılar `Veri/BossVeri.swift`, kuralın sayıları ve ekran satırları `Veri/BossKuralVeri.swift`, davranış `Dovus/BossKural.swift`, çizim `Arayuz/BossCiz.swift`. Can HV (hafif vuruş) cinsinden; evre canın yüzdesiyle değişir.
| Boss · can | Fikri | Evre 1 → 2 → 3 | Saldırılar (hazırlık) |
|---|---|---|---|
| **Mezar Bekçisi** 100 | **Işık:** yalnız fenerinin aydınlattığını görür | işaretleri öğren → karanlık: ışığın dışından vurulan çok daha ağır yer → feneri kırılır, koşanı duyar, yoksa rastgele vurur | savurma 36◆ · çakma 46▼ · ikili 34◆✖ · iki yana 40✖ |
| **Ölmeyen Kont** 140 | **Kan borcu:** her isabeti ona can verir | tek vuruşu karşıla → üçlü seriyi sonuna dek karşıla: çaldığını geri verir, dengesi kırılır → sisten çıkacağı yanı sesten bil | üçlü 30◆ · atılma 40✖ · mızrak 44▼ · kaybolma 72◆ |
| **Örs Kardeşler** 84 + 62 | **Birbirine vurdur** | kesin sırayla vururlar → abinin örsünü kardeşe indirt, kardeşin zincirini abiye değdir → kalan, ölenin silahını alır | abi: indirme 50✖ · atlama 62✖ · kor 42✖ · miras zinciri 44◆; kardeş: çekme, kesme, miras örsü 54✖ |
| **Ocak Anası** 150 | **Tırmanış:** gövdesi arenanın kendisi, yerinden kalkmaz | saplanan eline bas, koluna çık, kalbine vur (yerden vuruş taşa gelir) → eli bacayı kapatsın: ateş geri teper, kalbi açılır → yer tutuşur, raflar iner | el 48✖ · süpürme 42▼ · kusma 44✖ · nefes 50✖ · çağırma 84◯ · iki yumruk 48✖ |
| **Zangoç** 190 | **Tempo:** bütün hazırlıklar aynı vuruşa düşer | halkadan atla → asılı üç çana vur: ses dalgası dengesini yer, tempoda vurulan iki katı → tempo hızlanır (48, 41, 34 kare) | çan ▼ · savurma ◆ · ikili ◆▼ · atlama ✖ |
| **Boğulmuş Başrahip** 190 | **Yükselen su** | su gelince basamağa çık → düşen buz suyu dondurur, duasını ◯ bozarsan hepsi donar ve onu tutar → su altı: nefes, kabarcık | asa 34◆ · ikili 32◆ · buz 44✖ · dua 88◯ · top 40◆ |
| **Celladın Gölgesi** 215 | **Gölgeye bak** | bekletir → gövdesi başka hareketi oynar, arkasındaki gölge doğruyu söyler → ışıklar söner: ses, titreşim ve geldiği yanda işaret | sahte 62◆ · balta 36◆ · ikili 34◆ · indirme 48✖ |
| **Fırtına Atlısı** 190 | **Kovalamaca:** ekran akar | üstüne sürer, mızrak değerken karşıla → üçüncü karşılamada attan düşer → yerde bire bir | hücum 46◆ · mızrak 34◆ · şimşek 46✖ · atlama 64✖; yerde: dürtme 32◆ · savurma 34◆▼ · atılma 46✖ · şimşek 48✖ |
| **Eski Çırak** 265 | **Sen:** taktığın iki silahla gelir | silahını tanı → en çok yaptığın hareketi okur (üstünde yazar), ona karşılık verir → oyununu değiştir: şaşırır, açılır | her silahın hafifi ◆, koşusu ◆, ağırı ✖ (yayda ▼); tırpanda ayrıca hilal, çakma, hasat |
| **Ayna** (bölüm 10) | **Anılar:** can değil doğru cevap bitirir | yedi anı, her biri iki doğru cevap ister; yanlış cevapta anı sıranın sonuna geçer | eski boss'ların birer hareketi: ◆ ✖ ▼ ◯ ⛓ |
| **Ölümsüz Kral** 490 | **Üç taç:** canı eşikte durur, taç kopmadan inmez | ◆ taç vuruşunu karşıla → ◯ taç hazırlığını boz → son taç yalnız Büyük Hasat ile kopar (canı bitince her isabet Ruh doldurur) | üçlü 32◆ · indirme 48✖ · süpürme 40▼ · mızraklar 42▼ · kaybolma 60◆ · yağmur 46◆ · sahte 64◆ · hüküm 60✖ |

- **İmza hareket paylaşılmaz:** kaybolma yalnız Kont'un, yer dalgası yalnız Örs Kardeşler'in, sahte hazırlık yalnız Gölge'nin. Kral hepsini ödünç alır, Ayna hatırlar. Denetim: `DusmanSatir.imzalar`, `test veri`.
- **Öğretme:** ilk 15 saniyede kuralı gösteren saldırı önce gelir ve vuruşlar az acıtır; her evre başında tek satır yazı.
- **Yenilgi:** basınca ya da kendiliğinden boss kapısının önünde, en çok 3 saniyede yeniden. Üçüncü yenilgide ipucu, beşincide Sakin kip hatırlatması.
- **Sahne** (su, baca, raf, çan, karanlık) `BossSahne`'de: bölüm, kuyu ve test odasında aynı yoldan kurulur, dövüş bitince kalkar. Ayna Dipsiz Kuyu'nun listesinde değil.

## Yeni tür kapısı
Yeni tür ve boss test odasının listesine kendiliğinden düşer (`Veri/TestVeri.swift`): bir bölüme konmadıysa YENİ grubunda, arenası olmayan boss düz odada çıkar. Önce orada denenir, sonra haritaya konur.
1. Tek başına, 2'li ve bir Kalkanlı'yla denenir. 2. Usta bot hasarsız yenebilir (adil). 3. Basan bot en az bir kez vurulur (tehdit). 4. Gri tonda, 3 kat boyda silüeti ötekilerden ayrılır. 5. GIF'te hazırlığı sesi kapalıyken okunur.
