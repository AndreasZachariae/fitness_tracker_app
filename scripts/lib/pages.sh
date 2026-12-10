# shellcheck shell=bash
# Web-App auf GitHub Pages (2.2.0) – NUR AUF DEM PC, eingebunden von release.sh und release-dev.sh mit "source".
# Erwartet: PUSH_URL (SSH-Adresse des Repos) und fail(). Pusht per SSH, braucht keinen Token.
#
# Der Branch gh-pages enthält nur die Web-App: die echte unter / und die DEV-App unter dev/. Jede Veröffentlichung
# ersetzt genau ihren Teil, der andere bleibt unverändert. Der Branch besteht immer aus einem einzigen Commit (force push),
# damit das Repository nicht mit jedem Build um viele MB wächst; die Geschichte steht in main.
# Adresse und Pfade nie ändern (CLAUDE.md Regel 7): Die Daten auf den iPhones hängen daran.

PAGES_URL="https://andreaszachariae.github.io/fitness_tracker_app/"

# publish_pages <Build-Ordner> <"" für die echte App | "dev"> <Commit-Text>
publish_pages() {
  local src="$1" part="$2" message="$3" tmp site
  [ -f "$src/index.html" ] || fail "$src/index.html fehlt (Web-App nicht gebaut)."
  tmp="$(mktemp -d)"
  site="$tmp/site"
  if git ls-remote --exit-code "$PUSH_URL" refs/heads/gh-pages >/dev/null 2>&1; then
    git clone --quiet --depth 1 --branch gh-pages "$PUSH_URL" "$tmp/old" || fail "gh-pages ließ sich nicht holen."
    rm -rf "$tmp/old/.git"
    mv "$tmp/old" "$site"
  else
    mkdir -p "$site"
  fi
  if [ -z "$part" ]; then
    # Echte App: alles außer dev/ ersetzen.
    find "$site" -mindepth 1 -maxdepth 1 ! -name dev -exec rm -rf {} +
    cp -R "$src"/. "$site"/
  else
    rm -rf "${site:?}/$part"
    mkdir -p "$site/$part"
    cp -R "$src"/. "$site/$part"/
  fi
  # Ohne Jekyll liefert GitHub Pages die Dateien unverändert aus.
  touch "$site/.nojekyll"
  (
    cd "$site"
    git init --quiet
    git checkout --quiet -b gh-pages
    git add -A
    git commit --quiet -m "$message"
    git push --quiet --force "$PUSH_URL" HEAD:gh-pages
  ) || fail "Push nach gh-pages fehlgeschlagen."
  rm -rf "$tmp"
}
