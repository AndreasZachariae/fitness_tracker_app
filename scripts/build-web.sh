#!/usr/bin/env bash
# IM CONTAINER ausführen (darf auch Claude Code; release.sh und release-dev.sh auf dem PC rufen es auf).
# Baut die Web-App fürs iPhone (2.2.0) für GitHub Pages. Veröffentlicht nichts.
#
#   ./scripts/build-web.sh          → dist/web/      body.fit(), Adresse …/fitness_tracker_app/
#   ./scripts/build-web.sh --dev    → dist/web-dev/  body.dev(), Adresse …/fitness_tracker_app/dev/
#
# Adresse und Datenbanknamen nie ändern (CLAUDE.md Regel 7): Die Daten auf dem iPhone hängen daran.
# Alle Dateien liegen selbst gehostet im Build (CanvasKit, sqlite3.wasm, Drift-Worker, Schriften), kein CDN.
set -euo pipefail
cd "$(dirname "$0")/.."

fail() {
  echo >&2
  echo "Abbruch: $*" >&2
  exit 1
}

BASE="/fitness_tracker_app/"
DEV=false
if [ "${1:-}" = "--dev" ]; then
  DEV=true
  BASE="${BASE}dev/"
fi

if $DEV; then
  { read -r NAME; read -r CODE; } < <(./scripts/dev-version.sh)
  OUT="dist/web-dev"
  DEFINES=(--dart-define=GYMLOG_DEV=true)
  echo "body.dev() $NAME (Build $CODE) für $BASE"
else
  FULL="$(sed -n 's/^version: *\([^ ]*\).*/\1/p' pubspec.yaml)"
  NAME="${FULL%%+*}"
  CODE="${FULL##*+}"
  OUT="dist/web"
  DEFINES=()
  echo "body.fit() $NAME (Build $CODE) für $BASE"
fi

./tool/web/check-db-assets.sh

echo
echo "==> flutter build web"
flutter pub get >/dev/null
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run \
  --base-href "$BASE" --build-name "$NAME" --build-number "$CODE" "${DEFINES[@]}"

rm -rf "$OUT"
mkdir -p dist
cp -r build/web "$OUT"
# Nur CanvasKit wird gebraucht (dart2js); Symbole, skwasm/wimp (Wasm-Builds), Flutters veralteter Service Worker,
# flutter.js (steckt schon in flutter_bootstrap.js) und Bau-Notizen würden GitHub Pages nur aufblähen.
find "$OUT" -name '*.symbols' -delete
rm -f "$OUT"/canvaskit/skwasm* "$OUT"/canvaskit/wimp* "$OUT/flutter_service_worker.js" "$OUT/flutter.js" \
  "$OUT/.last_build_id" "$OUT/db-assets.txt"
if $DEV; then
  sed -i 's/body\.fit()/body.dev()/g' "$OUT/index.html" "$OUT/manifest.json"
  # Gelbe Symbole mit „DEV“ (tool/icons/generate_launcher_icons_test.dart).
  cp "$OUT"/icons/dev/* "$OUT/icons/"
fi
rm -rf "$OUT/icons/dev"

for f in index.html flutter_bootstrap.js sw.js sqlite3.wasm drift_worker.js main.dart.js canvaskit/canvaskit.wasm \
  assets/assets/fonts/Roboto-Regular.ttf version.json manifest.json icons/Icon-180.png icons/favicon.png; do
  [ -f "$OUT/$f" ] || fail "$OUT/$f fehlt."
done
grep -q "\"$NAME\"" "$OUT/version.json" || fail "version.json enthält nicht $NAME."

# Offline (sw.js): alle Dateien dieser Version vorab speichern; von CanvasKit nur die Variante, die der Browser
# nimmt (Safari eine andere als Chrome), wenn er sie lädt. Die Version enthält eine Prüfsumme über alle Dateien,
# damit jede Änderung als neue Version erkannt wird.
HASH="$(cd "$OUT" && find . -type f ! -name sw.js -print0 | sort -z | xargs -0 sha256sum | sha256sum | cut -c1-12)"
python3 - "$OUT" "$NAME+$CODE-$HASH" <<'PY'
import os, sys, json
out, version = sys.argv[1], sys.argv[2]
files = sorted(
    os.path.relpath(os.path.join(d, f), out).replace(os.sep, '/')
    for d, _, names in os.walk(out) for f in names
)
files = [f for f in files if f != 'sw.js']
pre = [f for f in files if not f.startswith('canvaskit/')]
lazy = [f for f in files if f.startswith('canvaskit/')]
path = os.path.join(out, 'sw.js')
text = open(path, encoding='utf-8').read()
for marker, value in [
    ("'__BODYFIT_VERSION__'", json.dumps(version)),
    ('[/* __BODYFIT_FILES__ */]', json.dumps(pre, indent=2)),
    ('[/* __BODYFIT_LAZY__ */]', json.dumps(lazy, indent=2)),
]:
    if marker not in text:
        sys.exit(f'sw.js: {marker} fehlt')
    text = text.replace(marker, value)
open(path, 'w', encoding='utf-8').write(text)
print(f'sw.js: Version {version}, {len(pre)} Dateien vorab, {len(lazy)} bei Bedarf')
PY

echo
echo "Fertig: $OUT ($(du -sh "$OUT" | cut -f1))"
