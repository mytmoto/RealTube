#!/usr/bin/env bash
# Rebuild RealTube from an official SmartTube APK (any ABI, any recent version).
# Usage: APKTOOL=apktool.jar SIGNER=uber-apk-signer.jar DX=dx.jar ./build.sh SmartTube_beta_32.99_arm64-v8a.apk your-keystore.jks key-alias
# Version: SmartTube 32.99 + patches/BUILD 1 -> RealTube 32.99.1 (versionCode 24891).
# Set KS_PASS to the keystore password, or the signer will ask for it.
set -euo pipefail
SRC=${1:?official SmartTube APK}; KS=${2:?keystore}; ALIAS=${3:?key alias}
HERE=$(cd "$(dirname "$0")" && pwd); WORK=$(mktemp -d)
SRC=$(realpath "$SRC"); KS=$(realpath "$KS")
APKTOOL=$(realpath "${APKTOOL:-apktool.jar}"); SIGNER=$(realpath "${SIGNER:-uber-apk-signer.jar}"); DX=$(realpath "${DX:-dx.jar}")
# RealTube's own code (src/java) -> realtube.dex. Needs a JDK and dx.jar (lib/dx-*.jar in the dex2jar release).
mkdir -p "$WORK/stubs" "$WORK/cls"
javac -nowarn --release 8 -d "$WORK/stubs" $(find "$HERE/src/stubs" -name '*.java')
javac -nowarn --release 8 -cp "$WORK/stubs" -d "$WORK/cls" $(find "$HERE/src/java" -name '*.java')
java -cp "$DX" com.android.dx.command.Main --dex --min-sdk-version=17 --output="$WORK/realtube.dex" "$WORK/cls"
java -jar "$APKTOOL" d -f "$SRC" -o "$WORK/app"
cd "$WORK/app"
patch -p1 < "$HERE/patches/AndroidManifest.diff"
B=$(tr -d ' \r\n' < "$HERE/patches/BUILD")
VC=$(sed -n 's/^  versionCode: *//p' apktool.yml); VN=$(sed -n 's/^  versionName: *//p' apktool.yml)
sed -i "s/^  versionCode: .*/  versionCode: $((VC * 10 + B))/; s/^  versionName: .*/  versionName: $VN.$B/" apktool.yml
patch -p1 < "$HERE/patches/code-hooks.diff"
patch -p1 < "$HERE/patches/touch-scroll.diff"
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
# add RealTube's code as the next classesN.dex
python3 - "$WORK/unsigned.apk" "$WORK/realtube.dex" <<'PY'
import sys, zipfile
apk, dex = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(apk) as z:
    n = max(int(x[7:-4] or 1) for x in z.namelist() if x.startswith("classes") and x.endswith(".dex") and "/" not in x)
with zipfile.ZipFile(apk, "a", zipfile.ZIP_DEFLATED) as z:
    z.write(dex, "classes%d.dex" % (n + 1))
print("added classes%d.dex" % (n + 1))
PY
java -jar "$SIGNER" -a unsigned.apk --ks "$KS" --ksAlias "$ALIAS" ${KS_PASS:+--ksPass "$KS_PASS" --ksKeyPass "$KS_PASS"} -o out
echo "Built: $(ls "$WORK"/out/*.apk)"
