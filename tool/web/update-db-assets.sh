#!/usr/bin/env bash
# Builds the database files of the web app (2.2.0) into web/:
#   web/sqlite3.wasm     – SQLite for package:sqlite3, from its GitHub release matching pubspec.lock
#   web/drift_worker.js  – the drift worker, compiled from tool/web/drift_worker.dart
#   web/db-assets.txt    – versions and checksums; scripts/check.sh compares them with pubspec.lock
# Run after every upgrade of drift or sqlite3 (check.sh says so).
set -euo pipefail
cd "$(dirname "$0")/../.."

locked() { awk -v p="  $1:" '$0==p{f=1} f&&/version:/{gsub(/"/,"",$2); print $2; exit}' pubspec.lock; }
SQLITE="$(locked sqlite3)"
DRIFT="$(locked drift)"
[ -n "$SQLITE" ] && [ -n "$DRIFT" ] || { echo "sqlite3/drift not found in pubspec.lock" >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "==> sqlite3.wasm $SQLITE"
curl -sSfL -o "$TMP/sqlite3.wasm" \
  "https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-$SQLITE/sqlite3.wasm"
[ "$(head -c 4 "$TMP/sqlite3.wasm" | od -An -tx1 | tr -d ' ')" = 0061736d ] || {
  echo "Download is not a WebAssembly file" >&2
  exit 1
}
cp "$TMP/sqlite3.wasm" web/sqlite3.wasm

echo "==> drift_worker.js (drift $DRIFT)"
dart compile js -O4 --no-source-maps -o "$TMP/drift_worker.js" tool/web/drift_worker.dart >/dev/null
cp "$TMP/drift_worker.js" web/drift_worker.js

sum() { sha256sum "$1" | cut -d' ' -f1; }
cat > web/db-assets.txt <<TXT
sqlite3 $SQLITE $(sum web/sqlite3.wasm)
drift $DRIFT $(sum web/drift_worker.js)
TXT
cat web/db-assets.txt
