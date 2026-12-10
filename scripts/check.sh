#!/usr/bin/env bash
# Formatierung, statische Analyse und Tests. Muss vor jedem Commit grün sein.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "==> dart format (ohne generierte Dateien)"
find lib test -name '*.dart' ! -name '*.g.dart' -print0 \
  | xargs -0 -r dart format --output=none --set-exit-if-changed

echo "==> flutter analyze"
flutter analyze

echo "==> flutter test"
flutter test

echo "==> Web-App: Datenbank-Dateien und Übersetzung (2.2.0)"
./tool/web/check-db-assets.sh
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run >/dev/null

echo "==> Alles grün."
