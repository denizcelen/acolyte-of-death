# 🏗️ Mimari ve bütçe
## Üç katman
1. **`Cekirdek/`** saf Swift, hiçbir Apple kütüphanesi yok, tam sayı ya da sabit adımlı 60 Hz benzetim, tohumlu rastgelelik. Girdi: kare başına düğme durumu. Çıktı: durum + **çizim listesi** (görsel adı, x, y, yön, renk, katman) + ses/titreşim olayları.
2. **`App/`** çizim listesini SpriteKit'e basar, dokunuşu girdiye çevirir, ses ve titreşim çalar. Oyun kuralı içermez. Menüler SwiftUI ya da aynı piksel çizim; oyun içi HUD piksel.
3. **`arac/`** aynı çizim listesini burada PNG/GIF'e basar.

**Neden:** Bu makinede iPhone benzetimi yok, Mac derlemesi ~11 dk bekletir. Çizim listesi sayesinde dövüş burada kare kare **görülür**, botlar binlerce dövüş oynar, her dövüş girdi kaydından birebir tekrarlanır (hata = kayıt dosyası).
Fizik için SKPhysics kullanılmaz: kendi dikdörtgen çarpışman, belirlenimci.

| Klasör | İçinde |
|---|---|
| `Cekirdek/Dovus` | `TestAdim` (test odasının kuralları ve ölçümü) · `KuyuKayit` · `Dunya` (kare döngüsü) · `Oyuncu` · `Dusman` · `Vurus` · `Kurallar` (silahların kuralı ve ağacı) · `RuhYolu` (adak, çağıran, biriktiren) · `BossKural` (boss'ların tek fikirleri ve sahnesi) · `Gizli` (silah kapıları, halka, yuva) · `Mermiler` · `Etki` (durum, gölge vuruş, ahenk) · `Bolum` (karo, tuzak, arena, ödül) · `Harita` |
| `Cekirdek/Veri` | bütün sayılar: hareket, silah, düşman, boss, his, ağaç (`AgacVeri`, `RuhVeri`, kuyu kümeleri `KumeVeri`), kahraman, haritalar |
| `Cekirdek/Arayuz` | `Oyun` (ekran akışı, kayıt) · `DunyaCiz` (sahne, ışık) · `KuralCiz` (iz, dikiş, tempo, ısı…) · `BossCiz` (su, çan, karanlık, taç, anı…) · `Gosterge` · `Ekranlar` · `Kol` (Xbox) · `TestOdasi` (panel, akış) · `Deneme` (kare aracının sahneleri) |
| `App` | `OyunView` (SpriteKit) · `Yonetici` (döngü, ses, titreşim) · `KolOkuyucu` (GameController) · `SesCalar` · `Titrestirici` |

## Çizim
- Bütün dokular `.nearest`; her konum çizimden önce tam piksele yuvarlanır.
- `SKEmitterNode` kullanma: parçacık dokusunda `.nearest` etkisiz kalıyor (K). Kendi kare parçacık havuzun olsun.
- Vuruş kutusu ve durum açıkken çizen deneme kipi ilk günden bulunur.
- **Işık:** her kare görünen ışıklar bir kez toplanır (meşale, fener, mermi, patlama…). Toplamalı hale + karanlık katmanı + en güçlü ışığın yönünde 1 piksel kenar ışığı (`Cizim.siluet`) ve ters yöne uzayan gölge. Bölüm teması sis rengini, ortam tonunu ve ay yönünü verir (`Tema`).
- **Hava katmanları** (`IsikCiz.swift`, sayılar `Veri/IsikVeri.swift`, görseller `hava` atlası ve `vinyet`): tavandan inen ışık demeti, ayın halesi, zemin kenarına düşen ışık ve yansıması, bölgenin yağmuru, karı, koru ya da tozu, karanlığın üstünde kalan parlama, savuruşun kendi ışığı, kişinin iki yanında iki renk kenar ışığı. Hepsi çizim listesinde: gölgelendirici ya da tam ekran geçişi yok, her kabukta aynı çıkar. Oyuncuya yakın kaynağın parlaması kısılır ki dövüş örtülmesin.
- **Doku yükleme:** yalnız o bölümün düşmanı, arka planı ve haritası; sıradaki bölüm arka planda ısıtılır.
- Yön: yalnız yatay (sol ve sağ).

## Telefon boyları
- Her telefonda **250 satır** görünür; yalnız genişlik değişir: 16:9 → 445, uzun ekran → 541–544 birim (`EKRAN_G`, uygulama açılırken `Olcu` yazar). Düşman menzili, kamera ve arka plan bu genişliğe göre çalışır.
- Göstergeler ve menüler 445'lik tasarımda yazılır, `Yerlesim` taşır: can ve Ruh sola, kül ve ahenk sağa, menü ve boss canı ortaya. `KENAR` = çentik ya da ada payı, iki yanda eşit.
- Düğme yerleri kayıtta tasarım birimiyle durur, kendi yarısının kenarına yaslanır: kayıt başka telefonda da doğru açılır.
- Oyun birim başına tam kat pikselle ayrı bir yüzeye çizilir (`OyunView.perde`, boyu `Olcu`'da), yüzey dönüşümle ekrana oturur: SE'de ölçekleme yok, ötekilerde pikseller eşit kalır. `SKView` `contentScaleFactor`'ı dinlemez (Mac'te ölçüldü).
- Gökler 560 geniş (ortadaki 445 asıl çizim, yanlar ayna). Burada denemek: `GENIS=542 KENAR=32` ile `arac/kare.sh`, `arac/film.sh`, `test/calistir.sh`.
- İpuçları (`IpucuVeri`): gerektiği anda çıkar, yapılınca söner, yapılmazsa en çok iki kez; hangileri görüldüğü kayıtta.

## Görsel üretim: 2,5B iskelet → piksel (oyunda kullanılan)
`python3 arac/uret/uret.py` bütün kareleri ~7 sn'de basar (Blender yok; numpy). `cizer.py` parça gövde + eklem açısı + 3 ton + dış çizgi · `oyuncu.py`, `dusmanlar.py` poz satırları · `efekt.py` silah izi ve kıvılcım · `dunya.py` arka plan · `yazi.py` Türkçe piksel yazı · `ses.py` vuruş sesleri · `muzik.py` iki katmanlı müzik. Çıktı `Kaynak/`. İkinci prototip: `silahlar.py` + `silah_poz.py` (7 silah) · `yenidusman.py` · `bosslar.py` · `temalar.py` + `karo.py` (7 bölge) · `nesneler.py` · `hava.py` (ışık ve hava) · `ikonlar.py` · `dugumler.py` (yol ağacının 36 simgesi) · `ses2.py`; bölüm görselleri `arac/bolum.py`.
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

## Denetim (`test/calistir.sh [grup…]`)
| Grup | Neye bakar |
|---|---|
| `veri` | süreler, görseller, boss imzaları, haritalar, ödüllerin bir kez bulunması |
| `agac` | yol ağacı, yol puanı bütçesi, eski kaydın iadesi, kuyu kümeleri, Ruh yolunun üç biçimi |
| `harita` | her durağa gerçek fizikle gidilir; ana yol silah istemez, her silah kapısının ardında bir şey var; mühürler, kapıların karşılığı, iki son |
| `tekrar` `iskence` | belirlenimcilik; rastgele düğme |
| `maymun` | bütün oyun: rastgele dokunuş, kol, kapatıp açma (`KEZ=110` uzun hâli) |
| `acemi [0-2]` | düşük isabetli bot ilk iki bölümde kaç kez düşer (tek başına çalıştırılır) |
| `kuyu` | Dipsiz Kuyu: kurallar, kabuğuyla uçtan uca, altı bot iniş dağılımı |
| `oda` | test odası: listeler veriden türer, kurallar tutar, yolculuğa yazmaz; yarım kalan kuyu inişi |
| `dovus` `zorluk` `adil` | §9 ölçütleri, her saldırıdan kaçılabilirlik (`adil <tür> …` yalnız o türler) |
| `boss [1,2,…]` | 12 boss dövüşü (`DENGE="bölüm:can%:güç%,…"` ile derlemeden denge denenir), 11 silah × 4 tohum, süre ve kazanma; yetenekli ve yeteneksiz; Yeni Yolculuk + hareketleri |
| `ekran` `kol` `kayit` | bütün menü hâlleri, Xbox tuşları, bozuk ve eski kayıt |
| `sefer [usta] 1,2,3` | bot bütün oyunu oynar (süreyi ve ölümleri yazar); iki usta sefer ek alanlardan geçip gerçek sona varır |

## Mac derlemesi
`main`'e `[ipa]`'lı push iki Mac türünde (Apple ve Intel) birden sıraya girer, ilk biten yayımlar. Dört iPhone boyunda (SE 3, ada, büyük, çentik) ilk açılış, dövüş ve düğme düzeni çekilir; açılışın zaman çizgisi `gunluk.txt`'de. Uzun sürdüğü için ara sonuç hemen yayıma gider (`ara-arm64.txt`, `ara-x86_64.txt`, çekimler, `AcolyteOfDeath-aday.ipa`); telefona giden `AcolyteOfDeath.ipa` yalnız `SONUC: PASS`'ten sonra değişir. Dönmeyen benzetimci çağrısı süresinde kesilir, o telefon atlanır. İlk kareyi çizmeyen telefon `DENENEMEDİ` satırında yazar. İletiye `[ipa] [deneme]` yazılırsa aynı kod yeniden denenir, yayımdaki IPA değişmez. Derleme sürerken `main`'e bir şey gönderme: süreni iptal eder.

## Android (`Android/`)
`Cekirdek/` aynen derlenir (`Sources/Acolyte/Cekirdek` bağı); kabuk yalnız `App/`'in karşılığıdır.
- `Kopru.swift`: ekran ölçüsü (`Olcu` ile aynı hesap), çizim listesi → üçgen, olaylar, dokunuş, kol. `CJni/jni.c` yalnız tür çevirir. `java/`: `Oyun` (pencere, dokunuş, kol) · `Cizer` (döngü, OpenGL ES 3) · `Ses` (kısa sesler, SoundPool) · `Muzik` (iki katman ve ortam, tek akışta karıştırılır) · `Titresim` · `Kol`.
- Çizim 1 birim = 1 piksel yüzeye yapılır, ekrana keskin kenarlı büyütülür: üst üste boyama (10–12 kat) küçük yüzeyde kalır. Işık aynı karıştırma kipinde (çıktı saydamlığı 0), küme yalnız atlas değişince bölünür.
- İki kabuğun ortak yanı bir yerde durur: ses dengesi ve müzik akışı `Cekirdek/Arayuz/SesDengesi.swift`, kayıt dosyası `App/Depo.swift` (Android'e bağla girer).
- Tablet (kısa kenarı 600 dp ve üstü): `TABLET` açılır, düğme yerleri ve parmak yolu `Duzen.swift`'te küçülür.
- Paylaşılan her APK'da `Android/derle.sh` içindeki `SAYI` bir artar; sürüm adı iPhone'unkiyle ortak (`MARKETING_VERSION`).
- Basmak: `arac/kur.sh --android` (~1 dk), `Android/derle.sh [arm64-v8a x86_64]` (~1,5–2,5 dk) → `Android/yapi/AcolyteOfDeath.apk`. Kalıcı imza `ANAHTAR` ve `SIFRE` ile verilir.
- Denemek: sanal cihaz KVM'siz makinede `ANDROID_I_WANT_MY_TCG=yes emulator -accel off -gpu swiftshader_indirect` ile ~8 dakikada açılır (`aosp_atd` Android 12, x86_64).

## Kayıt
Sürüm numaralı JSON, önce yeni dosyaya yazıp yer değiştirir, son 2 yedek durur. Bozuk kayıtta yedekten açılır; tek tek bozuk değer varsayılana ya da sınırına çekilir.
`Ayarlar.test` (test odası kurulumu) ve `Ayarlar.kuyu` (yarım kalan iniş) yolculuktan ayrı alanlardır; test odası `kah`, `kuyu` ve ipuçlarına hiç yazmaz.
**Aktarma** (`KayitAktar.swift`): kayıt `[AOD1 <base64> <denetim>]` metnine çevrilir, oyuncu kendine yollar, öbür cihaz panodan okur. Denetim sayısı tutmazsa hiç açılmaz; onaydan önce bir şey değişmez.
## Ses
Kod ile üretilen ya da CC0. Karşılama çanı oyunun imzasıdır, en çok emek ona. Kullanıcının müziği çalıyorsa oyun müziği susar.
