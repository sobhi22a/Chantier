#!/usr/bin/env bash
# Construit l'APK Android de production, depuis le poste (Git Bash).
#   bash scripts/build-apk-prod.sh [X.Y.Z]     sans argument : patch +1 ; le numero de build monte de 1
# Cle de signature : creee une seule fois par scripts/creer-cle-apk.ps1.
# pubspec.yaml n'est modifie que si le build et la signature reussissent.
set -euo pipefail

API_URL=${API_BASE_URL:-https://chantier-app.online/api/v1}
[[ $API_URL == https://*/api/v1 ]] || { echo "API_BASE_URL doit etre https://.../api/v1 : $API_URL"; exit 2; }

cd "$(dirname "$0")/../chantier-mobile"

read -r name number < <(sed -nE 's/^version:[[:space:]]*([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+).*/\1 \2/p' pubspec.yaml)
[ -n "${number:-}" ] || { echo "Ligne version: illisible dans pubspec.yaml"; exit 1; }
if [ -n "${1:-}" ]; then
  new=$1
else
  IFS=. read -r major minor patch <<<"$name"
  new=$major.$minor.$((patch + 1))
fi
[[ $new =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Version invalide : $new"; exit 2; }
[ "$(printf '%s\n%s\n' "$name" "$new" | sort -V | tail -1)" = "$new" ] || { echo "Version $new inferieure a $name"; exit 2; }
build=$((number + 1))

sdk=${ANDROID_HOME:-$(cygpath -u "${LOCALAPPDATA:?}")/Android/Sdk}
signer=$(ls "$sdk"/build-tools/*/apksigner.bat 2>/dev/null | sort -V | tail -1 || true)
[ -n "$signer" ] || { echo "apksigner introuvable sous $sdk/build-tools (definir ANDROID_HOME)"; exit 1; }

out=../dist/apk
mkdir -p "$out"
apk=$out/chantier-v$new-$build.apk

echo "== APK $new+$build pour $API_URL"
# CHANTIER_LIVRAISON=1 : Gradle refuse de construire sans cle de livraison.
CHANTIER_LIVRAISON=1 flutter build apk --release \
  --obfuscate --split-debug-info="$out/symbols-$new-$build" \
  --build-name="$new" --build-number="$build" \
  --dart-define=API_BASE_URL="$API_URL"

certs=$("$signer" verify --print-certs build/app/outputs/flutter-apk/app-release.apk)
if grep -q 'CN=Android Debug' <<<"$certs"; then
  echo "REFUSE : APK signe avec la cle de debug."; exit 1
fi
cp build/app/outputs/flutter-apk/app-release.apk "$apk"
sed -i "s/^version:[^\r]*/version: $new+$build/" pubspec.yaml

echo "APK : dist/apk/$(basename "$apk") ($(du -h "$apk" | cut -f1))"
grep -i 'SHA-256' <<<"$certs" | head -1

code=$(curl -s -m 15 -o /dev/null -w '%{http_code}' "${API_URL%/api/v1}/health/live" || true)
if [ "$code" != 200 ]; then
  echo "ATTENTION : ${API_URL%/api/v1}/health/live repond $code (attendu 200) : l'application se croira hors ligne."
fi
