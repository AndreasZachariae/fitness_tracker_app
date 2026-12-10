# body.fit()

## Quickstart
```bash
# Neue Features eintragen in ROADMAP.md unter
# Version 1.X.X Liste

docker compose up -d
docker compose exec dev bash
claude --resume

# Claude sagen: "Setze features aus Version 1.X.X um"

./scripts/phone-connect-usb.sh
./scripts/phone-connect-wifi.sh

./scripts/install-dev.sh
# Testliste fürs Handy in docs/PROGRESS.md durchgehen

# Außerhalb des containers, auf dem PC:
./scripts/release-dev.sh --quick   # DEV-App über GitHub ans Handy (quick ohne Testdurchläufe)
./scripts/release.sh               # echte Version veröffentlichen

./scripts/install-release.sh

docker compose down
```

Private Android-App fürs Krafttraining: Pläne, Sätze, Pausentimer, Statistik, Körpergewicht, Backup.
Alles bleibt auf dem Handy, ohne Konto und ohne Internet. Entwickelt wird mit Flutter in einem Docker-Container
zusammen mit Claude Code.

| | |
|---|---|
| **body.fit()** (blaues Icon) | die echte App fürs Studio, Paket `de.gymlog.app` |
| **body.dev()** (gelbes Icon) | Entwicklungsversion zum Ausprobieren, eigene Daten, Paket `de.gymlog.app.dev` |
| `docs/ROADMAP.md` | deine Ideen für neue Versionen |
| `CHANGELOG.md` | was sich in welcher Version geändert hat (wird zum Text der GitHub-Release) |
| `docs/SPEC.md` | Spezifikation der App (Stand 1.0) |
| `docs/PROGRESS.md` | Annahmen, Entscheidungen, Testlisten fürs Handy |
| `CLAUDE.md` | Regeln für Claude Code |

---

## Einmalige Einrichtung

**Voraussetzungen:** PC mit Intel/AMD-Prozessor und Docker (Linux: Docker Engine + Compose, Windows/macOS: Docker
Desktop; unter Windows das Projekt im WSL2-Dateisystem ablegen und alle Befehle im WSL-Terminal ausführen),
Android-Handy (Android 11+), Claude-Abo mit Claude Code.

```bash
# auf dem PC, im Projektordner
./scripts/host-setup.sh            # legt .secrets/ und (Linux) .env mit deiner User-ID an
docker compose up -d --build       # beim ersten Mal 10–30 min
docker compose exec dev bash       # in den Container; alle weiteren Befehle laufen dort in /workspace
```

### Signaturschlüssel – wichtig

```bash
./scripts/create-keystore.sh       # einmalig, im Container
```

Android aktualisiert eine App nur, wenn das Update mit **demselben Schlüssel** signiert ist. Ohne diesen Schlüssel
lässt sich body.fit() nur noch per Deinstallieren ersetzen, und **Deinstallieren löscht alle Trainingsdaten**.

- Den Ordner **`.secrets/` sofort an einem zweiten Ort sichern** (USB-Stick, Passwort-Manager). Er ist absichtlich
  nicht in git.
- Das Skript überschreibt einen vorhandenen Schlüssel nie. Keinen neuen erzeugen, sobald die App installiert ist.

### Handy vorbereiten

1. Einstellungen → Über das Telefon → 7× auf **Build-Nummer** tippen (schaltet die Entwickleroptionen frei).
2. Einstellungen → System → **Entwickleroptionen** → **USB-Debugging** (für Kabel) bzw. **Kabelloses Debugging**
   (für WLAN) einschalten.

### Nur für USB, nur Linux-PC

```bash
./scripts/host-setup-usb.sh        # auf dem PC (nicht im Container), fragt nach dem sudo-Passwort
```

Danach Kabel ab- und wieder anstecken und `docker compose up -d`. Unter Windows/macOS geht nur WLAN; dann in
`docker-compose.yml` die Zeile `/dev/bus/usb…` und den Block `device_cgroup_rules` auskommentieren.

---

## Weiterentwickeln (jedes Mal)

```bash
docker compose up -d               # auf dem PC: Container starten
docker compose exec dev bash       # in den Container
claude --resume                    # Claude Code mit dem letzten Gespräch fortsetzen (oder nur: claude)
```

### Handy verbinden – Option A: USB-Kabel (Linux)

```bash
./scripts/phone-connect-usb.sh
```

Handy entsperren und „USB-Debugging zulassen?“ bestätigen. Das Skript erklärt bei Problemen, was fehlt.

### Handy verbinden – Option B: WLAN

```bash
./scripts/phone-connect-wifi.sh
```

Handy und PC im selben WLAN, auf dem Handy „Kabelloses Debugging“ öffnen. Beim ersten Mal koppeln: „Gerät über
Kopplungscode koppeln“, IP:Port und Code eingeben. Danach IP:Port vom **Hauptbildschirm** „Kabelloses Debugging“
eingeben (ein anderer Port als beim Koppeln). Nach Neustart von Handy oder Container nur noch verbinden.

Kontrolle in beiden Fällen: `adb devices` zeigt das Gerät mit `device`.

### DEV-App aufs Handy

```bash
./scripts/install-dev.sh           # bauen, installieren, starten
flutter run                        # alternativ mit Live-Vorschau: r = neu laden, R = neu starten, q = beenden
```

In der DEV-App gibt es unter Einstellungen → „Entwicklung (nur body.dev())“ „Demo-Daten erzeugen“ und „Alle Daten löschen“.

### DEV-App über GitHub (ohne Kabel und WLAN-Debugging)

Ab 1.2.2 kommt die DEV-App auch über GitHub aufs Handy: als **eine einzige Vorab-Release „dev“**, die bei jedem Lauf
ersetzt wird (der Releases-Tab bleibt übersichtlich, „Latest“ bleibt die echte Version). Ihr Text enthält die
**Testliste fürs Handy** und die Änderungen. body.dev() findet sie beim nächsten Öffnen, meldet sie (blauer Punkt am
Zahnrad) und bietet „APK herunterladen“ an: Der Browser lädt die APK, du tippst sie an und installierst. Die Testliste
steht dort und unter Einstellungen → Über zum Aufklappen. Die App installiert absichtlich nichts selbst – das stuft
Play Protect als schädlich ein.

Voraussetzung: der [GitHub-Token](#einmalig-github-token) auf dem PC. **Jedes Mal, auf dem PC im Projektordner**
(alles committet, Container läuft):

```bash
./scripts/release-dev.sh           # Tests, DEV-APK bauen, main pushen, Vorab-Release "dev" ersetzen
./scripts/release-dev.sh --quick   # ohne Tests, für Kleinigkeiten
```

Die DEV-Version heißt `<pubspec-Version>-dev.<Anzahl Commits>`, z. B. `1.2.2-dev.31`. Ein neuer DEV-Build braucht also
einen neuen Commit; derselbe Stand wird nicht als Update angeboten. Gebaut wird im Container mit dessen Debug-Schlüssel
(wie `install-dev.sh`), daher passen Kabel-Installationen und Updates über GitHub zusammen. Der Schlüssel liegt im
Docker-Volume `android-home`: `docker compose down -v` erzeugt einen neuen, danach die DEV-App einmal deinstallieren
und neu installieren (nur Testdaten).

### Neue Funktionen: über `docs/ROADMAP.md`

1. Ideen unter einer Versionsnummer in `docs/ROADMAP.md` eintragen, Status `PLANNED`.
2. Claude Code beauftragen, zum Beispiel:
   ```
   Lies docs/ROADMAP.md. Setze jetzt Version 1.1.0 um.
   ```
3. Claude Code plant, setzt mit Tests um, erhöht die Version in `pubspec.yaml`, schreibt den Abschnitt in
   `CHANGELOG.md`, eine Testliste fürs Handy in `docs/PROGRESS.md`, setzt die Roadmap auf `FINISHED` und committet.
4. Testliste am Handy mit der DEV-App abarbeiten, dann auf dem PC veröffentlichen
   (siehe [Neue Version veröffentlichen](#neue-version-veröffentlichen-release)).

Ohne diesen Auftrag setzt Claude Code nichts aus der Roadmap um.

### Container stoppen

```bash
docker compose down                # auf dem PC; NICHT "down -v" (löscht Claude-Login, Gesprächsverlauf und Caches)
```

---

## Die echte App (body.fit())

### Aufs eigene Handy installieren oder aktualisieren

```bash
./scripts/install-release.sh       # Handy vorher verbinden (USB oder WLAN)
```

Updates behalten alle Daten. Dieses Skript führst du selbst aus, Claude Code darf es nicht.

### Veröffentlichen auf GitHub

Siehe [Neue Version veröffentlichen](#neue-version-veröffentlichen-release) weiter unten.

### APK-Datei ohne Release

```bash
./scripts/build-release-apk.sh     # erzeugt dist/body.fit()-<version>.apk, veröffentlicht nichts
```

Datei aufs Handy bringen, in der Dateien-App antippen und „Aus dieser Quelle zulassen“ erlauben. Warnt Play Protect
vor einem unbekannten Entwickler: „Trotzdem installieren“. Ein Update über eine neuere APK-Datei funktioniert genauso
und behält die Daten (gleicher Schlüssel).

### Daten schützen

- **body.fit() nie deinstallieren** und nie „Speicher löschen“; das löscht alle Trainings.
- In der App unter Einstellungen → Daten regelmäßig **„Backup erstellen“** und die Datei extern sichern. Die App erinnert
  dich daran. „Backup wiederherstellen“ spielt es wieder ein (auch auf einem neuen Handy).
- „CSV exportieren“ liefert ein ZIP mit Tabellen für Excel oder Python.
- `.secrets/` (Signaturschlüssel) separat sichern, siehe oben.

---

## Die Web-App fürs iPhone (ab 2.2.0)

Auf dem iPhone läuft body.fit() als Web-App von GitHub Pages, ohne App Store: derselbe Code, dieselbe Version wie die
APK. Was fehlt: Erinnerungen, Vibration (dafür ein Ton bei offener App), Pulsmesser, NFC, Widgets.

| | Adresse | veröffentlicht von |
|---|---|---|
| echte App | <https://andreaszachariae.github.io/fitness_tracker_app/> | `./scripts/release.sh` (am Ende, nach der GitHub-Release) |
| DEV-App | <https://andreaszachariae.github.io/fitness_tracker_app/dev/> | `./scripts/release-dev.sh` |

Beide liegen im Branch `gh-pages` (ein einziger Commit, wird jedes Mal ersetzt; die DEV-App unter `dev/` bleibt beim
Release stehen und umgekehrt).

**Einmalig nach dem ersten `release-dev.sh`:** GitHub → Repository → Settings → Pages → „Deploy from a branch“,
Branch `gh-pages`, Ordner `/ (root)` → Save. Nach 1–2 Minuten ist die Adresse erreichbar.

**Aufs iPhone:** Adresse in **Safari** öffnen → Teilen → „Zum Home-Bildschirm“ → vom neuen Symbol starten. Neue
Versionen lädt die Web-App selbst und bietet „Neu laden“ an (nie mitten im Training). Umzug von Android: dort
„Backup erstellen“, Datei aufs iPhone (AirDrop, iCloud, Mail), in der Web-App „Backup wiederherstellen“.

**Niemals:** das Repository umbenennen, den GitHub-Namen ändern oder Pages auf eine andere Adresse umstellen. Die
Daten auf den iPhones hängen an der Adresse; danach starten alle Web-Apps leer. Löscht jemand das Symbol vom
Home-Bildschirm, sind seine Daten weg – deshalb erinnert die Web-App alle 14 Tage an ein Backup.

**Geprüft wird im Container** mit Chromium ohne Fenster: `./scripts/test-web.sh` (Start, Speicher, offline, Update,
Backup → Wiederherstellen …, Bilder in `build/web-test/`). Safari selbst gibt es nur auf dem iPhone.

**Wenn etwas schiefgeht:**
- Scheitert am Ende von `release.sh` nur die Web-App: `./scripts/release-web.sh` (PC, auf dem Release-Commit).
- Die Web-App zeigt „Daten gerade nicht erreichbar“: „Neu laden“ tippen; es ist nichts gelöscht.
- Eine neue Web-Version ist kaputt: die vorige zurücklegen mit `git checkout vX.Y.Z && ./scripts/release-web.sh`,
  danach `git checkout main`. Das geht nur, wenn sich die Datenbank (Schema-Version unter „Über“) dazwischen nicht
  geändert hat – sonst öffnet die ältere Version die Daten nicht; dann lieber schnell ein Bugfix-Release.

## Einmalig: GitHub-Token

`release.sh` und `release-dev.sh` pushen mit deinem SSH-Schlüssel. Releases anlegen und die APK hochladen geht bei
GitHub aber nicht über git, sondern nur über die Web-Schnittstelle – dafür braucht es einen Token. Er bleibt auf dem PC
(außerhalb des Projektordners, der Container sieht ihn nie) und darf nur dieses eine Repository ändern.

1. GitHub → Settings → Developer settings → Personal access tokens → **Fine-grained tokens** → „Generate new token“.
2. Repository access: „Only select repositories“ → `fitness_tracker_app`. Permissions → Repository permissions →
   **Contents: Read and write** (sonst nichts). Ablaufdatum z. B. 1 Jahr.
3. Token auf dem PC speichern:
   ```bash
   mkdir -p ~/.config/gymlog
   (umask 077; read -rsp "Token: " T && printf '%s' "$T" > ~/.config/gymlog/github-token)
   ```

Läuft er ab, melden beide Skripte das gleich am Anfang; dann einen neuen anlegen und die Datei überschreiben.

## Neue Version veröffentlichen (Release)

Jede Version landet mit APK und Changelog unter
<https://github.com/AndreasZachariae/fitness_tracker_app/releases>. Zum Weitergeben an Freunde immer diesen Link
schicken, keine APK per Mail oder Teams: **<https://github.com/AndreasZachariae/fitness_tracker_app/releases/latest>**

Das Release startest **du auf dem PC** (nicht im Container): Gepusht wird mit deinem SSH-Schlüssel, die Release mit
Text und APK legt das Skript mit dem [GitHub-Token](#einmalig-github-token) an. Der Container testet, baut und signiert
nur und hat keinen Zugriff auf GitHub; Claude Code darf kein Release auslösen. Kontrolle des SSH-Zugangs:
`ssh -T git@github.com` („successfully authenticated“).

**Jedes Mal – Checkliste:**

1. Claude Code hat die Version umgesetzt: `pubspec.yaml` hat die neue Version, `CHANGELOG.md` einen Abschnitt
   `## [X.Y.Z] – unveröffentlicht`, alles ist committet.
2. Testliste in `docs/PROGRESS.md` mit der DEV-App am Handy (ab 2.2.0 auch mit der DEV-Web-App am iPhone)
   abgearbeitet.
3. In `docs/ROADMAP.md` steht die Version auf `STATUS: FINISHED` (selbst setzen und committen, falls nötig).
4. Auf dem PC im Projektordner:

```bash
cd ~/pfad/zu/fitness_tracker_app   # Projektordner auf dem PC
docker compose up -d               # Container muss laufen
./scripts/release-notes.sh notes X.Y.Z   # optional: Release-Text vorab ansehen
./scripts/release.sh               # prüfen, bauen, Vorschau, nach "ja" veröffentlichen
```

`release.sh` prüft alles (SSH-Zugang und Token, Branch `main`, alles committet, Stand von GitHub, neue Version und
Build-Nummer, Roadmap `FINISHED`, Changelog), lässt im Container Tests laufen, die APK `dist/body.fit()-X.Y.Z.apk` bauen
und signieren und vergleicht den Signaturschlüssel mit den bisherigen Releases. Dann zeigt es den Release-Text.
**Erst nach Eingabe von `ja`** trägt es Datum und Commits in `CHANGELOG.md` ein, committet, setzt den Tag `vX.Y.Z` und
pusht `main` und Tag per SSH. Jede andere Antwort bricht ab, ohne etwas zu ändern.

Zum Schluss legt es die GitHub-Release an: erst als Entwurf, dann lädt es die APK hoch und veröffentlicht sie als
„Latest“ – niemand sieht eine Release ohne APK. Nichts mehr im Browser. Nur wenn GitHub dabei streikt, öffnet es wie
früher die vorausgefüllte Release-Seite (APK in „Attach binaries“ ziehen, „Publish release“).

Gut zu wissen:
- Die APK enthält nur 64-Bit-ARM (~23 MB) und läuft auf praktisch jedem Handy ab Android 7.
- Freunde installieren wie in der Release beschrieben; mit [Obtainium](https://github.com/ImranR98/Obtainium) und der
  Repo-Adresse sehen sie neue Versionen automatisch.
- Danach die eigene body.fit()-App aktualisieren: ab 1.2.2 meldet die App das Update, „APK herunterladen“ und die Datei
  antippen; sonst `./scripts/install-release.sh` (im Container) oder die APK aus der Release – die Daten bleiben.
- Das Repository ist öffentlich: Code, Doku und Commit-Verlauf sind sichtbar, `.secrets/` nicht.

---

## Alle Skripte

| Skript | Wo | Wozu |
|---|---|---|
| `scripts/host-setup.sh` | PC | einmalig: `.secrets/` und `.env` anlegen |
| `scripts/host-setup-usb.sh` | PC (Linux) | einmalig: USB-Zugriff für den Container erlauben |
| `scripts/create-keystore.sh` | Container | einmalig: Signaturschlüssel erzeugen |
| `scripts/phone-connect-usb.sh` | Container | Handy per USB verbinden |
| `scripts/phone-connect-wifi.sh` | Container | Handy per WLAN koppeln/verbinden |
| `scripts/install-dev.sh` | Container | DEV-App bauen, installieren, starten |
| `scripts/release-dev.sh` | **PC** | DEV-App als Vorab-Release „dev“ auf GitHub (nur du, braucht den Token) |
| `scripts/build-dev-apk.sh` | Container | wird von `release-dev.sh` aufgerufen: DEV-APK nach `dist/body.dev().apk` |
| `scripts/dev-version.sh` | PC oder Container | DEV-Versionsname und Build-Nummer aus dem Commit-Stand |
| `scripts/install-release.sh` | Container | echte App installieren/aktualisieren |
| `scripts/build-release-apk.sh` | Container | echte App als APK-Datei nach `dist/` |
| `scripts/release.sh` | **PC** | Version als GitHub-Release veröffentlichen (nur du) |
| `scripts/release-build.sh` | Container | wird von `release.sh` aufgerufen: testen, bauen, signieren, prüfen |
| `scripts/release-notes.sh` | PC oder Container | Vorschau/Prüfung von Changelog und Release-Text |
| `scripts/lib/github.sh` | **PC** | gemeinsamer GitHub-Teil von `release.sh` und `release-dev.sh` (Token, Release, Upload) |
| `scripts/lib/pages.sh` | **PC** | gemeinsamer Teil für die Web-App: Build nach `gh-pages` (echte App unter `/`, DEV unter `dev/`) |
| `scripts/release-web.sh` | **PC** | Notweg: Web-App des Release-Stands nach `gh-pages:/`, falls das in `release.sh` scheiterte |
| `scripts/build-web.sh` | Container | Web-App fürs iPhone bauen (`--dev` für die DEV-App), wird von den Release-Skripten aufgerufen |
| `scripts/test-web.sh` | Container | Web-App in Chromium ohne Fenster prüfen (Bericht und Bilder in `build/web-test/`) |
| `scripts/check.sh` | Container | Formatierung, Analyse, alle Tests |
| `scripts/screenshot.sh` | Container | Screenshot vom Handy nach `build/screenshots/` |

## Probleme

| Problem | Lösung |
|---|---|
| `adb devices` zeigt nichts | USB: Kabel/Debugging prüfen, `./scripts/phone-connect-usb.sh` erneut. WLAN: gleiches Netz? Kabelloses Debugging noch an? `./scripts/phone-connect-wifi.sh` erneut. |
| Gerät steht auf `unauthorized` | Handy entsperren und Abfrage bestätigen. |
| USB und WLAN gleichzeitig verbunden | `install-dev.sh` braucht genau ein Gerät: `adb disconnect` trennt WLAN. |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | Die installierte App hat einen anderen Schlüssel. **Nicht deinstallieren**, erst in der App ein Backup erstellen und sichern; dann deinstallieren, neu installieren, Backup wiederherstellen. |
| Dateien gehören plötzlich „1001“ oder root (Linux) | `./scripts/host-setup.sh`, dann `docker compose build --no-cache && docker compose up -d`. |
| „Permission denied“ in Caches nach Änderung von `.env` | `docker compose down -v` (löscht Caches und Claude-Login, nicht `.secrets/`), dann neu bauen. |
| iPhone: Adresse zeigt „404“ | GitHub Pages noch nicht eingeschaltet (siehe [Web-App fürs iPhone](#die-web-app-fürs-iphone-ab-220)) oder 1–2 Minuten warten. |
| iPhone: Web-App startet leer | Wurde das Symbol gelöscht oder die Adresse geändert? Dann Backup wiederherstellen. Im privaten Safari-Tab speichert die App nichts (rote Warnung). |
| `release.sh`: „Kein SSH-Zugang zu GitHub“ | `ssh -T git@github.com` prüfen; SSH-Schlüssel bei GitHub unter Settings → SSH keys hinterlegen. |
| `release.sh`: „läuft auf dem PC, nicht im Container“ | Terminal auf dem PC öffnen, im Projektordner starten. |
| `release.sh`: „ANDEREN Schlüssel“ | `.secrets/` aus der Sicherung zurückholen; niemals mit einem neuen Schlüssel veröffentlichen. |
| `release.sh`: Push fehlgeschlagen | Das Skript nennt den Befehl zum Zurücksetzen. |
| „Kein GitHub-Token“ / „Token wird nicht akzeptiert“ | Token fehlt, ist abgelaufen oder hat nicht „Contents: Read and write“ für dieses Repository: neu anlegen ([Einmalig: GitHub-Token](#einmalig-github-token)). |
| Play Protect: „Schädliche App blockiert“ | Nicht deinstallieren lassen, wenn es die echte App ist (Daten!). Ursache war in 1.2.2 das Selbst-Installieren, das ist ausgebaut. Bei einer Warnung „unbekannter Entwickler“ über „Weitere Details“ → „Trotzdem installieren“. |
| DEV-Update: „App nicht installiert“ | Die DEV-App auf dem Handy hat einen anderen Debug-Schlüssel (Volume gelöscht): DEV-App deinstallieren, APK erneut installieren. Nur Testdaten. |
| `release.sh`: Release nur im Browser (Notweg) | GitHubs Schnittstelle hat nicht geantwortet; Commit und Tag sind schon auf GitHub. Release im geöffneten Fenster fertigstellen oder den Link aus der Ausgabe kopieren. |
| Skripte melden `\r`-Fehler (Windows) | Projekt im WSL-Dateisystem ablegen; `.gitattributes` erzwingt LF. |
