# derle.sh içinden okunur: SE 3 benzetiminde ekran görüntüleri ve kare hızı ölçümü. Seçenekler: Cekirdek/Arayuz/Deneme.swift
BEKLE=8 cek 01-ilk-acilis                     # gerçekten boş kayıtla, en başta
BEKLE=6 cek 02-agir-temas -sahne 0 -secenek "d=a@310" -senaryo "10 r:4 S:19 60" -dur 39
BEKLE=6 cek 03-mahzen -sahne 102 -secenek "usta,kapi=1" -dur 90
BEKLE=6 cek 04-boss -sahne 102 -secenek "usta,sunak=1,ruh" -senaryo "r:200 S:4 10 S:4 10 S:4 200" -dur 300
BEKLE=6 cek 05-sunak -sahne 101 -secenek "zengin,ekran=sunak/agac,kol" -dur 30
BEKLE=6 cek 06-dugme-duzeni -sahne 0 -secenek "ekran=duzen" -dur 30
T0=$(date +%s); BEKLE=16 cek 07-olcum -sahne 106 -secenek "usta,kapi=1" -senaryo "$(for i in $(seq 40); do echo -n 'r:40 S:3 12 S:3 12 A:3 30 Z:6 20 Y:3 40 '; done)" -olc; echo "ölçüm: açılıştan çekim sonuna $(($(date +%s) - T0)) sn"
cp "$(xcrun simctl get_app_container "$SIM" $B data)/Documents/olcum.txt" cikti/olcum.txt 2>/dev/null && { echo "OLCUM $(cat cikti/olcum.txt)"; } || echo "OLCUM yok"
