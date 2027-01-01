#!/bin/zsh
# Replaces the broken ELA project with the clean one from GitHub.
# The source folder ends up at:
#   /Users/beltran/Documents/App Griego ELA/Ela/ELA
set -euo pipefail

PARENT="/Users/beltran/Documents/App Griego ELA/Ela"
ROOT="/Users/beltran/Documents/App Griego ELA"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="${ROOT}/Ela-backup-${STAMP}"

if ! command -v gh >/dev/null 2>&1; then
  echo "Falta GitHub CLI. Instálalo y entra en tu cuenta:"
  echo "  brew install gh"
  echo "  gh auth login"
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "gh no tiene sesión. Ejecuta: gh auth login"
  exit 1
fi

echo "Cierro Xcode si está abierto…"
osascript -e 'tell application "Xcode" to quit' >/dev/null 2>&1 || true
sleep 1

if [ -d "$PARENT" ]; then
  echo "Muevo el proyecto que no compilaba a:"
  echo "  $BACKUP"
  mv "$PARENT" "$BACKUP"
fi

echo "Clono beltran-h/ELA en:"
echo "  $PARENT"
gh repo clone beltran-h/ELA "$PARENT"

echo "Borro la caché de compilación del proyecto viejo…"
rm -rf "$HOME/Library/Developer/Xcode/DerivedData"/ELA-* \
       "$HOME/Library/Developer/Xcode/DerivedData"/Ela-* || true

open "$PARENT/ELA.xcodeproj"

cat <<EOF

Abierto: $PARENT/ELA.xcodeproj
Carpeta de fuentes: $PARENT/ELA

En Xcode:
  1. Arriba a la izquierda, elige un iPhone (simulador o el tuyo).
  2. Target ELA → Signing & Capabilities → Team: tu Apple ID.
     En el simulador puedes dejar Personal Team.
  3. Pulsa Run (▶).

El navegador debe mostrar solo esto, sin ContentView y sin "ElaApp 2":
  ELA
    AppIcon
    Assets
    Curriculum
    DrillView
    ELAApp
    LinesView
    Models
    PrivacyInfo
    ProgressStore
    ScenesView
    SessionBuilder
    SpeechService
    Theme
    TonightView

La copia vieja sigue en:
  $BACKUP
EOF
