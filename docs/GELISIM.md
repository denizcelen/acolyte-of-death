# 🧬 Gelişim
Tek karakter, altı koldan. Kural: gelişimin çoğu sayı değil **yeni davranış** verir. Sayılar `Veri/KahramanVeri.swift`, `AgacVeri.swift`, toplamı `Nitelikler`.

| Kol | Nasıl | Ne verir |
|---|---|---|
| **Seviye** (en çok 40) | sunakta kül | 1 nitelik puanı; her üçüncü seviyede 1 yol puanı |
| **Nitelik** (Güç · Çeviklik · Dayanıklılık · İrade, en çok 20) | seviyeyle | **bütün yüzdeler burada**: Güç hasar, denge, ağır · Çeviklik crit, kaçınma dolumu, hava, sırt · Dayanıklılık can, karşılık · İrade Ruh, yetenek, durum süresi; 10'da davranış: çevreyi sarsan ölüm · üçüncü kaçınma · bir iksir · Ruh ile kalkma |
| **Yol ağacı** (Kemik · Gölge · Ruh, 3 × 12 düğüm) | seviye (13) ve boss (11) puanı: en çok 24 | 36 davranış, yüzde yok; her yolda 3 büyük düğümden biri, en çok 30'u açılabilir: hepsine puan yetmez |
| **Silah ağacı** (11 silah, +5) | sunakta kül + dövme taşı (silah başına 9) | +1 kuralı güçlenir · +2 ikinci yetenek · **+3 iki biçimden biri** · +4 yeteneklerden birinin geliştirmesi · **+5 Büyük Hasat değişir**; ayrıca basamak başına hasar +%6 |
| **Öz** (Kor · Buz · Kan · Çan) | boss ve hazine | silaha takılır: Yanık · Don · Kanama · Sarsıntı; birleşimleri `DOVUS.md` §7 |
| **Tılsım** (18 tür, 2 takılı) | hazine ve arena | kuralı değiştirir: uzun karşılama penceresi, Son Vuruş can verir, iksir iki kat hızlı, az canda sert vuruş… |

## Yol ağacı: dokuz sütun
Her sütun aşağıdan yukarı açılır, en üstteki büyüktür. Sayılar `Veri/RuhVeri.swift` ve `Dovus/` içinde, sözler `Veri/AgacVeri.swift`. Her düğümün simgesi (`arac/uret/dugumler.py`) ve dokunmadan okunan iki satırlık sözü var.
| Yol | Sütun | 1 → 4 |
|---|---|---|
| Kemik | Karşılama | Çan Dalgası → Kesintisiz → Borcunu Öde → **Cenaze Çanı** |
| | Siper | Omuz → Geri Gönder → Kemik Kalkan → **Ölümsüz Duruş** |
| | Ağır | Zırhlı Kol → Yere Mıhla → Sarsıntı → **Mezar Taşı** |
| Gölge | Kaçış | Geride Kalan → Karanlık İz → Zaman Kırığı → **İkiz** |
| | Hava | Havada Kaçın → Düşüş Çizgisi → Çifte Çakma → **Uçurum Dansı** |
| | Sırt | Omuzdan Geç → Gölge Vuruşu → Sessiz Adım → **Gece Yarısı** |
| Ruh | Adak | Adak → Kanla Öde → Eşikte → **Kan Borcu** |
| | Çağıran | Kalk → Çağrı → Son Görev → **Ölüler Safı** |
| | Biriktiren | Taş Kabuk → Sarsılmaz → Taşan Ruh → **Büyük Yangın** |

**Ruh yolu, üç yaşama biçimi** (`Dovus/RuhYolu.swift`), yeni düğme yok:
- **Adak:** yerde boştayken Ruh düğmesi canın onda birini bir Ruh'a çevirir. Ruh yetmezse yetenek canla ödenir (eksik göz başına %8, öldürmez). Yarının altında %20 sert vurur, biçtikçe iyileşirsin. Kan Borcu: verilen can altı saniye içinde vurdukça geri gelir, vurulunca silinir. Can çubuğunda yanıp sönen parça borç, sarı çizgi eşiktir.
- **Çağıran:** Son Vuruş'la biçilen düşman ruh renginde kalkar, on saniye kendi saldırısıyla yanında dövüşür (en çok 3). Ruh İptali son ölenin hayaletini çağırır. Büyük Hasat hepsini patlatır. Ölüler Safı'nda beş olurlar, gitmezler ve zincirin üçüncü vuruşunda hep birlikte vururlar.
- **Biriktiren:** dolu her Ruh gözü gelen vuruşu %6 yumuşatır. Dört Ruh doluyken hafif vuruş sendeletmez, çeyrek Ruh yer. Doluyken gelen Ruh birikip dalga olur. Tutulan dolu Ruh 18 saniyede Büyük Hasat'ı iki katına çıkarır ve ekranı yakar.

**Başka yere giden eski düğümler:** durum etkileri özlere yerleşti (herkes alır) · silah değiştirme yankısı silah ağacının +3'üne · yüzdeler niteliklere.
**Eski kayıt** (`Kahraman.duzen` yok ya da 0) ilk açılışta harcadığı bütün yol puanını, dövme taşını ve külünü geri alır; ekranda bir kez söylenir. Seviye, nitelik, silah, tılsım ve öz olduğu gibi kalır. Yol puanı 24'e dolunca yeni gelen puan dövme taşına döner.

- Yol ağacını sunakta yeniden dağıtmak **ücretsiz ve sınırsız**.
- Biçim ve geliştirme sunakta **ücretsiz** değişir; açılmamış basamak da okunur. Tek yolculuktaki taş en az üç silahı sonuna götürür (`test veri`).
- İki silah takılı; yeni silah bulununca sunakta denenir. Beceriler (Duvar Tırnağı, Ruh Kanadı) kalıcı ve haritayı açar.
- Kayda yeni alan eklenir, çıkarılmaz; her değer okunurken sınırına çekilir (`test kayit`).

## Hikâye: şimdilik yalnız çerçeve
Oyuncu Ölüm'ün çırağıdır; ölmeyi reddedenleri biçerek ustalaşır. Bu kadar. Ara sahne, uzun konuşma, görev metni **yapılmaz**.

## Sonra eklenebilir (söz değil)
Boss Dizisi · Sonsuz Mahzen · silah başına üçüncü yetenek · kayıtlı 3 düzen.
