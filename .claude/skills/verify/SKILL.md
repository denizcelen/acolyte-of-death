---
name: verify
description: Oyunun kodu, dengesi, görseli ya da derleme betiği değiştiğinde "bitti" demeden önce kullan. Oyunu gerçekten çalıştırır, bozmaya çalışır, görüleni raporlar.
---
# Çalıştır, bozmaya çalış, gördüğünü söyle
Yalnız değişeni dene, geçeni tekrarlama. En çok 3 düzelt-dene turu.

## 1. Burada (Mac'i beklemeden)
| Değişen | Dene |
|---|---|
| Her şey | `arac/kur.sh`; `arac/swiftc -frontend -parse <dosyalar>`; aynı işlevde çift ad var mı bak |
| Çekirdek, veri | `test/calistir.sh` (~25 sn, hepsi koşut) ya da tek bölüm: `veri` `tekrar` `dovus` (`docs/DOVUS.md` §9) `zorluk` `iskence` (düğmeler, kayıt) `hiz` |
| Hareket, his, düşman | `arac/kare.sh çıktı.png\|.gif <sahne> <ilk> <son> <seçenek\|-> "<senaryo>"` (kullanım dosyanın başında); kareleri Read ile **aç**: hazırlık okunuyor mu, vuruş kutusu görselle örtüşüyor mu |
| Görsel | `python3 arac/uret/uret.py`; gerçek boyda (3 kat) ve gri tonda bak: silüet, zeminden ayrılma, titreyen piksel, kesilen kare |

## 2. Bozmaya çalış (uyanlardan en az 3)
Bütün düğmelere aynı anda bas · duraksama, yavaşlama ve ölüm karesinde girdi · köşede 4 düşman · havada silah değiştir + iptal · kombo ortasında arkaya at/kapat · boş kayıt, eski kayıt, bozuk kayıt · evre geçişinde boss'u öldür · en uzun Türkçe yazı.

## 3. Mac'te (tek push, `[ipa]`)
`./bekle.sh /tmp/mac` (çıkış 2 = sürüyor). `SONUC: PASS`, PNG'lere **bakıldı**, fps ≥58, IPA var.

## 4. Rapor
`DENENEN · GÖRÜLEN · BOZULAN (düzeldi/duruyor) · ❔ DENENMEYEN`. Dokunma hissi, ses, titreşim, ısınma burada denenemez; her seferinde yaz.
