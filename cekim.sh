# derle.sh içinden okunur: birkaç iPhone boyunda ekran görüntüleri, açılış süresi ve kare hızı. Seçenekler: Cekirdek/Arayuz/Deneme.swift
ilk 01-ilk-acilis                             # gerçekten boş kayıtla, en başta
BEKLE=6 cek 02-agir-temas -sahne 0 -secenek "d=a@310" -senaryo "10 r:4 S:19 60" -dur 39
BEKLE=6 cek 03-test -sahne 0 -secenek "test,ekran=test,sekme=1" -dur 30
BEKLE=6 cek 04-boss -sahne 102 -secenek "usta,sunak=1,ruh" -senaryo "r:200 S:4 10 S:4 10 S:4 200" -dur 300
BEKLE=6 cek 05-sunak -sahne 101 -secenek "zengin,ekran=sunak/agac,kol" -dur 30
BEKLE=5 cek 06-kayit -sahne 100 -secenek "zengin,ekran=ayar/kayit" -dur 30
BEKLE=6 cek 08-tacsiz -sahne 124 -secenek "usta,boss=uclu" -dur 20
BEKLE=6 cek 09-ayna -sahne 110 -secenek "usta,s=testere/fener,boss=savur" -dur 20
olc 07-olcum; birak cikti/0*.png
# uzun telefonlar: her birinde ilk açılış, dövüş ve düğme düzeni; ölçüm en büyüğünde. Geç kalınırsa kalan telefon atlanır, sonuç yine yayımlanır
for t in "20-buyuk|iPhone 17 Pro Max|iPhone 16 Pro Max|iPhone 15 Pro Max" "10-ada|iPhone 17 Pro|iPhone 16 Pro|iPhone 15 Pro" "30-centik|iPhone 16e|iPhone 14|iPhone 13"; do
    IFS='|' read -r ad a b c <<< "$t"; [ $(($(date +%s) - T)) -lt 1500 ] || { z "$ad: süre doldu, atlandı"; continue; }      # Apple Mac'te üçü de sığar; Intel'de tek telefon 25 dk sürer
    telefon "$a" "$b" "$c" || { z "$ad: açılamadı"; continue; }
    ilk "$ad-ilk"
    BEKLE=8 cek "$ad-dovus" -sahne 102 -secenek "usta,sunak=1,ruh" -senaryo "r:200 S:4 10 S:4 10 S:4 200" -dur 300; izi "$ad"
    BEKLE=5 cek "$ad-duzen" -sahne 101 -secenek "ekran=duzen,ruh" -dur 30
    [ "$ad" = 20-buyuk ] && olc "$ad-olcum"
    birak cikti/"$ad"*.png
done
