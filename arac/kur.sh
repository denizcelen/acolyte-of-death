#!/bin/bash
# Yeni makinede oyunun araçlarını kurar; kuruluysa yalnız eksik bağları tamamlar (makine yeniden başlayınca bağlar düşer).
#   arac/kur.sh            Swift derleyicisi (/opt/sw, Ubuntu resolute): bot, kare.sh ve onizle.sh için
#   arac/kur.sh --model    ayrıca numpy + pillow + scipy: görsel ve ses üretimi (arac/uret)
#   arac/kur.sh --android  yalnız Android araçları (/opt/android, ~1 dk): Swift 6.4.4, Android SDK ve NDK; sonra Android/derle.sh. JDK 11+ gerekir
#   arac/kur.sh --blender  ayrıca Blender (/opt/b3d/v, bpy): yalnız eski yöntem örneği arac/piksel.py için
set -eo pipefail
if [ "$1" = --android ]; then
  A=${ANDROID_ARAC:-/opt/android}; V=6.4.4; W=https://download.swift.org/swift-$V-release; G=https://dl.google.com/android/repository; . /etc/os-release; mkdir -p "$A"/{swift,ndk,sdk/cmdline-tools}; cd "$A"
  al() { local d; d=$(mktemp -p "$A"); curl -fsSL --retry 3 -o "$d" "$1"; echo "$d"; }
  [ -x swift/bin/swift ] || { f=$(al "$W/ubuntu${VERSION_ID//./}/swift-$V-RELEASE/swift-$V-RELEASE-ubuntu$VERSION_ID.tar.gz"); tar xzf "$f" -C swift --strip-components=2; rm "$f"; } & p1=$!
  [ -d ndk/android-ndk-r30 ] || { f=$(al $G/android-ndk-r30-Linux.zip); unzip -qo "$f" -d ndk; rm "$f"; } & p2=$!
  [ -d sdk/platforms/android-35 ] || { f=$(al $G/commandlinetools-linux-17093898_latest.zip); rm -rf sdk/cmdline-tools/latest; unzip -qo "$f" -d sdk/cmdline-tools; mv sdk/cmdline-tools/cmdline-tools sdk/cmdline-tools/latest; rm "$f"; s=sdk/cmdline-tools/latest/bin/sdkmanager; (yes || true) | $s --licenses > /dev/null 2>&1 || true; $s platform-tools "build-tools;35.0.0" "platforms;android-35" > /dev/null 2>&1; } & p3=$!
  wait $p1; wait $p2; wait $p3
  swift/bin/swift sdk list 2>/dev/null | grep -q "swift-$V-RELEASE_android" || swift/bin/swift sdk install $W/android-sdk/swift-$V-RELEASE/swift-$V-RELEASE_android.artifactbundle.tar.gz --checksum 02cbb6152920de71709c135d21e4b6797ee136825f834ed68396246f4a20f770
  ANDROID_NDK_HOME=$A/ndk/android-ndk-r30 bash "$(find ~/.swiftpm ~/.config/swiftpm -name setup-android-sdk.sh -path "*$V*" 2>/dev/null | head -1)"
  swift/bin/swift --version 2>&1 | head -1; ls sdk/build-tools; exit 0
fi
K=${KOK:-/opt/sw}; R=$(cd "$(dirname "$0")" && git rev-parse --show-toplevel)
bagla() { mkdir -p "$K$2"; mountpoint -q "$K$2" || mount $1 "$2" "$K$2"; }
if [ ! -x "$K/usr/bin/swiftc" ]; then
  command -v debootstrap >/dev/null || { apt-get update -qq; apt-get install -y -qq debootstrap; } >/dev/null
  S=/usr/share/debootstrap/scripts; [ -e $S/resolute ] || ln -s gutsy $S/resolute
  debootstrap --variant=minbase --components=main,universe --include=ca-certificates resolute "$K" http://archive.ubuntu.com/ubuntu > /tmp/kur-sw.log 2>&1 || { tail -5 /tmp/kur-sw.log; exit 1; }
  bagla "-t proc" /proc; bagla --bind /dev
  chroot "$K" apt-get install -y --no-install-recommends swiftlang libstdc++-15-dev libc6-dev binutils >> /tmp/kur-sw.log 2>&1 || { tail -5 /tmp/kur-sw.log; exit 1; }
fi
bagla "-t proc" /proc; bagla --bind /dev; bagla --bind "$R"; mkdir -p "$K/yapi"
[ "$1" != --model ] || python3 -c "import numpy, PIL, scipy" 2>/dev/null || pip install -q numpy pillow scipy
if [ "$1" = --blender ] && [ ! -d /opt/b3d/v ]; then
  mkdir -p /opt/b3d/{on,son}; uv venv -q --python 3.13 /opt/b3d/v; uv pip install -q --python /opt/b3d/v/bin/python bpy==5.3.1 numpy pillow scikit-image scipy
fi
chroot "$K" swiftc --version 2>&1 | grep -m1 version
[ "$1" != --blender ] || /opt/b3d/v/bin/python -c 'import bpy; print("Blender", bpy.app.version_string)' | tail -1
