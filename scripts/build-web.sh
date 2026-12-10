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
# Nur CanvasKit wird gebraucht (dart2js); Symbole, skwasm/wimp (Wasm-Builds) und Flutters veralteter Service Worker
# würden GitHub Pages nur aufblähen.
find "$OUT" -name '*.symbols' -delete
rm -f "$OUT"/canvaskit/skwasm* "$OUT"/canvaskit/wimp* "$OUT/flutter_service_worker.js"
if $DEV; then
  sed -i 's/body\.fit()/body.dev()/g' "$OUT/index.html" "$OUT/manifest.json"
fi

for f in index.html flutter_bootstrap.js sw.js sqlite3.wasm drift_worker.js main.dart.js canvaskit/canvaskit.wasm \
  assets/assets/fonts/Roboto-Regular.ttf version.json; do
  [ -f "$OUT/$f" ] || fail "$OUT/$f fehlt."
done
grep -q "\"$NAME\"" "$OUT/version.json" || fail "version.json enthält nicht $NAME."

echo
echo "Fertig: $OUT ($(du -sh "$OUT" | cut -f1))"
