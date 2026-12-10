#!/usr/bin/env bash
# Checks that web/sqlite3.wasm and web/drift_worker.js (2.2.0) belong to the sqlite3 and drift versions in
# pubspec.lock and were not changed by hand. Fix: ./tool/web/update-db-assets.sh
set -euo pipefail
cd "$(dirname "$0")/../.."

locked() { awk -v p="  $1:" '$0==p{f=1} f&&/version:/{gsub(/"/,"",$2); print $2; exit}' pubspec.lock; }
sum() { sha256sum "$1" | cut -d' ' -f1; }
expected="sqlite3 $(locked sqlite3) $(sum web/sqlite3.wasm)
drift $(locked drift) $(sum web/drift_worker.js)"
if [ "$expected" != "$(cat web/db-assets.txt)" ]; then
  echo "Die Datenbank-Dateien der Web-App passen nicht zu pubspec.lock. Neu erzeugen: ./tool/web/update-db-assets.sh" >&2
  exit 1
fi
