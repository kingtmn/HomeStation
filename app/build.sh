#!/usr/bin/env bash
# Build HomeStation APK without Gradle.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
OUTDIR="$ROOT/build"
APPID="dev.homestation.dashboard"
VERSION_CODE=5
VERSION_NAME="1.4.0"
MIN_SDK=34
TARGET_SDK=36

find_sdk() {
  if [ -n "${ANDROID_HOME:-}" ] && [ -d "$ANDROID_HOME" ]; then echo "$ANDROID_HOME"; return; fi
  if [ -n "${ANDROID_SDK_ROOT:-}" ] && [ -d "$ANDROID_SDK_ROOT" ]; then echo "$ANDROID_SDK_ROOT"; return; fi
  if [ -d "$HOME/Library/Android/sdk" ]; then echo "$HOME/Library/Android/sdk"; return; fi
  if [ -d "$HOME/Android/Sdk" ]; then echo "$HOME/Android/Sdk"; return; fi
  echo ""
}

find_java() {
  if [ -n "${JAVA_HOME:-}" ] && [ -x "$JAVA_HOME/bin/javac" ]; then echo "$JAVA_HOME"; return; fi
  if command -v javac >/dev/null 2>&1; then
    javac_path="$(command -v javac)"
    javac_dir="$(dirname "$javac_path")"
    dirname "$javac_dir"
    return
  fi
  echo ""
}

default_test_key_dir() {
  if [ -n "${HOMESTATION_TEST_KEY_DIR:-}" ]; then
    echo "$HOMESTATION_TEST_KEY_DIR"
    return
  fi
  echo "${XDG_CONFIG_HOME:-$HOME/.config}/homestation/signing"
}

SDK="$(find_sdk)"
JAVA_HOME_DETECTED="$(find_java)"
if [ -z "$SDK" ]; then echo "Android SDK not found. Set ANDROID_HOME."; exit 1; fi
if [ -z "$JAVA_HOME_DETECTED" ]; then echo "JDK not found. Set JAVA_HOME."; exit 1; fi
export JAVA_HOME="$JAVA_HOME_DETECTED"
export PATH="$JAVA_HOME/bin:$PATH"

BT="$(ls -d "$SDK"/build-tools/* 2>/dev/null | sort -V | tail -1 || true)"
AJAR="$SDK/platforms/android-${TARGET_SDK}/android.jar"
if [ ! -d "$BT" ]; then echo "build-tools missing in $SDK"; exit 1; fi
if [ ! -f "$AJAR" ]; then echo "missing $AJAR"; exit 1; fi

AAPT2="$BT/aapt2"
D8="$BT/d8"
ZIPALIGN="$BT/zipalign"
APKSIGNER="$BT/apksigner"
[ -x "$AAPT2" ] || AAPT2="$BT/aapt2.exe"
[ -x "$D8" ] || D8="$BT/d8.bat"

echo "== clean =="
rm -rf "$OUTDIR"
mkdir -p "$OUTDIR/classes" "$OUTDIR/dex"

echo "== 1/7 aapt2 compile =="
"$AAPT2" compile --dir "$ROOT/res" -o "$OUTDIR/res.zip"

echo "== 2/7 aapt2 link =="
"$AAPT2" link \
  -o "$OUTDIR/base.apk" \
  -I "$AJAR" \
  --manifest "$ROOT/AndroidManifest.xml" \
  -A "$ROOT/assets" \
  -R "$OUTDIR/res.zip" \
  --min-sdk-version "$MIN_SDK" \
  --target-sdk-version "$TARGET_SDK" \
  --version-code "$VERSION_CODE" \
  --version-name "$VERSION_NAME" \
  --auto-add-overlay

echo "== 3/7 javac =="
srcs=()
while IFS= read -r src; do
  [ -n "$src" ] && srcs+=("$src")
done <<EOF
$(find "$ROOT/src" -name '*.java' | sort)
EOF
"$JAVA_HOME/bin/javac" -encoding UTF-8 -source 17 -target 17 -nowarn \
  -classpath "$AJAR" -d "$OUTDIR/classes" "${srcs[@]}"

echo "== 4/7 d8 =="
"$JAVA_HOME/bin/jar" cf "$OUTDIR/classes.jar" -C "$OUTDIR/classes" .
"$D8" --release --lib "$AJAR" --min-api "$MIN_SDK" --output "$OUTDIR/dex" "$OUTDIR/classes.jar"

echo "== 5/7 pack dex =="
cp "$OUTDIR/base.apk" "$OUTDIR/withdex.apk"
(
  cd "$OUTDIR/dex"
  zip -q -X "../withdex.apk" classes.dex
)

echo "== 6/7 zipalign =="
"$ZIPALIGN" -f -p 4 "$OUTDIR/withdex.apk" "$OUTDIR/aligned.apk"

echo "== 7/7 sign =="
KS="${HOMESTATION_KEYSTORE:-}"
KS_PASS="${HOMESTATION_KEYSTORE_PASS:-}"
KEY_PASS="${HOMESTATION_KEY_PASS:-$KS_PASS}"
ALIAS="${HOMESTATION_KEY_ALIAS:-hs-public}"
SIGN_LABEL="unsigned"

if [ -n "$KS" ] && [ -f "$KS" ] && [ -n "$KS_PASS" ]; then
  "$APKSIGNER" sign --ks "$KS" --ks-pass "pass:$KS_PASS" --key-pass "pass:$KEY_PASS" \
    --ks-key-alias "$ALIAS" --out "$OUTDIR/HomeStation-${VERSION_NAME}.apk" "$OUTDIR/aligned.apk"
  SIGN_LABEL="keystore"
else
  TEST_DIR="$(default_test_key_dir)"
  mkdir -p "$TEST_DIR"
  TEST_KS="$TEST_DIR/homestation-public-test.jks"
  TEST_PASS="${HOMESTATION_TEST_PASS:-homestation-test}"
  if [ ! -f "$TEST_KS" ]; then
    "$JAVA_HOME/bin/keytool" -genkeypair -keystore "$TEST_KS" -storepass "$TEST_PASS" -keypass "$TEST_PASS" \
      -alias "$ALIAS" -keyalg RSA -keysize 2048 -validity 3650 \
      -dname "CN=HomeStation Public Test, OU=DIY, O=HomeStation Contributors, C=US"
  fi
  "$APKSIGNER" sign --ks "$TEST_KS" --ks-pass "pass:$TEST_PASS" --key-pass "pass:$TEST_PASS" \
    --ks-key-alias "$ALIAS" --out "$OUTDIR/HomeStation-${VERSION_NAME}-TESTSIGNED.apk" "$OUTDIR/aligned.apk"
  SIGN_LABEL="TEST signature, not a release key"
fi

APK=""
for candidate in "$OUTDIR"/HomeStation-"$VERSION_NAME"*.apk; do
  APK="$candidate"
  break
done
"$APKSIGNER" verify --print-certs "$APK" | head -8
echo
echo "Built: $APK"
echo "Sign:  $SIGN_LABEL"
ls -l "$APK"
if command -v shasum >/dev/null; then shasum -a 256 "$APK"; else sha256sum "$APK"; fi
