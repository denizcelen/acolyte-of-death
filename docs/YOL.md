# 🛤️ Yol: aşama aşama, kapıdan geçmeden ilerleme yok
Her aşama bir IPA ile biter. Deniz'e giden mesaj: ne yeni, telefonda bakacağı en çok 5 şey, indirme bağlantısı.

| Aşama | Yapılacak | Kapı (hepsi kanıtlı) |
|---|---|---|
| **0. İskelet** | Xcode projesi (yatay, kimlik `app.acolyteofdeath.oyun`), çekirdek + çizim listesi, `arac/kare` (PNG/GIF), `test/calistir.sh`, `cekim.sh` | Aynı girdi kaydı iki kez aynı sonucu verir · burada GIF çıkar · ilk Mac derlemesi `SONUC: PASS` |
| **1. Dövüş odası** ⭐ | Tek oda, son hâline yakın oyuncu ve tırpan, his odası (kukla + 3 ayar) + 3 düşman (Ayaklanan, Kalkanlı, Kemik Okçu); bütün savunma, denge, Ruh, §8'in tamamı, düğme ayarı | `DOVUS.md` §8 kendini denetle + §9 tırpanla geçer · GIF'lere kare kare bakıldı · IPA Deniz'e |
| **2. Dikey dilim** | 1. bölge baştan sona, 3 silah, silah değiştirme, 6 düşman, ara boss + boss, kamp, nitelik, ağaçların ilk katı, kayıt, müzik | Yeni kayıtla açılıştan boss sonuna bot bitirir · zorluk tablosu tutar · bütçeler tutar · Deniz ~30 dk oynar |
| **3. Derinlik** | 7 silah, 3 ağaç, 12 yetenek, donanım, demirci, durum birleşimleri | bot `duzen` ve silah dengesi geçer |
| **4. Dünya** | 2–5. bölgeler, 30 düşman, 10 boss, bölgeye özgü oda kuralları | her bölge bot + Mac çekimi; bütün oyun tek kayıtla biter |
| **5. Cila** | Yeni Oyun+, Sonsuz Mahzen, Boss Dizisi, oyun kolu, erişilebilirlik, denge | soğuk göz incelemesi (`/code-review medium`), bilinen hata listesi boş |

## Kurallar
- **Aşama 1 en uzun sürmesi gereken aşamadır.** Deniz "dövüş olmuş" demeden yeni silah ve bölge yapılmaz. O beklenirken yapılabilir: görsel üretim hattı, araçlar, ses, bölge taslakları, ağaç verisi.
- Kapsam taşarsa **kesme sırası:** bölge 4 → yetenek sayısı → düşman çeşidi. Dövüş hissi, 60 fps ve kayıt güvenliği kesilmez.
- Mac derlemesi: repo açıkken sınırsız. Derleme + çekim ~11 dk sürer; çekim listesini kısa tut, değişen ekranı çek.
