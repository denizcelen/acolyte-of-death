#!/bin/bash
# GitHub'ın Mac'inde çalışır: imzasız IPA + birkaç iPhone boyunda ekran görüntüleri -> cikti/
set -o pipefail; cd "$(dirname "$0")"; mkdir -p cikti
exec > >(tee cikti/gunluk.txt) 2>&1
B=app.acolyteofdeath.oyun; T=$(date +%s); echo "commit $GITHUB_SHA $(uname -m)"; xcodebuild -version | sed -n 1p
derle() { xcodebuild -project AcolyteOfDeath.xcodeproj -target AcolyteOfDeath -configuration Release -sdk "$1" SYMROOT="$PWD/yapi-$1" OBJROOT="$PWD/yapi-$1" CURRENT_PROJECT_VERSION="$((${GITHUB_RUN_NUMBER:-0} + 100))" CODE_SIGNING_ALLOWED=NO "${@:2}" -quiet build 2>&1 | grep -E "error|BUILD" | sort -u; return "${PIPESTATUS[0]}"; }
derle iphoneos > cikti/iphoneos.txt 2>&1 & A=$!
derle iphonesimulator ARCHS="$(uname -m)" > cikti/benzetim.txt 2>&1 & C=$!
RT=$(xcrun simctl list runtimes -j | python3 -c 'import json,sys; print([r["identifier"] for r in json.load(sys.stdin)["runtimes"] if r["platform"]=="iOS" and r["isAvailable"]][-1])')
SIM=$(xcrun simctl create SE "iPhone SE (3rd generation)" "$RT") && xcrun simctl boot "$SIM"
K=0; wait $A || K=1; head -60 cikti/iphoneos.txt; wait $C || K=1; [ $K = 0 ] || diff cikti/iphoneos.txt cikti/benzetim.txt | grep '^>' | head -40
[ $K = 0 ] && [ -d yapi-iphoneos/Release-iphoneos/AcolyteOfDeath.app ] || { echo "SONUC: FAIL derleme"; exit 1; }
rm -rf Payload; mkdir Payload; cp -R yapi-iphoneos/Release-iphoneos/AcolyteOfDeath.app Payload/; zip -qry cikti/AcolyteOfDeath-aday.ipa Payload; ls -l cikti/AcolyteOfDeath-aday.ipa
z() { echo "[$(($(date +%s) - T)) sn] $*"; }; z derlendi
# ara sonuç: her adım yayıma hemen gider (uzun denemede beklemeden bakılır); günlük her makinede ayrı ad alır
birak() { [ -n "$GH_TOKEN" ] || return 0; cp cikti/gunluk.txt "/tmp/ara-$(uname -m).txt"; gh release upload acolyte-son "/tmp/ara-$(uname -m).txt" "$@" --clobber > /dev/null 2>&1 & giden="$giden $!"; }
birak cikti/AcolyteOfDeath-aday.ipa
# benzetimci bazen hiç dönmez: her çağrının süresi sınırlı
sk() { local s=60 k; case "$1" in bootstatus) s=420;; launch) s=240;; install|boot) s=180;; io) s=90;; esac; perl -e 'alarm shift @ARGV; exec @ARGV' $s xcrun simctl "$@"; k=$?; [ $k = 142 ] && z "simctl $1: $s saniyede dönmedi" >&2; return $k; }
sk bootstatus "$SIM" > /dev/null; sk install "$SIM" yapi-iphonesimulator/Release-iphonesimulator/AcolyteOfDeath.app; z "SE hazır"
belge() { echo "$(sk get_app_container "$SIM" $B data 2>/dev/null)/Documents"; }
bilgi() { cat "$(belge)/$1" 2>/dev/null; echo; }
foto() { sk io "$SIM" screenshot "cikti/$1.png" > /dev/null 2>&1; }
# oyunu seçeneklerle açar, ilk kare gelince sahnenin oynaması için BEKLE saniye verir, çeker
cek() { sk terminate "$SIM" $B 2>/dev/null; local d i; d=$(belge); rm -f "$d/iz.txt"; sk launch "$SIM" $B "${@:2}" -iz "$(date +%s)" > /dev/null; for i in $(seq 45); do grep -q "ilk kare" "$d/iz.txt" 2>/dev/null && break; sleep 2; done; grep -q "ilk kare" "$d/iz.txt" 2>/dev/null || { eksik="$eksik $1"; z "$1: oyun ilk kareyi çizmedi"; }; sleep "${BEKLE:-3}"; foto "$1"; z "$1"; }
izi() { echo "İZ $1:"; bilgi iz.txt; }
# ilk açılış: ekran dolana kadar aralıklı çeker (düz renk PNG küçüktür: SE'de 21 KB, Pro Max'te 78 KB); düz kalan ilk kare de saklanır
ilk() { sk launch "$SIM" $B -iz "$(date +%s)" > /dev/null; local t0=$(date +%s) n; for s in 1 2 3 4 5 5 10 15; do sleep $s; foto "$1"; n=$(stat -f%z "cikti/$1.png" 2>/dev/null || echo 0); echo "$1: $(($(date +%s) - t0)). saniye $n bayt"; [ "$n" -gt 120000 ] && break; [ -f "cikti/$1-duz.png" ] || cp "cikti/$1.png" "cikti/$1-duz.png"; done; izi "$1"; }
olc() { local t0=$(date +%s); BEKLE=16 cek "$1" -sahne 106 -secenek "usta,kapi=1" -senaryo "$(for i in $(seq 40); do echo -n 'r:40 S:3 12 S:3 12 A:3 30 Z:6 20 Y:3 40 '; done)" -olc; echo "OLCUM $1 ($(($(date +%s) - t0)) sn): $(bilgi olcum.txt)" | tee -a cikti/olcum.txt; }
# listedeki ilk var olan telefonu açar ve oyunu kurar; aynı anda tek benzetimci açık kalır
telefon() { local t y; sk shutdown "$SIM"; for t in "$@"; do y=$(sk create "$t" "$t" "$RT" 2>/dev/null) && break; done; [ -n "$y" ] || return 1; SIM=$y; sk boot "$SIM"; sk bootstatus "$SIM" > /dev/null || return 1; sk install "$SIM" yapi-iphonesimulator/Release-iphonesimulator/AcolyteOfDeath.app; z "$t hazır"; }
source ./cekim.sh; z "çekim bitti"
sleep 1; ls ~/Library/Logs/DiagnosticReports/ 2>/dev/null | grep -i acolyte && { cp "$(ls -t ~/Library/Logs/DiagnosticReports/*colyte* | head -1)" cikti/cokme.txt; echo "SONUC: FAIL çökme"; exit 1; }
# yavaş makinede uzun telefon açılmayabilir: hangisinin denenemediği yazılır; SE açılmazsa kalır
[ -z "$eksik" ] || echo "DENENEMEDİ:$eksik"; case "$eksik" in *" 0"*) echo "SONUC: FAIL SE'de ilk kare yok"; exit 1;; esac
wait $giden
# [deneme]: aynı kodu başka telefonda yeniden dener, yayımdaki IPA'ya dokunmaz
git log -1 --format=%B | grep -q '\[deneme\]' && { echo "SONUC: DENEME bitti"; exit 0; }
mv cikti/AcolyteOfDeath-aday.ipa cikti/AcolyteOfDeath.ipa; echo "SONUC: PASS"
