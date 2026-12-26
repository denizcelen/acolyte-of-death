#!/bin/bash
# Android APK'sı: Swift çekirdeği + ince kabuk. Gradle yok. Araçlar: arac/kur.sh --android (/opt/android).
#   Android/derle.sh [mimari…]     varsayılan arm64-v8a (tablet) · sanal cihaz için x86_64
#   ANAHTAR=dosya SIFRE=…           kalıcı imza (depoda DURMAZ); yoksa bu makineye özel deneme anahtarı
set -euo pipefail; cd "$(dirname "$0")"; A=${ANDROID_ARAC:-/opt/android}; SDK=$A/sdk; BT=$SDK/build-tools/35.0.0; PLT=$SDK/platforms/android-35/android.jar
export ANDROID_NDK_HOME=$A/ndk/android-ndk-r30; Y=$PWD/yapi; mkdir -p $Y; MIM=${*:-arm64-v8a}; S=swift-6.4.4-RELEASE_android; U=android28
grep -n 'static let duzey: \[String: Float\]' ../App/SesCalar.swift > /dev/null || { echo "SesCalar.swift: duzey tablosu bulunamadı"; exit 1; }
{ echo "// ÜRETİLDİ (derle.sh): App/SesCalar.swift'teki karışım dengesi"; sed -n '/static let duzey: \[String: Float\]/,/\]$/p' ../App/SesCalar.swift | sed 's/.*static let duzey:/let SES_DUZEY:/'; } > $Y/duzey.swift; cmp -s $Y/duzey.swift Sources/Acolyte/SesDuzey.swift || cp $Y/duzey.swift Sources/Acolyte/SesDuzey.swift
rm -rf $Y/apk; mkdir -p $Y/apk/lib $Y/varlik/ses $Y/res/drawable $Y/sinif $Y/dex
for m in $MIM; do
  case $m in arm64-v8a) t=aarch64;; x86_64) t=x86_64;; *) echo "bilinmeyen mimari $m"; exit 1;; esac
  $A/swift/bin/swift build -c release --swift-sdk $S --triple $t-unknown-linux-$U --static-swift-stdlib --scratch-path $Y/swift-$t 2>&1 | grep -E "error|warning: unre|Complete" || true
  L=$(find $Y/swift-$t -name libAcolyte.so -not -path '*/dSYM/*' | head -1); [ -n "$L" ] || { echo "SONUC: FAIL Swift $m"; exit 1; }
  B=$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64; mkdir -p $Y/apk/lib/$m; $B/bin/llvm-strip -o $Y/apk/lib/$m/libAcolyte.so $L; $B/bin/llvm-strip -o $Y/apk/lib/$m/libc++_shared.so $B/sysroot/usr/lib/$t-linux-android/libc++_shared.so
done
rm -rf $Y/varlik; mkdir -p $Y/varlik/ses; cp ../Kaynak/*.png ../Kaynak/gorsel.txt $Y/varlik/; for f in ../Kaynak/ses/*.wav; do case $f in */ortam_*) ;; *) cp $f $Y/varlik/ses/;; esac; done
cp ../App/Assets.xcassets/AppIcon.appiconset/simge.png $Y/res/drawable/simge.png
$BT/aapt2 compile --dir res -o $Y/a.zip; $BT/aapt2 compile --dir $Y/res -o $Y/b.zip
$BT/aapt2 link -I $PLT --manifest AndroidManifest.xml --min-sdk-version 28 --target-sdk-version 34 --version-code ${SAYI:-1} --version-name "${SURUM:-0.3-A1}" -A $Y/varlik -0 wav -0 png -o $Y/ham.apk $Y/a.zip $Y/b.zip
rm -rf $Y/sinif/* $Y/dex/*; javac -Xlint:-options --release 11 -cp $PLT -d $Y/sinif java/app/acolyteofdeath/oyun/*.java
$BT/d8 --release --min-api 28 --lib $PLT --output $Y/dex $(find $Y/sinif -name '*.class')
(cd $Y/dex && zip -qj $Y/ham.apk classes.dex); (cd $Y/apk && zip -qr9 $Y/ham.apk lib)
if [ -z "${ANAHTAR:-}" ]; then ANAHTAR=$Y/deneme.jks; SIFRE=android; [ -f $ANAHTAR ] || keytool -genkeypair -keystore $ANAHTAR -storepass $SIFRE -alias oyun -keyalg RSA -keysize 2048 -validity 9999 -dname "CN=Acolyte" 2> /dev/null; fi
$BT/zipalign -f -p 4 $Y/ham.apk $Y/AcolyteOfDeath.apk; $BT/apksigner sign --ks "$ANAHTAR" --ks-pass "pass:$SIFRE" $Y/AcolyteOfDeath.apk; $BT/apksigner verify $Y/AcolyteOfDeath.apk
ls -l $Y/AcolyteOfDeath.apk; echo "SONUC: PASS"
