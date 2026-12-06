#!/bin/bash
# Bible Quiz 1.0: builds the APK in WSL Ubuntu, in a copy at ~/kc-biblequiz-apk
# (the build stays out of the Windows folder). Signing: the same way as Quiz Biblico and
# Biblia Traduzida (default Android SDK debug key of this machine, in ~/.android).
# The version (versionName/versionCode) is in app/build.gradle.kts.
# Usage (PowerShell):
#   wsl -e bash /mnt/c/Users/Shalom/Documents/bible-quiz-apps/app/android/montar-apk.sh
set -euo pipefail
RAIZ="$(cd "$(dirname "RAIZ=/mnt/c/Users/Shalom/Documents/bible-quiz-apps")/../.." && pwd)"  # raiz deste projeto, onde quer que esteja
ORIGEM="$RAIZ/app"
COPIA="$HOME/kc-biblequiz-apk"
SAIDA="$RAIZ/${1:-releases-1.0}"
NOME="${2:-BibleQuiz.apk}"
SDK="$HOME/android-sdk"

mkdir -p "$COPIA" "$SAIDA"
rsync -a --delete --exclude 'build/' --exclude '.gradle/' --exclude 'local.properties' "$ORIGEM/android/" "$COPIA/android/"
rsync -a --delete "$ORIGEM/ui/" "$COPIA/ui/"
echo "sdk.dir=$SDK" > "$COPIA/android/local.properties"
cd "$COPIA/android"
sed -i 's/\r$//' gradlew
chmod +x gradlew
./gradlew --no-daemon -q assembleDebug

APK="$COPIA/android/app/build/outputs/apk/debug/app-debug.apk"
DEST="$SAIDA/$NOME"
cp "$APK" "$DEST"
BT="$SDK/build-tools/34.0.0"
echo "== apksigner verify"
"$BT/apksigner" verify --print-certs "$DEST" | grep -E "certificate (DN|SHA-256)" | head -2
"$BT/apksigner" verify "$DEST" && echo "ASSINATURA_OK"
echo "== aapt badging"
"$BT/aapt" dump badging "$DEST" | grep -E "^(package|application-label|application:|sdkVersion|targetSdkVersion|uses-permission|launchable)" || true
echo "== permissoes"
"$BT/aapt" dump permissions "$DEST"
echo "== assets"
unzip -l "$DEST" | grep 'assets/ui/' | awk '{print $1, $4}'
echo "== icones"
unzip -l "$DEST" | grep -c 'res/.*ic_quiz' || true
echo "== sha256"
sha256sum "$DEST"
ls -l "$DEST"
