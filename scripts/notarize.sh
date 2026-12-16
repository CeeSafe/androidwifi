#!/bin/sh
# Packs the app for any Mac: signed with the Developer ID, notarized by Apple, the ticket stapled to it. The result is
# out/dist/Android-WiFi-VERSION.zip.
#
# Needs a "Developer ID Application" certificate in the keychain (SIGN_IDENTITY, else the first one) and an App Store
# Connect API key: ASC_DIR (default ~/.appstoreconnect) holds private_keys/AuthKey_<id>.p8 and issuer-id.txt.
set -e
here=$(cd "$(dirname "$0")/.." && pwd)
cd "$here"
asc=${ASC_DIR:-$HOME/.appstoreconnect}
key=$(ls "$asc"/private_keys/AuthKey_*.p8 | head -1)
id=$(basename "$key" .p8); id=${id#AuthKey_}
issuer=$(tr -d '[:space:]' < "$asc/issuer-id.txt")
identity=${SIGN_IDENTITY:-$(security find-identity -v -p codesigning | awk '/Developer ID Application/{print $2; exit}')}
[ -n "$identity" ] || { echo "notarize: no Developer ID Application certificate" >&2; exit 1; }

# The oldest macOS it runs on, as its Info.plist says; without this the compiler takes this Mac's own version.
export MACOSX_DEPLOYMENT_TARGET=12.0
"${CEEUI_PACK:-../CeeUI/ceeui-pack/out/ceeui_pack}" macos --name "Android WiFi" --id com.ceesafe.androidwifi
if [ "$(vtool -show-build "out/pack/Android WiFi.app/Contents/MacOS/androidwifi" | awk '/minos/{print $2}')" != 12.0 ]; then
    echo "notarize: the program was not built for macOS 12" >&2
    exit 1
fi
rm -rf out/dist
mkdir -p out/dist
app="out/dist/Android WiFi.app"
ditto "out/pack/Android WiFi.app" "$app"
# Shown when macOS asks whether the app, and the adb it runs, may reach the local network.
plutil -replace NSLocalNetworkUsageDescription -string \
    "Android WiFi finds your phone on the local network to pair and connect with it." "$app/Contents/Info.plist"
codesign --force --options runtime --timestamp --sign "$identity" "$app"
codesign --verify --strict --deep "$app"

ditto -c -k --keepParent "$app" out/dist/upload.zip
xcrun notarytool submit out/dist/upload.zip --key "$key" --key-id "$id" --issuer "$issuer" --wait \
    --output-format json > out/dist/notary.json || true
submission=$(plutil -extract id raw out/dist/notary.json)
status=$(plutil -extract status raw out/dist/notary.json)
echo "notarize: $status ($submission)"
if [ "$status" != Accepted ]; then
    xcrun notarytool log "$submission" --key "$key" --key-id "$id" --issuer "$issuer"
    exit 1
fi
xcrun stapler staple "$app"
rm out/dist/upload.zip
version=$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")
ditto -c -k --keepParent "$app" "out/dist/Android-WiFi-$version.zip"
echo "notarize: out/dist/Android-WiFi-$version.zip"
