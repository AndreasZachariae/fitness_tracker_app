# GymLog – Anweisungen für Claude Code

GymLog ist eine private, rein lokale Android-App (Flutter) zum Tracken von Krafttraining im Studio:
Trainingspläne, Sätze mit Gewicht/Wiederholungen/Dauer, Session-Timer, Statistiken, Körpergewicht, Export.
Es gibt genau einen Nutzer. Die App läuft offline, ohne Konto und ohne Server.
Seit 2.0.0 heißt die App für Nutzer **body.fit()** (DEV: body.dev()); Paket, Datenbank, Dateinamen und der Ordner
`Download/GymLog` behalten den Namen gymlog, damit keine Daten verloren gehen.

- **Verbindliche Spezifikation:** `docs/SPEC.md` – lies sie vollständig, bevor du anfängst.
- **Version 2.0 (Roboter-Tab, neuer Name body.fit()):** `docs/ROBOTER.md` – verbindlich für 2.0, Umsetzung in Etappen.
- **Fortschritt, Annahmen, Testlisten:** `docs/PROGRESS.md` – halte sie aktuell.
- **Anleitung für den Menschen:** `README.md` (nicht für dich gedacht, nicht überschreiben).

## Umgebung

Du läufst in einem Docker-Dev-Container (Debian, User `flutter`, Projekt unter `/workspace`).
Installiert: Flutter 3.47.9 (stable) unter `/home/flutter/sdks/flutter`, Android SDK (Platform 36, Build-Tools 36, NDK) unter
`$ANDROID_HOME`, JDK 17, `adb`, `sqlite3`, Chromium ohne Fenster für die Browser-Tests der Web-App (`$CHROME_EXECUTABLE`). Es gibt **keinen Emulator**. Ein echtes Handy ist eventuell per WLAN-adb verbunden
(`adb devices`). Internetzugang für pub.dev, Maven und GitHub ist vorhanden.

Halte dich an die Projektvorlage, die `flutter create` mit dieser Flutter-Version erzeugt. Nimm Framework- und Paket-APIs nicht
aus dem Gedächtnis an: Bei Unsicherheit im lokalen SDK (`/home/flutter/sdks/flutter`) oder im Pub-Cache (`$PUB_CACHE`) nachsehen.

## Befehle

| Zweck | Befehl |
|---|---|
| Format + Analyse + Tests (muss grün sein) | `./scripts/check.sh` |
| Code-Generierung (drift) | `dart run build_runner build --delete-conflicting-outputs` |
| Debug-APK bauen | `flutter build apk --debug` |
| DEV-APK wie für GitHub bauen (Debug-Schlüssel, nur lokal) | `./scripts/build-dev-apk.sh [--quick]` → `dist/gymlog-dev.apk` |
| DEV-App aufs Handy + starten | `./scripts/install-dev.sh` |
| Screenshot vom Handy | `./scripts/screenshot.sh <name>` → gibt Pfad zur PNG aus, die du dir ansehen kannst |
| Vorschau Release-Text (nur lesen) | `./scripts/release-notes.sh notes <version>`, Prüfung: `./scripts/release-notes.sh check <version>` |
| Feedback der Nutzer abholen (1.8.0) | `./scripts/feedback-pull.sh` → `docs/feedback/inbox.csv` (nicht im Repo) |
| Web-App fürs iPhone bauen (2.2.0, nur bauen) | `./scripts/build-web.sh [--dev]` → `dist/web/` bzw. `dist/web-dev/` |
| Web-App in Chromium prüfen (baut beide, dann Start, Speicher, offline, Update …) | `./scripts/test-web.sh [--no-build]` → Bericht und Bilder in `build/web-test/` |
| Datenbank-Dateien der Web-App nach Upgrade von drift/sqlite3 | `./tool/web/update-db-assets.sh` (`check.sh` meldet es) |

`flutter run` ist interaktiv und blockiert – das startet nur der Mensch.

## Arbeitsweise

1. Arbeite die Meilensteine aus `docs/SPEC.md` §11 **der Reihe nach** ab. Ziehe nichts aus späteren Meilensteinen vor.
2. Vor jedem Meilenstein: kurzer Plan als Unterpunkte in `docs/PROGRESS.md`.
3. Nach jedem Meilenstein:
   - `./scripts/check.sh` grün, `flutter build apk --debug` erfolgreich, ab 2.2.0 auch `./scripts/test-web.sh` grün
     (die Bilder in `build/web-test/` ansehen),
   - wenn ein Gerät verbunden ist: `./scripts/install-dev.sh`, Screenshots der neuen Screens prüfen,
   - `docs/PROGRESS.md` aktualisieren (Häkchen, Annahmen, neue Abhängigkeiten, **manuelle Testliste fürs Handy**),
   - Commit (Conventional Commits, Englisch),
   - **Stopp:** dem Menschen berichten, was fertig ist und was er am Handy testen soll. Auf „weiter“ warten.
4. **Ab Version 1.0 (Roadmap):** Neue Funktionen stehen in `docs/ROADMAP.md` unter Versionsnummern. Eine Version nur
   umsetzen, wenn der Mensch es ausdrücklich sagt („Setze jetzt Version X um“). Ablauf wie bei einem Meilenstein (Plan,
   Tests, Testliste in `docs/PROGRESS.md`, Commit, Stopp), zusätzlich:
   - `version` in `pubspec.yaml` auf `X.Y.Z+N` setzen (Build-Nummer N immer + 1),
   - in `CHANGELOG.md` oben einen Abschnitt `## [X.Y.Z] – unveröffentlicht` auf Deutsch für Nutzer schreiben
     (Neu / Geändert / Behoben, ein Eintrag pro Zeile ohne Zeilenumbruch), `./scripts/release-notes.sh check X.Y.Z` grün,
   - Status der Version in `docs/ROADMAP.md` auf `FINISHED` setzen.
   Veröffentlichen (`scripts/release.sh`, auf dem PC) macht nur der Mensch.
5. Unklarheiten in der Spezifikation: Triff die Annahme, die Daten sicherer und die Bedienung einfacher macht, und dokumentiere
   sie unter „Annahmen“ in `docs/PROGRESS.md`. Nur bei grundlegenden Zielkonflikten nachfragen.
6. **Feedback der Nutzer (ab 1.8.0)** auf „Werte das Feedback aus“: `./scripts/feedback-pull.sh` ausführen, nur die neuen
   Zeilen aus `docs/feedback/inbox.csv` lesen (seit dem Zeitstempel in `docs/feedback/last-processed.txt`), Doppeltes
   zusammenfassen, Tests/Spam verwerfen. In `docs/feedback/FEEDBACK.md` je Punkt: Nummer, Datum, Art, Kurzfassung in
   eigenen Worten ohne persönliche Angaben, Version, Einschätzung (machbar / teilweise / nicht – mit Grund, z. B. harte
   Regeln) und zwei bis drei Optionen (Umfang, betroffene Bereiche, Migration/Berechtigungen, Aufwand S/M/L, Risiken),
   darunter „[ ] A  [ ] B  [ ] C  [ ] nicht umsetzen“. Erst nach der Entscheidung des Menschen eine neue Version in
   `docs/ROADMAP.md` anlegen (STATUS: PLANNED) und `last-processed.txt` fortschreiben. `docs/feedback/` und
   `.local/` nie committen (öffentliches Repo; Nutzertexte und die halb geheime Adresse der Antworttabelle).

## Harte Regeln (Datensicherheit – keine Ausnahmen)

Auf dem Handy liegen echte Trainingsdaten in der Release-App `de.gymlog.app`. Deinstallation oder Signaturwechsel löscht sie.

1. **Niemals** `applicationId`/`namespace` (`de.gymlog.app`), den Debug-Suffix `.dev`, die Signatur-Konfiguration oder den
   Keystore ändern, neu erzeugen oder entfernen.
2. **Niemals** `adb uninstall`, `adb shell pm …`, `adb install …`, `flutter install`, `scripts/install-release.sh`,
   `scripts/build-release-apk.sh`, `scripts/release-build.sh`, `scripts/release.sh`, `scripts/release-dev.sh`,
   `scripts/release-web.sh` oder
   `flutter build apk --release` ausführen (Release-Builds nutzen `.secrets/`; `release-dev.sh` veröffentlicht die
   DEV-App auf GitHub) und `scripts/lib/github.sh` nicht einbinden. `~/.config/gymlog/` (GitHub-Token, nur auf dem PC)
   nie lesen. Kein `git push`, kein `git tag`, keine `gh`-Befehle, keine Aufrufe der GitHub-API. Releases startet nur
   der Mensch auf seinem PC; im Container gibt es absichtlich keinen GitHub-Zugang.
   Interaktion mit dem Handy ausschließlich über `scripts/install-dev.sh` und `scripts/screenshot.sh` (nur Paket `de.gymlog.app.dev`).
   Die Web-App (2.2.0) veröffentlichen ebenfalls nur `scripts/release.sh` bzw. `scripts/release-dev.sh` auf dem PC
   (Notweg: `scripts/release-web.sh`): Sie
   legen den Build in den Branch `gh-pages` (Release unter `/`, DEV unter `/dev/`; freigegeben am 10.12.2026). Claude
   baut sie im Container nur (`scripts/build-web.sh`).
3. `.secrets/` weder lesen noch schreiben.
4. Datenbankschema nur per Migration ändern: `schemaVersion` + 1, Schema-Dump (`drift_dev schema dump`), Migrationstest.
   Keine destruktiven Migrationen, kein Drop/Recreate von Tabellen mit Nutzerdaten.
5. Jeder erfasste Satz wird **sofort** in der Datenbank gespeichert, nie erst beim Beenden der Session.
6. Keine Analytics, keine Crash-Reporter, keine Laufzeit-Downloads (Schriften als Assets bündeln). Erlaubte Permissions
   (jeweils vom Menschen freigegeben): `VIBRATE`; `USE_EXACT_ALARM` und `SCHEDULE_EXACT_ALARM` mit `maxSdkVersion="32"`
   (Pausen-Vibration, 1.0.1); `POST_NOTIFICATIONS` und `RECEIVE_BOOT_COMPLETED` (Erinnerungen, 1.2.0); `INTERNET`
   **ausschließlich** für die Update-Abfrage der GitHub-Releases (1.2.0, abschaltbar) und den angetippten APK-Download von
   GitHub (Release-Datei bzw. Asset der GitHub-API) über Androids Download-Manager (1.6.1) sowie das Absenden des
   Feedbacks an das öffentliche GymLog-Google-Formular (`docs.google.com`, nur nach Tippen auf „Senden“, 1.8.0); `BLUETOOTH_SCAN` mit
   `usesPermissionFlags="neverForLocation"` und `BLUETOOTH_CONNECT` (Pulsmesser, 1.5.0, nur Android 12+, keine
   Standort-Rechte; die Alt-Rechte `BLUETOOTH`/`BLUETOOTH_ADMIN` des Plugins werden per `tools:node="remove"` entfernt); `NFC`
   (Roboter-Austausch per Kartenemulation und Lesemodus, nur solange der Austausch-Bildschirm offen ist, 2.0.0) sowie der
   QR-Scanner der Google-Play-Dienste ohne Kamera-Recht (die Play-Dienste laden sein Modul selbst nach, 2.0.0; beides
   freigegeben am 05.12.2026). Kein anderer
   Netzzugriff, keine weiteren Permissions. Insbesondere **kein** `REQUEST_INSTALL_PACKAGES`, kein Speicher-Recht und kein Installieren von
   APKs durch die App: Play Protect hat die DEV-App damit als schädlich blockiert (1.2.2). Updates lädt Androids Download-Manager nach
   `Download/GymLog` (1.6.1, auf Wunsch des Menschen; vorher der Browser); installieren muss der Nutzer selbst durch Antippen der Datei.
   **Web-App (2.2.0, freigegeben am 10.12.2026):** wird von GitHub Pages geladen
   (`https://andreaszachariae.github.io/fitness_tracker_app/`, DEV unter `…/dev/`); alle Dateien liegen dort selbst gehostet
   (CanvasKit, `sqlite3.wasm`, Drift-Worker, Schriften), kein CDN, keine nachgeladenen Ersatzschriften. Sonst kein Netz außer
   dem Absenden des Feedbacks an das Google-Formular. Keine Browser-Berechtigungen (Kamera, Standort, Push …).
7. **Web-App: Adresse und Datenbanknamen nie ändern** (2.2.0, freigegeben am 10.12.2026). Die Daten auf dem iPhone hängen an der
   Origin und dem Pfad: Repo-Name `fitness_tracker_app`, GitHub-Nutzer, Pfade `/` und `/dev/` sowie die Datenbanknamen `gymlog`
   (Release) und `gymlog_dev` (DEV) bleiben. Der Speicher der Web-App wird nie gelöscht oder ersetzt; ein Wechsel der Speicherart
   (IndexedDB ↔ OPFS) nur mit Übernahme der vorhandenen Datenbank.

## Konventionen

- Code, Bezeichner, Kommentare und Commit-Messages auf Englisch. **UI-Texte auf Deutsch**, zentral in
  `lib/core/l10n/strings_de.dart`. Zahlen/Datum über `intl` mit Locale `de_DE` (Anzeige „62,5 kg“), Eingaben akzeptieren Komma und Punkt.
- Architektur und Ordnerstruktur wie in `docs/SPEC.md` §4. Domain-Logik (Formeln, Vorbefüllung, Rekorde, Kraftindex, CSV/JSON)
  als reines Dart ohne Flutter-Imports, vollständig unit-getestet.
- UI greift nie direkt auf die Datenbank zu, sondern über Repositories/Provider (Riverpod, ohne Codegen).
- Zeit nur über den injizierbaren Clock-Provider, damit Tests deterministisch sind. Zeitpunkte in UTC speichern, lokal anzeigen.
- Pakete: jeweils aktuelle stabile Version per `flutter pub add`. Vor Aufnahme pub.dev prüfen (Wartung, Android-Support).
  Neue Abhängigkeiten außerhalb von `docs/SPEC.md` §2 in `docs/PROGRESS.md` begründen.
- `flutter analyze` mit 0 Hinweisen; keine `print`-Aufrufe im App-Code.
- Generierte Dateien (`*.g.dart`) werden eingecheckt.
