#!/bin/sh
# Usage: ./Scripts/release.sh 0.5.0
# Notarizes only if SIGN_ID and NOTARY_PROFILE are both set.
set -eu
cd "$(dirname "$0")/.."
VERSION="${1:?give a version, e.g. 0.5.0}"
swift test
rm -rf build dist; mkdir dist
./Scripts/make-app.sh
KIND=not-notarized
if [ -n "${SIGN_ID:-}" ] && [ -n "${NOTARY_PROFILE:-}" ]; then
  for APP in build/*.app; do
    plutil -replace CFBundleShortVersionString -string "$VERSION" "$APP/Contents/Info.plist"
    codesign --force --options runtime --timestamp --entitlements Scripts/entitlements.plist --sign "$SIGN_ID" "$APP"
  done
  ditto -c -k build dist/submit.zip
  xcrun notarytool submit dist/submit.zip --keychain-profile "$NOTARY_PROFILE" --wait
  for APP in build/*.app; do xcrun stapler staple "$APP"; done
  rm dist/submit.zip
  KIND=notarized
else
  for APP in build/*.app; do
    plutil -replace CFBundleShortVersionString -string "$VERSION" "$APP/Contents/Info.plist"
    codesign --force --sign - "$APP"
  done
fi
FILE="OpenWolf-$VERSION-$(uname -m)-$KIND.zip"
ditto -c -k build "dist/$FILE"
(cd dist && shasum -a 256 "$FILE" > "$FILE.sha256")
echo "Created dist/$FILE"
