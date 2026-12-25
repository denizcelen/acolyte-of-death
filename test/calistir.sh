#!/bin/bash
# Bot ve kural denetimi. test/calistir.sh [veri|harita|tekrar|dovus|zorluk|iskence|ekran|kol|kayit|adil|boss|sefer|hiz]  (boş: hepsi, bölümler yan yana)
set -e; cd "$(git rev-parse --show-toplevel)"; mkdir -p yapi
if [ ! -x yapi/test ] || [ -n "$(find Cekirdek test -newer yapi/test -name '*.swift' | head -1)" ]; then arac/derle.sh test test/botlar.swift test/gezgin.swift test/savasci.swift test/sefer.swift test/bossbak.swift test/adil.swift test/kolkayit.swift test/main.swift; fi
[ -n "$1" ] && exec chroot /opt/sw "$PWD/yapi/test" "$PWD" "$@"
K=0; P=(); for b in veri harita tekrar dovus zorluk iskence ekran kol kayit adil boss sefer hiz; do chroot /opt/sw "$PWD/yapi/test" "$PWD" $b > yapi/t_$b.txt & P+=($!); done
for p in "${P[@]}"; do wait $p || K=1; done; for b in veri harita tekrar dovus zorluk iskence ekran kol kayit adil boss sefer hiz; do cat yapi/t_$b.txt; done
[ $K = 0 ] && echo "HEPSİ GEÇTİ" || { echo "BAŞARISIZ VAR"; exit 1; }
