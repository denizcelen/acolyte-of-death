#!/bin/bash
# GitHub'ın Mac'inde çalışır: imzasız IPA + SE 3 ekran görüntüleri -> cikti/
set -o pipefail; cd "$(dirname "$0")"; mkdir -p cikti
exec > >(tee cikti/gunluk.txt) 2>&1
B=app.acolyteofdeath.oyun; echo "commit $GITHUB_SHA $(uname -m)"; xcodebuild -version | sed -n 1p
derle() { xcodebuild -project AcolyteOfDeath.xcodeproj -target AcolyteOfDeath -configuration Release -sdk "$1" SYMROOT="$PWD/yapi-$1" OBJROOT="$PWD/yapi-$1" CURRENT_PROJECT_VERSION="$((${GITHUB_RUN_NUMBER:-0} + 100))" CODE_SIGNING_ALLOWED=NO "${@:2}" -quiet build 2>&1 | grep -E "error|BUILD" | sort -u; return "${PIPESTATUS[0]}"; }
derle iphoneos > cikti/iphoneos.txt 2>&1 & A=$!
derle iphonesimulator ARCHS="$(uname -m)" > cikti/benzetim.txt 2>&1 & C=$!
SIM=$(xcrun simctl create SE "iPhone SE (3rd generation)" "$(xcrun simctl list runtimes -j | python3 -c 'import json,sys; print([r["identifier"] for r in json.load(sys.stdin)["runtimes"] if r["platform"]=="iOS" and r["isAvailable"]][-1])')") && xcrun simctl boot "$SIM"
K=0; wait $A || K=1; head -60 cikti/iphoneos.txt; wait $C || K=1; [ $K = 0 ] || diff cikti/iphoneos.txt cikti/benzetim.txt | grep '^>' | head -40
[ $K = 0 ] && [ -d yapi-iphoneos/Release-iphoneos/AcolyteOfDeath.app ] || { echo "SONUC: FAIL derleme"; exit 1; }
rm -rf Payload; mkdir Payload; cp -R yapi-iphoneos/Release-iphoneos/AcolyteOfDeath.app Payload/; zip -qry cikti/AcolyteOfDeath.ipa Payload; ls -l cikti/AcolyteOfDeath.ipa
xcrun simctl bootstatus "$SIM" > /dev/null; xcrun simctl install "$SIM" yapi-iphonesimulator/Release-iphonesimulator/AcolyteOfDeath.app
cek() { xcrun simctl terminate "$SIM" $B 2>/dev/null; xcrun simctl launch "$SIM" $B "${@:2}" > /dev/null; sleep "${BEKLE:-3}"; xcrun simctl io "$SIM" screenshot "cikti/$1.png" > /dev/null 2>&1; }
source ./cekim.sh
sleep 1; ls ~/Library/Logs/DiagnosticReports/ 2>/dev/null | grep -i acolyte && { cp "$(ls -t ~/Library/Logs/DiagnosticReports/*colyte* | head -1)" cikti/cokme.txt; echo "SONUC: FAIL çökme"; exit 1; }
echo "SONUC: PASS"
