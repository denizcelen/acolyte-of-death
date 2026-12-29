# 📋 PLAN: büyük güncelleme (29 Aralık 2026)
**Her iş başlamadan bu dosya okunur, biten madde aşağıdaki listede işaretlenir.** Deniz'in planı en altta, aynen durur.

## Çalışma kuralları (Deniz'in plandan sonraki sözleri; planla çelişen yerde bunlar geçerli)
1. **Aşama bitince dur:** kısa bilgi ver, Deniz'in onayını bekle. O "sormadan git" demedikçe sonraki aşamaya geçilmez.
2. **Derleme yok:** Deniz söyleyene kadar IPA ve APK çıkarılmaz, commit iletisine `[ipa]` yazılmaz. "Buraya kadar compile et" derse o anki hâl doğrudan APK olur.
3. **Test yok:** aşama aralarında `test/calistir.sh`, bot ölçümü ve kare çekimi yapılmaz; yalnız kodun derlendiğine bakılır (`arac/derle.sh`). Yedi aşama bitince **bir kez** tam tur. O güne kadar her şey `DURUM.md`'de "denenmedi" yazar. Plandaki "bitti sayılır" ölçütleri ve "her aşamanın kapısı" da o turda aranır.
4. Öncelik geliştirmelerin tamamlanması; token tasarruflu kullanılır.

## İlerleme
### Aşama 1 · Test odası, kuyu kaydı, iki yeni işaret
- [x] 1.1 Test odası (29 Ara; botla denendi; biçim A/B ve yetenek geliştirmesi Aşama 2'de eklendi): düşman · boss ve evre · silah · gelişim ve hazır ayarlar · kurallar · ölçüm · bölüme git · yeniden · yalnız karşılaştıkların
- [x] 1.2 Kuyu inişi kaydı, İNİŞE DEVAM ET (29 Ara; botla denendi)
- [x] 1.3 ◯ boz ve ⛓ tut (29 Ara; botla denendi)
### Aşama 2 · Silahlar
- [x] 7 silahın kuralı ve yetenek işleri · [x] 4 yeni silah (test odası, harita, kuyu) · [x] silah ağacı (+1…+5, biçim A/B) · [x] Ruh iadesi · [x] karşılama ve kaçış dengesi (hepsi 29 Ara; botla denendi)
### Aşama 3 · Boss'lar
- [x] 10 boss'un tek fikri · [x] Ayna (yeni) · [x] ortak hareketlerin çıkarılması · [x] can, süre, ipucu, 3 saniyede yeniden dövüş (hepsi 29 Ara; botla denendi)
### Aşama 4 · Düşmanlar
- [x] 22 imza · [x] 10 yeni tür · [x] yolculukta seçkin düşman (bölüm 4–11) · [x] kuyu havuzları (hepsi 29 Ara; botla denendi)
### Aşama 5 · Yol ağacı
- [x] 36 davranış düğümü · [x] Adak, Çağıran, Biriktiren · [x] eski kayda puan ve taş iadesi · [x] kuyu güçleri kümelenir (hepsi 29 Ara; botla denendi)
### Aşama 6 · Haritalar
- [x] yollar %20 uzar · [x] silah kapıları · [x] iki isteğe bağlı alan · [x] dört mühür · [x] Yeni Yolculuk + (hepsi 29 Ara; botla denendi)
### Aşama 7 · Toparlama
- [x] denge tabloları · [x] acemi ölçümü · [x] soğuk göz · [x] tek seferlik tam test (29 Ara; sayılar `DURUM.md`) · [x] APK A3 (29 Ara) · [ ] IPA (Deniz isteyince)
- Tutmayan ölçütler: yetenekler kapanınca kayıp 15 yerine 13 puan. Bot yolculuğu 60–75 dakika yerine ~35. Boss 1 ve 2 orta botta %90'ın üstünde (acemi ölçümü kötüleşmesin diye).

---
# BÜYÜK GÜNCELLEME: silahlar, düşmanlar, boss'lar, gelişim, test odası
Oyunu bitirdim, yaklaşık 3 saat sürdü. Aşağıdakilerin **hepsi onaylı**. Tek tek sormadan, aşama aşama uygula. Bu mesaj `CLAUDE.md` ve `docs/` ile çelişirse bu mesaj geçerli.

**İlk iş:** bu metnin tamamını `docs/PLAN.md`'ye kaydet; `CLAUDE.md`, `docs/YOL.md` ve ilgili belgeleri ona göre güncelle. Her iş başlamadan `docs/PLAN.md`'yi okusun, biten maddeyi işaretlesin.

**Ne istiyorum:** her silah başka bir oyun gibi hissettirsin · düşman yalnız "karşıla ya da kaç" demesin · her boss'un kendi fikri ve öğrenme eğrisi olsun, zorluk can çubuğundan gelmesin · geliştirme gerçek bir seçim olsun · her bölümün kendi düşmanı ve kendi boss'u olsun · hepsini baştan oynamadan **test odasında** deneyebileyim.

**Bugünkü durum (`341bed6`, botla ölçüldü):** bütün silah yetenekleri kapatılınca orta bot boss'larda kötüleşmiyor (kazanma %91 → %95). On boss dövüşünün 5'inde kaybolup arkada belirme, 7'sinde yer dalgası, 6'sında üçlü seri var. 11 bölümün 10'unda yalnız o bölüme ait bir düşman yok. Bölüm 5'ten sonra yeni silah yok. Seviye 40'ta 56 puan, açılabilen 48 düğüm var: seçim kalmıyor.

## Değişmeyecekler
Görsel tarz · **yeni dokunma düğmesi yok** · 60 kare · eski kayıt açılır · kırmızı-yeşile dayanmayan işaret (şekil + ses) · her saldırıdan kaçılabilir · böcek, akrep, örümcek yok · oyun ağ kullanmaz. **Reklam, satın alma, İngilizce bu işin dışında**; sonra konuşacağız.

## Çalışma biçimi
- Aşağıdaki yedi aşama **sırayla**. Her aşama kendi IPA'sı ve APK'sıyla biter; benden cevap beklemeden sonrakine geç. Geri bildirimim gelirse o öne geçer.
- Dövüş çekirdeğine aynı anda tek iş dokunur.
- Yeni silah, düşman ve boss **önce test odasına** girer, sonra haritaya.
- Bir fikir oynanınca kötü çıkarsa aynı amaca hizmet eden daha iyisini yap, nedenini `DURUM.md` "Kararlar"a yaz.
- Her aşama sonunda bana: ne yeni, test odasında **sırayla neyi deneyeyim (en çok 5 madde)**, ne ölçüldü, ne denenmedi.

---
## AŞAMA 1 · Test odası, kuyu kaydı, iki yeni işaret
### 1.1 Test odası (Dead Cells'in antrenman odası gibi)
Bugünkü His Odası'nı büyüt; açılış ekranında adı **TEST ODASI**. Yolculuk kaydına hiçbir şey yazmaz (bugünkü `deneme` kahramanı gibi).
| Bölüm | Ne yapabilmeliyim |
|---|---|
| **Düşman** | Oyundaki her türü seç; 1–5 arası sayı, karışık grup, seçkin huy. Bölüme göre listelensin; "bu bölümün hepsi" düğmesi olsun |
| **Boss** | Her boss'u seç, istediğim evreden başlat; kendi arenasında dövüş (su, ışık, tırmanış orada çalışsın) |
| **Silah** | İki yuvaya istediğim silah; +0…+5, biçim A/B, yetenek geliştirmesi, öz |
| **Gelişim** | Yol ağacından istediğim düğüm, 2 tılsım, nitelikler. Hazır ayar: "bölüm N'e gelen oyuncu" (test botundaki `beklenen` hesabı), "her şey açık", "yeni başlayan" |
| **Kurallar** | Ölmezlik · bitmeyen Ruh · bitmeyen iksir · düşman saldırmasın · **yalnız seçtiğim saldırıyı tekrarlasın** · yarım ve çeyrek hız · vuruş kutularını göster · zorluk |
| **Ölçüm** | Son kombonun hasarı, saniyelik hasar, denge; karşılama ve kaçışta "kaç kare erken/geç"; dövüş süresi ve yenen vuruş |
| **Bölüme git** | Herhangi bir bölümün girişinden, sunağından ya da **boss kapısından** seçilen gelişimle başla: harita değişikliklerini baştan oynamadan göreyim |
- Seçimler bir panelde, dövüşten bir dokunuşla açılır; son kurulum hatırlanır. **YENİDEN** düğmesi en çok bir saniyede başa sarar. Dokunma ve kolla çalışır.
- Her şey baştan açık. Tek ayarla "yalnız karşılaştıkların" kipine dönebilsin; yayın sürümünde onu kullanacağız.
- Yeni eklenen her silah, düşman ve boss listeye **kendiliğinden** düşer; test bunu denetler.

### 1.2 Kuyu inişi kaybolmasın
Dalga başında ve güç seçiminden sonra kaydet; açılışta "İNİŞE DEVAM ET". Yarıda kapatmak ölümü geri almaz.

### 1.3 Beş işaret
| İşaret | Cevap |
|---|---|
| ◆ karşıla · ✖ kaç · ▼ zıpla | bugünkü gibi |
| **◯ boz** (yeni) | Hazırlık sırasında dolan halka; yeterli denge hasarı ya da **bozan yetenek** kırar ve düşman açılır. Dolarsa sert sonuç |
| **⛓ tut** (yeni) | Değerse yakalar; **silah değiştirmek** kurtarır, yoksa kısa süre tutar. Tek silahı olan oyuncuya gelmez |
İlk görüldüklerinde ipucu çıksın. Telefonda beş işaret fazla gelirse ⛓ sadeleşir, ◯ kalır.

---
## AŞAMA 2 · Silahlar
**İlke:** her silahın tek bir kuralı, her yeteneğin tek bir işi var (boz · topla · kurtul · yaklaş · alan kapat). İş, menüde yetenek adının yanında yazsın. Aynı düğmeler, silaha göre başka anlam.
| Silah | Yeni kuralı | Yeteneklerin işi |
|---|---|---|
| **Çırak Tırpanı** | **İz:** parlayan üçüncü vuruş iz bırakır; ağır vuruş bütün izleri aynı anda biçer | Hilal izi uzaktan bırakır · Ruh Çarkı dönüşte izleri toplar |
| **Çift Hançer** | **Dikiş:** arkadan her vuruş bir dikiş; silah değiştirince hepsi birden sökülür | Bin Kesik içinden geçip dikiş atar · Gölge Adımı ⛓'den kurtarır |
| **Tokmak** | **Kuruluş:** basılı tutarken üç tık; tam tıkta bırakan bir vuruş yutar ve çok sert iner, kaçıran sıradan vurur | Deprem ◯ bozar · Meteor yaklaşır |
| **Mızrak** | **Uçta kal:** ucuyla vurdukça hızlanır, dibine girilince sıfırlanır; düşmanın üstünden sırıkla atlanır | Yıldırım Hamlesi mesafe açar · Kazıklar alan kapatır |
| **Zincirli Tırpan** | **Bağ:** kanca takılı kalır; yön + saldır ile yakaladığını ötekilere savurursun, ağırsa kendini çekersin | Girdap toplar ve ◯ bozar · Kanca uzaktan bağlar |
| **Kemik Yumruk** | **Nabız:** her karşılama ısıtır; sıcakken zincir bitmez, soğuyunca zayıflar | Yüz Yumruk ◯ bozar · Fırlatma düşmanı mermi yapar |
| **Kemik Yay** | **Saplanan ok:** oklar düşmanda kalır; tam gerilen ağır atış hepsini patlatır | Ok Yağmuru alan kapatır · Delici Ok sıradakilere ok saplar |

**Yeni dört silah**
| Silah | Nerede | Kuralı | Yetenekleri |
|---|---|---|---|
| **Cenaze Çanı** | Bölüm 5, Zangoç | **Ritim:** tempoda basılan vuruş dalga yayar ve zinciri uzatır; tempo dışı zayıf ama cezasız. Tempo ses, titreşim ve parlamayla; ses kapalıyken de oynanır | Büyük Çınlama ◯ bozar · Ağıt düşmanları tempoda sersemletir |
| **Tabut Kalkanı** | Bölüm 7 | **Saklama:** siperde yenen hasar tabutta birikir, bırakınca geri çıkar; taşarsa kırılır | Kapak kendine çeker · Gömü kısa süre dokunulmaz kılar, ⛓'den kurtarır |
| **Ruh Feneri** | Bölüm 9 | **Emir:** hayalet vurur, sen yerini ve hedefini seçersin; sen kaçarken o saldırır | Yer Değiştir hayaletle yerini değiştirir · Parla ◯ bozar |
| **Kemik Testere** | Dipsiz Kuyu, 15. derinlik ödülü | **Isınma:** basılı tuttukça keser ve ısınır; tam sıcakta bırakmak patlatır, geç kalmak kilitler | Biçme ileri sürer · Soğutma çevreyi yakar |

**Dövmenin yerine silah ağacı** (her silah)
+1 kuralı güçlenir · +2 ikinci yetenek · **+3 iki biçimden biri** (oynanışı değiştirir: Tokmak "Örs" ağır ve zırhlı, "Çekiç" iki kat hızlı) · +4 yeteneğin iki geliştirmesinden biri · **+5 ustalık:** o silahın Büyük Hasat'ı değişir. Küçük hasar artışı arkada kalır. Biçim sunakta ücretsiz değişir. Dövme taşı sayısını 11 silaha göre ayarla: tek yolculukta en az üç silah sonuna kadar gider.

**Ruh:** doğru işarete kullanılan yetenek harcadığı Ruh'un yarısını geri verir.
**Karşılama:** ◆ saldırıda son anda kaçmak tam Ruh vermesin; kusursuz oyuncu da karşılamak istesin (bugün işarete bakmadan hep kaçan kusursuz bot kuyuda, işareti okuyanın %81'i kadar iniyor; hedef en çok %65).

**Bitti sayılır:** yetenekler kapalıyken orta botun boss kazanması ortalama en az 15 puan düşer · hiçbir silah ötekilerden %20'den fazla hızlı ya da yavaş öldürmez · her silahın kısa videosu yan yana konunca ritimleri ayırt edilir.

---
## AŞAMA 3 · Boss'lar
**Kural:** kaybolma yalnız Kont'un, yer dalgası yalnız Örs Kardeşler'in, sahte hazırlık yalnız Celladın Gölgesi'nin. Kral hepsini ödünç alır. Öteki boss'lardan bu hareketleri çıkar.
| Boss | Tek fikri | Öğret → uygula → çevir |
|---|---|---|
| **Mezar Bekçisi** | **Işık:** yalnız fenerinin aydınlattığını görür | İşaretleri öğren → karanlıkta arkasına geç → feneri kırılınca o da rastgele vurur |
| **Ölmeyen Kont** | **Kan borcu:** sana vurdukça iyileşir | Tek karşıla → zinciri sonuna dek karşıla → sisten çıkışını sesten bil |
| **Örs Kardeşler** | **Birini ötekine vurdur** | Sırayı oku → abinin örsünü kardeşe indirt → kalan, ölenin silahını alır |
| **Ocak Anası** | **Tırmanış:** gövdesi arenanın kendisi | Ellerinden kaç → eli bacayı kapatsın → sırtına çık, kalbine vur |
| **Zangoç** | **Müzik:** bütün dövüş tek tempoda | Halkadan atla → arenadaki üç çanı ona karşı çal → tempo hızlanır |
| **Boğulmuş Başrahip** | **Yükselen su** | Basamakta kal → suyu dondur, üstünde dövüş (öz gerekmesin) → su altında kısa nefesle bitir |
| **Celladın Gölgesi** | **Gölgeye bak:** gövde yalan söyler, duvardaki gölge söylemez | Bekle → gölgeden oku → ışıklar söner, yalnız ses kalır (titreşim ve ekran izi yedeği olsun) |
| **Fırtına Atlısı** | **Kovalamaca:** ekran akar, mızraklı karşılaşma | Zamanla → tam anda karşılayıp düşür → yerde kısa düello |
| **Eski Çırak** | **Sen:** taktığın iki silahla gelir | Silahını tanı → en çok yaptığın harekete karşılık verir → oyununu değiştir |
| **Ayna** (yeni, bölüm 10) | **Anılar:** eski boss'lardan birer an, art arda | Yedi kısa tek soruluk düello; can değil doğru cevap bitirir |
| **Ölümsüz Kral** | **Ölmüyor:** üç taç, her biri ayrı hareketle koparılır | Karşılama tacı → ◯ bozma tacı → Büyük Hasat ile son |
- Son boss'ların canı %25–30 insin; her dövüş 60–110 saniye (Kral en çok 140).
- Yeni kural ilk 15 saniyede, düşük cezayla bir kez gösterilsin. Ölümden yeniden dövüşe en çok 3 saniye.
- **Hafif zor:** hedef 3–6 deneme. Üçüncü yenilgide ipucu, beşincide Sakin kip hatırlatması.

**Bitti sayılır:** işareti okuyan usta bot her boss'u yener · orta bot %60–90 aralığında · iki boss aynı imza hareketi paylaşmaz (testle denetlenir) · hepsi test odasında her evresinden açılır.

---
## AŞAMA 4 · Düşmanlar: imza hareketler ve bölüme özgü türler
### 4.1 Eldeki 22 türe birer imza
| Düşman | İmza | Cevabı |
|---|---|---|
| Ayaklanan | Yerdeyken bacağına tutunur ⛓ | Silah değiştir |
| Kalkanlı | İki kalkanlı yan yana duvar örer | Üstünden atla, ayır |
| Kemik Okçu | Göğe ok yağmuru; gölgeler yerde belirir | Gölgeye düşman çek |
| Mezar Tazısı | Sürü başı ulur ◯, ötekiler hızlanır | Önce onu sustur |
| Kazmacı | Çukur açar; çukur kalır, o da düşer | Kendi çukuruna it |
| Ağıtçı | Ölen birini diriltir ◯ | Yetiş, boz |
| Kor Kafa | Patlaması ötekilere de işler | Kalabalığa savur |
| Örs Taşıyan | Örsü fırlatır, silahsız kalır | O arada yüklen |
| Zincirci | Seni tutar, başkası vurur ⛓ | Silah değiştir |
| Kemik Yığını, Kemikçik | Kemikçikler birleşip yığını geri kurar | Hızlı temizle |
| Boğulmuş Rahip | Yavaşlatan su birikintisi; Buz dondurur | Zemini çevir |
| Buz Şövalyesi | Kalkanı mermiyi geri yollar | Arkadan ya da ağırla |
| Zıpkıncı | Zıpkın duvarda kalır, üstüne basılır | Basamak yap |
| Çan Taşıyan | Çanı ötekileri zırhlar ◯ | Çalmadan kır |
| Karga | Külünü kapıp kaçar | Kovala, iki katını al |
| İkiz Cellat | Yarı canda ikiye ayrılır | Birini hızla bitir |
| Avcı | Tuzak kurar; düşman da basar | Tuzağa çek |
| Saray Muhafızı | Bekler, ilk vuruşunu karşılar | Ağırı başlat, iptal et |
| Düellocu | Selam verir; bekleyene ötekiler karışmaz | Teke tek ya da hile |
| Aynalı Büyücü | İki kopya; gerçeğin gölgesi var | Gölgeye bak |
| Çürümüş Çırak | Son kullandığın yeteneği kullanır | Zayıfını kullan |

### 4.2 Her bölümün kendi düşmanı (10 yeni tür)
| Bölüm | Yalnız burada | Sorusu |
|---|---|---|
| 1 Açık Mezarlık | Ayaklanan (var) | Kombo |
| 2 Kontun Mahzeni | **Kan Uşağı:** yaralı dostunun kanını içip iyileşir ◯ | Önce kim? |
| 3 Kemik Ocağı | **Körükçü:** havayla iter, alevleri uzatır | Rüzgârı arkana al |
| 4 Kor Kuyusu | **Asılı Madenci:** tavandan üstüne iner ⛓ | Yukarı bak |
| 5 Donuk Avlu | **Donmuş Nöbetçi:** heykel gibi durur, sırtını dönünce yürür | Yüzünü dönük tut |
| 6 Batık Manastır | **Dipteki:** suyun altında dokunulmaz, eliyle yakalar ⛓ | Çıktığı anı bekle |
| 7 Darağacı Uçurumu | **İpteki:** sallanarak vurur; ipi kesilince düşer | İpi ötekilerin üstünde kes |
| 8 Fırtına Sırtı | **Yıldırımcı:** demir çubuk diker, şimşek çubuğa iner | Çubuğun yanına çek |
| 9 Saray Kapısı | **Sancaktar:** sancağı ötekilere yeni hareket verir ◯ | Sancağı devir |
| 10 Aynalı Salon | **Yansıma:** hareketini ters yapar | Onu kendi hatana sür |
| 11 Ölümsüz Taht | **Soytarı:** üç bıçak çevirir; karşıladığın sana geçer | Bıçakları çal, geri at |
- Bir bölümdeki düşmanların en az üçte biri o bölüme ya da o bölgeye özgü olsun. Bir tür en çok iki bölümde yerli sayılır (bölüm 10 hariç, orası karışık).
- Yeni tür kapısı geçerli (`docs/DUSMANLAR.md`): tek başına öğret, sonra karıştır; silüeti ayrı; sesi kapalıyken okunur.
- **Seçkin düşman yolculuğa girsin:** bölüm 3'ten sonra bölüm başına bir, adı ve ödülüyle. Kuyu havuzlarına yeni türleri de ekle.
- Aynı arenada en çok bir **yeni** imza öğretilir. Normalde bir yakın bir uzak saldırgan kuralı kalır; ikinci yarıda ikili uyumlar olabilir.

---
## AŞAMA 5 · Yol ağacı
- 54 düğüm → **36, hepsi davranış.** Yüzde düğümleri niteliklere geçer. Seviye 40'ta ~24 puan: hepsi alınamaz. Yeniden dağıtmak ücretsiz.
- Düğümlerin kendi simgesi olsun; dokunmadan ne işe yaradığı anlaşılsın.
- **Kemik** (karşılama, siper, ağır) ve **Gölge** (kaçış, hava, arkadan) sadeleşir.
- **Ruh yolu baştan:** durum etkileri özlere, silah değiştirme silah ağacına gider. Yerine üç yaşama biçimi:
  - **Adak:** can verip Ruh al, eşikte yaşa. Ruh bitince yetenek canla ödenir.
  - **Çağıran:** Ruh'u hayalete çevir. Son Vuruş hayalet bırakır, Büyük Hasat hepsini patlatır.
  - **Biriktiren:** harcama, taş gibi ol. Dolu her Ruh gözü gelen vuruşu yumuşatır, Hasat hepsini yakar.
- Eski kayıtta harcanmış yol puanı ve dövme taşı **eksiksiz geri verilir**; oyuncuya bir kez söylenir.
- Kuyu güçlerini yeni ağaca bağla: bugün 74 gücün yalnız üçü botun derinliğini belirgin değiştiriyor. Güçler kümelensin, ikincisi birinciyi büyütsün.

---
## AŞAMA 6 · Haritalar
- **Boss'a giden yol her bölümde yaklaşık %20 uzasın.** Ölçü: botun girişten boss kapısına süresi, bugüne göre %15–25 fazla. Uzayan yer boş koridor olmasın: yeni düşmanın öğretildiği bir oda, bir karşılaşma, bir gizli yer ya da kısa bir platform bölümü. Sunak ile boss arası uzamasın.
- **Silah kapıları:** her yeni silah eski bölümlerde en az bir gizli yer açar (Zincirli Tırpan halkaya tutunur, Tokmak zemini kırar, Mızrak sırıkla atlar, Çan kapıyı titreştirir…). Hiçbiri ana yol için zorunlu değil.
- **İki isteğe bağlı alan:** biri mühür kollarında, biri Sığınak'ın altında. Kendi düşmanı ve kendi ödülü olsun.
- **Dört mühür:** üçü saray kapısını açar; dördüncüsü Kral'dan sonra gerçek sonu açar.
- **Yeni Yolculuk +:** boss'lara birer yeni hareket ya da evre, yalnız sayı artışı değil.

**Bitti sayılır:** bot yolculuğu bitirir (bugün ~32 dk; hedef 60–75) · bölüm 10'da takılan `sefer` tohum 5 düzelir · her yere gerçek fizikle ulaşılır.

---
## AŞAMA 7 · Toparlama
Bütün denge tabloları baştan ölçülür; `acemi` ölçümü bugünkünden kötü olmaz; soğuk göz incelemesi yapılır. Bütün sayılar `Veri/` tablolarında, belgeler gerçek hâlle aynı.

## Her aşamanın kapısı
`verify` skill'i · `test/calistir.sh` bütünüyle geçer (yeni işaretler `adil`e, yeni ekranlar `ekran`a, yeni kayıt alanları `kayit`e eklenir) · kare araçlarıyla **bakılmış** görüntü · eski kayıtla açılış · SE 3 ve uzun telefonda düzen · Mac `SONUC: PASS` · IPA ve APK hazır · `DURUM.md` güncel, denenmeyen açıkça yazılı.

Şimdi `docs/PLAN.md`'yi yaz ve Aşama 1'e başla.
