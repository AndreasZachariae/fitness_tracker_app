#!/usr/bin/env bash
# Findet den Browser für die Browser-Tests der Web-App (2.2.0) und gibt die nötigen exports aus:
#   eval "$(./tool/web/chrome.sh)"
# Reihenfolge: $CHROME_EXECUTABLE, Chromium aus dem Container-Image (docker/Dockerfile), sonst ein von Hand
# entpacktes Chrome for Testing unter ~/.local/share/chrome-dl (Übergangslösung bis zum Neubau des Containers).
set -euo pipefail

if [ -n "${CHROME_EXECUTABLE:-}" ] && [ -x "$CHROME_EXECUTABLE" ]; then
  echo "export CHROME_EXECUTABLE='$CHROME_EXECUTABLE'"
  exit 0
fi
for c in /usr/bin/chromium /usr/bin/chromium-browser /usr/bin/google-chrome; do
  if [ -x "$c" ]; then
    echo "export CHROME_EXECUTABLE='$c'"
    exit 0
  fi
done
LOCAL="$HOME/.local/share/chrome-dl/chrome-headless-shell-linux64/chrome-headless-shell"
LIBS="$HOME/.local/share/apt-user/root/usr/lib/x86_64-linux-gnu"
if [ -x "$LOCAL" ]; then
  echo "export CHROME_EXECUTABLE='$LOCAL'"
  [ -d "$LIBS" ] && echo "export LD_LIBRARY_PATH='$LIBS'"
  exit 0
fi
echo "Kein Chrome/Chromium gefunden. Container neu bauen: docker compose up -d --build" >&2
exit 1
