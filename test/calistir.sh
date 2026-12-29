#!/bin/bash
# Bot ve kural denetimi. test/calistir.sh [grup …]  (boş: hepsi; gruplar yan yana çalışır). Ayrıntılı tek iş: test/calistir.sh sefer usta 1,2,3 · acemi [zorluk 0-2] · seferbak … · bosskayit … · tuzak
GRUP="veri harita tekrar dovus zorluk iskence maymun ekran kol kayit oda adil imza boss agac kuyu sefer hiz"
set -e; cd "$(git rev-parse --show-toplevel)"; mkdir -p yapi
python3 arac/ciftad.py
if [ ! -x yapi/test ] || [ -n "$(find Cekirdek test -newer yapi/test -name '*.swift' | head -1)" ]; then arac/derle.sh test test/botlar.swift test/gezgin.swift test/savasci.swift test/sefer.swift test/bossbak.swift test/kuyubak.swift test/maymun.swift test/adil.swift test/kolkayit.swift test/oda.swift test/dusmanbak.swift test/agacbak.swift test/main.swift; fi
coklu=1; for a in "$@"; do case " $GRUP " in *" $a "*) ;; *) coklu=0;; esac; done
if [ $# -eq 1 ] || [ $coklu = 0 ]; then exec chroot /opt/sw "$PWD/yapi/test" "$PWD" "$@"; fi
[ $# -gt 0 ] && GRUP="$*"
K=0; P=(); for b in $GRUP; do chroot /opt/sw "$PWD/yapi/test" "$PWD" $b > yapi/t_$b.txt & P+=($!); done
for p in "${P[@]}"; do wait $p || K=1; done; for b in $GRUP; do cat yapi/t_$b.txt; done
[ $K = 0 ] && echo "HEPSİ GEÇTİ" || { echo "BAŞARISIZ VAR"; exit 1; }
