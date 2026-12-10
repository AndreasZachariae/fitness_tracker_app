#!/usr/bin/env bash
# AUF DEM PC ausführen (nicht im Container), im Projektordner, Container läuft. Nur durch dich.
# Holt die Veröffentlichung der Web-App fürs iPhone (2.2.0) nach, falls sie am Ende von release.sh gescheitert ist:
# baut im Container die Web-App des Release-Stands und legt sie per SSH in den Branch gh-pages unter / (dev/ bleibt).
# Nur auf dem Commit mit dem Release-Tag vX.Y.Z (sonst ginge ungeprüfter Code an die iPhones).
set -euo pipefail
cd "$(dirname "$0")/.."

REPO="AndreasZachariae/fitness_tracker_app"
PUSH_URL="git@github.com:$REPO.git"

fail() {
  echo >&2
  echo "Abbruch: $*" >&2
  exit 1
}
step() {
  echo
  echo "==> $*"
}

# shellcheck source=lib/pages.sh
source scripts/lib/pages.sh

step "Voraussetzungen"
[ ! -f /.dockerenv ] || fail "Dieses Skript läuft auf dem PC, nicht im Container."
git ls-remote "$PUSH_URL" HEAD >/dev/null ||
  fail "Kein SSH-Zugang zu GitHub ($PUSH_URL). Prüfen mit: ssh -T git@github.com"
docker compose ps --status running --services 2>/dev/null | grep -qx dev ||
  fail "Der Container läuft nicht. Erst: docker compose up -d"
[ -z "$(git status --porcelain)" ] || fail "Es gibt nicht committete Änderungen (git status)."
FULL="$(sed -n 's/^version: *\([^ ]*\).*/\1/p' pubspec.yaml)"
VERSION="${FULL%%+*}"
TAG="v$VERSION"
[ "$(git describe --exact-match --tags HEAD 2>/dev/null || true)" = "$TAG" ] ||
  fail "HEAD ist nicht das Release $TAG. Erst: git checkout $TAG (danach zurück mit: git checkout main)"

step "Im Container: Web-App $VERSION bauen"
docker compose exec -T dev ./scripts/build-web.sh
grep -q "\"$VERSION\"" dist/web/version.json 2>/dev/null || fail "Der Container hat keine Web-App $VERSION geliefert."

step "Web-App nach gh-pages:/"
publish_pages dist/web "" "body.fit() $VERSION"
echo "Fertig: $PAGES_URL (nach 1–2 Minuten)"
