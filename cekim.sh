# derle.sh içinden okunur: SE 3 benzetiminde ekran görüntüleri ve kare hızı ölçümü.
BEKLE=8 cek 01-ilk-acilis                     # gerçekten boş kayıtla, en başta
cek 02-agir-temas -sahne 0 -dusman a@310 -senaryo "10 r:4 S:19 60" -dur 39
cek 03-karsilama -sahne 0 -dusman a@310 -senaryo "46 C:5 60" -dur 58
cek 04-menu -sahne 0 -menu
cek 05-dugme-duzeni -sahne 0 -duzen
BEKLE=9 cek 06-tur6 -sahne 6 -olc
cp "$(xcrun simctl get_app_container "$SIM" $B data)/Documents/olcum.txt" cikti/olcum.txt 2>/dev/null && { echo "OLCUM $(cat cikti/olcum.txt)"; } || echo "OLCUM yok"
