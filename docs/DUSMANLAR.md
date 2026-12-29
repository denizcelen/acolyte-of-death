# 👹 Düşmanlar ve boss'lar
Sayılar başlangıç değeridir. **Her tür oyuncuya tek bir soru sorar**; sorusu olmayan ya da başka türle aynı olan tür yapılmaz. Böcek, akrep, örümcek yok. Her türün kendi silüeti ve kendi gözü var.

## Ortak kurallar
- Can, tırpanın 1. hafif vuruşu cinsinden yazılır (HV). Sınıf: hafif / orta / ağır (tepki farkı `DOVUS.md` §8).
- Her türün: 2–4 saldırısı (en az biri ◆ karşılanır), 3 yönlü vuruş tepkisi, denge kırılma, havada, ölüm (son vuruşa göre 2 çeşit), bekleme tehdidi.
- Davranış üç durumlu: yaklaş/dolan → jeton al, saldır → açık ver (toparlanma ≥30 kare). Açık vermeyen saldırı yok.
- **Uyum:** aynı hareketi 4 kez üst üste yiyen orta/ağır düşman beşincide siper alır ya da geri çekilir. Çeşitlilik ödüllenir, ezber değil.
- **Her türün tek imzası ve tek cevabı var** (`Veri/ImzaVeri.swift`; davranış `Dovus/Imza.swift`, `Dovus/Bolgesel.swift`; çizim `Arayuz/ImzaCiz.swift`). Cevabı çoğu kez ötekilere zarar verir: çukur, kapan, gölge, patlama ve şimşek **düşmana da işler**.
- Bir imza ilk görüldüğünde adı ve cevabı bir kez yazılır (`Kahraman.imza`). Aynı arenada en çok bir **yeni** imza oynanır, ikincisi bekler. Bir yakın bir uzak saldırgan kuralı sürer.
- **Yerli kuralı** (`ImzaVeri.yerli`): bir tür en çok iki bölümün yerlisi; her bölümde düşmanların en az üçte biri yerli (bölüm 10 karışık). On bölgesel tür yalnız kendi bölümünde ve kuyuda çıkar.

## Düşmanlar (34 tür + kukla; sayılar `Veri/DusmanVeri.swift`, `YeniDusmanVeri.swift`, `BolgeDusmanVeri.swift`)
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

### İmzalar
| Düşman | İmza | Cevabı |
|---|---|---|
| Ayaklanan | Yerdeyken bacağına tutunur ⛓ | Silah değiştir, üstünden atla |
| Kalkanlı | İkisi yan yana duvar örer: önden hiçbir şey geçmez, birlikte yürür | Üstünden atla, ayır |
| Kemik Okçu | Göğe beş ok; gölgeler yerde belirir | Gölgeye düşman çek |
| Mezar Tazısı | Tüylü sürü başı ulur ◯, ötekiler hızlanır | Önce onu sustur |
| Kazmacı | Çukur açar; çukur kalır, düşen sersemler | Kendi çukuruna it |
| Ağıtçı | Ölen birini yarı canla diriltir ◯ | Yetiş, boz |
| Kor Kafa | Biçilince fitili yanarak savrulur, patlaması herkese işler | Kalabalığa savur |
| Örs Taşıyan | Örsü fırlatır, geri alana dek eli boş | O arada yüklen |
| Zincirci | Uzun tutar ⛓, o sırada başkası vurur | Silah değiştir |
| Kemik Yığını, Kemikçik | İki kemikçik buluşursa yığın yeniden kurulur | Hızlı temizle |
| Boğulmuş Rahip | Yavaşlatan birikinti; Buz değen su donar, düşmanı tutar | Zemini çevir |
| Buz Şövalyesi | Kalkanı mermiyi geri yollar | Arkadan ya da ağırla |
| Zıpkıncı | Zıpkın duvarda kalır, üstüne basılır | Basamak yap |
| Çan Taşıyan | Çanı ötekileri zırhlar ◯ | Çalmadan kır |
| Karga | Biraz kül kapıp kaçar | Kovala, iki katını al |
| İkiz Cellat | Yarı canda ikiye ayrılır; biri ölünce öteki şaşırır | Birini hızla bitir |
| Avcı | Kapan kurar; düşman da basar | Kapana çek |
| Saray Muhafızı | Bekler, ilk vuruşunu karşılar | Ağırı başlat, kaçarak iptal et |
| Düellocu | Selam verir; bekleyene ötekiler karışmaz | Teke tek ya da hile |
| Aynalı Büyücü | İki kopya; yalnız gerçeğin gölgesi var | Gölgeye bak |
| Çürümüş Çırak | Son kullandığın yeteneği kullanır | Zayıfını kullan |

### Bölgesel türler (29 Ara; her biri yalnız bir bölümde)
| Bölüm | Düşman · can (HV) | İmza | Saldırılar | Sorusu |
|---|---|---|---|---|
| 2 | **Kan Uşağı** 9 | Yaralı dostunun kanını içip iyileşir ◯ | pençe 28◆ · içme 70◯ | Önce kim? |
| 3 | **Körükçü** 11 | Havayla iter (düşmanı da), alevleri uzatır | kor 42✖ · üfleme 40 · vuruş 30◆ | Rüzgâr arkanda mı? |
| 4 | **Asılı Madenci** 9 | Tavandan üstüne iner ⛓; vurulursa ipi kopar | iniş 42⛓ (tek silahlıya ✖) · kazma 34◆ | Yukarı bakıyor musun? |
| 5 | **Donmuş Nöbetçi** 12 | Bakınca heykel (hasar %45, denge ×1,7), sırtını dönünce hızla yürür | mızrak 32◆ · çakma 42✖ | Yüzün ona dönük mü? |
| 6 | **Dipteki** 9 | Su birikintisinin altında dokunulmaz, elini uzatıp yakalar | yakalama 42⛓ ya da 42✖ | Çıktığı anı bekliyor musun? |
| 7 | **İpteki** 8 | İpte sallanıp vurur; ip kesilince düştüğü yerdekiler de yıkılır | sallanma 46◆ · tekme 28◆ | İpi kimin üstünde keseceksin? |
| 8 | **Yıldırımcı** 8 | Demir çubuk diker, şimşek en yakın çubuğa iner; herkese işler | dikme 38 · şimşek 54✖ · asa 28◆ | Çubuk kimin yanında? |
| 9 | **Sancaktar** 12 | Sancağı ötekilere atılış verir ◯; iki vuruşta devrilir | dürtme 34◆ · dikme 62◯ | Önce sancak mı? |
| 10 | **Yansıma** 10 | Hareketini ters yapar; duvara, çukura, kapana sürülürse çatlar | vuruş 28◆ | Onu kendi hatana sürebilir misin? |
| 11 | **Soytarı** 10 | Üç bıçak çevirir; karşıladığın sana geçer, sonraki vuruşunla geri gider | atış 34◆ · yaylım 44◆ · tekme 26◆ | Bıçakları çalabiliyor musun? |

**İsteğe bağlı iki alanın yerlileri** (yalnız orada, kuyuda da yok):
| Bölüm | Düşman · can (HV) | İmza | Saldırılar | Sorusu |
|---|---|---|---|---|
| 22 | **Yalan Sandık** 13 | Sandık gibi bekler; kapağı nefes alır | ısırma 34✖ · yutma 46⛓ · tükürme 36◆ | Bu sandık gerçek mi? |
| 23 | **Suskun** 13 | Çevresine halka serer ◯: içinde yetenek çalışmaz, Ruh dolmaz | avuç 32◆ · etek 36▼ · susturma 74◯ | Yeteneksiz dövüşebiliyor musun? |

### Seçkinler
**Yolculukta** bölüm 4'ten başlayarak bölüm başına bir **adlı seçkin** (`seckin` satırı, `Haritalar.swift`): canı huyunun üstüne ×1,3, ödülü dövme taşı + kül; bir kez biçilir, geri gelmez. 4 **Kopuk Halka** (zincirci, öfkeli) · 5 **Kırağı** (buz şövalyesi, zırhlı) · 6 **Kara Zıpkın** (zıpkıncı, ruh emen) · 7 **Sol El** (cellat, öfkeli) · 8 **Kırk Kemik** (yığın, lanetli) · 9 **Suskun Nöbet** (muhafız, zırhlı) · 10 **Yarım Yüz** (düellocu, ruh emen) · 11 **İlk Çırak** (çırak, öfkeli).

**Huylar** (kuyuda rastgele; adı ve renkli dış çizgisi görünür): **zırhlı** dengesi kırılana dek hasarın %45'ini keser · **öfkeli** daha hızlı yürür, yarı süre bekler · **lanetli** ölürken patlar, uzaklaş · **ruh emen** (6. derinlik) isabet ederse iyileşir ve Ruh'unu alır · **koruyan** (8.) yakınındakilerin aldığı hasarı %55 keser, altın ışığını izle ve önce onu biç. Kuyuda ağır, uçan ve patlayan türden seçkin çıkmaz.

## Boss'lar: her birinin tek fikri
Saldırılar `Veri/BossVeri.swift`, kuralın sayıları ve ekran satırları `Veri/BossKuralVeri.swift`, davranış `Dovus/BossKural.swift`, çizim `Arayuz/BossCiz.swift`. Can HV (hafif vuruş) cinsinden (yetenekler Aşama 7'de üç katına çıktı, canlar ona göre); `guc` boss'un bütün vuruşlarının yüzdesi. Evre canın yüzdesiyle değişir.
| Boss · can | Fikri | Evre 1 → 2 → 3 | Saldırılar (hazırlık) |
|---|---|---|---|
| **Mezar Bekçisi** 285 | **Işık:** yalnız fenerinin aydınlattığını görür | işaretleri öğren → karanlık: ışığın dışından vurulan çok daha ağır yer → feneri kırılır, koşanı duyar, yoksa rastgele vurur | savurma 36◆ · çakma 46▼ · ikili 34◆✖ · iki yana 40✖ |
| **Ölmeyen Kont** 442 | **Kan borcu:** her isabeti ona can verir | tek vuruşu karşıla → üçlü seriyi sonuna dek karşıla: çaldığını geri verir, dengesi kırılır → sisten çıkacağı yanı sesten bil | üçlü 30◆ · atılma 40✖ · mızrak 44▼ · kaybolma 72◆ |
| **Örs Kardeşler** 295 + 218 | **Birbirine vurdur** | kesin sırayla vururlar → abinin örsünü kardeşe indirt, kardeşin zincirini abiye değdir → kalan, ölenin silahını alır | abi: indirme 50✖ · atlama 62✖ · kor 42✖ · miras zinciri 44◆; kardeş: çekme, kesme, miras örsü 54✖ |
| **Ocak Anası** 262 | **Tırmanış:** gövdesi arenanın kendisi, yerinden kalkmaz | saplanan eline bas, koluna çık, kalbine vur (yerden vuruş taşa gelir) → eli bacayı kapatsın: ateş geri teper, kalbi açılır → yer tutuşur, raflar iner | el 48✖ · süpürme 42▼ · kusma 44✖ · nefes 50✖ · çağırma 84◯ · iki yumruk 48✖ |
| **Zangoç** 405 | **Tempo:** bütün hazırlıklar aynı vuruşa düşer | halkadan atla → asılı üç çana vur: ses dalgası dengesini yer, tempoda vurulan iki katı → tempo hızlanır (48, 41, 34 kare) | çan ▼ · savurma ◆ · ikili ◆▼ · atlama ✖ |
| **Boğulmuş Başrahip** 315 | **Yükselen su** | su gelince basamağa çık → düşen buz suyu dondurur, duasını ◯ bozarsan hepsi donar ve onu tutar → su altı: nefes, kabarcık | asa 34◆ · ikili 32◆ · buz 44✖ · dua 88◯ · top 40◆ |
| **Celladın Gölgesi** 548 | **Gölgeye bak** | bekletir → gövdesi başka hareketi oynar, arkasındaki gölge doğruyu söyler → ışıklar söner: ses, titreşim ve geldiği yanda işaret | sahte 62◆ · balta 36◆ · ikili 34◆ · indirme 48✖ |
| **Fırtına Atlısı** 525 | **Kovalamaca:** ekran akar | üstüne sürer, mızrak değerken karşıla → üçüncü karşılamada attan düşer → yerde bire bir | hücum 46◆ · mızrak 34◆ · şimşek 46✖ · atlama 64✖; yerde: dürtme 32◆ · savurma 34◆▼ · atılma 46✖ · şimşek 48✖ |
| **Eski Çırak** 495 | **Sen:** taktığın iki silahla gelir | silahını tanı → en çok yaptığın hareketi okur (üstünde yazar), ona karşılık verir → oyununu değiştir: şaşırır, açılır | her silahın hafifi ◆, koşusu ◆, ağırı ✖ (yayda ▼); tırpanda ayrıca hilal, çakma, hasat |
| **Ayna** (bölüm 10) | **Anılar:** can değil doğru cevap bitirir | yedi anı, her biri iki doğru cevap ister; yanlış cevapta anı sıranın sonuna geçer | eski boss'ların birer hareketi: ◆ ✖ ▼ ◯ ⛓ |
| **Ölümsüz Kral** 815 | **Üç taç:** canı eşikte durur, taç kopmadan inmez | ◆ taç vuruşunu karşıla → ◯ taç hazırlığını boz → son taç yalnız Büyük Hasat ile kopar (canı bitince her isabet Ruh doldurur) | üçlü 32◆ · indirme 48✖ · süpürme 40▼ · mızraklar 42▼ · kaybolma 60◆ · yağmur 46◆ · sahte 64◆ · hüküm 60✖ |

| **Taçsız** (24, gerçek son) 645 | **Dört mühür:** her çeyrekte bir mühür kırılır, onu taşıyan boss'un kuralı geri gelir | çan: her vuruş tempoda → su: basamağa ya da buza çık → gölge: karanlıkta sesi dinle → fırtına: ekranı aşan atılışını karşıla | mühre göre: üçlü ◆ · halka ▼ · buz ✖ · dua ◯ · kaybolma ◆ · indirme ✖ · şimşek ✖ · hüküm ✖ |

### Yeni Yolculuk + (29 Ara)
Her boss yalnız burada gelen bir hareket öğrenir (`BossVeri` `.kos(.yeni)`; arka arkaya gelenler `.sur("ad")`). Test odasında BOSS sekmesindeki "YOLCULUK +" ile açılır.
| Boss | Yeni hareket |
|---|---|
| Mezar Bekçisi | fenerini yere vurur ▼, kalkarken savurur ◆ |
| Ölmeyen Kont | sisten çıkıp karşılanan vuruşun ardından hemen atılır ✖ |
| Örs Kardeşler | abi örsü iki kez indirir ✖✖; kardeş zinciri artık bırakmaz ⛓ |
| Ocak Anası | kolu gider ve döner ▼▼ |
| Zangoç | üç halka ▼; sonuncusu yarım vuruş gecikir |
| Başrahip | ruh topunun ardından buz: önce karşıla, sonra çekil |
| Celladın Gölgesi | uzun bekletip indirir ✖, ardından balta ◆ |
| Fırtına Atlısı | geçer, döner, bir daha sürer ◆◆ |
| Eski Çırak | silahını senden erken değiştirir ve değiştirince koşarak vurur ◆ |
| Ayna | sekizinci anı: Eski Çırak |
| Ölümsüz Kral | arkanda belirir ve tutar ⛓ |
| Taçsız | iki hüküm art arda ✖✖; sahte vuruşun ardından kaybolur; son mühürde su da yükselir |

- **İmza hareket paylaşılmaz:** kaybolma yalnız Kont'un, yer dalgası yalnız Örs Kardeşler'in, sahte hazırlık yalnız Gölge'nin. Kral hepsini ödünç alır, Ayna hatırlar, Taçsız mühürlerin sahiplerinden alır. Denetim: `DusmanSatir.imzalar`, `test veri`.
- **Öğretme:** ilk 15 saniyede kuralı gösteren saldırı önce gelir ve vuruşlar az acıtır; her evre başında tek satır yazı.
- **Yenilgi:** basınca ya da kendiliğinden boss kapısının önünde, en çok 3 saniyede yeniden. Üçüncü yenilgide ipucu, beşincide Sakin kip hatırlatması.
- **Sahne** (su, baca, raf, çan, karanlık) `BossSahne`'de: bölüm, kuyu ve test odasında aynı yoldan kurulur, dövüş bitince kalkar. Ayna Dipsiz Kuyu'nun listesinde değil.

## Yeni tür kapısı
Yeni tür ve boss test odasının listesine kendiliğinden düşer (`Veri/TestVeri.swift`): bir bölüme konmadıysa YENİ grubunda, arenası olmayan boss düz odada çıkar. Önce orada denenir, sonra haritaya konur.
1. Tek başına, 2'li ve bir Kalkanlı'yla denenir. 2. Usta bot hasarsız yenebilir (adil). 3. Basan bot en az bir kez vurulur (tehdit). 4. Gri tonda, 3 kat boyda silüeti ötekilerden ayrılır. 5. GIF'te hazırlığı sesi kapalıyken okunur.
