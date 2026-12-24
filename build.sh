#!/usr/bin/env bash
# Rebuild RealTube from an official SmartTube APK (any ABI, any recent version).
# Usage: APKTOOL=apktool.jar SIGNER=uber-apk-signer.jar ./build.sh SmartTube_beta_32.99_arm64-v8a.apk your-keystore.jks key-alias
# Version: SmartTube 32.99 + patches/BUILD 1 -> RealTube 32.99.1 (versionCode 24891).
# Set KS_PASS to the keystore password, or the signer will ask for it.
set -euo pipefail
SRC=${1:?official SmartTube APK}; KS=${2:?keystore}; ALIAS=${3:?key alias}
HERE=$(cd "$(dirname "$0")" && pwd); WORK=$(mktemp -d)
SRC=$(realpath "$SRC"); KS=$(realpath "$KS")
APKTOOL=$(realpath "${APKTOOL:-apktool.jar}"); SIGNER=$(realpath "${SIGNER:-uber-apk-signer.jar}")
java -jar "$APKTOOL" d -f "$SRC" -o "$WORK/app"
cd "$WORK/app"
patch -p1 < "$HERE/patches/AndroidManifest.diff"
B=$(tr -d ' \r\n' < "$HERE/patches/BUILD")
VC=$(sed -n 's/^  versionCode: *//p' apktool.yml); VN=$(sed -n 's/^  versionName: *//p' apktool.yml)
sed -i "s/^  versionCode: .*/  versionCode: $((VC * 10 + B))/; s/^  versionName: .*/  versionName: $VN.$B/" apktool.yml
patch -p1 < "$HERE/patches/code-hooks.diff"
cp "$HERE"/patches/smali/*.smali smali_classes3/com/liskovsoft/smartyoutubetv2/common/utils/
# app name in every language
for f in res/values*/strings.xml; do sed -i 's#<string name="app_name">[^<]*</string>#<string name="app_name">RealTube</string>#' "$f"; done
# icons
mkdir -p "$WORK/icons"; python3 "$HERE/art/make_icons.py" "$WORK/icons"   # writes app_icon/app_logo/app_banner; see art/
cp "$WORK/icons/app_icon.png"  res/mipmap-nodpi/app_icon.png
cp "$WORK/icons/app_icon.png"  res/mipmap-nodpi/app_icon_alt.png
cp "$WORK/icons/app_icon.png"  res/mipmap-nodpi-v30/app_icon.png
cp "$WORK/icons/app_banner.png" res/mipmap-nodpi/app_banner.png
for f in app_logo app_logo_semi_grey app_logo_semi_red; do cp "$WORK/icons/app_logo.png" "res/mipmap-nodpi/$f.png"; done
for d in res/mipmap-*dpi; do
  [ -f "$d/ic_launcher.png" ] || continue
  python3 -c "import sys; sys.path.insert(0, '$HERE/art'); from PIL import Image; import make_icons as m; m.icon('$d/ic_launcher.png', Image.open('$d/ic_launcher.png').width)"
done
cd "$WORK"
java -jar "$APKTOOL" b app -o unsigned.apk
java -jar "$SIGNER" -a unsigned.apk --ks "$KS" --ksAlias "$ALIAS" ${KS_PASS:+--ksPass "$KS_PASS" --ksKeyPass "$KS_PASS"} -o out
echo "Built: $(ls "$WORK"/out/*.apk)"
