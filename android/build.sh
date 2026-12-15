#!/usr/bin/env bash
# Build a standalone test APK from the same files used by the browser.
set -euo pipefail
cd "$(dirname "$0")/.."
SDK=${ANDROID_HOME:-${ANDROID_SDK_ROOT:?Set ANDROID_HOME to the Android SDK}}
TOOLS="$SDK/build-tools/35.0.0"
PLATFORM="$SDK/platforms/android-35/android.jar"
mkdir -p build
out=$(mktemp -d "$PWD/build/apk.XXXXXX")
mkdir -p "$out"/{assets,classes,dex}
cp -R index.html style.css game.js cloud-config.js cloud.js vendor art manifest.webmanifest font.ttf OFL.txt "$out/assets/"
"$TOOLS/aapt2" compile --dir android/res -o "$out/resources.zip"
"$TOOLS/aapt2" link -I "$PLATFORM" --manifest android/AndroidManifest.xml -A "$out/assets" \
    -o "$out/base.apk" "$out/resources.zip"
javac -encoding UTF-8 --release 8 -classpath "$PLATFORM" -d "$out/classes" android/GameActivity.java
"$TOOLS/d8" --min-api 26 --lib "$PLATFORM" --output "$out/dex" "$out"/classes/ir/dehkadehsabz/gilehja/*.class
(cd "$out/dex" && zip -q -0 ../base.apk classes.dex)
"$TOOLS/zipalign" -f -p 4 "$out/base.apk" "$out/aligned.apk"
# Use a disposable debug certificate. No production key or repository secrets.
keytool -genkeypair -keystore "$out/debug.keystore" -alias androiddebugkey \
    -storepass android -keypass android -dname "CN=Android Debug,O=Android,C=US" \
    -keyalg RSA -keysize 2048 -validity 3650 -noprompt
"$TOOLS/apksigner" sign --ks "$out/debug.keystore" --ks-pass pass:android \
    --out build/GilehJa-test.apk "$out/aligned.apk"
"$TOOLS/apksigner" verify --verbose build/GilehJa-test.apk
"$TOOLS/aapt" dump badging build/GilehJa-test.apk > "$out/manifest.txt"
grep -E '^(package:|application-label:|launchable-activity:)' "$out/manifest.txt"
