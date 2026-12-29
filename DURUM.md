# 📍 DURUM (en yeni üstte; kısa tut)
**Büyük güncelleme (`docs/PLAN.md`): Aşama 6 (haritalar) yazıldı, Deniz'in onayı bekleniyor.** Sıradaki: Aşama 7 (toparlama), onaydan sonra. Aşama 1–6'nın **hiçbir şeyi denenmedi**: yalnız kod derlendi, yeni görsellerin sayfasına bakıldı. Test, bot ölçümü, kare çekimi, IPA ve APK yok (Deniz: yedi aşama bitince bir kez).
- **Aşama 6 · haritalar:** 11 bölümün ana yolu uzadı (yeni karşılaşma, yerlinin öğretildiği oda, platform bölümü, gizli yer; sunak ile boss arası aynı). **15 silah kapısı:** on yeni silahın her biri eski bölümlerde en az bir gizli yer açar, hiçbiri ana yolda gerekmez. **İki isteğe bağlı alan:** Kemiklik (Sığınak'ın altı; Yalan Sandık, tılsım Yalan Dişi) ve Sessiz Kule (Donuk Avlu'nun sonu; Suskun, tılsım Sessizlik Yemini). **Dört mühür:** üçü sarayı, dördü Kral'ın ardını açar; orada yeni boss **Taçsız** (dört evre, dört eski boss'un kuralı) ve gerçek son. **Yeni Yolculuk +:** her boss'a yalnız orada gelen bir hareket; test odasında da açılır. `docs/BOLUMLER.md`, `docs/DUSMANLAR.md`
- **Aşama 6'da ölçülmeyen:** yolların süresi (hedef %15–25 uzun; harita dosyasında oda uzunlukları bölüme göre %7–30, çoğunda %16–22 arttı, gizli yerler dahil; botun süresi ölçülmedi), her yere fizikle ulaşılması, silah kapılarının açılması, Taçsız'ın canı ve süresi, yeni hareketlerin zorluğu, iki yeni düşman, 4 yeni ses (kulakla dinlenmedi), `sefer` tohum 5 (bölüm 10 baştan değişti, düzelip düzelmediği bilinmiyor). **Yazıldı, çalıştırılmadı:** `harita` (silahlı gezgin, mühürler, iki son), `boss` (Taçsız, Yolculuk +), `imza`, `oda`, `adil`, `sefer` (60–75 dk ve gerçek sona giden tam sefer).
- **Aşama 5 · yol ağacı:** 54 düğüm → **36, hepsi davranış**; her birinin simgesi ve dokunmadan okunan sözü var. Yüzdeler niteliklere, durum etkileri özlere, silah yankısı +3 dövmeye geçti. Seviye 40'ta 24 yol puanı (13 seviyeden, 11 boss'tan). **Ruh yolu baştan:** Adak, Çağıran, Biriktiren. Eski kayıt harcadığı puanı, taşı ve külü geri alır, bir kez söylenir. Kuyuda güçler on kümede toplanır, ikincisi bütün kümeyi %35 büyütür. `docs/GELISIM.md`, `docs/BOLUMLER.md`
- **Aşama 5'te ölçülmeyen:** nitelik yüzdeleri, adağın bedeli, hayaletlerin hasarı, kabuğun yumuşatması, yangının süresi, kümenin %35'i ve kuyu derinliğine etkisi; 5 yeni ses (kulakla dinlenmedi). **Yazıldı, çalıştırılmadı:** `test/calistir.sh agac` (ağaç, puan bütçesi, iade, kümeler, üç biçim).
- **Aşama 4 · düşmanlar:** eldeki 22 türün her birine tek imza ve tek cevap (çukur, kapan, gölge, patlama ve şimşek düşmana da işler). **On yeni tür**, her biri yalnız kendi bölümünde: Kan Uşağı, Körükçü, Asılı Madenci, Donmuş Nöbetçi, Dipteki, İpteki, Yıldırımcı, Sancaktar, Yansıma, Soytarı. Bölüm 4–11'de birer **adlı seçkin**. Kuyu havuzlarına hepsi girdi. İlk görülen imzanın adı ve cevabı bir kez yazılır. `docs/DUSMANLAR.md`
- **Aşama 4'te ölçülmeyen:** bütün imza süreleri ve payları, yeni türlerin canı ve hasarı, seçkinlerin zorluğu, bölümlerin yeni zorluğu, 19 yeni ses (kulakla dinlenmedi). **Yazıldı, çalıştırılmadı:** `test/calistir.sh imza` (her imza oynanıyor mu, dövüş donuyor mu, yerli oranı, seçkin ödülü, eski kayıt).
- **Aşama 3 · boss'lar:** on boss'un her biri tek fikrin çevresinde yeniden kuruldu (ışık, kan borcu, kardeşler, tırmanış, tempo, yükselen su, gölge, kovalamaca, sen, üç taç), her birinin üç evresi ayrı. **Yeni boss Ayna** bölüm 10'un sonunda, kendi salonu ve sunağıyla. Kaybolma, yer dalgası ve sahte hazırlık öteki boss'lardan çıkarıldı. `docs/DUSMANLAR.md`
- **Son boss'ların canı** %28 indi (Gölge, Atlı, Çırak, Kral), Zangoç %12, Başrahip %19. İlk 15 saniye vuruşlar az acıtır ve kuralı gösterir. Yenilince boss kapısının önünden en çok 3 saniyede yeniden; 3. yenilgide ipucu, 5.'de Sakin kip.
- **Aşama 3'te ölçülmeyen:** bütün süreler, canlar ve kazanma oranları; çanın, suyun, bacanın ve sürüşün payları; Ayna'nın yedi anısının uzunluğu; 15 yeni ses (kulakla dinlenmedi). **Yazıldı, çalıştırılmadı:** imza denetimi, orta %60–90, 60–110 saniye, her boss her evresinden, boss kuralıyla oynayan bot.
- **Aşama 2 · silahlar:** 7 silahın her birine tek kural (iz, dikiş, kuruluş, uçta kal, bağ, saplanan ok, nabız) ve yeteneklerine tek iş. **Dört yeni silah:** Cenaze Çanı (bölüm 5, Zangoç), Tabut Kalkanı (bölüm 7 sandığı), Ruh Feneri (bölüm 9 sandığı), Kemik Testere (kuyu 15). Eski kayıt, yerini geçtiyse silahı açılışta alır.
- **Silah ağacı** dövmenin yerine: +1…+5, biçim A/B ve geliştirme ücretsiz değişir. Test odasında ikisi de seçilir, ağaç oradan da açılır. Her silahın kuralı ilk kez ele alınınca ipucuyla hatırlatılır (11 yeni ipucu).
- **Ruh iadesi:** doğru işarete kullanılan yetenek yarısını geri verir. **◆'den kaçmak** çeyrek Ruh verir, crit vermez.
- **Ölçülmeyen denge:** 11 silahın süreleri ve hasarları, silah hasar artışı %10 yerine %6, zincirin ağırı artık çekmemesi, kazıkların bir buçuk saniye durması, soğuk yumruğun zayıflığı. Aşama 1'den: Ağıtçı, Zincirci, Ocak Anası.
- **Yazıldı, çalıştırılmadı:** silahın kuralıyla oynayan bot, yeteneksiz boss karşılaştırması, silah süresi ±%20, hep kaçan bot, taş hesabı, eski kayıt; Aşama 1'den `oda` ve `adil`.
- **Aşama 1:** test odası (yedi sekme, yolculuğa yazmaz), kuyu inişi kaydı (İNİŞE DEVAM ET), ◯ boz ve ⛓ tut işaretleri.

**Yayında:** 0.4 · 122 yayımda (yeni ışık, kayıt aktarma). Önceki 0.3 · 117: bütün iPhone boyları, ilk kez oynayana ipuçları, Dipsiz Kuyu ve olay dalgaları.
**Android tam sürüm A2 (27 Ara, Deniz istedi):** iPhone'daki her işlev tablette: yolculuk, kuyu, kayıt, müzik, ortam sesi, titreşim, Xbox kolu, yeni ışık. Düğmeler tablette köşeye doğru dörtte bir küçülür. `docs/MIMARI.md` "Android"
**Kayıt aktarma:** AYARLAR, KAYIT AKTAR: kayıt kendine yollanan bir mesaj olur, öbür cihaz panodan okur (Android'de "Paylaş" ile de). İki yönde, ağ yok. iPhone'da 0.4 eskisinin ÜSTÜNE kurulmalı: uygulama silinirse kayıt gider.

**Işık güncellemesi (27 Ara, Deniz istedi: Replaced'in ışık ve piksel birleşimi):** var olan görsellere dokunulmadı; ışık demetleri, zemin kenar ışığı, yansıma, bölgeye göre yağmur, kar, kor, toz, parlama, iki renk kenar ışığı ve vinyet eklendi. `docs/MIMARI.md` "Hava katmanları"
- Görüldü: 13 bölge karesi önce/sonra, dört bölgede dövüş, altı bölümde bot yolculuğu, uzun ekran. Çizim sayısı 445 genişlikte en çok 263, uzun ekranda 457 (bütçe 500).
- Denetim: `sefer` tohum 5 kaldı (bölüm 10'da bot ikinci arenayı geçemiyor); ışıktan önceki kodda da birebir aynı kalıyor. Gerisi geçti. Mac'te 0.4 · 122: SE 3, 17 Pro Max ve 17 Pro görüldü; 58,0 ve 56,6 fps (117'de 57,6–57,8), bellek 71–74 MB. 16e'ye süre yetmedi. **Denenmedi:** gerçek telefonda fps ve ısınma, paylaşma penceresi ve yapıştırma izni.

## Bekleyen
- [ ] Deniz ve deneyenler: geri bildirim (vuruş hissi, düğmeler, zorluk, ses, Xbox kolu). Açılış ekranının sol üstündeki sürüm numarası hangi derleme olduğunu söyler.

## Ne var
- **Dünya:** Sığınak + 11 bağlı bölüm, iki isteğe bağlı alan, gerçek sonun arenası, 7 görünüş, sunak (dinlen, seviye, ağaç, donanım, dövme, geçiş), kestirme, geri alınan kül, mühürlü saray kapısı, yeni yolculuk. `docs/BOLUMLER.md`
- **Dövüş:** 11 silah × 16 hareket (2 özel yetenek dahil), her silahın kendi kuralı ve ağacı, geçiş vuruşu, Ruh İptali, Büyük Hasat, Son Vuruş, karşılık, ahenk, 4 öz ve durum birleşimleri, duvar ve çift zıplama. `docs/DOVUS.md`
- **Düşman:** 34 tür (12'si tek yere ait), 10 adlı seçkin, 12 boss dövüşü (13 boss). `docs/DUSMANLAR.md` · **Gelişim:** 40 seviye, 36 düğüm, 20 tılsım. `docs/GELISIM.md`
- **Işık:** bütün ışıklar tek listeden; kenar ışığı, ışıktan kaçan gölge, sis, karanlık katmanı. `docs/MIMARI.md`
- **Dipsiz Kuyu:** sonu olmayan dalga kipi; 5 kat ve 5 boss çukuru, 78 lütuf (on kümede), seçkin düşman, rekor ve eşik ödülleri. Açılış ekranından da girilir. `docs/BOLUMLER.md`
- **Kol:** Xbox düzeni ×2, bütün menüler kolla, titreşim, kopunca duraklar.
- **Telefon boyları:** 16:9 (SE, 8) ve uzun ekran (çentik, ada, Pro Max), iOS 16+. `docs/MIMARI.md` "Telefon boyları"
- **İlk dakikalar:** ilk bölümün tabelaları + 24 ipucu (gerektiği anda çıkar, düğmesi parlar, yapılınca bir daha gelmez).

## Denenen ve görülen (25 Ara, bu makinede)
- Bot bütün oyunu 20 yolculuğun 20'sinde bitirdi (silah ve yol karışık). Her durağa gerçek fizikle gidilebildi.
- 301 saldırı ve uzaklıkta kaçış penceresi en az 7 kare, ortalama 15; 16 tuzağın hepsi iki yönden geçilir.
- Boss, orta bot kazanma %: 100 · 95 · 83 · 95 · 90 · 95 · 97 · 92 · 92 · son 80; usta bot hepsinde 100. Süre 42–130 sn. Silah süresi farkı 88–115 (ortalama 100).
- Dövüş ölçütleri, 216.000 karelik rastgele düğme, 30 kaydın birebir tekrarı, 218 ekran hâli, 224 eksik + 300 bozuk kayıt: hepsi geçti.
- Kuyu: 72 bot inişi (takılan yok), 12 iniş kabuğuyla uçtan uca (kapı, lütuf, kat, ölüm, sonuç, bir daha, dönüş); beş kat ve çukurlar kare kare.
- Rastgele dokunuş ve kol: 110 oyun × 6 dk, uygulama arada kapanıp açılarak; çökme, sınır dışı sayı, takılan ekran yok.
- Kol benzetimle denendi: iki düzende bütün eylemler, 60 menü hâli.
- Kare kare bakıldı: 12 bölümün girişi, 10 boss'un her saldırısı, 6 yeni silahın hafif, ağır, hava ve iki yeteneği.
- Geniş ekran (542 birim, çentik payıyla): bütün menüler, 11 bölüm, kuyunun katları kare kare; rastgele dokunuş, kol, kuyu ve iki baştan sona yolculuk geçti. SE görünümü değişmedi.
- Acemi bot, ilk iki bölüm (Çırak): isabet %20 → 2,8 ve 18,8 ölüm · %35 → 0,2 ve 4,5 · %50 → 0 ve 1,3. Sakin kipte %20 isabetle 0,1 ve 1. İkinci bölümün boss'u gerçek sınav; beşinci yenilgide Sakin kip hatırlatılır.
- Mac'in sanal telefonlarında (SE 3, 17 Pro Max, 17 Pro, 16e): açılış, dövüş ve düğme düzeni; tam ekran, ada ve çentik göstergeyi kapatmıyor, pikseller eşit. Kare başına iş 1,1–1,3 ms, bellek 73 MB; bölüm yüklemeleri dahil ortalama 57,6–57,8 fps (sanal makine).

## Android A2: denenen (27 Ara, sanal Android 12, 2000×1200)
- Örnek iPhone kaydı mesajla geldi, DEVAM ET bölüm 5'ten sürdü; tabletten geri gönderilen mesaj okundu. Boş pano, başka yazı, yarım mesaj söylenir. 400 bozuk mesajın hiçbiri yanlış kayıt vermedi.
- A1 üstüne kurulum, kapatıp açma, arkaya alma; bozuk kayıt yedekten açılır. 900 rastgele dokunuş: çökme yok, bellek ~47 MB. Sistemin ses hizmeti düşürülünce müzik kendiliğinden döndü.
- Müzik karışımı bilgisayarda ölçüldü: döngü dikişsiz, taşma yok. iPhone'un ses hesabı ortak dosyaya taşındı, 2 milyon adımda eskisiyle birebir.
- Yeni ışık dört bölümde bakıldı: kare başına en çok 318 parça, 45 küme (sınır 2400 ve 600).
- **Denenmedi:** A2 gerçek tablette, gerçek kol ve titreşimi, gerçek fps, sesler kulakla, iPhone'da paylaşma penceresi (sanal telefonda yalnız ekranı görüldü).

## Hiç denenmedi
- Gerçek telefon: dokunma, titreşim, ısınma, pil, gerçek fps. Gerçek Xbox kolu ve titreşimi. Sesler ve müzik **kulakla dinlenmedi**.
- Telefon araması ya da başka uygulamayla kesilince sesin geri gelmesi.

## Kararlar
- 29 Ara · Dördüncü mühür ayrı bir eşya değil, dört kol boss'unun hepsi: hangi üçünü önce yeneceğin yine sana kalır, gerçek son da kimseyi aynı yere bir daha göndermez.
- 29 Ara · Kemiklik ve Sessiz Kule'nin düşmanları kuyuda çıkmaz: iki alanın ödülü görülmemiş bir soru olsun.
- 29 Ara · Silah kapısında yanlış silah tıkırdar, ne istediği yazıyla söylenir: gizli yer aranır, kural aranmaz.
- 29 Ara · Yeni Yolculuk +'nın hareketleri kuyuda 25. derinlikten sonra da gelir: ikinci yolculuğa başlamayan da görür.
- 29 Ara · Taçsız dört eski boss'un kuralını taşır, yeni kural öğretmez: son sınav öğrendiklerin olsun.
- 29 Ara · Adak yalnız yerde boştayken ve yeni basışta olur: İptal için basılıp geç kalan düğme can harcatmasın.
- 29 Ara · Hayalet biçilen düşmanın kendisidir (kendi görüntüsü, kendi yakın saldırısı); boss hayalet olmaz, görüntüsü olmayanın yerine senin gölgen kalkar. Yeni çizim gerekmedi.
- 29 Ara · Eski kayıtta silahların dövmesi de sıfırlanır ve taşı, külü geri verilir: plan "dövme taşı eksiksiz geri" diyordu, silah ağacı zaten baştan yazıldı.
- 29 Ara · Yol puanı 24'te durur, fazlası dövme taşına döner: ikinci yolculukta bile seçim seçim kalsın.
- 29 Ara · Kuyuda üst güçler kaynağını da getirir (Ölüler Safı tek başına da hayalet kaldırır): boşa giden lütuf olmasın.
- 29 Ara · Yansıma'nın ayrı görseli yok, oyuncunun kendi karelerini kullanır: hangi silahla gelirsen onunla karşına çıkar. Soytarı bölüm 11'de arena olmadığından yalnız gezer.
- 29 Ara · Asılı Madenci'nin inişi ⛓, elinde tek silah olana ✖ gelir (tek silahlı tutuştan kurtulamaz). Tavan 6 ile 14 karo arasında değilse yerde dövüşür; İpteki de ip sığmayan yerde yaya.
- 29 Ara · Karga'nın kaptığı kül azdır (taşıdığının sekizde biri, bölüme göre sınırlı) ve kargayı kaçıran yalnız onu yitirir: ölünce kül düşürme kuralı zaten var, ikinci bir ceza olmasın.
- 29 Ara · Adlı seçkinler bir kez biçilir: sunakta geri gelselerdi taş ve puan sonsuz olurdu.
- 29 Ara · Boss'a yenilince son sunak değil boss kapısının önü: 3 saniye kuralı yürüyüşe sığmıyordu. Boss dışında ölünce hâlâ son sunak.
- 29 Ara · Kral'ın son tacında can bitince her isabet Ruh doldurur: Büyük Hasat beklemek değil, dövüşün sonu olsun.
- 29 Ara · Ayna'nın canı yok, cevap sayılır: silahı güçlü olan da zayıf olan da aynı yedi soruyu cevaplar. Tek silah takana ⛓ sorusu karşılama olarak gelir.
- 29 Ara · Ayna Dipsiz Kuyu'ya konmadı: kuyunun gücü hasarla büyür, Ayna hasar saymaz.
- 29 Ara · Gölge'nin karanlığında işaret geldiği yanda belirir: ses kapalı oynayan da okuyabilsin.
- 29 Ara · Eski Çırak öteki silahlarda oyuncunun kendi görsellerini kullanır: gerçekten senin silahınla gelir, yeni çizim gerekmez.
- 29 Ara · Eski silahların kuralı yeni düğme istemez: hepsi basılı tutma, zamanlama ya da silah değiştirmeden doğar.
- 29 Ara · Zincirin kancası ağır düşmanı ve boss'u çekmez, bağlar; yön + saldır oyuncuyu ona uçurur: boss'u sürüklemek dövüşü bozuyordu.
- 29 Ara · Çanın temposu gerçek zamanda akar (vuruş donması onu durdurmaz): kulakla tutulan tempo kaymasın. Ses kapalıyken ayaktaki çizgiler ve titreşim aynı şeyi söyler.
- 29 Ara · Fenerde kaçmak ve savunmak hayaletin emrini kesmez: "sen kaçarken o vurur" silahın kendisi.
- 29 Ara · Yıldırım Hamlesi'nin işi "kurtarır": yer yarığından ve ⛓'den de çıkarır, yoksa mızrağın kurtaran yeteneği olmuyordu.
- 29 Ara · Hançer ◆'den kıl payı kaçınca crit'ini korur: kuralı arkaya geçmek.
- 29 Ara · Biçimler görünüşü değiştirmez, hızı, hasarı ve davranışı değiştirir: 22 ayrı çizim yerine oynanış.
- 29 Ara · ◯'nin ilk örnekleri Ağıtçı ve Ocak Anası, ⛓'ninki Zincirci: üçünün de hareketi zaten "hazırlan" ya da "yakala" diyordu; öbür düşmanlar Aşama 3 ve 4'te alır.
- 29 Ara · ⛓ hasarını tutuşun sonunda verir: silah değiştirip kurtulan hiç can kaybetmez.
- 29 Ara · Kuyuda dalganın ortasında çıkan aynı dalganın başından sürer ama eksilen can, Ruh ve iksir geri gelmez: kapatıp açmak hile olmasın.
- 29 Ara · Test odasında ağır çekim dünyayı iki ya da dört karede bir ilerletir; aradaki basışlar birikir, tuş kaybolmaz.
- 29 Ara · Test odasından kuyuya inilmez: kuyunun kaydı ve rekoru yolculuğundur.
- 27 Ara · Kayıt aktarma mesajla: oyun ağ kullanmıyor, hesap istemiyor; iPhone ile Android arasında ortak yol pano ve mesaj. Düğme yerleri ve ses ayarı cihazda kalır, yolculuk ve zorluk taşınır.
- 27 Ara · Işık iyileştirmesi gölgelendiriciyle değil çizim listesiyle: iPhone, Android ve buradaki kare aracı aynı görüntüyü verir.
- 26 Ara · Android kabuğu Kotlin değil Java, Gradle yok: ek araç inmez, `Android/derle.sh` tek betikle basar. iPhone uygulaması tamamen Swift kalır.
- 26 Ara · APK imza anahtarı depoda durmaz (depo açık): projenin özel dosyalarında; başka anahtarla basılan APK eskisinin üstüne kurulmaz.
- 25 Ara · Uzun telefonda 250 satır sabit, manzara yana genişler (Deniz: bütün iPhone boyları): karakter boyu ve dövüş mesafesi her telefonda aynı kalır.
- 25 Ara · En düşük iOS 17 → 16: iPhone 8 ve X de kurabilsin; kod bunun için yalnız bir satır değişti.
- 25 Ara · Kapsam (Deniz): bağlı haritalarla en az 10 bölüm, derin dövüş, silaha özgü yetenek, Xbox kolu; grafik tarzı korunur, ışık ve gölge iyileşir; müziğe emek harcanmaz.
- 25 Ara · Ölünce yalnız kül kaybedilir ve geri alınır; eşya, seviye, açılan kapı kalır.
- 25 Ara · Dipsiz Kuyu eklendi (Deniz: eğlenceli eklemeler serbest): kısa oturumda dövüş; yolculuğun dengesine dokunmaz, yalnız kül ve birkaç taş verir.
- 25 Ara · İkinci yetenek dövme +2'de açılır: her silaha dönmek için neden olsun.
- 25 Ara · İşaret dili renkle de konuşur (kemik beyazı ◆, turuncu ✖, lila ▼), ama şekil hep yanında: kırmızı-yeşile dayanmaz.
- 25 Ara · Mac derlemesi iki makine türünde birden sıraya girer: Apple Mac'lerde yer bulunamayınca derleme hiç başlamadı.
- 24 Ara · Ad (Deniz): Acolyte of Death. Hikâye sonra.
- 24 Ara · Görseller Blender yerine kendi numpy çizicimizle. · Büyük Hasat için ayrı Ruh düğmesi. · Dövüş ekranın biraz solunda; altında biri olan düğme solar.

## Dersler
- `swiftc -frontend -parse` ad çakışmasını görmez; aynı işlevde iki kez aynı ad 7 dakikalık derlemeyi düşürdü. App ile Cekirdek arasındaki çift adı `arac/ciftad.py` yakalar (her `test/calistir.sh`'te koşar).
- SwiftUI: kapanırken solan pencere hemen açılırsa eski `@State` ile dirilir; `.id(numara)` ver.
- Ekran çekiminde "ilk açılış" gerçekten boş kayıtla ve en başta çekilir.
- Derleme sürerken `main`'e bir şey gönderilirse süren derleme iptal olur.
- `SKView` ilk kareye dek açık gri durur ve `contentScaleFactor`'ı dinlemez: açılışı örtü (`ortu`) kapatır, tam kat ayrı yüzey (`perde`) ile sağlanır. İkisi de Mac görüntüsüyle doğrulandı.
- İki benzetimci aynı anda açıkken Mac denemesi 4 kat yavaşlar; önceki telefon kapatılır.
- Ödül listesi elle yazılınca biri eksik, biri iki kez çıktı: `test veri` artık sayıyor.

## Geçmiş
- 2026-12-25 · Kullanıcı testi sürümü: telefon boyları, ipuçları, kuyu olayları. Dipsiz Kuyu. İkinci prototip: bölümler, silahlar, boss'lar, gelişim, kol, ışık.
- 2026-12-24 · Aşama 0 ve 1: çekirdek, his odası + 6 tur, ilk IPA. Araştırma, tasarım ve araçlar.
