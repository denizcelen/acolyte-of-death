# 📍 DURUM (en yeni üstte; kısa tut)
**Şimdi:** Dipsiz Kuyu Mac derlemesinde (a5ccf8f). Çalışma dalında sonraki derlemeye hazır: ruh emen ve koruyan seçkinler, olay dalgaları (sürü, düello, karanlık); burada denendi. **Deniz'in sözü bekleniyor (25 Ara 13.04): duraklat; talimat gelince** kalan işler → kullanıcı testi için son derleme, **yalnız SE 3 değil bütün iPhone boyutları** (çentik, ada, geniş ekran; düğme düzeni).

## Bekleyen
- [ ] Deniz: his odası (ilk IPA) ve ikinci prototip üstüne geri bildirim: vuruş hissi, düğmeler, Xbox kolu, zorluk, ses.

## Ne var
- **Dünya:** Sığınak + 11 bağlı bölüm, 7 görünüş, sunak (dinlen, seviye, ağaç, donanım, dövme, geçiş), kestirme, geri alınan kül, mühürlü saray kapısı, yeni yolculuk. `docs/BOLUMLER.md`
- **Dövüş:** 7 silah × 16 hareket (2 özel yetenek dahil), geçiş vuruşu, Ruh İptali, Büyük Hasat, Son Vuruş, karşılık, ahenk, 4 öz ve durum birleşimleri, duvar ve çift zıplama. `docs/DOVUS.md`
- **Düşman:** 22 tür, 10 boss dövüşü (11 boss). `docs/DUSMANLAR.md` · **Gelişim:** 40 seviye, 54 düğüm, 18 tılsım. `docs/GELISIM.md`
- **Işık:** bütün ışıklar tek listeden; kenar ışığı, ışıktan kaçan gölge, sis, karanlık katmanı. `docs/MIMARI.md`
- **Dipsiz Kuyu:** sonu olmayan dalga kipi; 5 kat ve 5 boss çukuru, 77 lütuf, seçkin düşman, rekor ve eşik ödülleri. Açılış ekranından da girilir. `docs/BOLUMLER.md`
- **Kol:** Xbox düzeni ×2, bütün menüler kolla, titreşim, kopunca duraklar.

## Denenen ve görülen (25 Ara, bu makinede)
- Bot bütün oyunu 20 yolculuğun 20'sinde bitirdi (silah ve yol karışık). Her durağa gerçek fizikle gidilebildi.
- 301 saldırı ve uzaklıkta kaçış penceresi en az 7 kare, ortalama 15; 16 tuzağın hepsi iki yönden geçilir.
- Boss, orta bot kazanma %: 100 · 95 · 83 · 95 · 90 · 95 · 97 · 92 · 92 · son 80; usta bot hepsinde 100. Süre 42–130 sn. Silah süresi farkı 88–115 (ortalama 100).
- Dövüş ölçütleri, 216.000 karelik rastgele düğme, 30 kaydın birebir tekrarı, 218 ekran hâli, 224 eksik + 300 bozuk kayıt: hepsi geçti.
- Kuyu: 72 bot inişi (takılan yok), 12 iniş kabuğuyla uçtan uca (kapı, lütuf, kat, ölüm, sonuç, bir daha, dönüş); beş kat ve çukurlar kare kare.
- Rastgele dokunuş ve kol: 110 oyun × 6 dk, uygulama arada kapanıp açılarak; çökme, sınır dışı sayı, takılan ekran yok.
- Kol benzetimle denendi: iki düzende bütün eylemler, 60 menü hâli.
- Kare kare bakıldı: 12 bölümün girişi, 10 boss'un her saldırısı, 6 yeni silahın hafif, ağır, hava ve iki yeteneği.

## Hiç denenmedi
- Gerçek telefon: dokunma, titreşim, ısınma, pil, gerçek fps. Gerçek Xbox kolu ve titreşimi. Sesler ve müzik **kulakla dinlenmedi**.
- Telefon araması ya da başka uygulamayla kesilince sesin geri gelmesi.

## Kararlar
- 25 Ara · Kapsam (Deniz): bağlı haritalarla en az 10 bölüm, derin dövüş, silaha özgü yetenek, Xbox kolu; grafik tarzı korunur, ışık ve gölge iyileşir; müziğe emek harcanmaz.
- 25 Ara · Ölünce yalnız kül kaybedilir ve geri alınır; eşya, seviye, açılan kapı kalır.
- 25 Ara · Dipsiz Kuyu eklendi (Deniz: eğlenceli eklemeler serbest): kısa oturumda dövüş; yolculuğun dengesine dokunmaz, yalnız kül ve birkaç taş verir.
- 25 Ara · İkinci yetenek dövme +2'de açılır: her silaha dönmek için neden olsun.
- 25 Ara · İşaret dili renkle de konuşur (kemik beyazı ◆, turuncu ✖, lila ▼), ama şekil hep yanında: kırmızı-yeşile dayanmaz.
- 25 Ara · Mac derlemesi iki makine türünde birden sıraya girer: Apple Mac'lerde yer bulunamayınca derleme hiç başlamadı.
- 24 Ara · Ad (Deniz): Acolyte of Death. Hikâye sonra.
- 24 Ara · Görseller Blender yerine kendi numpy çizicimizle. · Büyük Hasat için ayrı Ruh düğmesi. · Dövüş ekranın biraz solunda; altında biri olan düğme solar.

## Dersler
- `swiftc -frontend -parse` ad çakışmasını görmez; aynı işlevde iki kez aynı ad 7 dakikalık derlemeyi düşürdü.
- SwiftUI: kapanırken solan pencere hemen açılırsa eski `@State` ile dirilir; `.id(numara)` ver.
- Ekran çekiminde "ilk açılış" gerçekten boş kayıtla ve en başta çekilir.
- Derleme sürerken `main`'e bir şey gönderilirse süren derleme iptal olur.
- Ödül listesi elle yazılınca biri eksik, biri iki kez çıktı: `test veri` artık sayıyor.

## Geçmiş
- 2026-12-25 · Dipsiz Kuyu. İkinci prototip: bölümler, silahlar, boss'lar, gelişim, kol, ışık.
- 2026-12-24 · Aşama 0 ve 1: çekirdek, his odası + 6 tur, ilk IPA. Araştırma, tasarım ve araçlar.
