#!/bin/bash
# Bot ve kural denetimi. test/calistir.sh [veri|tekrar|dovus|zorluk|iskence|hiz]  (boş: hepsi, bölümler yan yana)
set -e; cd "$(git rev-parse --show-toplevel)"; mkdir -p yapi
if [ ! -x yapi/test ] || [ -n "$(find Cekirdek test -newer yapi/test -name '*.swift' | head -1)" ]; then arac/swiftc -O -wmo -o yapi/test $(find Cekirdek -name '*.swift') test/botlar.swift test/main.swift; fi
[ -n "$1" ] && exec chroot /opt/sw "$PWD/yapi/test" "$PWD" "$1"
K=0; P=(); for b in veri tekrar dovus zorluk iskence hiz; do chroot /opt/sw "$PWD/yapi/test" "$PWD" $b > yapi/t_$b.txt & P+=($!); done
for p in "${P[@]}"; do wait $p || K=1; done; for b in veri tekrar dovus zorluk iskence hiz; do cat yapi/t_$b.txt; done
[ $K = 0 ] && echo "HEPSİ GEÇTİ" || { echo "BAŞARISIZ VAR"; exit 1; }
