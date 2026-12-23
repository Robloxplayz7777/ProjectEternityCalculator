#!/usr/bin/env bash
# Builds ForgingXP.apk without Gradle: aapt2 -> javac -> d8 -> zipalign -> apksigner
set -euo pipefail
SDK=${ANDROID_HOME:-/opt/android}
BT=$SDK/build-tools/${BUILD_TOOLS:-35.0.0}
JAR=$SDK/platforms/${PLATFORM:-android-34}/android.jar
cd "$(dirname "$0")"
rm -rf build && mkdir -p build/res build/gen build/classes build/apk
rm -rf assets/www && mkdir -p assets && cp -r ../www assets/www
$BT/aapt2 compile --dir res -o build/res.zip
$BT/aapt2 link -I "$JAR" --manifest AndroidManifest.xml -A assets \
  --java build/gen -o build/apk/unsigned.apk build/res.zip --min-sdk-version 24 --target-sdk-version 34 \
  --version-code 13 --version-name 1.5.2
javac -nowarn -source 8 -target 8 -bootclasspath "$JAR" -classpath "$JAR" -d build/classes \
  $(find src build/gen -name '*.java') 2>&1 | grep -v "warning: \[options\]" || true
(cd build/classes && jar cf ../classes.jar .)
$BT/d8 --release --min-api 24 --lib "$JAR" --output build build/classes.jar
(cd build && zip -q -j apk/unsigned.apk classes.dex)
$BT/zipalign -f -p 4 build/apk/unsigned.apk build/apk/aligned.apk
# Signing. The release key (forgingxp.keystore) is never committed: it lives with the owner and
# in the ANDROID_KEYSTORE_B64 / ANDROID_KEYSTORE_PASSWORD repository secrets.
# Without it, a throwaway test key is used. That APK works on a fresh install only and can't
# update an installed copy. Set REQUIRE_RELEASE_KEY=1 to fail instead (CI releases do this).
EXPECTED=$(tr -d ' \n:' < signing-cert.sha256 | tr 'A-F' 'a-f')
if [ -f forgingxp.keystore ]; then
  KS=forgingxp.keystore
  KS_PASS=${KEYSTORE_PASSWORD:?"KEYSTORE_PASSWORD must be set to the release key's password"}
  KS_PASS=$(printf '%s' "$KS_PASS" | tr -d '\r\n')   # pasted secrets sometimes carry a trailing line break
else
  if [ "${REQUIRE_RELEASE_KEY:-0}" = 1 ]; then
    echo "ERROR: forgingxp.keystore (release signing key) not found." >&2; exit 1
  fi
  echo "WARNING: no release key - signing with a throwaway TEST key (won't update an installed app)." >&2
  KS=build/test-only.keystore; KS_PASS=testonly
  keytool -genkeypair -keystore "$KS" -storepass "$KS_PASS" -keypass "$KS_PASS" \
    -alias test -keyalg RSA -keysize 2048 -validity 365 -dname "CN=Test only" >/dev/null 2>&1
fi
$BT/apksigner sign --ks "$KS" --ks-pass "pass:$KS_PASS" --key-pass "pass:$KS_PASS" \
  --out ForgingXP.apk build/apk/aligned.apk
$BT/apksigner verify ForgingXP.apk
ACTUAL=$($BT/apksigner verify --print-certs ForgingXP.apk | sed -n 's/^Signer #1 certificate SHA-256 digest: //p' | head -1)
if [ "$ACTUAL" = "$EXPECTED" ]; then
  echo "Signed with the project release key."
elif [ "${REQUIRE_RELEASE_KEY:-0}" = 1 ]; then
  echo "ERROR: APK signing certificate $ACTUAL does not match signing-cert.sha256 ($EXPECTED)." >&2
  echo "       Updates would fail with 'package conflicts with an existing package'." >&2
  rm -f ForgingXP.apk; exit 1
else
  echo "NOTE: not signed with the project release key - test build only." >&2
fi
echo "OK -> $(pwd)/ForgingXP.apk"
