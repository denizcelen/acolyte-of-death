# ⚔️ Dövüş tasarımı
Her sayı **başlangıç değeridir**; botla ve Deniz'in parmağıyla ayarlanır. Zaman birimi kare (60 kare = 1 sn). (K) = kaynağı `ARASTIRMA.md`'de.

## 1. Beş ilke
1. **Tuşa bastığım an olur.** Oyun girdiyi yutmaz; erken basılanı saklar, ilk uygun karede yapar.
2. **Her ölüm benim hatam.** Saldırı önceden okunur, ekran dışından vurulmaz.
3. **Her silah başka oyun.** Fark hasar sayısında değil, ne zaman ve nereden vurduğunda.
4. **Savunma saldırıdır.** İyi karşılama ve kaçınma, beklemeyi değil atağı besler.
5. **Kolay başla, ustalaşması uzun sürsün.** Tek düğmeyle oynanır; iptaller ve silah değiştirmeyle derinleşir.

## 2. Kontrol (yatay, iki başparmak)
| Yer | Girdi | İş |
|---|---|---|
| Sol yarı | Parmağın değdiği yerde beliren çubuk (sabit seçeneği var) (K) | yürü/koş; aşağı-yukarı saldırıyı değiştirir |
| Sağ alt, büyük (≥72 nokta) | **Saldır** | dokun: hafif · basılı tut: ağır · yukarı kaydır: havaya kaldır · aşağı kaydır: yere çak |
| Çevresinde yay (≥58) | **Kaçın** · **Karşıla** (dokun: karşıla, tut: siper) · **Zıpla** | |
| Üst yay (≥48) | **Yetenek 1–2** · **Silah değiştir** | |
| Üst kenar | iksir, harita, duraklat | başparmaktan uzak (K) |
- Her düğme taşınır, büyür, küçülür, saydamlaşır. Dokunma alanı görünenden %20 geniş. İki düğme arası ≥10 nokta.
- Sağ başparmak kaldırılmadan bir düğmeden ötekine **kayarak** da basılabilir.
- **Yumuşak nişan:** saldırı başında en yakın uygun düşmana döner, en çok 14 piksel yaklaşır. Kapatılabilir.
- **Seçenek: Otomatik hafif saldırı** (yakındaysa vurur; gerisi elle) (K). Varsayılan kapalı.
- Ekran kenarı hareketleri ertelenir (`preferredScreenEdgesDeferringSystemGestures`), çoklu dokunuş açık. 
- Dokunma düğmeleri: Saldır (tut: ağır) · Kaçın · Karşıla (tut: siper) · Zıpla · Yetenek (yukarı/aşağı ile ikinci) · Ruh · Silah · İksir · Kullan (yalnız yakında bir şey varken).

**Xbox kolu** (Bluetooth; bağlanınca dokunma düğmeleri gizlenir, menüler de kolla gezilir). Sayılar `Arayuz/Kol.swift`.
| Tuş | İş | Tuş | İş |
|---|---|---|---|
| Sol çubuk | yürü, yön | A | zıpla, duvardan sıçra |
| X | hafif | Y | ağır (yukarı: kaldır, aşağı: çak) |
| B | kaçın | LB | karşıla, tut: siper |
| RB | yetenek (yukarı: ikinci) | LT | silah değiştir |
| RT | Ruh İptali / Büyük Hasat | yön yukarı ya da R3 | iksir (yön aşağı: ikinci yetenek, yanlar: silah) |
| | Kullan: çubuk yukarı | | |
| Görünüm | harita | Menü | duraklat |
Ayarlar'da ikinci düzen (omuz tuşlarıyla vur) ve yön tuşuyla yürüme seçeneği.


## 3. Hareketin anatomisi
Hazırlık → etkin → toparlanma. Her hareket veri satırıdır: kare sayıları, vuruş kutuları, hasar, denge hasarı, itme, vuruş duraksaması, iptal pencereleri, ses, sarsıntı.
| Hareket (tırpan) | Hazırlık | Etkin | Toparlanma | Duraksama |
|---|---|---|---|---|
| Hafif 1 / 2 / 3 | 5 / 5 / 8 | 3 / 3 / 4 | 11 / 12 / 20 | 3 / 3 / 6 |
| Ağır (tam dolu) | 22 | 4 | 24 | 9 |
| Kaldırma | 8 | 4 | 18 | 5 |
- **Girdi saklama:** 9 kare (150 ms) (K). En son basılan geçerlidir; kaçınma ve karşılama saldırının önüne geçer.
- **İptal sırası:** kaçınma/karşılama hazırlıkta ve toparlanmada her an · isabetten sonra sıradaki saldırı, yetenek, zıplama, silah değiştirme · boşa giden saldırının toparlanması yalnız kaçınmayla kesilir.
- **Vuruş duraksaması** yalnız vuran ve vurulanı dondurur; dünya, girdi ve parçacık akar.
- Affetme: köşeden sonra 6 kare zıplama hakkı, yere 6 kare kala basılan zıplama saklanır.

## 4. Savunma
| Hareket | Kural | Ödül |
|---|---|---|
| **Kaçın** | 24 kare; 3–14 arası dokunulmaz; 2 hak, biri 50 karede dolar | Son 7 karede kaçış = **Kıl payı**: dünya 24 kare yavaşlar, sonraki vuruş crit, +1 Ruh. **◆ saldırıda yalnız onda bir Ruh, crit yok** (hançer hariç): karşılanacak olanı karşılamak daha kârlı |
| **Karşıla** | 12 kare pencere (200 ms) (K) + 3 kare dokunma gecikmesi payı. Ayar: 18 / 15 / 11 | **Cenaze çanı** (oyunun imza sesi), düşmanın dengesi kırılır, +1 Ruh; mermi geri döner |
| **Siper** | tutarken hasarın %70'i kesilir, kendi dengen düşer | denge biterse 45 kare sersemlersin |
Dayanıklılık (stamina) çubuğu **yok**; sınırlayan şey harekete bağlanmaktır, bekleme değil.

## 5. Oyunu derinleştiren üç sistem
**Denge (düşmanda):** her vuruş, en çok da karşılama ve ağır saldırı doldurur; dolunca tok kırılma sesi, 90 kare sersemlik ve **Son Vuruş** (küçükte infaz, boss'ta %12 can + evre kilidi). Baskı kesilirse 2 sn sonra boşalır: atak ödüllenir.

**Ruh (0–5):** karşılama, kıl payı ve **çeşitli** vuruşla dolar; aynı hareketi üst üste yapmak gittikçe az verir. Harcama:
- Ruh yolunun üç biçimi bu üçlüyü değiştirir (can verip Ruh almak, hayalet çağırmak, harcamadan taşımak): `GELISIM.md`
- 1 Ruh: **Ruh İptali** = her hareketin herhangi bir karesini kes, 6 kare zaman yavaşlat, komboyu sürdür
- 1–2 Ruh: yetenek, komboya göre üç kat hasar (`KuralVeri.yetenekHasar`): Ruh biriktirip harcamak düz vurmaktan iyidir; **doğru işarete kullanılırsa yarısı geri döner** (◯'yi bozan, ✖ ve ⛓'den kurtaran) · 5 Ruh: **Büyük Hasat** (silaha özgü final)

**İki silah:** her an iki silah takılı. Kombo ortasında değiştirmek **Geçiş Vuruşu** yapar ve yeni silahın crit koşulunu hazırlar. +3 dövülmüş silah elden çıkarken bir kez daha vurur (%60). En derin oyun burada: 11 silahtan 55 çift.

**Ahenk (0–5: Ağıt, Çan, Cenaze, Hasat, Kıyamet):** çeşitli ve kesintisiz dövüş yükseltir, tekrar ve hasar düşürür; her basamak +%8 Ruh, +%10 kül.

**Karşılık:** karşılamadan sonraki 45 karede ilk vuruş daha sert; ağır ve yetenek komboyu buradan açar.

**Hareket becerileri:** Duvar Tırnağı (tutun, sıçra) ve Ruh Kanadı (çift zıplama) dövüşte de çalışır; düşman duvara çarpınca ek hasar ve sersemlik.

## 6. Silahlar: her birinin tek kuralı
Öldürme süresi hedefi, denk sıradan düşman (K): yakın ve riskli ~1 sn · normal ~2 sn · uzak ve güvenli ~4 sn. Metinler ve sayılar `Veri/KuralVeri.swift`, davranış `Dovus/Kurallar.swift`, oyun içi göstergeler `Arayuz/KuralCiz.swift`. Aynı düğmeler silaha göre başka anlam taşır; yeni dokunma düğmesi yok.
| Silah | Kural | 1. yetenek ve işi | 2. yetenek (+2) ve işi | +3 biçim A · B |
|---|---|---|---|---|
| Çırak Tırpanı | **İz:** parlarken basılan üçüncü vuruş iz bırakır, ağır vuruş hepsini aynı anda biçer | Hilal · alan | Ruh Çarkı: izleri toplar · toplar | Uzun Sap · Çift Ağız |
| Çift Hançer | **Dikiş:** arkadan vuruş diker, silah değiştirince hepsi sökülür | Bin Kesik · yaklaşır | Gölge Adımı · kurtarır | İğne · Kasap |
| Tokmak | **Kuruluş:** basılı tutunca üç tık; tam tıkta bırakan bir vuruş yutar, çok sert iner | Deprem · bozar | Meteor · yaklaşır | Örs · Çekiç |
| Mızrak | **Uçta kal:** ucuyla vurdukça hızlanır, dibine girilince sıfırlanır; düşmana doğru zıplayınca sırıkla atlar | Yıldırım Hamlesi · kurtarır | Kazıklar: bir süre duran çit · alan | Sırık · Kısa Mızrak |
| Zincirli Tırpan | **Bağ:** kanca takılı kalır; yön + saldır hafifi savurur, ağıra kendini çeker | Girdap · bozar | Kanca · toplar | Kısa Zincir · Gemi Çapası |
| Kemik Yay | **Saplanan ok:** oklar düşmanda kalır, tam gerilen ağır atış hepsini patlatır | Ok Yağmuru · alan | Delici Ok · alan | Kurmalı Yay · Avcı Yayı |
| Kemik Yumruk | **Nabız:** karşılama yumruğu ısıtır; sıcakken zincir bitmez, soğukken zayıf | Yüz Yumruk · bozar | Fırlatma · alan | Demir Eldiven · Çıplak Kemik |
| Cenaze Çanı (bölüm 5, Zangoç) | **Ritim:** 34 karelik tempo (ses, titreşim, ayaktaki çizgiler); tempoda vuruş dalga yayar | Büyük Çınlama · bozar | Ağıt · alan | Kule Çanı · El Çanı |
| Tabut Kalkanı (bölüm 7) | **Saklama:** siperde yenen hasar birikir, bırakınca salınır; taşarsa kırılır; siperin yuttuğu ◆ boss kuralında karşılama sayılır | Kapak: çeker · toplar | Gömü: tabuta girer · kurtarır | Kurşun Tabut · Boş Tabut |
| Ruh Feneri (bölüm 9) | **Emir:** hayalet vurur, sen yön ve hedef verirsin; ağır arkasına geçirir | Yer Değiştir · kurtarır | Parla · bozar | İki Ruh · Aç Ruh |
| Kemik Testere (kuyu, 15. derinlik) | **Isınma:** basılı tuttukça keser, ısınır; tam sıcakta bırakmak patlatır, geç kalan kilitlenir | Biçme · yaklaşır | Soğutma · alan | Kör Diş · Kızgın Diş |

Crit koşulları eskisi gibi `SilahVeri.bilgi`'de. **İşler:** boz · topla · kurtul · yaklaş · alan kapat; menüde yetenek adının yanında yazar.
Her silah: 3'lü hafif zincir, 2 ağır (düz ve zincir içi dönüş), kaldırma, hava zinciri, yere çakma, koşu vuruşu, geçiş vuruşu, Büyük Hasat. **Silah ağacı** (+1…+5): `GELISIM.md`.

## 7. Düşman kuralları (türler: `DUSMANLAR.md`)
- **Okunurluk:** hazırlık ≥26 kare (433 ms), ağır saldırıda ≥42; tepki süresi ~250 ms (K) + dokunma payı. İşaret **şekil + ses**: ◆ karşılanır (ince ses) · ✖ karşılanmaz, kaç (tok ses) · ▼ yere çakma, zıpla · ◯ **boz**: hazırlık boyunca dolan halka; dolmadan 30 denge hasarı (Ağıtçı 24, Ocak Anası 70) ya da bozan yetenek kırar ve düşman açık kalır, dolarsa sert sonuç · ⛓ **tut**: değerse 46 kare tutar, hasarı sonunda verir; silah değiştirmek kurtarır ve Geçiş Vuruşu yapar. Tek silahı olana ⛓ gelmez. Siper ✖, ◯ ve ⛓'yi durdurmaz. Bozan yetenekler: Deprem, Girdap, Yüz Yumruk.
- **Sıra jetonu (K):** aynı anda en çok 1 yakın + 1 uzak saldıran (Usta'da 2 + 1). Beklerken dolanır, tehdit eder, boş durmaz. Ekran dışındaki düşman saldırı başlatmaz.
- Havada tutma sınırlı: her ek vuruş sersemliği %12 kısaltır; sonsuz kombo yok.
- **Durumlar (4):** Yanık (zaman hasarı) · Don (yavaşlık) · Kanama (vurdukça) · Sarsıntı (denge). Üç birleşim: Don+ağır = Kırılma · Yanık+Sarsıntı = patlama · Kanama+Büyük Hasat = can çalma. Özü olan herkeste: yanan ölünce ateş sıçrar · kanayan ölünce kanı yerde kalır · sarsılan ölünce Ruh bırakır · Geçiş Vuruşu etkiyi yakındakilere taşır · üç durum bir arada fırtına çıkarır. Her durumun kendi simgesi ve vücut üstünde şekli var.

## 8. ⭐ Vuruş hissi (oyunun kalbi)
Bir vuruşun değdiği karede **hepsi birden** olur; biri eksikse vuruş "havaya" gibi hisseder.
| Katman | Hafif | 3. vuruş | Ağır | Crit | Karşılama | Son Vuruş |
|---|---|---|---|---|---|---|
| Duraksama, vuran / vurulan (kare) | 3 / 4 | 6 / 8 | 9 / 12 | +3 / +4 | 8 / 14 | 14 / 20 |
| Ekran sarsıntısı, vuruş yönünde (piksel) | 0–1 | 2 | 3 | +1 | 2 | 4 |
| İtme (piksel) | 4 | 12 | 26 | ×1,3 | 10 | savrulma |
| Parçacık | 4 | 8 | 14 | şekilli kıymık | halka | parçalanma |
| Ses | temas + malzeme | + bas | + bas + çınlama | ayrı imza | cenaze çanı | 6 kare sessizlik, sonra bas |
| Titreşim (Core Haptics) | hafif keskin | orta | güçlü | çift vuruş | uzun çınlama | güçlü + sönen |

**Kurallar**
- **Silah izi** etkin karede tam boy çıkar, 4–6 karede incelerek söner; vuruş kutusu izle örtüşür. Hazırlık yavaş, etkin an ani: karakter bir karede yer değiştirir, ara kare aranmaz.
- **Vurulan** hemen tepki verir: vuruş yönüne göre 3 poz (yukarı, orta, aşağı) + yalnız kendi üstünde 2 kare açık ton. Duraksamada vurulan 1 piksel titrer, vuran titremez.
- **Ağırlık sınıfı:** hafif savrulur, orta sendeler, ağır yalnız dengesi kırılınca sendeler ama her vuruşta parça, ses ve can çubuğu tepkisi verir. Hiçbir vuruş tepkisiz kalmaz.
- **Malzeme:** kemik, et, zırh, taş, ruh ayrı ses ve ayrı parçacık. Aynı ses üst üste çalmaz: malzeme başına en az 4 çeşit, ±%6 perde.
- Hasar sayısı küçük ve kısa; crit yalnız renkle değil boy ve şekille ayrılır. Can çubuğunda giden parça 20 kare geriden erir.
- Öldüren vuruş bir üst katmanın değerlerini alır; odadaki son düşmanda 20 kare yavaşlama.
- **Kalabalıkta** duraksama toplanmaz: tek savuruş en uzun olanı alır. Sarsıntı en çok 4 piksel, 8 kare; ekran parlaması yok.
- Sıradan vuruşta kontrol asla kaybolmaz: duraksama boyunca basılan düğme saklanır.

**Test odası** (eski his odası; `Veri/TestVeri`, `Dovus/TestAdim`, `Arayuz/TestOdasi`): her düşman, boss ve evre, silah, gelişim ve bölüm baştan oynamadan denenir; ölçüm kaç kare erken ya da geç bastığını yazar. KURAL sekmesinde üç his ayarı da durur: **Keskin** (duraksama ×0,7) · **Ağır** (tablo ×1) · **Vahşi** (×1,3 + sarsıntı). Oyuncu hangisini seçerse varsayılan o olur; duraksama, sarsıntı, titreşim ayrı ayrı da kısılır.

**Kendini denetle:** her silahın her vuruşu için 1/4 hızda GIF. Sor: temas karesi hangisi, tek bakışta belli mi? Sesi ve sayıyı kapatınca vuruşun ağırlığı hâlâ görünüyor mu? Hafif ile ağır gri tonda ayrılıyor mu? Bir "hayır" = yeniden.

## 9. Mekanik ölçütler (bot `dovus`; geçmeden içerik yok)
| Ölçüt | Sınır |
|---|---|
| Girdiden hareketin ilk karesine | ≤1 benzetim karesi, saklamadayken ilk uygun kare |
| Yalnız Saldır'a basan bot | 1. bölgeyi bitirir ama 1. boss'ta ölür |
| 300 ms gecikmeli usta bot | bastığı karşılamaların ≥%80'i tutar; aldığı hasar basan botun ≤%25'i, süresi ≤%60'ı |
| Sonsuz kombo arayan bot | tam canlı eşdeğer düşmanı yere değmeden öldüremez |
| 11 silah, denk donanım, orta bot | boss süresi ortalamanın ±%20'si içinde; yetenekler kapanınca kazanma ≥15 puan düşer |
| İşarete bakmadan hep kaçan kusursuz bot | kuyuda, işareti okuyanın en çok %65'i kadar iner |
| Görülmeden gelen hasar | 0 (ekran dışı ya da hazırlığı kısa) |
| Tepkisiz vuruş (duraksama, ses, poz ya da parçacığı eksik) | 0 |
| Zorluk eğrisi (orta bot) | `BOLUMLER.md` "Zorluk" tablosu |
