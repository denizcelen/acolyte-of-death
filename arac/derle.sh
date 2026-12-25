#!/bin/bash
# Çekirdeği bu makinede artımlı derler: ilk sefer ~25 sn, tek dosya değişince ~6 sn. Kullanım: arac/derle.sh <çıktı adı> <ek .swift dosyaları>  → yapi/<ad>
set -e; cd "$(git rev-parse --show-toplevel)"; A=$1; shift; D=yapi/inc_$A; mkdir -p $D; F="$(find Cekirdek -name '*.swift' | sort) $*"
{ echo '{"":{"swift-dependencies":"'$D'/ana.swiftdeps"}'; for f in $F; do k=$(echo "${f%.swift}" | tr / _); echo ',"'$f'":{"object":"'$D/$k.o'","swift-dependencies":"'$D/$k.swiftdeps'"}'; done; echo '}'; } > $D/yeni.json
cmp -s $D/yeni.json $D/dosyalar.json || mv $D/yeni.json $D/dosyalar.json
arac/swiftc -O -incremental -output-file-map $D/dosyalar.json -enable-batch-mode -j4 -module-name ${A^} -o yapi/$A $F
