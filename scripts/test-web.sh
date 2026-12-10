#!/usr/bin/env bash
# IM CONTAINER ausführen (darf auch Claude Code). Prüft die Web-App fürs iPhone (2.2.0) in Chromium ohne Fenster:
# Start, Isolation, Speicher (OPFS), Sätze nach Neuladen und Browser-Neustart, Speicher-Schutz, Release und DEV
# nebeneinander, keine Anfragen an fremde Seiten. Safari gibt es nur auf dem iPhone.
#
#   ./scripts/test-web.sh           baut Release und DEV neu, dann die Prüfungen
#   ./scripts/test-web.sh --no-build  nimmt dist/web und dist/web-dev wie sie sind
#
# Bilder und Bericht: build/web-test/
set -euo pipefail
cd "$(dirname "$0")/.."

eval "$(./tool/web/chrome.sh)"

if [ "${1:-}" != "--no-build" ]; then
  ./scripts/build-web.sh
  ./scripts/build-web.sh --dev
fi
[ -f dist/web/index.html ] && [ -f dist/web-dev/index.html ] || {
  echo "dist/web oder dist/web-dev fehlt: ohne --no-build starten." >&2
  exit 1
}

echo
echo "==> Browser-Prüfungen ($CHROME_EXECUTABLE)"
dart run tool/web/browser_test.dart dist/web dist/web-dev build/web-test
