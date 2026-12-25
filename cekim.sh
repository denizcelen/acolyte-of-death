# derle.sh içinden okunur: birkaç iPhone boyunda ekran görüntüleri, açılış süresi ve kare hızı. Seçenekler: Cekirdek/Arayuz/Deneme.swift
ilk 01-ilk-acilis                             # gerçekten boş kayıtla, en başta
BEKLE=6 cek 02-agir-temas -sahne 0 -secenek "d=a@310" -senaryo "10 r:4 S:19 60" -dur 39
BEKLE=6 cek 03-mahzen -sahne 102 -secenek "usta,kapi=1" -dur 90
BEKLE=6 cek 04-boss -sahne 102 -secenek "usta,sunak=1,ruh" -senaryo "r:200 S:4 10 S:4 10 S:4 200" -dur 300
BEKLE=6 cek 05-sunak -sahne 101 -secenek "zengin,ekran=sunak/agac,kol" -dur 30
olc 07-olcum
ikinci=$SIM
# uzun telefonlar: her birinde ilk açılış, dövüş, menü ve düğme düzeni; ölçüm en büyüğünde
for t in "10-ada|iPhone 17 Pro|iPhone 16 Pro|iPhone 15 Pro" "20-buyuk|iPhone 17 Pro Max|iPhone 16 Pro Max|iPhone 15 Pro Max" "30-centik|iPhone 16e|iPhone 14|iPhone 13"; do
    IFS='|' read -r ad a b c <<< "$t"; telefon "$a" "$b" "$c" || { echo "$ad: benzetimci yok"; continue; }
    ilk "$ad-ilk"
    BEKLE=6 cek "$ad-dovus" -iz "$(date +%s)" -sahne 102 -secenek "usta,sunak=1,ruh" -senaryo "r:200 S:4 10 S:4 10 S:4 200" -dur 300; izi "$ad"
    BEKLE=5 cek "$ad-duzen" -sahne 101 -secenek "ekran=duzen,ruh" -dur 30
    [ "$ad" = 20-buyuk ] && olc "$ad-olcum"
    xcrun simctl shutdown "$SIM"
done
SIM=$ikinci
