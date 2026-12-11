# Fortschritt

Wird von Claude Code gepflegt. Vor jedem Meilenstein den Plan als Unterpunkte eintragen, danach abhaken.

## Meilensteine

- [x] M0 Grundgerüst (0.1.0+1)
  - [x] `flutter create --project-name gymlog --org de.gymlog --platforms android .`, vorhandene Dateien unverändert lassen, `.gitignore` ergänzen
  - [x] Android: `namespace`/`applicationId` `de.gymlog.app`, Debug-Suffix `.dev`, App-Namen per `resValue`, Release-Signatur aus `../.secrets/key.properties` mit Abbruch ohne Datei
  - [x] Manifest: nur `VIBRATE`, Hochformat, `allowBackup` Standard; `INTERNET` nur in debug/profile-Manifest (Flutter-Tooling)
  - [x] Lints (`flutter_lints` + strengere Regeln, `avoid_print`), Pakete aus §2
  - [x] Ordnerstruktur §4, `strings_de.dart`, Clock-Provider, Formatierung de_DE (Grundlage)
  - [x] Theme hell/dunkel von Hand (§9), Barlow + Barlow Semi Condensed als Assets inkl. OFL-Lizenz
  - [x] Shell mit vier Tabs (`StatefulShellRoute`), Zahnrad → Einstellungen-Route über der Shell
  - [x] Tests (Clock, Formatierung, Kontraste, Widget-Test Navigation), `check.sh` grün, Debug-APK
- [x] M1 Datenbank (0.2.0+2)
  - [x] Domain-Modelle (reines Dart): Enums mit Spec-Codes (`weight_reps`, `full_body` …), `LocalDate`, Modelle aller Tabellen, Satz-Validierung
  - [x] drift-Tabellen §5 mit `@UseRowClass` auf die Domain-Modelle, FKs (cascade/restrict/set null), CHECKs, Unique-Keys, Indizes,
        Teil-Index „höchstens eine aktive Session“, DateTime als UTC-ISO-Text, `foreign_keys`, WAL + `synchronous=FULL`
  - [x] Settings-Zeile `id = 1` bei Erstellung + Absicherung beim Öffnen
  - [x] DAOs + Repositories (Exercise, Plan, Session, BodyWeight, Settings) mit Streams, Clock, eigene Exceptions
  - [x] Schema-Dump-Setup (`build.yaml`, `drift_schemas/`, `make-migrations`, Schema-Test für v1)
  - [x] Repository-/Schema-Tests: eine aktive Session, Archivieren statt Löschen, Kaskaden, Restrict, Set-null, CHECKs
  - [x] Demo-Daten-Generator (rein, deterministisch) + `replaceAll`/`wipeAll` in einer Transaktion
  - [x] Einstellungen (nur Dev-Build): „Demo-Daten erzeugen“, „Alle Daten löschen“ mit Bestätigung; Theme folgt `themeMode`
- [x] M2 Übungen und Pläne (0.3.0+3)
  - [x] Repository-Ergänzungen: letzte Leistung je Übung („Zuletzt: …“), zuletzt verwendete Übungen, Anzahl Übungen je Plan,
        Plan-Eintrag wiederherstellen (Rückgängig), Typwechsel bei Übungen mit Historie sperren
  - [x] Formatierung: Ziel („3 × 10“, „3 × 45 s“, „3 Sätze“), Satz-Zusammenfassung („60 kg × 10, 10, 8“), Kategorie-/Typ-Namen
  - [x] Geteilte Widgets: Stepper, Namensdialog, gestrichelter „+ Übung hinzufügen“-Button, Fehlermeldungen auf Deutsch
  - [x] Einstellungen → Übungen: Suche, Kategorie-Filter, anlegen, bearbeiten, archivieren/löschen, Archiv mit „Wiederherstellen“
  - [x] Einstellungen → Pläne: Reorder, anlegen, umbenennen, duplizieren, löschen
  - [x] Training-Tab §6.1: Plan-Chips (+ Plan, Long-Press-Menü, Auswahl gemerkt), Liste mit Reorder/Wischen+Rückgängig/
        „Im Plan bearbeiten“, Übung-hinzufügen-Sheet (Suche, Zuletzt verwendet, nach Kategorie, Neue Übung), Modus „Frei“,
        „Training starten“
  - [x] Bis M3: schlichte Platzhalter-Ansicht für die laufende Session (nur Übersicht + „Beenden“ → verwerfen)
  - [x] Widget- und Repository-Tests
- [x] M3 Session-Kern (0.4.0+4)
  - [x] Domain (rein, Tabellentests): Vorbefüllung §7.1, Reorder-Regeln (erledigte fest), nächste offene Übung, vergessene
        Session (12 h, Ende = letzter Satz + 5 min), Volumen §7.6, bester Satz, „Plan geändert?“
  - [x] SessionRepository: Satz speichern mit Statuswechsel (+ `autoActivateNext`) und Rückgängig, aktivieren, überspringen,
        Übung beenden, wieder öffnen, +1 Satz, Satz ändern/löschen, Übung zur Session, Reorder, Beenden nach §6.3, Notiz,
        Vergleich mit letzter Session desselben Plans
  - [x] PlanRepository: Reihenfolge/neue Übungen aus Session übernehmen, Session als Plan speichern
  - [x] Session-Ansicht §6.2: AppBar mit Timer + „Beenden“, Kacheln offen/aktiv/erledigt/übersprungen, große Stepper je Typ,
        Zahlentastatur per Tap, Stoppuhr, „Letztes Mal (…)“, Satzliste mit Ändern/Löschen, Snackbar „Satz gespeichert“ +
        Rückgängig, Haptik, nächste offene Kachel markiert, Reorder nur offen/aktiv, „+ Übung hinzufügen“
  - [x] Beenden §6.3 (Dialoge) + Zusammenfassung (Dauer, Übungen, Sätze, Volumen, ±% zum letzten Mal, Plan übernehmen /
        als Plan speichern, Notiz, „Fertig“)
  - [x] Leiste „Training läuft – 42:13“ + Punkt am Training-Icon auf anderen Tabs; Wiederaufnahme; Dialog vergessene Session
  - [x] Widget-Tests: Session-Ablauf, Reorder-Regeln, Rückgängig, Beenden-Dialoge, vergessene Session
- [x] M4 Komfort im Studio (0.5.0+5)
  - [x] Domain: e1RM (§7.3), Rekordarten + Rekord-Erkennung chronologisch inkl. „erste Session“ (§7.7), Steigerungsvorschlag
        (§7.2), Pausendauer/-zustand (§6.2.1)
  - [x] Geräte-Dienste injizierbar (Vibration, Haptik, Display an) mit Fakes für Tests
  - [x] Repository: Rekorde beim Speichern, Rekord-Sätze einer Session als Stream, neue Rekorde für die Zusammenfassung
  - [x] Pausentimer-Leiste über der Tableiste (−15 s/+15 s/Überspringen, Fortschritt, Vibration, „Pause vorbei“ 10 s)
  - [x] Display bleibt an während der Session (`keepScreenOn`)
  - [x] Vorschlags-Chip in Satz 1, Rekord: rotes Aufleuchten + Label + mittlere Haptik, Rekorde in der Zusammenfassung
  - [x] Übungsnotiz in der aktiven Kachel (Tap → bearbeiten)
  - [x] Tests (Tabellen für Domain, Repository, Widgets)
- [x] M5 Verlauf (0.6.0+6)
  - [x] Repository: Verlaufsliste als Stream (Dauer, Sätze, Volumen, Rekord-Markierung), Session beobachten, Zeiten ändern
        (validiert), Übung aus Session entfernen
  - [x] Domain: Prüfung Start/Ende, Monatsgruppen
  - [x] Verlauf-Tab: nach Monat gruppiert, Einträge „Di, 3.11.“, Plan/Freies Training, Dauer, Sätze, Volumen, Rekord
  - [x] Detail: Datum, Start–Ende ändern, Notiz, Sätze je Übung (ändern/löschen, Rekord-Label), Übung entfernen, Session
        löschen mit Bestätigung (Datum + Planname)
  - [x] Tests
- [x] M6 Körper (0.7.0+7)
  - [x] Domain: Zeiträume 4 W/3 M/1 J/Alles, gleitender 7-Tage-Durchschnitt (§7.8), Kennzahlen (aktuell Ø 7 Tage,
        Veränderung 30 Tage, Min/Max im Zeitraum)
  - [x] Eingabekarte: kg (eine Nachkommastelle, letzter Wert vorbefüllt), Datum-Chip „Heute“ (keine Zukunft), Speichern,
        Überschreiben-Rückfrage
  - [x] Diagramm (Messpunkte + Ø-7-Linie) mit Zeitraum-Auswahl, Kennzahlen
  - [x] Liste neueste zuerst, Wischen → löschen mit „Rückgängig“, Tippen → bearbeiten
  - [x] Tests
- [x] M7 Statistik (0.8.0+8)
  - [x] Domain `calendar.dart`: ISO-Wochen (Jahreswechsel), Wochenanfang
  - [x] Domain `statistics.dart`: effektive Last (§7.3), Leistungswert P (§7.4), Kraftindex mit Fortschreiben ≤ 8 Wochen
        (§7.5), Wochenvolumen (§7.6), Metriken je Übungstyp, Rekordpunkte, Heatmap 26 Wochen, Ø Trainings/Woche, Serie,
        Trainingsdauer, Sätze pro Kategorie, Rekord-Übersicht – alles Tabellentests
  - [x] Repository: alle beendeten Trainings + Körpergewicht als ein Stream
  - [x] Statistik-Tab: Zeitraum, Tabs Übung (Auswahl mit Suche, Metrik-Chips, Liniendiagramm mit Tooltip und Rekordpunkten,
        Kennzahlen, letzte 10 Trainings) · Gesamt (Kraftindex + 100-%-Linie, Körpergewicht einblendbar, Wochenvolumen,
        Kalender-Heatmap mit Ø/Woche und Serie, Dauer, Sätze pro Kategorie) · Rekorde (Tippen → Übung)
  - [x] Leerzustände je Diagramm; Performance-Messung mit 1 Jahr Demo-Daten (`compute`, falls > ~50 ms)
- [x] M8 Daten und Einstellungen (0.9.0+9)
  - [x] Domain `serialization/`: CSV nach RFC 4180 (4 Dateien, Spalten §8.1), JSON-Backup (§8.2) mit Validierung
        (Format, Version, Pflichtfelder, Typen, referentielle Integrität) und Vorschau
  - [x] Export/Import-Dienst: ZIP, Backup, Sicherheitskopie vor Import (letzte 3), Import in einer Transaktion, gesperrt
        während einer Session; Teilen/„Speichern unter …“/Datei wählen hinter injizierbarer Schnittstelle
  - [x] Pflicht-Test Export → Import → identischer Datenbankinhalt
  - [x] Einstellungen §6.7: Training, Darstellung, Daten (CSV, Backup erstellen/wiederherstellen, letztes Backup,
        Erinnerung), Über (Version, Build, Schemaversion)
  - [x] Backup-Hinweis in der Zusammenfassung (§6.3)
  - [x] Tests
- [x] M9 Verbesserungen aus `docs/ROADMAP.md` (Version 0.10.0) (0.10.0+10, zusätzlicher Meilenstein auf Wunsch, vor 1.0)
  - [x] Info-Symbole in der Statistik (Metriken, Kraftindex, Wochenvolumen, Kalender, Rekorde) und am Schalter
        „Im Kraftindex“ im Übungsformular (Erklärung inkl. rückwirkender Neuberechnung)
  - [x] Plan-Chips ohne Haken, farbig hervorgehoben, sofortige Auswahl ohne Ruckeln
  - [x] Statistik „Veränderung“: Prozentwert immer in eigener Zeile
  - [x] Schema 2 (Migration 1 → 2, additiv): `plan_groups` (Superset/Rotation mit Pause, Wechselrhythmus,
        aktueller Übung, Zähler), `plan_exercises.group_id`, `session_supersets`, `session_exercises.superset_id`;
        Backup-Format 2 (liest weiterhin Format 1)
  - [x] Domain: Blöcke (einzeln/Gruppe), Superset-Ablauf abwechselnd mit Pause nach jeder Runde, Rotation
        (Weiterrücken nur, wenn die aktive Übung trainiert wurde), Plan übernehmen/als Plan speichern mit Gruppen
  - [x] Training-Tab: „Superset erstellen“ (orange) und „Rotation erstellen“ (grün, nur Pläne) unter „+ Übung
        hinzufügen“; Gruppen als Rahmen, als Ganzes verschiebbar, innen umsortierbar; Menü (Pause, Wechsel, Übung
        hinzufügen, auflösen)
  - [x] Laufende Session: Supersets anzeigen, befolgen und neu bilden; Pausentimer erst nach der Runde
  - [x] Demo-Daten mit Superset und Rotation, Tests (Domain, Migration, Repository, Widgets), Testliste
  - [x] Zusätzlich: Test, dass jedes Zeichen der UI-Texte in den gebündelten Schriften existiert („→“ fehlte)
- [x] M10 Feinschliff, Version 1.0.0 (SPEC §11 „M9“; nach dem eingeschobenen M9 jetzt M10) (1.0.0+11)
  - [x] Leerzustände aller Screens geprüft; neu: leere Session und Verlaufsdetail ohne Übungen (Test mit leerer Datenbank)
  - [x] Hell/Dunkel: Startbild und Statusleiste passend zum Theme (kein weißer Blitz, dunkle Symbole im hellen Modus),
        Android-12-Splash mit farbigem Icon-Kreis
  - [x] Schriftskalierung: alle Screens mit Demo-Daten bei 1,3/1,5/2,0 ohne Überlauf (automatischer Test mit den echten
        Schriften); behoben: Snackbar, Verlaufsdetail „übersprungen“, Sätze pro Kategorie, Statistik-Tabs
  - [x] Launcher-Icons: Hantel, adaptiv + themed (Android 13) + Legacy; Release blau/weiß, DEV gelb mit „DEV“
        (debug/profile-Ressourcen), Generator `tool/icons/generate_launcher_icons_test.dart`
  - [x] Performance-Check mit 1 Jahr Demo-Daten (`test/data/performance_test.dart`, Messwerte unter „Annahmen“)
  - [x] Gesamt-Testliste fürs Handy, Version 1.0.0+11
  - [x] Nachtrag aus `docs/ROADMAP.md` (1.0.0+12): mitgelieferte Übungsbibliothek mit 94 Übungen (Geräte, Kabel,
        Lang-/Kurzhantel, Eigengewicht, Zeitübungen, Ausdauergeräte) in allen acht Kategorien; neue Datenbank startet
        damit, Einstellungen → Übungen → „Standardübungen hinzufügen“ ergänzt fehlende; Tests
  - [x] Gesamt-Testliste am Handy abgearbeitet (Mensch, 2026-11-06); Anmerkungen → Version 1.0.1
- [x] 1.0.1 Bugfixes nach dem Handytest (`docs/ROADMAP.md`, 1.0.1+13), erste veröffentlichte Version
  - [x] Snackbars: keine Bestätigungen mehr; nur Fehler, Hinweise und Löschen mit „Rückgängig“ (Körpergewicht, Training
        im Verlauf – neu mit Wiederherstellung –, Übung aus Plan/freier Liste); verschwinden nach 5 s von selbst
  - [x] „+ Plan“: Trainingsseite schrumpft nicht mehr hinter der Tastatur (gelb-schwarzer Überlaufstreifen)
  - [x] Supersets/Rotationen beim Ziehen am Griff auf eine Zeile verkleinert → landen zuverlässig zwischen zwei Übungen
        (Plan, freie Liste und Session)
  - [x] Superset-Texte kürzer („Pause wie bei letzter Übung“, Menü „Pause einstellen“), Pausendialog mit fester Größe;
        Rotationsdialog kompakt („[−] 2 [+] Trainings“), Menü „Wechsel einstellen“
  - [x] Pausen-Vibration im Hintergrund/bei gesperrtem Display über exakten Android-Alarm (neue Permissions, vom Menschen
        freigegeben); nach „Beenden“/„Verwerfen“ endet die Pause
  - [x] Backup-Hinweis aus der Zusammenfassung in Einstellungen → Daten verschoben; Erinnerung standardmäßig 30 Tage
  - [x] Statistik: Serie als eigene Karte direkt nach dem Kraftindex (mit längster Serie „nicht aktiv“), Körpergewicht
        ohne Schalter
  - [x] CHANGELOG 1.0.1 (enthält die nie veröffentlichte 1.0.0), Tests, Testliste
- [x] 1.1.0 Gewichtseinstellungen (`docs/ROADMAP.md`, 1.1.0+14)
  - [x] Schema 3 (Migration 2 → 3, additiv): `exercises.step_mode`, `increment_lbs`, `level_kg`;
        `app_settings.default_step`, `default_step_unit`; Datenschritt für Standardübungen an Geräten/Kabeln
  - [x] Domain `weight_steps.dart`: kg-Schritte, lbs-Scheiben (kg gerundet), Stufen mit/ohne kg pro Stufe
  - [x] Einstellungen → Training: Standard-Steigerung mit kg/lbs; Übungsformular: Standard / Eigene (kg/lbs) / Stufen
  - [x] Training: Stepper, Direkteingabe (Stufe), Vorschlag; Anzeige „Stufe 10 (45 kg)“ in Session, Verlauf, Statistik,
        Rekorden; Stufen ohne kg nicht im Volumen
  - [x] Umrechnen beim Wechsel zwischen „Stufen ohne kg“ und kg (mit Rückfrage), Backup-Format 3, CSV-Spalten
  - [x] Tests (Domain, Migration mit Daten, Repository, Widgets), CHANGELOG, Testliste
- [x] 1.2.0 Benachrichtigungen (`docs/ROADMAP.md`, 1.2.0+15)
  - [x] Schema 4 (additiv): `plans.active`, Tabelle `plan_schedules` (Wochentag + Uhrzeit), Einstellungen für
        Benachrichtigungen, Buchungslink, Update-Prüfung
  - [x] Pläne: Trainingstage mit Uhrzeit beim Anlegen und Bearbeiten, „aktiv“; inaktive Pläne ausgegraut
  - [x] Erinnerungen (flutter_local_notifications, offline): Abend vorher mit „Slot buchen“, 1 h vorher mit
        Motivationsspruch, Training noch offen (3 h), Backup fällig, Serie in Gefahr (Sa 18 Uhr); nach Neustart neu geplant
  - [x] Pause als Countdown-Benachrichtigung auf dem Sperrbildschirm
  - [x] Update-Hinweis: höchstens einmal am Tag GitHub-Releases abfragen (einziger Internetzugriff), Link im Browser
  - [x] Einstellungen → Benachrichtigungen; Backup-Format 4; Demo-Pläne mit Trainingstagen; Tests; CHANGELOG; Testliste
- [x] 1.2.1 Verbesserungen an 1.2.0 (`docs/ROADMAP.md`, 1.2.1+16), gemeinsames Release mit 1.2.0
  - [x] Einstellungen: Startseite mit Unterseiten (Übungen, Pläne, Training, Benachrichtigungen, Automatische Buchung,
        Darstellung, Daten, Über), Abschnitte mit Linie und farbiger Überschrift; Stepper-Beschriftung wie Listeneinträge
  - [x] Buchungsseite unter „Automatische Buchung“; Untertitel der Update-Suche ohne „einziger Internetzugriff“
  - [x] Plan-Seite (Name, Aktiv, Trainingstage, Duplizieren, Löschen) statt Drei-Punkte-Menü und Blatt; öffnet sich aus
        Einstellungen → Pläne, per langem Druck auf einen Chip und nach dem Anlegen
  - [x] „Frei“ abgeschafft: immer ein Plan gewählt (sonst der erste), ohne Pläne Hinweis mit „Plan anlegen“
  - [x] Über → „Nach Updates suchen“ auf Antippen, mit „Zur Release-Seite“; Tests; CHANGELOG [1.2.1]
- [x] 1.2.2 DEV-App und Updates über GitHub (`docs/ROADMAP.md`, 1.2.2+17)
  - [x] Build-Typ `beta`: DEV-App (`.dev`, Debug-Schlüssel) im Release-Modus; Version `X.Y.Z-dev.N`, Build `100000 + N`
        (N = Anzahl Commits), auch für `install-dev.sh`
  - [x] Skripte: `dev-version.sh`, `build-dev-apk.sh` (Container), `release-dev.sh` (PC: Token, Push per SSH, eine
        Vorab-Release „dev“ ersetzen, APK hochladen), `release-notes.sh dev` (Testliste + Änderungen + Commits)
  - [x] App: Suche bei jedem Start und Zurückkehren, echte App → neueste Release, DEV → Vorab-Release „dev“
  - [x] Update-Seite: Neuerungen/Testliste, „APK herunterladen“ (Browser), „Auf GitHub ansehen“; öffnet sich einmal pro
        Version (nicht im Training), auch aus der Benachrichtigung und aus Über
  - [x] Über: „Neuerungen der neuesten Version“ bzw. „Testliste und Änderungen (DEV)“ zum Aufklappen
  - [x] CLAUDE.md-Regeln, Deny-Liste, README, Tests
  - [x] Nach dem ersten Handy-Test: Play Protect blockierte die DEV-App als schädlich → Selbst-Installieren samt
        `REQUEST_INSTALL_PACKAGES`, Download und FileProvider ausgebaut, der Browser lädt die APK
  - [x] Nach dem ersten Handy-Test: Update beim Öffnen nicht gefunden (15-Minuten-Sperre) → bei jedem Start sofort, beim
        Zurückkehren höchstens jede Minute, Anfragen mit ETag; blauer Punkt an Zahnrad und „Über“
  - [x] Auf Wunsch: `release.sh` legt die Release mit Text und APK selbst an (gleicher Token, gemeinsamer Teil
        `scripts/lib/github.sh`); der Browser nur noch als Notweg
- [x] 1.3.0 Verbesserungen während des Trainings (`docs/ROADMAP.md`, 1.3.0+18)
  - [x] Zeitübungen: Pfeil neben dem Timer schaltet Hochzählen/Countdown, pro Übung gemerkt (Schema 5, additiv:
        `exercises.timer_countdown`, Backup-Format 5); Countdown startet beim Wert des Dauer-Steppers (vorbefüllt wie
        bisher: letzter Satz, letztes Training, Planziel; sonst 60 s), vibriert am Ende und übernimmt die Zeit
  - [x] Vibrationen deutlich stärker (längere Impulse, volle Stärke), auch die Hintergrund-Vibration
  - [x] Sperrbildschirm: Pausen- und Satz-Timer als Benachrichtigung, die dort wirklich erscheint (neuer Kanal, nicht
        „lautlos“, öffentlich sichtbar); am Ende „Pause vorbei“ bzw. „Zeit um“ als Benachrichtigung
  - [x] Angetippte (oder automatisch nächste) Übung scrollt so, dass ihr Anfang sichtbar ist
  - [x] Tests, CHANGELOG, Testliste
- [x] 1.3.1 Fehlerbehebungen (`docs/ROADMAP.md`, 1.3.1+19)
  - [x] Benachrichtigungen der echten App: Ursache gefunden (Symbol `ic_notification` fehlte in der Release-APK, nicht
        der Kanal) → `res/raw/keep.xml`, Test, Prüfung in `scripts/release-build.sh`
  - [x] Vibration nur noch für Timer (nicht bei „Satz speichern“/Rekord), Pausenende 3 × 300 ms
  - [x] Update-Seite öffnet sich nicht mehr von selbst; Benachrichtigung und blauer Punkt reichen
  - [x] Verlauf: „+3 %“ gegenüber dem vorherigen Training des Plans, wie in der Zusammenfassung
  - [x] Statistik: Trainingsvolumen (ein Balken pro Training, nebeneinander) statt Wochenvolumen
  - [x] Tests, CHANGELOG, Testliste
- [x] 1.4.0 Import aus FitNotes (`docs/ROADMAP.md`, 1.4.0+20)
  - [x] Domain `fitnotes_import.dart`: Text-Export einlesen (Datum, Übungen, Gruppe in Klammern, Sätze kg/lbs × Wdh.,
        nur Wdh., Zeit, Gewicht × Zeit), Typ erkennen, Sätze mit 0 Wdh. weglassen, Ziele (Sätze, häufigste Wdh./Zeit),
        Gruppen („Rotate“ → Rotation, „Set“ → Superset), Vorschläge für vorhandene Übungen (gleicher Name, Alias-Tabelle)
  - [x] Import-Service: in einer Transaktion neue Übungen, Plan mit Gruppen und – wenn gewählt – das Training als
        beendete Session am Datum der Datei (Gewichte für „Letztes Mal“)
  - [x] Einstellungen → Pläne: „Aus FitNotes importieren“ → Datei wählen → Vorschau (Planname, Zuordnung je Übung,
        Training übernehmen) → Import → Plan-Seite für Trainingstage
  - [x] Tests, CHANGELOG, Testliste
- [x] 1.5.0 Herzfrequenz per Bluetooth (`docs/ROADMAP.md`, 1.5.0+21)
  - [x] Paket `universal_ble` (BSD-3; `flutter_blue_plus` scheidet aus: Lizenz erlaubt Telemetrie beim Bauen),
        Rechte `BLUETOOTH_SCAN` (neverForLocation) und `BLUETOOTH_CONNECT`, Plugin-Altrechte entfernt, nur Android 12+
  - [x] Domain `heart_rate.dart`: Messwert (BLE 0x2A37) auslesen, Ø/Max, Kurve verdichten
  - [x] Schema 6 (additiv): Tabelle `heart_rate_samples`, `app_settings.hr_device_id/name`; Backup-Format 6, CSV
  - [x] Einstellungen → Pulsmesser: suchen, merken, Live-Test, entfernen
  - [x] Während einer Session automatisch verbinden (mit Wiederverbinden), Puls in der Kopfzeile, alle 5 s speichern
  - [x] Zusammenfassung und Verlauf: Ø/Max-Puls und Kurve
  - [x] Tests, CHANGELOG, Testliste
- [x] 1.5.1 Puls: Verbesserungen (`docs/ROADMAP.md`, 1.5.1+22)
  - [x] Pulsanzeige in der aktiven Übung (rechtsbündig vor dem Griff), nicht mehr in der Kopfzeile
  - [x] Volle Auflösung im Puffer (alle 10 s gesammelt geschrieben); beim Beenden Zusammenfassungen speichern
        (Satz: Ø/Spitze; Übung: Ø/Max; Training: Ø/Max/Min, Verteilung, Kurve 1/min), Puffer löschen; Schema 7 mit
        Umrechnung vorhandener Werte; Backup-Format 7; CSV nur Zusammenfassungen
  - [x] Zusammenfassung/Verlauf: Kurve, Violinplot gegen den Durchschnitt des Plans, Spitze je Übung; ♥ in Satzzeilen
  - [x] Pulsmesser testen: RR-Intervalle ja/nein
  - [x] Statistik: Tabs Gesamt | Übung | Rekorde; Ø/Max-Trainingspuls, Spitzenpuls je Übung
  - [x] Tests, CHANGELOG, Testliste
- [x] 1.6.0 Pulsbereiche, Cardio und Auswertungen (`docs/ROADMAP.md`, 1.6.0+23)
  - [x] Schema 8 (additiv): Puls-Profil in `app_settings` (Maximalpuls, Geburtsjahr, Geschlecht, Warnung, Pausengrenze),
        `exercises` (Pause nach Puls, Pulsziel Bereich/bpm/Minuten), `set_entries.hr_target_sec`,
        `session_heart_rates.recovery_bpm`; Backup-Format 8
  - [x] Domain: Garmin-Bereiche, Zeit in Bereichen, Edwards-TRIMP, Kalorien (Keytel), Erholungspuls, Zeit im Pulsziel
  - [x] Körper: Puls-Profil mit Bereichen und Info-i; Übungsformular: Pause nach Puls, Pulsziel
  - [x] Training: Bereichsfarben, Warnung, Pause nach Puls, Cardio-Timer
  - [x] Zusammenfassung/Verlauf/Statistik: Bereiche, Erholungspuls, Kalorien, Wochenbelastung
  - [x] Tests, CHANGELOG, Testliste
- [x] 1.6.1 Bugfixes und Laktatschwellen-Zonen (`docs/ROADMAP.md`, 1.6.1+24)
  - [x] Zonen nach Laktatschwellen-Puls (LSHF, Garmin %LSHF: 57/67/79/90/101–113 %), überall „Zone“; Schema 9 (additiv:
        `app_settings.hr_threshold`); Info-i am Eingabefeld mit Garmin-Pfad und Umstellung auf %LSHF
  - [x] Profil-Dialog: Vorschläge direkt eingetragen (mit i), „Pause endet wenn Puls unter“, Geschlecht wählbar und
        optional, Speichern ohne Jahr/Geschlecht; Speicherfehler (Dialog nutzt eigenes `ref`)
  - [x] Pausen-Alarm nach „Training beenden“ (Pausen vor dem Beenden stoppen, Alarm prüft laufendes Training)
  - [x] Puls-Grafiken so breit wie die Kacheln; Violinplot mit Max-Puls; Erholungspuls robuster
  - [x] Info-Texte überall kürzen
  - [x] Körper: Einträge auf eigener Seite; Buchungsseite im Browser testen
  - [x] Update-APK: Download in der App mit Fortschritt in „Downloads“ (Android-Download-Manager), alte APKs löschen,
        Installieren weiter von Hand; Backup ohne Ordnerwahl direkt in „Downloads“ (Ort ändern bleibt möglich)
  - [x] Tests, CHANGELOG, Testliste
- [x] 1.6.2 Boxplot, Geschlecht, APK installieren (`docs/ROADMAP.md`, 1.6.2+25)
  - [x] Puls-Profil: gewähltes Geschlecht blau hervorgehoben
  - [x] Pulsverteilung als Boxplot (Median, Quartile, Whisker 1,5 × Kasten, Ausreißer, Min/Max) statt Violinplot,
        Vergleich mit früheren Trainings ebenso; kurzes i
  - [x] Update-APK (Entscheidung des Menschen: Empfehlung): „Ordner öffnen“ direkt in Download/GymLog; Hinweis mit Knopf
        zur Einstellung „Unbekannte Apps installieren“; Download-Benachrichtigung nur während des Ladens, danach eine
        eigene „Update geladen“-Benachrichtigung, die den Ordner öffnet (nicht mehr den Installer über den Medienspeicher)
  - [x] Tests, CHANGELOG, Testliste

- [x] 1.6.3 Bugfixes: Berechtigung, Übungs-Rekord, Steigerung, Vibrationsstärke (`docs/ROADMAP.md`, 1.6.3+26)
  - [x] „Geräte in der Nähe“ in der echten App: Anfrage über eigenen Kanal in `MainActivity` statt nur über das Plugin,
        dauerhaft abgelehnt → Knopf zu den App-Einstellungen; Keep-Regeln für universal_ble (R8 nur im Release)
  - [x] Garmin-Benachrichtigungen beim Puls-Übertragen: prüfen/erklären (keine App-Lösung erwartet)
  - [x] Rekord je Übung (Entscheidung: live): Volumen (Gewicht × Wdh), Gesamt-Wdh bzw. Gesamtdauer; „noch X bis zum
        Rekord“, „Neuer Rekord!“ mit Vibration; Satz-Abzeichen im Training entfallen, Tab Rekorde bleibt
  - [x] Steigerung (Entscheidung: Idee + Ziel): alle Arbeitssätze gleich (Gewicht und Wdh) oder alle Ziel-Wdh erreicht →
        ein Schritt mehr; Begründung im Vorschlag
  - [x] Vibrationsstärke als Regler in Einstellungen → Training (0 = aus), Testpuls beim Loslassen; Schema 10 (additiv)
  - [x] Tests, CHANGELOG, Testliste
- [x] 1.7.0 Mehr Körperdaten, Ansicht für die Gerätehalterung (`docs/ROADMAP.md`, 1.7.0+27)
  - [x] Körper: Muskelanteil, Körperfettanteil, Körperwasseranteil (%) und Knochenmasse (kg) je Eintrag, optional;
        Eingabe über „Weitere Werte“ neben dem Gewicht; Diagramm und Kennzahlen umschaltbar; Einträge zeigen die Werte
  - [x] Schema 11 (additiv): vier Spalten in `body_weight_entries`, `app_settings.training_layout`; Backup-Format 11,
        CSV-Spalten
  - [x] Training: zweite Ansicht „Optimiert für Trainingsgerätehalterung“ (Pause oben, „Satz speichern“ oben in der
        Übung), Standard bleibt unverändert; Umschalter in Einstellungen → Training
  - [x] Tests, CHANGELOG, Testliste
- [x] 1.7.1 Bugfixes (`docs/ROADMAP.md`, 1.7.1+28)
  - [x] Update: Knopf „Zur APK“ statt „Ordner GymLog öffnen“
  - [x] Körper: graues Feld über der Tastatur bei den weiteren Werten (Android-Autofill aus)
  - [x] Tests, CHANGELOG, Testliste
- [x] 1.8.0 Feedback aus der App über ein Google-Formular (`docs/ROADMAP.md`, 1.8.0+29)
  - [x] Domain: Formularfelder (Art, Beschreibung, App-Version, Kanal, Android-Version), Link zum Vorausfüllen
  - [x] Senden per HTTPS-POST an `docs.google.com/…/formResponse` (Regel 6 vom Menschen freigegeben), Erfolg = 200;
        Entwurf bleibt gespeichert, bis er angekommen ist; Rückfall „Im Browser öffnen“
  - [x] Einstellungen → „Feedback geben“: Bug / Funktionswunsch, Text, Hinweis „keine persönlichen Daten“,
        mitgesendete Angaben sichtbar
  - [x] `scripts/feedback-pull.sh` (Container, `.local/feedback-csv-url` → `docs/feedback/inbox.csv`, ignoriert),
        Ablauf „Werte das Feedback aus“ in CLAUDE.md
  - [x] CLAUDE.md Regel 6, Architekturtest, SPEC, Tests, CHANGELOG, Testliste
- [x] 1.8.1 Bugfixes (`docs/ROADMAP.md`, 1.8.1+30)
  - [x] lbs-Scheiben: kg-Werte wie aufgedruckt (Foto des Gerätestapels), alte 39/73 kg führen zur richtigen Scheibe
  - [x] Körper: 7-Tage-Durchschnitt für alle Werte
  - [x] Erinnerung vor dem Training: 64 Sprüche, der Reihe nach
  - [x] Tests, CHANGELOG, Testliste
- [x] 2.0.0 Roboter-Tab und neuer Name body.fit() (`docs/ROADMAP.md`, Spezifikation `docs/ROBOTER.md`, 7 Etappen)
  - [x] E1 Navigation (2.0.0+31)
    - [x] Tab 2 „Roboter“ (`/robot`) mit Pixel-Roboterkopf als Symbol (umrandet/gefüllt), Platzhalterseite
    - [x] Verlauf als 4. Reiter der Statistik (Gesamt | Übung | Rekorde | Verlauf), Zeitraum-Wähler dort ausgeblendet,
          schmalere Reiter für 150 % Schrift
    - [x] Session-Detail von `/history/:id` nach `/stats/session/:id` (in der Shell, Zurück → Verlauf-Reiter)
    - [x] Trainings ohne Übungen (nicht in der Statistik) bleiben im Verlauf erreichbar
    - [x] CLAUDE.md Regel 6: NFC und QR-Scanner (Freigabe 05.12.2026, umgesetzt in E6); Verweis auf `docs/ROBOTER.md`
    - [x] Tests, CHANGELOG-Abschnitt 2.0.0 begonnen, Testliste
  - [x] E2 Spielwerte (Domain, `lib/domain/robot/`)
    - [x] Regionen = Übungskategorien, Anteile der Arbeitssätze der letzten 7 Tage (gleitend, sonst eingefroren am letzten
          Training), Ganzkörper je 1/6, Stärke 1–4
    - [x] Stufen „Serie + Drittel“, Präzision, Tempo, Leben, Glück, Akku (Neu/Voll/Halb/Niedrig/Notstrom/Lädt)
    - [x] Skillpunkte aus Übungs-Rekorden mit mindestens 3 früheren Trainings (`exerciseRecordEvents`), Startpunkte
    - [x] Katalog: 6 Attacken, 11 Module mit Kosten, Überhitzung, Standardprogramm
    - [x] Tab zeigt die Werte vorläufig als Liste, Hinweis auf Übungen ohne Kategorie
    - [x] Tests, CHANGELOG, Testliste
  - [x] E3 Pixel-Roboter
    - [x] Sprite aus Ebenen (Rücken, Beine, Becken, Rumpf, Schulterbügel, Brust, Hals, Arme, Schultern, Kopf), je
          Region 3 Stufen, Umriss und Schattierung automatisch, Details als kleine Text-Stempel
    - [x] Auf Wunsch die detaillierte Version mit 72 × 96 statt 48 × 64 Pixeln (Schrauben, Kabel, Kolben, Finger,
          Warnstreifen, Licht von oben links); Sixpack in Stufe 3 mit zwei kleineren Zellen oben; Leuchten im Notstrom aus
    - [x] Gesichter (fröhlich, neutral, müde, schlafend, beschädigt), Antenne blinkt, 1 Pixel Wippen, Rost bei Notstrom
          und „Lädt“, Batteriezellen zeigen den Akku, heller Rand im Dunkelmodus
    - [x] Bühne: Beschriftungen mit Linien (Name, Prozent, Stärke-Punkte), Antippen erklärt die Attacke; Sprechblase
          (8 Sätze je Anlass, der Reihe nach), Akku-Zeile, Zzz im Notstrom
    - [x] Lackierungen Stahl/Blau/Rot/Gold/Carbon nach Trainingszahl (bis E4 automatisch die beste)
    - [x] Kontaktbogen `tool/robot/render_sheet_test.dart`, Seitenbild `tool/robot/render_page_test.dart`
    - [x] Tests, CHANGELOG, Testliste
  - [x] E4 Kampfprogramm und Module (Schema 12, Backup 12)
    - [x] Schema 12 (additiv): Tabellen `robot` (eine Zeile: Name, Baudatum, Lackierung, Programm, Steckplätze,
          freigeschaltete Module) und `robot_battles` (für E5); Migrationstest 11 → 12, CHECK-Listen im Schematest
    - [x] Roboter wird beim ersten Start mit der App-Uhr gebaut (Baudatum = Start der Skillpunkte), nie neu
    - [x] Backup-Format 12 mit Roboter und Kampf-Tagebuch; ältere Backups und Demo-Daten behalten den aktuellen Roboter
    - [x] Kampfprogramm: 5 (6) Slots, Aktion wählen (Attacken und freigeschaltete aktive Module, „Abwarten“), ziehen
          zum Sortieren, Werte mit Überhitzung und Trefferchance, „Standard“ zurück
    - [x] Module freischalten (Bestätigung), passive in 2 Steckplätze; Werte zeigen Modul-Boni; Lackierung wählen
    - [x] Name: Hinweis-Karte bis zur ersten Benennung, Stift in der Kopfzeile, 1–12 Zeichen
    - [x] Tests, CHANGELOG, Testliste
  - [x] E5 Kampf, Übungsgegner, Tagebuch, Balancing-Simulator
    - [x] Kampfregeln (`simulateBattle`), eigener Zufallsgenerator (Mulberry32, Referenzwerte), Startwert aus beiden Codes
    - [x] Robotercode „BF1-…“ (aus E6 vorgezogen, das Tagebuch braucht ihn) mit CRC16 und Bereichsprüfung
    - [x] Fünf Übungsgegner, nacheinander freigeschaltet; „Nochmal“ würfelt neu
    - [x] Kampfbildschirm (Gegner oben rechts, eigener Roboter unten links, Lebensbalken, Textkasten, Antippen,
          Automatisch, Überspringen, Aufblitzen, Umfallen bei K.O.), wird beim Start ins Tagebuch geschrieben
    - [x] Kampf-Tagebuch mit Bilanz, Fortschritt der Übungsgegner und Wiederholung
    - [x] Balancing-Simulator als Test; Zahlen eingestellt (Stärke-Schwellen, Präzision, Leben, Zielsensor, Startpunkte)
    - [x] Tests, CHANGELOG, Testliste
  - [x] E6 Austausch: Text-Code, QR, NFC
    - [x] „Kämpfen“ bietet: Handys aneinander (NFC), QR-Code zeigen, QR-Code scannen, Code einfügen
    - [x] NFC in Kotlin: `RobotHceService` (Karte, eigene AID, Kategorie „other“, nur solange die Seite offen ist und
          die App im Vordergrund) und Lesemodus; ein Antippen tauscht beide Codes, beide Handys starten denselben Kampf
    - [x] QR-Code zeigen (Paket `qr`) mit Text-Code zum Kopieren und Teilen; Scannen mit dem Google-Code-Scanner
    - [x] Fehlermeldungen für fremde, beschädigte, neuere und unmögliche Codes; Hinweis bei anderer Regelversion
    - [x] Manifest: `NFC`, Features ohne Pflicht, HCE-Dienst mit `BIND_NFC_SERVICE`; Architekturtest; zusammengeführte
          Berechtigungen der APK geprüft
    - [x] Tests (Fake für NFC und Scanner), CHANGELOG, Testliste
  - [x] E7 Name body.fit() und Icon, Release-Vorbereitung (2.0.0+31)
    - [x] Vorab (Wunsch des Menschen): App-Icon-Motiv „Roboter stemmt Hantel“ mit Armen/Schultern in Stufe 2 und
          schwerer Hantel (`composeLifter`), über der Hüfte abgeschnitten (`iconLifter`, keine Lücke zwischen den
          Beinen), Gesicht in der Kreismitte und so groß wie möglich mit kleinem Abstand (`fitInCircle`); Tab-Symbol = das echte
          Pixel-Gesicht des Roboters, ausgewählt farbig, sonst grau (zwischendurch ein 16 × 16-Pixel-Kopf)
    - [x] Name „body.fit()“ / „body.fit(dev)“, später „body.dev()“ (nur `resValue` in Gradle, Titel der App, sichtbare Texte; technische
          Namen, Ordner `Download/GymLog`, Backup-Kennung und Dateinamen bleiben)
    - [x] Icons aus dem Motiv (`tool/icons/generate_launcher_icons_test.dart`): Release blau, DEV gelb mit „DEV“,
          Themen-Icon Android 13 als Silhouette mit ausgeschnittenem Gesicht, Benachrichtigung = Roboterkopf
    - [x] SPEC, CLAUDE.md, ROBOTER.md, CHANGELOG, ROADMAP FINISHED, Testliste
  - [x] Umbau nach dem ersten Handytest (Wünsche des Menschen, 2.0.0+31)
    - [x] DEV-App heißt „body.dev()“ (Gradle, Texte, `release-dev.sh`, `release-notes.sh`, `build-dev-apk.sh`, Doku)
    - [x] Tab-Symbol größer: der Kopf so hoch wie die anderen Symbole, die Antenne ragt darüber (Screenshot-Vergleich)
    - [x] Benachrichtigungen mit dem farbigen Robotergesicht als großem Bild (`ic_notification_large`, in `keep.xml`)
    - [x] Werte neu: Präzision 75–90 %, Leben 10–13 (+1 je Training in 7 Tagen), Glück 5 % + 20 % je Rekord (max.
          45 %), Initiative aus Cardio-Minuten statt Tempo; Robotercode `BF2-` (alte `BF1-` → „ältere Testversion“)
    - [x] Symbole je Kampfwert (Herz, Akku, Fadenkreuz, Kleeblatt, Blitz, Schaden, Heilung) überall gleich
    - [x] Roboter-Tab auf einem Bildschirm: Werte oben, Roboter, Programm-Kacheln, zwei Steckplätze, „Kämpfen“ und
          „Upgrades“ mit Skillpunkten; Sprechblase entfernt; Erklärblätter je Wert und Region im selben Aufbau
    - [x] Eigene Seiten: Kampfprogramm, Upgrades, Roboter anpassen (Schraubenschlüssel: Name, Lackierung)
    - [x] „Kämpfen“: NFC, ein Punkt „QR-Code“ (zeigen, scannen, Code eingeben), Übungsgegner, Kampf-Tagebuch
    - [x] Kampf: Roboter mit der Zwei-Bild-Animation, Kampftext mit Symbolen, eine Zeile je Wirkung
    - [x] Tests, Screenshots (vier Handygrößen, hell/dunkel), CHANGELOG, ROBOTER.md, Testliste
  - [x] Akku mit vier Vierteln und Überhitzung je Aktionsart (zweiter Handytest, 2.0.0+31)
    - [x] Akku 0–4 Viertel: +¼ je Woche mit Training (max. 4), −¼ je Woche ohne; leer = eingerostet. Der Akku begrenzt
          die Stärke je Körperbereich (¼ → höchstens 1 … voll → 4) und das Aussehen (¼ → Stufe 1, ½ → 2, ab ¾ → 3)
    - [x] Läuft der Roboter auf Akku (eine ganze Woche ohne Training): je fehlendem Viertel −15 % Präzision und −1 Leben;
          die Serie für die Präzision bleibt dabei erhalten (wie ein Streak-Schutz), bis der Akku leer ist
    - [x] Überhitzung: direkt aufeinanderfolgende Schadensattacken bzw. Heilungen verlieren je Folgeaktion 1 (bis 0);
          eine andere Aktionsart dazwischen setzt zurück; Standardprogramm, Übungsgegner und Balancing angepasst
    - [x] Robotercode Format 3 (`BF3-`, Akkustand), Regelversion 3
    - [x] Roboter im Tab bis 15 % größer (ganze Gerätepixel), Tab-Symbol samt Antenne so hoch wie die anderen
    - [x] Schadens-/Heilungssymbol am fetten Wert der Körperbereiche; Texte „Körperbereich“ statt „Region“,
          „15 % deiner Sätze … waren Armübungen“ statt „Arbeitssätze“
    - [x] Upgrades: Knopf nur Schloss + Kosten, rechts neben dem Namen
    - [x] Tests, Screenshots, ROBOTER.md, CHANGELOG, Testliste
  - [x] Feinschliff nach dem dritten Handytest (2.0.0+31)
    - [x] Akku verlängert keine Serie mehr: Präzision wieder aus der Serie der App, der Akku begrenzt nur die Stärke
    - [x] Glück +10 % je Rekord (max. 45 %), Leben 5–8 (10 mit Zusatzakku), Übungsgegner −5 Leben (Stahlkoloss 9)
    - [x] Initiative als Startchance ab 50 % angezeigt (Wirkung unverändert)
    - [x] Stärke-Punkte über der Akku-Grenze grau und rot durchgekreuzt
    - [x] Kampfprogramm/Upgrades: Zeilenumbruch nach dem Doppelpunkt, keine Aufzählungspunkte, keine doppelte
          Heilungszeile; Upgrades mit „Passiv“/„Aktiv“ als Tag unter dem Knopf
    - [x] „Kämpfen“ mit gekreuzten Schwertern; Standardprogramm nach Schaden statt Stärke
    - [x] Robotername bis 20 Zeichen: Schema 13 mit Spalte `long_name` (additiv), Backup-Format 13, Robotercode `BF4-`;
          Speichern-Knopf so hoch wie das Feld
    - [x] Tests, Screenshots, ROBOTER.md, CHANGELOG, Testliste
  - [x] Kategorie „Cardio“ und Serie als Flamme (2.0.0+31)
    - [x] `ExerciseCategory.cardio` in allen Bereichen (Formular, Filter, Auswahl, Statistik, Bibliothek, FitNotes-Import,
          Demo-Daten mit Laufband, Backup-Format 14, SPEC)
    - [x] Schema 14: Kategorie in der neuen Spalte `category_v2` (die CHECK-Liste von `category` kennt kein `cardio`, Regel 4
          verbietet das Neuanlegen); Migration kopiert alles und macht die sechs Bibliotheksgeräte zu Cardio; Migrationstest
    - [x] Initiative nur aus Cardio-Minuten, ganze Prozent (+1 % je volle 3 Minuten)
    - [x] Vierter Wert oben: Serie in Wochen mit Flamme, Erklärblatt (Präzision +1 % je Woche)
    - [x] Tests, Screenshots, ROBOTER.md, CHANGELOG, Testliste
  - [x] Stärke 1–3 und neue Module (vierter Handytest, 2.0.0+31)
    - [x] Stärke = Stufe der Grafik, 1–3: unter 10 %, ab 10 %, ab 30 %; drei Punkte; Akku begrenzt beides (¼ → 1, ½ → 2, ab ¾ → 3)
    - [x] Modulerweiterung (3 Punkte): 4 passive Steckplätze in einer Reihe, kompakt dargestellt
    - [x] Zielsensor +10 %, Turbolüfter +20 %, Störsender passiv: Gegner dauerhaft −15 % Trefferchance
    - [x] Aktionsauswahl als umrandete Kacheln, die aktive farbig mit Haken; Trennlinie unter dem Roboter entfernt;
          Lebensregel „max. +3“
    - [x] Robotercode `BF5-`, Regelversion 5; Übungsgegner leiten Stärke und Aussehen aus ihren Anteilen ab
    - [x] Tests, Screenshots, ROBOTER.md, CHANGELOG, Testliste
  - [x] Herausforderer, Seite „Kämpfen“, Symbole im Kampf (fünfter Handytest, 2.0.0+31)
    - [x] Jede Attacke Stufe + 1 Schaden; Modulerweiterung zweimal kaufbar, je +1 Steckplatz, belegt keinen
    - [x] Herausforderer nach jedem Training (`challenger.dart`: gleiche Stufensumme und Skillpunkte, Kandidat nahe 50 %),
          gespeichert in der Roboterzeile, Benachrichtigung, Abzeichen an „Kämpfen“, Sieg graut ihn aus
    - [x] Schema 15 (nur neue Spalten: `robot.challenge_*`, `robot_battles.challenge`), Backup-Format 15
    - [x] Seite „Kämpfen“ statt Blatt; im Kampf Programm und Module beider Roboter als Symbole (laufende Aktion farbig)
    - [x] „Nochmal“ über den Router (vorher ein Navigator-Push daneben, der spätere Seiten durcheinanderbrachte)
    - [x] Tests, Screenshots, ROBOTER.md, CHANGELOG, Testliste
  - [x] Herausforderer ohne Simulation, ein Kampf, Bilanz (sechster Handytest, 2.0.0+31)
    - [x] Herausforderer zufällig (gleiche Stufensumme und Skillpunkte, eigene Werte wie beim Nutzer), keine 50-%-Suche
    - [x] Nur ein Kampf je Herausforderer (`challengeFought`, Spalte `challenge_beaten` behält ihren Namen), kein „Nochmal“
    - [x] Bilanz nur aus Herausforderern und Freunden: oben auf „Kämpfen“ und im Tagebuch; Übung zählt nicht
    - [x] „Gegen Freunde“; Übungsgegner als Zeile mit Blatt; Herausforderer-Karte größer mit „Programm“ und „Kämpfen“
    - [x] Tests, Screenshots, ROBOTER.md, CHANGELOG, Testliste
  - [x] Version 2.2.1: Fix QR-Code scannen (2.2.1+35; Fehler gemeldet und Fix entschieden vom Menschen 11.12.2026)
    - [x] Ursache: Fehler des Google-Code-Scanners kamen als unbehandelte `PlatformException` an, „Scannen“ tat nichts
    - [x] `RobotScanner.kt`: Modul per `ModuleInstallClient` prüfen und sonst anfordern (Fehler `loading`), Fehlercode
          von ML Kit an Dart; Abbruch zählt als Abbruch
    - [x] `scanProblemFor`/`ScanException`: Meldungen für Modul lädt, Kamera der Play-Dienste, Play-Dienste zu alt,
          sonst Fehlernummer und „Code kopieren und einfügen“; Scanner schon offen → still
    - [x] Nachtrag: in DEV ging es immer, nur im Release nicht → Release ohne R8/Ressourcen-Schrumpfen
          (`build.gradle.kts`), Architektur-Test; `proguard-rules.pro` bleibt ungenutzt liegen
    - [x] Tests (Kanal-Fehler → Grund, Meldung auf der QR-Seite), CHANGELOG, ROADMAP FINISHED, Testliste
  - [x] Version 2.2.0: body.fit() fürs iPhone als Web-App (2.2.0+34; Wunsch und Freigaben des Menschen 10.12.2026:
        Regeln 2, 6 und 7 in CLAUDE.md, Auslieferung per Link auf GitHub Pages ohne Datei an der Release)
    - [x] Etappe 1 – Grundlage, Datenbank, DEV-Auslieferung
      - [x] Web-Ziel (`web/`), `PlatformFeatures`-Provider; Ersatz ohne Fehler für Benachrichtigungen, Vibration,
            Pausen-Alarm, Pulsmesser, Widgets, NFC/Scanner (nur Teilen), APK, Update-Abfrage; Dateien über Teilen,
            Download und Dateiauswahl des Browsers
      - [x] `AppFiles` statt Dokumentordner (Sicherheitskopien, Feedback-Entwurf): Android wie bisher im Dokumentordner,
            Web in IndexedDB (`gymlog_files` / `gymlog_dev_files`)
      - [x] Drift im Web: `web/sqlite3.wasm` (sqlite3 3.8.0) und `web/drift_worker.js` (drift 2.35.3) über
            `tool/web/update-db-assets.sh`, Prüfsummen in `web/db-assets.txt`, `check.sh` vergleicht mit pubspec.lock;
            Datenbank `gymlog` bzw. `gymlog_dev`; `navigator.storage.persist()`; Speicherart unter „Über“, rote
            Warnung, wenn der Browser nichts speichert
      - [x] Eigener Service Worker `web/sw.js` mit COOP/COEP (für OPFS in Safari), eigenes `flutter_bootstrap.js`
            (einmal neu laden vor dem ersten Start, damit die Datenbank gleich im endgültigen Speicher entsteht)
      - [x] Kein Netz außer GitHub Pages: `--no-web-resources-cdn`, Roboto als gebündelte Schrift (sonst lädt CanvasKit
            sie von Google), Ersatzschriften nur lokal (`fontFallbackBaseUrl`)
      - [x] Kein automatisches Backup und keine Update-Abfrage im Web; „Über“ ohne Update-Zeilen
      - [x] `scripts/build-web.sh [--dev]`, `check.sh` baut das Web mit; `scripts/lib/pages.sh` + `release-dev.sh`
            legen die DEV-Web-App nach `gh-pages:/dev/` (ein Commit, force push; lokal mit Test-Repo geprüft)
      - [x] Tests (Provider im Web, Ersatz-Klassen, `AppFiles`, „Über“, Warnung, kein Auto-Backup), CHANGELOG, Testliste
    - [x] Etappe 2 – App-Hülle und iPhone-Bedienung (dazu Browser-Tests im Container, Wunsch des Menschen 10.12.2026)
      - [x] Browser-Tests: Chromium im Container-Image (`docker/Dockerfile`), `puppeteer` als Dev-Abhängigkeit,
            `scripts/test-web.sh` baut Release und DEV und prüft sie über den Semantik-Baum (Start, Isolation, OPFS,
            Satz nach Neuladen und Browser-Neustart, Release neben DEV, offline, Update, Home-Leiste, Querformat,
            Zurück nach Neuladen, Speicher-Schutz, keine fremden Anfragen); Bilder in `build/web-test/`
      - [x] Gefunden und behoben: Der Start lud nicht neu, wenn der Service Worker die Seite sofort übernahm → Seite
            ohne Isolation, Datenbank in IndexedDB statt OPFS (jetzt zählt nur `crossOriginIsolated`)
      - [x] Speicher-Schutz: Liegt die Datenbank in OPFS (oder merkt sich der Browser das), OPFS geht aber gerade
            nicht, öffnet die App nichts und zeigt „Daten gerade nicht erreichbar – Neu laden“ statt still eine leere
            zweite Datenbank in IndexedDB anzulegen (`web_storage_choice.dart`)
      - [x] Symbole aus dem Roboter-Motiv (blau, DEV gelb mit „DEV“): 180 px für den Home-Bildschirm, 192/512 und
            maskable fürs Manifest, Favicon; Manifest mit Farben und `id`; Startbild statt weißem Aufblitzen
      - [x] Service Worker: alle Dateien dieser Version offline (CanvasKit nur in der Variante des Browsers), neue
            Version lädt im Hintergrund und wartet; Hinweis „Neue Version bereit – Neu laden“, nie während eines
            Trainings, nie von selbst; Release-Worker lässt `dev/` in Ruhe
      - [x] Ränder: Flutter-Web kennt keine Safe Area → die App misst `env(safe-area-inset-*)` und gibt sie an
            `MediaQuery`; Statusleiste „default“ (die App beginnt darunter), unten Platz für die Home-Leiste
      - [x] Querformat: iOS sperrt es nicht → Hinweis „Bitte das iPhone ins Hochformat drehen“, die App darunter
            behält ihren Stand
      - [x] Geprüft ohne Änderung: Zahlenfelder mit Komma nutzen schon die Dezimal-Tastatur, ganze Zahlen die
            Ziffern-Tastatur; alle Seiten haben eine App-Leiste mit Zurück (Zusammenfassung mit „Fertig“); Bildschirm
            bleibt im Training an über `wakelock_plus` (im Web per Wake-Lock-API, Datei gebündelt)
    - [x] Etappe 3 – Funktionen ohne Android-Technik
      - [x] Einstellungen nur mit dem, was geht: Pulsmesser, Benachrichtigungen und Buchung ausgeblendet, „Über“ und
            „Daten“ mit passenden Untertiteln; Puls-Profil (Körper) und Puls-Ziele (Übung) im Web verborgen, die Werte
            bleiben erhalten; ein Pulsmesser aus einem Android-Backup wird nicht gesucht
      - [x] Ton statt Vibration (`SoundFeedback`, Web Audio in `flutter_bootstrap.js`, jeder Tipp weckt den Ton auf):
            Pausenende, Countdown, Rekord im Rhythmus der Vibration; der Regler „Vibration“ heißt im Web „Ton am
            Pausenende“ und ist die Lautstärke (gleiche Einstellung, keine Migration). Der Pausen-Timer rechnete schon
            aus Zeitstempeln
      - [x] Backup im Web: erst erstellen, dann Dialog „Backup bereit“ mit „Teilen“ (Safari öffnet das Teilen-Menü nur
            direkt nach einem Tipp), danach gilt es als Backup; CSV genauso. Hinweis „Backup fällig“ über der App nach
            14 Tagen (wie das Android-Auto-Backup, nicht im Training, „Später“ bis zum nächsten Start). Wiederherstellen
            öffnet die Dateiauswahl ohne vorheriges Warten auf die Datenbank
      - [x] Roboter: NFC-Eintrag und „Scannen“ im Web ausgeblendet; QR-Code zeigen, Code teilen/kopieren/eintippen
            bleiben; das Bild zum Teilen wird beim Öffnen der Seite vorab gezeichnet
      - [x] Feedback: „Im Browser senden“ öffnet das ausgefüllte Formular in Safari (die Isolation der Seite blockiert
            die Antwort von Google, ein Senden aus der App wäre nicht prüfbar); statt der Android-Version „iOS 17.4“
      - [x] Browser-Tests dazu: Einstellungen ohne Pulsmesser/Benachrichtigungen, „Ton am Pausenende“, Backup aus DEV
            über das Teilen-Menü und Wiederherstellen in der Release-Web-App (wie ein Umzug von Android)
    - [x] Etappe 4 – Release-Auslieferung und Texte
      - [x] `release-build.sh` baut die Web-App mit (`dist/web/`), `release.sh` prüft sie und legt sie nach der
            GitHub-Release nach `gh-pages:/` (`dev/` bleibt); scheitert nur das, holt `scripts/release-web.sh` es nach
            (nur auf dem Release-Commit; in CLAUDE.md Regel 2 für Claude verboten wie die anderen Release-Skripte)
      - [x] Release-Text: Abschnitt „iPhone“ in `.github/release-footer.md` (Link, drei Schritte, Symbol nicht löschen,
            Backup, Umzug von Android), „Installieren“ heißt jetzt „Android“; DEV-Release-Text mit Link zur DEV-Web-App
      - [x] „Über“ zeigt im Web die Adresse (antippen kopiert sie)
      - [x] README-Abschnitt „Die Web-App fürs iPhone“ (Pages einschalten, Adressen, Rückweg, Probleme), Skript-Tabelle
      - [x] Umzug Android → iPhone mit Backup: im Browser-Test durchgespielt (Backup aus DEV, Wiederherstellen in der
            Release-Web-App; dasselbe JSON wie Android); am iPhone in der Testliste
      - [x] ROADMAP 2.2.0 auf FINISHED
  - [x] Version 2.1.1: Bugfixes und Balancing (2.1.1+33; Wünsche und Entscheidungen des Menschen 08.12.2026)
    - [x] Akku-Abzug immer nach Ladung (nicht nur auf Akku), frischer Roboter ohne Abzug; Blätter zu Leben,
          Präzision und Akku erklären es; „eingerostet“ aus der Akku-Tabelle
    - [x] Initiative: Startchance = eigene ÷ Summe beider; Regelversion 12
    - [x] Präzise bis 0; Zielsensor +15 % (Präzision höchstens 95 %); Überladung −2 Leben, −10 %, 3 Punkte;
          Energieschild 3 Punkte
    - [x] Texte Panzerplatten, Durchschlag, Korrosion, Turbolüfter; Sortierung nach Preis; Shop-Reiter ohne Kasten,
          gekaufte Module farbig mit Rahmen; Hinweise statt Shop-Knopf in den Auswahllisten
    - [x] Tests, Balancing-Bericht, Screenshots, CHANGELOG, Testliste
    - [x] Allgemein (09.12.2026): Ordner öffnen mit Ausweich-Apps (Dateien, Samsung, beliebige, Files by Google,
          Download-Liste; Hinweis, wenn keine), Backup-Auswahl in Download/GymLog (eigene SAF-Auswahl, die Auswahl von
          file_picker kennt keinen Startordner auf Android)
    - [x] Automatisches Backup alle 14 Tage (`gymlog-auto-…json`, die 5 neuesten bleiben), Backup-Erinnerung,
          Hinweiskarte und Einstellung der Tage entfernt
    - [x] Schema 17 (`notify_robot`, additiv, Migrationstest), Backup-Format 17; Schalter „Roboterkampf“
    - [x] Trainingsansicht unter Darstellung; Shop-Liste mit Rahmen ohne Fläche, gewählter Reiter ohne Trennlinie;
          Reiter folgen beim Wischen der Seitenposition (vorher erst nach dem Auslaufen, wirkte schwammig)
  - [x] 2.1.0 Teil 7 – Einfacher Kampfstart (fünfzehnter Handytest, Wünsche des Menschen 08.12.2026)
    - [x] Kein Anpassen nach dem Münzwurf; NFC mit einer Berührung (kein Countdown, keine zweite Berührung)
    - [x] Initiative: Zufall wie bisher (Entscheidung des Menschen), Anzeige mit beiden Werten, Zeiger über die ganze
          Breite und immer im Balken
    - [x] Kampflog: Filter „Freunde“ statt NFC/QR-Code, kompakte gleich hohe Einträge, „Replay“ und „Üben“
    - [x] Upgrade-Auswahl im Design der Kampfmodule (gemeinsames `ModuleChoiceCard`); Shop: Punkte kompakt oben,
          Reiter wie Karteikarten; Herausforderer-„1“ gelb hinter „Kämpfen“
    - [x] Tests, Screenshots, Doku, Testliste
  - [x] 2.1.0 Teil 6 – Upgrades statt Hotswap (vierzehnter Handytest, Wünsche des Menschen 07.12.2026)
    - [x] Hotswap entfernt; Programm immer die sechs Attacken; Reparaturdrohne als Upgrade (einmal unter 50 % +3);
          Energieschild, Überladung, Zielerfassung als Kampfmodule (gleicher Preis); Ranziehen, Wegdrücken,
          Glückstreffer entfernt; gekaufte Hotswaps/Glückstreffer werden verworfen (Punkte zurück), kein neues Schema
    - [x] „Passive Module“ heißen überall „Upgrades“, die Modulerweiterung „Speichererweiterung“; Shop mit zwei Reitern
    - [x] Kampfprogramm auf einer Seite: kein Text oben, Modul-Steckplatz im hinteren Drittel; Auswahl nur mit
          freigeschalteten Modulen, belegte schraffiert und gesperrt
    - [x] Roboter-Tab: Körperbereich-Beschriftungen wieder voll groß (Roboter macht Platz), Rahmen um Programm und
          Upgrades, Upgrades orange
    - [x] Gegnerkarte: großer Roboter, Name rechts, Werte als Tabelle, Upgrades darunter; beide Programme gleich breit,
          Knöpfe gleich hoch
    - [x] QR-Code und NFC wieder eigene Seiten; Löschen im Code-Feld als runder Pfeil; Bilanz bricht nicht vor „0“ um
    - [x] Robotercode `BF9`, Regelversion 11; Übungsgegner und Herausforderer ohne Hotswap; Tests, Bericht, Screenshots
  - [x] 2.1.0 Teil 5 – Feinschliff (dreizehnter Handytest)
    - [x] Kurzansicht: Endwert auf der Kachel, Modul-Abzeichen oben rechts in der Kachel, überall gleich
    - [x] Schaden = Stufe; Präzise +20 % / −1; Rekuperation halbe Heilung; Drohne 2; Herausforderer setzen Module
          auf ihre stärksten Attacken, ohne Rekuperation
    - [x] Attacken-Symbol neben den Körperbereichen; Farben: Hotswap wie Supersets, Kampfmodule wie Rotationen
    - [x] Kampflog: QR-Code und Code ein Filter, kein „Alle“, Filter ein/aus, Übung anfangs aus
  - [x] 2.1.0 Teil 2 – Kampfmodule (Entscheidungen des Menschen 07.12.2026), eigener Commit
    - [x] Alle sechs Attacken gleich: Stärke 0 → 0, sonst Stärke + 1 Schaden, Präzision ohne Zu- und Abschläge; der
          Sixpack-Akku heilt nicht mehr (Sixpack-Schock)
    - [x] Kampfmodule: je Attacke ein Steckplatz, jedes Modul nur einmal; frei: Risiko, Ranziehen, Wegdrücken,
          Durchschlag, Präzise, Rekuperation; im Shop: Korrosion, Funkenflug, Glückstreffer (neue Gruppe „Kampfmodule“)
    - [x] Hotswap über einen kleinen Knopf an der Attacke; ersetzt die Attacke samt Steckplatz; Attacken selbst nur
          verschieben; Hervorhebung orange statt gelb
    - [x] Schema 16 (Spalte `attack_mods`, additiv), Backup-Format 16, Robotercode `BF8`, Übungsgegner und
          Herausforderer mit Kampfmodulen, Balancing-Bericht
  - [x] 2.1.0 Teil 3 – Kampfsystem, eigener Commit
    - [x] Münzwurf mit Animation nach Initiative vor Übungs- und Herausforderer-Kämpfen; fängt der Gegner an, darfst du
          dein Programm anpassen; Knopf „Programm“ an der Herausforderung entfällt
    - [x] NFC: Austausch, Vorschau, Münzwurf; der Zweite hat 1 Minute zum Anpassen, dann zweiter Scan, beide Handys
          kämpfen denselben Kampf (zählt)
    - [x] QR/Code wie bisher (Vorschau, anpassen, Kampf, zählt) – Entscheidung des Menschen statt „zu Übungsgegnern
          hinzufügen“
    - [x] Kampflog mit allen Kämpfen (auch Übung), Tag der Quelle, Filter, jeden Gegner erneut herausfordern
  - [x] 2.1.0 Teil 4 – Info-Blätter kurz und mit Symbolen (Körperbereiche, Akku mit Stufen-Bildern), eigener Commit
  - [x] Version 2.1.0: Balancing und Kämpfen-Seite (2.1.0+32; Entscheidungen des Menschen 07.12.2026; 2.0.0 war
        inzwischen veröffentlicht, deshalb eine neue Version)
    - [x] Kampfprogramm: immer 6 Plätze, jeder Körperbereich genau einmal, nur die Reihenfolge wählbar; 1 Hotswap
          (aktives Modul ersetzt eine Attacke), Upgrade „Hotswap“ bis 2× (max. 3) ersetzt die Speichererweiterung
    - [x] Kampf bis zum K.O.: Programm läuft in Schleife; Überhitzung entfällt; Absicherung gegen endlose Kämpfe
    - [x] Stufen dynamisch nach Rang: die zwei größten Anteile 3, die mittleren 2, die zwei kleinsten 1, 0 % = 0
    - [x] Akku: −10 % Präzision je fehlendem Viertel, erst ab ½ (erste Woche ohne Training ohne Malus), Leben ebenso
    - [x] Fehler: Leben, Glück und Cardio zählen nur die echten letzten 7 Tage, nicht das eingefrorene Fenster
    - [x] Robotercode `BF7`, Regelversion 7; Herausforderer (deine Stärken auf andere Regionen) und Übungsgegner mit
          6er-Programmen; ROADMAP 2.1.0 FINISHED, Block-Programmierung wird 2.2.0
    - [x] Kämpfen-Seite ohne Scrollen: Bilanz in eigener Box, ein Knopf „Gegen Freunde“, Übungsgegner im Blatt
    - [x] Freunde-Seite ohne Scrollen: QR-Code, daneben „Scannen“ und „NFC“, darunter Code-Feld mit Löschen und
          „Kämpfen“; keine Anleitung
    - [x] Vorschau des Gegners vor Freundeskämpfen mit „Programm anpassen“ und „Kämpfen“
    - [x] Mini-Ansichten (Teilen, Herausforderer, Widgets, Kampf): 6 Symbole, getauschte Module hervorgehoben
    - [x] Tests, Balancing-Bericht, Screenshots, Doku, Testliste
  - [x] Teilen, Widgets, Benachrichtigungssymbol (neunter Handytest, 2.0.0+31)
    - [x] Teilen: Text nur der Code; auf der Karte unten rechts „Code einfügen: Kämpfen → QR-Code“ (gleiche Größe)
    - [x] Kein Link über GitHub Pages (Entscheidung des Menschen); Empfang geteilter Texte entfernt
    - [x] Widgets: Roboter bzw. Gesicht deutlich größer (genaue statt ganzzahlige Skalierung), nächstes Training unten
          über die ganze Breite; groß zusätzlich alle Werte, Programm, Module und Bilanz
    - [x] Varianten für das Benachrichtigungssymbol gerendert (`tool/icons/render_notification_variants_test.dart`);
          der Mensch behält das bisherige Symbol
  - [x] Widgets nach Screenshot vom Handy (zehnter Handytest, 2.0.0+31): mittleres Widget schmal (Launcher meldet etwa
        136 × 230 dp) mit großem Roboter in der Mitte und Werten darunter; großes Widget mit größerem Roboter, Bilanz
        rechts über dem Termin, Planname nicht mehr abgeschnitten; kleines Widget: Herausforderer-Punkt in der
        Termin-Zeile
  - [x] Teilen und Widgets nachgebessert (achter Handytest, 2.0.0+31)
    - [x] Roboter-Karte klein im Querformat: Werte, Programm und Module nur als Symbole, ohne Anleitung; kürzerer Text
    - [x] Teilen an die App entfernt (die Nachricht ist ein Bild, kein Text); das Code-Feld nimmt die ganze Nachricht
    - [x] Widgets in der vom Launcher gemeldeten Größe gezeichnet (füllen die Kacheln), Layout passt sich an, Name nie
          abgeschnitten; kurze Titel, Beschreibung mit dem Inhalt
    - [x] Upgrades: letzter Satz der blauen Karte und Erklärung der drei Arten entfernt
    - [x] Einschätzung Link über GitHub Pages (Entscheidung offen)
  - [x] Roboter teilen als Bild und Startbildschirm-Widgets (Wunsch vor dem Release, 2.0.0+31)
    - [x] Teilen: Roboter-Karte (Roboter, Werte, Kampfprogramm, Module) als Bild plus Text mit dem Code (kein https-Link,
          keine Webseite – Entscheidung des Menschen); ohne Bild nur der Text
    - [x] Empfangen: Text mit Robotercode über „Teilen → Roboterkampf“ (eigene kleine Activity, die an die laufende App
          weitergibt) startet den Kampf; Text ohne Code wird erklärt
    - [x] Widgets in drei Größen (klein 2×1, mittel 2×2, groß 4×2): Roboter, Akku, Leben, Serie, nächstes Training,
          Herausforderer oder Bilanz, freie Skillpunkte; von Flutter als Bild gerendert (hell und dunkel), Android zeigt
          es an; Antippen öffnet den Roboter-Tab
    - [x] Tests, Screenshots, Doku, Testliste
  - [x] Release-Vorbereitung 2.0.0: CHANGELOG geprüft, ROADMAP-Hinweis auf die Abweichungen, Release-APK-Prüfung auch für
        `ic_notification_large`, Gesamt-Testliste für die echte App
  - [x] Kampflog, Abschnitte, Erweiterungen (siebter Handytest, 2.0.0+31)
    - [x] „Kampflog“ statt „Kampf-Tagebuch“: Knopf neben der Bilanz, nur Herausforderer und Freunde; je Kampf „Replay
          ansehen“ und „Nochmal üben“ (aktuelles Programm, als Übung gespeichert, zählt nicht)
    - [x] „Kämpfen“: drei Abschnitte mit gleicher Überschrift, Übungsgegner wieder als Liste
    - [x] Speichererweiterung als Erweiterung (zweimal kaufbar, bis 7 Aktionen); Upgrades in drei Gruppen
    - [x] Robotercode `BF6-`, Regelversion 6; Backups mit der Speichererweiterung im Steckplatz werden ohne sie gelesen
    - [x] Tests, Screenshots, ROBOTER.md, CHANGELOG, Testliste
## Annahmen
- **2.2.0 Web-App, Etappe 4:** Die Web-App geht erst nach der GitHub-Release raus und nie ohne sie: Scheitert die
  Release, ist auch die Web-App unverändert; scheitert nur die Web-App, bleibt die Release gültig und
  `release-web.sh` holt sie nach. Eine ältere Web-Version zurückzulegen geht nur ohne Schema-Änderung dazwischen (eine
  ältere App öffnet eine neuere Datenbank nicht); das steht im README. „Über“ zeigt im Web die Adresse statt eines
  QR-Codes: Weitergeben geht am iPhone am einfachsten als Link.
- **2.2.0 Web-App, Etappe 3:** Für den Ton gibt es keine neue Einstellung: Der Regler „Vibration“ (0–100 %) ist im
  Web die Lautstärke, 0 = aus; so braucht es keine Migration, und ein Backup trägt den Wert mit. Der Ton kommt nur
  bei offener App (iOS lässt Web-Apps im Hintergrund nicht klingen) und folgt dem Lautlos-Schalter. Ein Backup zählt
  erst, wenn das Teilen-Menü nicht abgebrochen wurde; ob der Nutzer dort wirklich „In Dateien sichern“ wählt, sieht
  die App nicht. Feedback geht im Web über das ausgefüllte Formular in Safari, weil die Kopfzeilen für OPFS die
  Antwort von Google sperren und ein stilles Senden ohne Rückmeldung Daten verlieren könnte; der Entwurf wird danach
  gelöscht, der Text steht im Formular. Die Android-App bleibt unverändert bis auf eins: „Backup wiederherstellen“
  prüft das laufende Training jetzt ohne Warten (gleiche Meldung).
- **2.2.0 Web-App, Etappe 2:** Neue Versionen der Web-App starten nur auf Tipp oder beim nächsten Kaltstart (dann
  hat der alte Worker keine offene Seite mehr), nie mitten in einem Training; die Sätze stehen ohnehin schon in der
  Datenbank. Die Speicherart merkt sich der Browser zusätzlich in `localStorage`; fehlt sie bei einem Start, fragt
  die App nach einem Neuladen statt eine leere Datenbank zu öffnen. Ist der Speicher wirklich weg (Symbol gelöscht),
  ist auch `localStorage` weg, und die App beginnt leer wie beim ersten Mal. Die Statusleiste bleibt in iOS-Farbe
  („default“): mit „black-translucent“ wäre die weiße Uhr auf dem hellen Hintergrund unlesbar. Im Querformat deckt
  ein Hinweis die App ab (Hochformat-Sperre im Manifest beachtet iOS nicht). Der Chromium-Test ersetzt Safari nicht:
  Tastatur, Wischgesten, Safe Area und OPFS in Safari prüft nur das iPhone.
- **2.2.0 Web-App, Etappe 1:** Ein Branch für Android und Web; die UI fragt `platformFeaturesProvider`, nie `kIsWeb`.
  Was im Browser fehlt, ersetzt eine stille Klasse (`No…`), damit nie ein Fehler erscheint. Die Speicherart wählt
  drift (OPFS, sonst IndexedDB); eine vorhandene Datenbank bleibt in ihrem Speicher. Damit sie gleich beim ersten
  Start im besten Speicher entsteht, lädt die Seite beim allerersten Besuch einmal neu, bevor Flutter startet. Ob
  Safari die Kopfzeilen aus dem Service Worker für OPFS anerkennt, zeigt erst das iPhone („Über“ → Speicher im
  Browser). Im Web gibt es kein automatisches Backup (es wäre ein Download, den niemand angetippt hat); den Hinweis
  „Backup fällig“ bringt Etappe 3. Die Sicherheitskopien vor einem Import liegen im Web in IndexedDB. Vom Nutzer
  eingetippte Emojis fehlen im Web (keine Ersatzschriften von Google), alle Texte der App stecken in Barlow bzw.
  Roboto (geprüft: die übrigen Sonderzeichen stehen nur in Kommentaren). Die DEV-Web-App heißt im Titel body.dev();
  eigene Symbole folgen in Etappe 2.
- **2.2.1 QR-Scanner:** Fehlt das Scanner-Modul, fordert die App es bei den Play-Diensten an und bittet, gleich noch
  einmal zu tippen, statt auf das Ende des Downloads zu warten (kein Fortschrittsbalken, kein Warten auf eine Antwort, die
  bei fehlendem Netz nie kommt). Kann die Verfügbarkeit nicht geprüft werden, wird trotzdem gescannt; der Scanner meldet dann
  selbst seinen Fehler. Die Meldung nennt bei unbekannten Fehlern die Nummer von ML Kit, damit ein Bericht weiterhilft.
  Ursache war aber sehr wahrscheinlich R8: Scannen ging in der DEV-App (nie geschrumpft), nur nicht in der echten App.
  Welche Klasse R8 genau verändert hat, lässt sich im Container nicht nachstellen (Release-Build verboten, kein Handy);
  deshalb keine gezielte Keep-Regel, sondern Release ohne R8 wie DEV (drittes Release-only-Problem nach 1.3.1 und
  1.6.3). Kosten: ca. 3,5 MB größere APK (DEV-APK 30,9 MB, Release 2.2.0 27,3 MB); der Dart-Code ist ohnehin AOT.
- **2.1.1 Automatisches Backup und Ordner:** Das Backup läuft beim Start und bei jeder Rückkehr in die App, wenn das
  letzte Backup (auch ein von Hand gemachtes) 14 Tage alt ist oder es keins gibt, es mindestens ein beendetes
  Training gibt und gerade kein Training läuft; still, ein Fehler wartet auf den nächsten Start. Aufgeräumt werden
  nur die eigenen `gymlog-auto-…`-Dateien über MediaStore (ohne Speicher-Recht sieht die App nur ihre eigenen); nach
  einer Neuinstallation bleiben ältere liegen. Die alten Spalten `backup_reminder_days` und `notify_backup` bleiben
  ungenutzt in der Datenbank (keine destruktive Migration). Der Schalter „Roboterkampf“ betrifft heute nur die
  Herausforderer-Benachrichtigung; der Herausforderer selbst kommt trotzdem. Für das Öffnen des Ordners stehen die
  Datei-Apps als `<package>` in den `<queries>` des Manifests – Sichtbarkeit, keine Berechtigung.
- **2.1.1 Bugfixes und Balancing:** Kein Rechenfehler bei den Leben: Abzüge galten bis 2.1.0 nur, wenn der Roboter auf
  Akku lief. Seit 2.1.1 zählen sie immer nach der Ladung (Entscheidung des Menschen), mit freiem ersten Viertel wie
  bisher (¾ ohne Abzug, ½ −1, ¼ −2, 0 −3). Ein Roboter ganz ohne Training (`Battery.fresh`) bekommt keinen Abzug,
  damit ein neuer Nutzer sofort einen Übungskampf versuchen kann. Initiative: Startchance = eigene Initiative ÷
  Summe beider (50 + Cardio + Turbolüfter), ohne Begrenzung auf 30–70 % (höchstens 90 gegen 50 = 64 %). Überladung
  kostet 2 Leben, nie das letzte. Die Präzision mit Zielsensor ist auf 95 % begrenzt (vorher konnte ein Robotercode
  mit 100 % entstehen, den andere Handys ablehnten). Der Energieschild gewinnt auf der stärksten Attacke weiter etwa
  80 % gegen andere Programme; der Mensch lässt ihn so und macht ihn teurer (3 Punkte), der Balancing-Test nimmt ihn
  deshalb von der 70-%-Grenze aus. Ausgegebene Punkte werden aus dem heutigen Preis der gekauften Module berechnet:
  Wer Schild oder Überladung schon gekauft hat, hat danach je 1 freien Punkt weniger; reicht es nicht, zeigt der Shop 0,
  und die nächsten Rekord-Punkte gleichen es aus (kein neues Schema für alte Preise). Der Robotercode bleibt `BF9`; 2.1.0 und 2.1.1 können gegeneinander
  kämpfen, zeigen aber den Hinweis auf unterschiedliche Regeln.
- **2.1.0 Einfacher Kampfstart (15. Handytest):** Gemeint war das Anpassen nach dem Münzwurf (Übung, Herausforderer,
  NFC). Die Vorschau vor QR-/Code-Kämpfen behält „Programm anpassen“, weil sie keinen Münzwurf hat und der Mensch sie
  im 14. Handytest gerade erst angeglichen hat – auf Wunsch fällt sie auch weg. Bei NFC endet das Funken direkt nach
  der Berührung; beide Handys kämpfen mit den getauschten Codes. Die Upgrade-Auswahl sperrt Upgrades in anderen
  Steckplätzen (wie bei den Kampfmodulen), statt sie zu tauschen. Die Regel der Skillpunkte steht hinter dem i im
  Punkte-Kasten des Shops.
- **2.1.0 Upgrades statt Hotswap (14. Handytest):** Die Reparaturdrohne greift direkt nach dem Schaden, der den
  Roboter unter 50 % bringt (auch nach den Kosten der Überladung), nicht erst im nächsten Zug; nach der Notreserve
  (1 Leben) greift sie ebenfalls. Energieschild: das Schild steht nach der Attacke, egal ob sie trifft, und hält bis
  zum nächsten gegnerischen Treffer. Überladung: Wert ×2 (Kachel zeigt den Endwert), kostet bei jedem Einsatz 1 Leben,
  nie das letzte; ein kritischer Treffer legt den einfachen Wert obendrauf (wie bisher dreifach). Zielerfassung trifft
  immer, die Würfel werden trotzdem geworfen. Gekaufte Hotswaps (Code `memory_expansion`, auch die Speicher-
  erweiterung aus 2.0.0) und Glückstreffer werden beim Lesen verworfen: Die Punkte sind wieder frei, statt sie
  automatisch in etwas anderes umzuwandeln. Ein früher per Hotswap eingesetztes Modul wird nicht automatisch als
  Kampfmodul gesteckt (der Platz bekommt wieder seine Attacke, das Modul bleibt gekauft). In der Modul-Auswahl bleiben
  anderswo steckende Module gesperrt (nicht verschieben), grau und blass mit „Platz n“ rechts, unten einsortiert
  (Schraffur gefiel dem Menschen nicht). Roboter-Tab: Roboter und Beschriftungen reichen bis 4 dp an den Rand, damit der
  Roboter so groß wie vor dem 14. Handytest bleibt und die Beschriftungen voll groß; bis 1,15-fache Schrift macht der
  Roboter Platz, darüber werden sie kleiner (Wunsch: 1,5-fach muss nicht schön sein).
  Balancing (Bericht): „Mit Schild“ gewinnt gegen jedes andere Programm 67–92 %, Überladung 32–93 % – unter der
  70-%-Grenze des Tests, aber stark; die Panzerkiste hat statt Wegdrücken Präzise und die Drohne als Upgrade,
  der Stahlkoloss Überladung auf den Beinen und Zielerfassung auf der Brust.
- **2.1.0 Feinschliff (13. Handytest):** Präzise ist das Gegenstück zu Risiko (+20 % / −1, nie unter 1 Schaden).
  Rekuperation heilt den halben Wert, aufgerundet (Stärke 1 → 1, 3 → 2). Mit Schaden = Stufe heilte die Drohne mit 3
  zu stark (Neuling gegen Veteran 26 %), deshalb 2. Herausforderer setzen ihre Module auf die stärksten Attacken und
  nehmen keine Rekuperation (sonst zu leicht). Damit die Beschriftungen mit Attacken-Symbol lesbar bleiben, darf der
  Roboter im Tab eine Pixelstufe kleiner werden; alle sechs Beschriftungen haben dieselbe Schriftgröße.
- **2.1.0 Münzwurf und NFC:** Der Münzwurf hängt an beiden Codes vor jeder Anpassung, dem Tag und dem Versuch; so
  sehen beide Handys denselben, und gegen den Herausforderer lässt er sich nicht neu würfeln. Wer anfängt, sieht keinen
  Knopf zum Anpassen; ändert er sein Programm trotzdem über den Roboter-Tab, zählt bei NFC sein Code der ersten
  Berührung, bei Übung und Herausforderer das Programm beim Tippen auf „Kämpfen“. Bei NFC bleiben die Rollen (bereit
  oder scannen) für die zweite Berührung gleich; ist die Minute um, gilt das Programm, wie es dann ist. Berührt man
  die Handys, bevor beide bereit sind, passiert auf keinem etwas. Der Startspieler steckt im Seed; Kämpfe aus älteren
  Regelversionen würfeln ihn beim Wiederholen wie damals.
- **2.1.0 Kampfmodule:** Rekuperation braucht keinen Treffer (wie der frühere Sixpack-Akku), heilt den Wert der Attacke
  (mit Risiko +1) und kann nicht kritisch treffen. Funkenflug: 1 Schaden ohne Panzerung, plus Hitze. Korrosion wirkt
  je Treffer, solange der Gegner Panzerung hat (das Modul gibt es nur einmal). Ein Kampfmodul auf einer Attacke mit
  Stärke 0 bringt nichts (außer Funkenflug). Ein Modul, das schon steckt, ist in der Auswahl gesperrt und zeigt
  seinen Platz (statt es zu verschieben). Übungsgegner und Herausforderer bekommen Kampfmodule (Herausforderer zwei
  bis drei zufällig aus denen, die sie besitzen). Kämpfe sind kurz (bei 5–10 Leben und 2–5 Schaden je Treffer etwa drei
  Aktionen je Roboter), deshalb zählen vor allem die ersten Plätze; der Spezialist mit drei leeren Attacken verliert
  dadurch kaum (gemessen 62,5 % gegen den Allrounder). Vorschlag an den Menschen: mehr Leben, damit das ganze Programm
  zählt.
- **2.1.0 Balancing:** Gleiche Anteile entscheidet die Körperreihenfolge (Brust, Rücken, Beine, Schultern, Arme, Rumpf),
  damit es immer genau zwei Dreier, zwei Zweier und zwei Einser gibt (sonst wäre gleichmäßiges Training überall 3). Ganz
  ohne gezählte Sätze (neuer Roboter) ist jede Region 1, damit er kämpfen kann. „0 %“ heißt wie angezeigt (gerundet).
  Eine Region mit Stärke 0 macht 0 Schaden, auch ohne Panzerung; in der heißen Arena trifft sie mit der Hitze. Die
  Akku-Strafe beginnt ab ½ (`freeQuarters = 1`) für Präzision **und** Leben. Gegen endlose Heil-Schleifen: ab Runde 13
  +1 Schaden je Runde, Schluss nach 30 Runden je Roboter. Herausforderer bekommen die Stärken des Nutzers gemischt auf
  andere Regionen (bei Stärken nach Rang bleibt das fair) und tauschen ihre schwächsten Attacken gegen Module. Ein
  offener Herausforderer aus 2.0.0 (`BF6`) lässt sich nicht mehr lesen und verfällt; Replays alter Kämpfe gehen nicht
  mehr (Hinweis wie bisher). Die Speichererweiterung heißt jetzt Hotswap, ihr gespeicherter Code bleibt.
- **2.1.0 Gegner-Vorschau:** Gilt für QR, NFC und eingetippte Codes. Bei NFC tauschen beide Handys ihre Codes vor der
  Vorschau; passt danach nur einer sein Programm an, sehen die Handys verschiedene Kämpfe.
- **2.0.0 Teilen und Widgets (vor dem Release):** Eine echte Link-Vorschau je Roboter bräuchte einen Server; der Mensch
  hat „Bild + Code ohne Webseite“ gewählt. Das Teilen an die App („Roboterkampf“) ist nach dem achten Handytest wieder
  entfernt: Die Nachricht ist ein Bild mit Bildunterschrift, Android bietet ein Text-Ziel dafür nicht an. Die Widgets zeichnet die App selbst als Bild (hell und dunkel, Android wählt per `layout-night`), beim Start
  und immer, wenn die App in den Hintergrund geht – ohne neue Abhängigkeit, ohne Berechtigung, ohne Arbeit im
  Hintergrund. Deshalb ändern sie sich nur, wenn die App lief; „nächstes Training“ steht als Wochentag mit Uhrzeit
  („Do, 18:30“) statt „heute/morgen“, damit es auch Tage später stimmt. Alle drei Größen werden gezeichnet, sobald ein
  Widget auf dem Startbildschirm liegt (ein neu abgelegtes hat sofort ein Bild); ohne Widget zeichnet die App nichts.
  Gezeichnet wird in der Größe des ersten Widgets jeder Art (Launcher-Angabe: kleinste Breite, größte Höhe = Hochformat);
  ändert man die Größe, während die App zu ist, passt Android das alte Bild bis zum nächsten Öffnen ein.
  Vor dem ersten Zeichnen steht „Öffne die App einmal …“ im Widget. Riverpod 3 pausiert Provider ohne Zuhörer:
  `HomeLink` hört deshalb während der Arbeit selbst zu (`listenManual`).
- **2.0.0 nach dem siebten Handytest:** Übungskämpfe werden weiter gespeichert (nötig für das Freischalten der
  Übungsgegner), aber im Kampflog nicht gezeigt. „Nochmal üben“ ist ein Übungskampf mit neuen Würfeln, nie die Würfel des
  echten Kampfes. Eine Speichererweiterung, die in DEV-Builds in einem Steckplatz steckte, gilt jetzt als Erweiterung
  (einmal gekauft = +1 Aktion); aus dem Steckplatz fällt sie heraus.
- **2.0.0 nach dem sechsten Handytest:** Ein Unentschieden gegen den Herausforderer entscheidet ihn ebenfalls (nur ein
  Kampf) und zählt in der Bilanz als Unentschieden. Die Datenbank bleibt rückwärtskompatibel (Begründung im Bericht): die
  drei Altlasten (`exercises.category` neben `category_v2`, `robot.name` neben `long_name`, `robot_battles.kind` mit
  `challenge`) kosten zur Laufzeit nichts; ein Neuanlegen der Übungstabelle mit echten Trainingsdaten wäre das größere
  Risiko.
- **2.0.0 Herausforderer:** „Jede Attacke +1“ gilt für Schadensattacken; Heilung (Sixpack-Akku) bleibt bei der Stufe. Der
  Herausforderer bekommt die Skillpunkte des Nutzers (frei + ausgegeben) und kauft zufällig Module davon; Leben und
  Präzision übernimmt er ohne die Module des Nutzers und rechnet seine eigenen dazu. Die 50 % entstehen, indem von acht
  Kandidaten der mit der Simulation am nächsten an 50 % genommen wird. Jedes beendete Training (auch ein vergessenes)
  bringt einen neuen Herausforderer, auch wenn der alte noch offen war; ein importiertes FitNotes-Training nicht. Die
  Benachrichtigung nutzt den Kanal „Erinnerungen“ und hat keinen eigenen Schalter. Kämpfe gegen ihn speichert die
  Datenbank als „practice“ mit Spalte `challenge`, weil die CHECK-Liste von `kind` kein neues Wort lernen kann (Regel 4).
- **2.0.0 nach dem vierten Handytest:** „Erster Punkt unter 10 %, zweiter unter 20 %, dritter ab 30 %“ hatte eine Lücke
  (20–29 %); umgesetzt: unter 10 % → 1, 10–29 % → 2, ab 30 % → 3. Stufe und Stärke sind dasselbe; die Rangfolge
  („Drittel“) entfällt. Der Akku begrenzt Stufe und Stärke gleich: bis ¼ → 1, ½ → 2, ab ¾ → 3 (voll bringt keine
  zusätzliche Stufe mehr, schützt aber länger). Der Störsender wird passiv und kostet 2 statt 1 Punkt (dauerhafte
  Wirkung); gespeicherte Programme mit dem alten aktiven Störsender lesen ihn als „Abwarten“, ebenso Backups. Die
  Modulerweiterung kostet 3 Punkte wie die Speichererweiterung und belegt selbst einen der vier Plätze; nimmt man sie
  heraus, bleiben die ersten zwei übrigen Module stecken. Passive Module stehen im Katalog vorn, damit sie als Bits in ein
  Byte des Robotercodes passen.
- **2.0.0 Kategorie „Cardio“:** Die Übungstabelle hat seit Schema 1 eine CHECK-Liste der Kategorien. SQLite kann sie nur
  durch Neuanlegen der Tabelle ändern (Regel 4 verbietet das bei Nutzerdaten). Schema 14 führt deshalb die Spalte
  `category_v2` ein, kopiert alle Kategorien hinein und liest/schreibt nur noch sie; die alte Spalte bleibt ungenutzt
  stehen. Nur die sechs Geräte der Bibliothek (exakter Name, bisher „Sonstige“) werden automatisch Cardio – eigene
  Übungen nicht, um keine Nutzerdaten zu raten; „Sonstige“ zählt nicht mehr für die Initiative. Die Initiative steigt in
  ganzen Prozent (+1 % je volle 3 Minuten). Die Serie oben ist dieselbe wie in der Statistik („6 Wo.“).
- **2.0.0 nach dem dritten Handytest:** Der Robotername darf 20 Zeichen haben. Die Spalte `name` hat seit Schema 12 eine
  Prüfung auf 12 Zeichen, die SQLite nur durch Neuanlegen der Tabelle ändern kann (Regel 4 verbietet das). Deshalb
  speichert Schema 13 längere Namen zusätzlich ganz in der neuen Spalte `long_name`; `name` hält die ersten 12 Zeichen.
  Leben 5 + 1 je Training (max. 8, mit Zusatzakku 10, auf Akku bis −4: mindestens 1). Die Initiative zeigt die
  Startchance ohne Gegner (50 % + Bonus); im Kampf zählt wie bisher der Unterschied der Boni (30–70 %). Das
  Standardprogramm wählt die zwei Attacken mit dem meisten Schaden, damit bei schwachem Akku keine Seilwinde mit 0 drinsteht.
  Die gekreuzten Schwerter sind als kleines Vektor-Symbol gezeichnet (Material Icons hat in dieser Flutter-Version keine).
- **2.0.0 nach dem zweiten Handytest (Akku, Überhitzung):** Der Akku zählt Wochen ab dem ersten Training: +¼ je Woche
  mit Training (max. 4), −¼ je ganzer Woche ohne; die laufende Woche zählt erst mit einem Training und entlädt nie. Die
  Abzüge (−15 % Präzision, −1 Leben je fehlendem Viertel) gelten nur, solange der Roboter „auf Akku läuft“ (die letzte
  ganze Woche ohne Training und diese Woche noch keins) – nicht beim Aufladen, sonst würden neue Roboter doppelt bestraft.
  Präzision nie unter 30 % (wie die kleinste Trefferchance). (Die Überbrückung der Serie durch den Akku hat der Mensch
  nach dem dritten Handytest wieder gestrichen: die Präzision folgt der Serie der App.) Das Aussehen folgt jetzt auch dem
  Akku (bis ¼ Stufe 1, ½ Stufe 2, ab ¾ Stufe 3) statt den Serienwochen. Überhitzung: Abwarten und Module ohne Zahl
  setzen die Reihe zurück wie eine Heilung; eine auf 0 überhitzte Attacke richtet auch gegen Panzerplatten nichts an.
  Standardprogramm: die zwei stärksten Attacken, Sixpack-Akku, beide noch einmal (der Rumpf zählt nicht als Attacke). Die
  Übungsgegner kühlen ebenfalls mit Heilungen; der Stahlkoloss trägt Panzerplatten statt der Notreserve, damit die
  Reihenfolge der Schwierigkeit hält. Robotercode Format 3 (`BF3-`, Akku-Phase und Viertel in einem Byte). Das Tab-Symbol
  nimmt die größte ganze Zahl Gerätepixel, bei der Kopf samt Antenne in 24 dp passt (auf 2,75-fach etwa 20 dp hoch);
  der Roboter im Tab ist bis 15 % größer und auf ganze Gerätepixel abgerundet (auf 2,75-fach 9 statt 8). **Balance:**
  Ein Neuling in der ersten Woche (alle Stärken 1) gewinnt nur 2 % gegen den Veteranen, schlägt aber die Rostlaube (86 %);
  nach vier Wochen 43 %. Kämpfe enden seltener durch K.O. (etwa 2–26 % statt 40–80 %), meist entscheiden die Leben.
- **2.0.0 nach dem ersten Handytest:** Die Initiative zählt die Dauer der Arbeitssätze von Übungen der Kategorie
  „Sonstige“ (Cardio) der letzten 7 Tage: +1 % Startchance je 3 Minuten, max. +20 % ab 60 Minuten (vom Menschen gewählt,
  ebenso die Obergrenze 45 % für Glück). Die Lebensleiste hat Platz bis zum Maximum (13, mit Zusatzakku 15). Die beiden
  Steckplätze haben keine Lücken: Leert man den ersten, rückt der zweite nach; ein Modul in einem leeren Platz kommt
  hinter die belegten (keine Schemaänderung). Ein leerer Steckplatz ohne freigeschaltete passive Module führt zu den
  Upgrades. Der Name verlangt 1–12 Zeichen (mehr lässt das Feld nicht zu). Codes der ersten Testversionen (`BF1-`, mit
  Tempo) werden mit einem eigenen Hinweis abgelehnt, statt sie umzurechnen. Der Roboter-Tab scrollt nur, wenn er bei
  sehr großer Schrift nicht passt. **Balance:** Mit den neuen Spannen gewinnt ein Neuling mit gleichem Wochenaufwand
  22,6 % gegen den Veteranen (Ziel bisher 30 %, Test jetzt ≥ 20 %); mit Glück +10 % je Rekord wären es 29 %.
  Notification-Statusleiste: Android färbt das kleine Symbol immer einfarbig ein, deshalb bleibt dort die Kopf-Silhouette;
  das farbige Gesicht kommt als großes Bild daneben.
- **2.0.0 E7 Name und Icon:** In Sätzen steht „die App“ statt des Namens, wo „body.fit()“ holprig wäre; als Produktname
  (Update-Hinweis, Backup-Fehler, Feedback) steht „body.fit()“. Der Ordner heißt weiter `Download/GymLog`, weil dort
  die alten Backups und APKs liegen. Das Icon füllt den sichtbaren 72-dp-Kreis bis 3 dp vor dem Rand (= 66-dp-Safe-
  Zone), das Gesicht in der Mitte; unter 2 Bildschirmpunkten pro Sprite-Pixel wird weich verkleinert, darüber scharf.
  README, die Release-Titel in `scripts/release*.sh` („GymLog $VERSION“) und den Titel des Google-Formulars ändert der
  Mensch.
- **2.0.0 E6 Austausch:** Beim NFC-Austausch ist das eigene Handy sofort „bereit“ (Karte), „Ich scanne“ wechselt in
  den Lesemodus. Die Karte antwortet nur, solange die NFC-Seite offen und die App im Vordergrund ist (beim Pausieren
  aus, beim Zurückkehren wieder an), sonst mit „nicht gefunden“. `requireDeviceUnlock` ist an. Der
  Google-Code-Scanner bringt `ACCESS_NETWORK_STATE` mit; das Recht wird entfernt, weil die Play-Dienste das Modul mit
  ihren eigenen Rechten laden (CLAUDE.md Regel 6: keine weiteren Berechtigungen). Ein Kampf mit einem fremden Code
  wird wie ein Übungskampf beim Start gespeichert. Beim NFC-Tausch schließt sich die NFC-Seite, damit „Fertig“ im
  Kampf zurück in den Roboter-Tab führt. Die Auswahl „Kämpfen“ gibt den Riverpod-Zugriff der Roboter-Seite weiter
  (nicht den des Blatts), sonst bräche „Nochmal“ nach dem Schließen des Blatts.
- **2.0.0 E5 Balancing:** Der Simulator hat die Startwerte aus `docs/ROBOTER.md` verschoben, damit die Zielbänder halten
  (Neuling gegen Veteran ≥ 30 %, Spezialist gegen Allrounder 35–65 %):
  - Stärke ab 5/15/30 % statt 10/25/40 %, gleichmäßiges Training ergibt also 3 statt 2.
  - Präzision 72 % + 1 % je Woche bis 78 % statt 65 % + 2,5 % bis 85 %; Leben höchstens +2 statt +3.
  - Zielsensor +5 % statt +10 %; Tempo ±1 % je Punkt statt 1,5 %.
  - 4 statt 2 Startpunkte, damit auch ein neuer Roboter beide Steckplätze füllen kann.
  Der Robotercode kam aus E6 nach E5, weil das Tagebuch beide Roboter speichern muss, um einen Kampf erneut abzuspielen.
  „Kämpfen“ steht direkt unter der Bühne (statt am Ende der Seite), damit es ohne Scrollen erreichbar ist. Ein Kampf
  wird beim Start gespeichert, Abbrechen macht ihn also nicht ungeschehen. „Panzerschrank“ heißt „Panzerkiste“ (Namen
  höchstens 12 Zeichen).
- **2.0.0 E4 Roboter-Daten:** Der Roboter wird beim Öffnen der Datenbank mit der App-Uhr gebaut (in Tests beim ersten
  Zugriff des Repositorys), nicht in der Migration selbst – so zählen Skillpunkte ab dem ersten Start mit 2.0. Beim
  Einspielen eines Backups vor Format 12 und bei Demo-Daten bleiben Roboter und Kampf-Tagebuch erhalten; ein Backup ab
  Format 12 ersetzt beide; „Alle Daten löschen“ (DEV) löscht sie, beim nächsten Öffnen entsteht ein neuer Roboter. Statt
  eines Dialogs beim ersten Öffnen bittet eine Karte oben im Tab um einen Namen, bis einer vergeben ist (stört nicht
  und bleibt sichtbar). Ohne eigenes Programm folgt der Roboter dem Standard (stärkste Attacken); ein eigenes Programm
  bleibt, bis „Standard“ getippt wird. Aktionen gesperrter Module werden zu „Abwarten“. Freischalten fragt nach, weil
  Punkte nicht zurückkommen. Die Lackierung ist ohne Wahl die beste freigeschaltete.
- **2.0.0 E3 Pixel-Roboter:** Statt jedes Teil komplett als Text-Raster zu zeichnen, entstehen die Teile aus einfachen
  Formen (Rechtecke, Ellipsen) in einem Pixelraster; Umriss (1 Pixel) und Schattierung kommen automatisch, Details
  (Gesicht, Lüftungsschlitze, Nieten, Kolben, Batteriezellen) sind kleine Text-Stempel. So passen alle 729 Kombinationen
  sicher zusammen und sind symmetrisch; das Ergebnis ist trotzdem ein reines Pixelraster (`composeRobot`), einzelne Teile
  lassen sich später durch handgezeichnete Raster ersetzen. Die Beschriftungen sitzen in drei festen Plätzen je Seite,
  die Linien laufen schräg zum Körperteil (sonst überlappen Rücken/Brust/Rumpf). Im Dunkelmodus bekommt der Roboter einen
  hellen 1-Pixel-Rand, weil der dunkle Umriss sonst im Hintergrund verschwindet. Detaillierte Version (72 × 96): je
  Sprite-Pixel eine ganze Zahl physischer Pixel (Breite ca. 56 % des Tabs), damit die Pixel scharf bleiben. Bis zur Auswahl in E4 trägt der Roboter
  automatisch die beste freigeschaltete Lackierung. Die Leerlauf-Animation pausiert, solange der Tab nicht sichtbar ist
  oder Animationen in Android abgeschaltet sind.
- **2.0.0 E2 Spielwerte:** Die Stärke folgt dem auf ganze Prozent gerundeten Anteil, damit Beschriftung und Stärke nie
  widersprechen (9,5 % zählt als 10 % → Stärke 2). Tempo = alle Arbeitssätze ÷ alle Minuten der Trainings mit ≥ 12
  Sätzen im Fenster. „Lädt“ gilt, solange seit dem Ende einer Pause (eine ganze Woche ohne Training) weniger als 2
  Trainings gemacht wurden; nur „Notstrom“ schwächt im Kampf. Gleich verteilte Regionen haben alle denselben Rang, ein
  ausgewogen trainierter Roboter ist bei langer Serie also überall massiv. Das Baudatum des Roboters (Start der
  Skillpunkte) kommt mit der Tabelle `robot` in E4; bis dahin zeigt der Tab 2 Startpunkte und die Zahl der Rekorde mit
  Skillpunkt-Wert aus der ganzen Historie. Der Hinweis „ohne Kategorie“ zählt nur Übungen, die im Fenster trainiert
  wurden.
- **2.0.0 E1 Verlauf in der Statistik:** „Gesamt“ bleibt Startseite der Statistik, „Verlauf“ ist der letzte Reiter. Der
  Zeitraum-Wähler gilt nicht für die Verlaufsliste und wird dort ausgeblendet. Hat die Statistik keine Daten, aber der
  Verlauf Einträge (Trainings, aus denen alle Übungen entfernt wurden), zeigen die drei Statistik-Reiter den Leerhinweis
  und der Verlauf die Trainings – sonst wären sie nicht mehr erreichbar. Das Tab-Symbol des Roboters ist ein eigener
  12 × 12-Pixel-Kopf (`RobotIcon`); E3/E7 leiten Sprite und App-Icon davon ab.
- **1.8.1 lbs → kg:** Keine Formel trifft alle 15 Aufdrucke des Gerätestapels (Foto 1.12.2026): Exakt gerundet ergibt
  85 lbs 39 und 160 lbs 73 kg, aufgedruckt sind 38 und 72; Rundung mit 0,45 kg/lbs, 2,2 lbs/kg oder Abrunden passt an
  anderen Stellen nicht. Daher fest die Aufdrucke für 25–235 lbs (15er-Schritte), sonst wie bisher gerundet. Bereits
  gespeicherte Sätze mit 39/73 kg bleiben unverändert (Nutzerdaten); „+“/„−“ von dort aus landet auf 38/72 bzw. der
  nächsten echten Scheibe.
- **1.8.1 Sprüche (auf Wunsch je Erinnerung, nicht je Training):** Zeile = Position der Erinnerung in der endlosen
  Folge aller Trainingszeiten der aktiven Pläne (Wochentag + Uhrzeit), gezählt ab Montag 5.1.2026, modulo Anzahl. So
  bekommt jede Erinnerung den nächsten Spruch, auch wenn ein Training verschoben wurde oder ausfiel, ohne gespeicherten
  Zähler. Ändern sich die Trainingstage, springt die Folge einmal an eine andere Stelle. Vorher bestimmte die
  Erinnerungs-ID den Spruch; ihre Tagesschritte von 1000 trafen bei 32 Sprüchen nur 4.
- **1.8.1 Körperwerte:** 7-Tage-Durchschnitt über die Messungen des jeweiligen Werts (Tage ohne Messung zählen nicht).
- **1.8.0 Feedback:** Regel 6 vom Menschen freigegeben (15.11.2026): die App sendet nach „Senden“ per HTTPS-POST an
  `docs.google.com/forms/d/e/<ID>/formResponse` (öffentliches Formular „GymLog Feedback“, Felder im Code in
  `lib/domain/feedback.dart`; nicht geheim). Angekommen = HTTP 200 (fehlendes Pflichtfeld oder geändertes Formular gibt
  400). Inoffizieller, aber stabiler Weg; Rückfall „Im Browser öffnen“ (vorausgefüllt, Text auf 1.200 Zeichen gekürzt).
  Entscheidungen: „Feedback geben“ auf der Seite „Version, Updates und Feedback“ (vorher „Über“; auf Wunsch des
  Menschen zusammengelegt, damit es nicht noch eine Einstellungsseite gibt); in der
  echten und der DEV-App; App-Version, Kanal und Android-Version gehen immer mit und stehen sichtbar darüber (keine
  persönlichen Daten, für die Auswertung nötig). Entwurf als kleine JSON-Datei im App-Dokumentenordner (keine
  Datenbank-Migration), gelöscht nach Ankommen. Text höchstens 2.000 Zeichen. Abholen: `scripts/feedback-pull.sh`
  (Adresse in `.local/feedback-csv-url`, Ausgabe in `docs/feedback/`, beides in `.gitignore`); Auswertung nach
  CLAUDE.md, Arbeitsweise 6.
- **1.7.1 Graues Feld über der Tastatur (Ursache gefunden mit den Screenshots des Menschen):** Kein Autofill, sondern
  ein Layoutfehler: `HomeShell` legte `MediaQuery.removePadding` mit dem Kontext *außerhalb* seines Scaffolds um die
  Tabs. Das brachte die Tastaturhöhe (`viewInsets`) zurück, die der Scaffold schon abgezogen hatte; jede Seite darin
  (Körper, Training, Verlauf …) schrumpfte ein zweites Mal um die Tastaturhöhe – ein leerer Streifen über der Tastatur,
  bei allen Eingaben, wohl seit dem „Training läuft“-Balken (1.0.x). Behoben mit einem `Builder` (Kontext im Scaffold);
  Regressionstest mit simulierter Tastatur. Der erste Versuch (Autofill und Vorschläge in Zahlenfeldern aus) bleibt,
  schadet nicht, war aber nicht die Ursache.
- **1.7.0 Körperwerte:** Muskelanteil, Körperfett und Körperwasser in % (wie die Waage sie zeigt, „Anteil“), Knochenmasse
  in kg; je Tag am Gewichtseintrag (Gewicht bleibt Pflicht, eine Waage misst es immer mit). Plausibel: 1–99 % bzw.
  0,1–20 kg, eine Nachkommastelle. „Weitere Werte“ ist zugeklappt (Standard nur Gewicht); zugeklappt speichern lässt
  vorhandene Werte des Tages stehen, aufgeklappt ersetzen die Felder sie. Bearbeiten in der Liste ändert nur das
  Gewicht. Diagramm-Chips nur für Werte mit mindestens einer Messung; Kennzahlen dieser Werte ohne 7-Tage-Mittel
  (seltener gemessen). Schema 11 (vier Spalten), Backup-Format 11, CSV-Spalten `muscle_pct, fat_pct, water_pct,
  bone_kg`.
- **1.7.0 Ansicht Gerätehalterung:** Einstellung `training_layout` (Standard/Gerätehalterung). Die Pausenleiste ist ein
  einziges Widget, das per GlobalKey zwischen unten (Standard, andere Tabs) und oben im Training (Gerätehalterung)
  wandert – so bleibt der an Android übergebene Pausen-Alarm erhalten und es gibt nie zwei Leisten. In der aktiven
  Übung: Name, Vorschlag, Eingabe, „Satz speichern“, dann Letztes Mal, Sätze, Rekord, „+1 Satz“/„Überspringen“,
  Notiz. Navigationsleiste und „Beenden“ bleiben, wo sie sind.
- **1.6.3 Berechtigung „Geräte in der Nähe“:** Die DEV-App (nicht geschrumpft) fragte, die echte App (vom Flutter-Plugin
  für „release“ mit R8 geschrumpft) nicht. Den Release-Build kann ich im Container nicht bauen (Regel 2), die genaue
  Ursache im Plugin ist daher nicht belegt. Lösung unabhängig davon: GymLog prüft und fragt selbst über
  `MainActivity` (`bluetoothGranted`, `requestBluetooth`, Ergebnis granted/denied/blocked); „blocked“ (dauerhaft
  abgelehnt, Android fragt nicht mehr) → Hinweis mit „Einstellungen öffnen“ (App-Details). Zusätzlich
  `android/app/proguard-rules.pro` mit Keep-Regel für universal_ble (wirkt nur im Release).
- **1.6.3 Garmin-Benachrichtigungen beim Puls-Übertragen:** Keine App-Lösung – ob die Uhr Benachrichtigungen zeigt,
  entscheidet Garmin. Hinweis an den Menschen (nicht verifiziert): Statt des Modus „Herzfrequenz übertragen“ eine
  Aktivität (z. B. Krafttraining) mit „HF während Aktivität übertragen“ starten; dann gilt die Einstellung
  „Benachrichtigungen während der Aktivität“ in Garmin Connect.
- **1.6.3 Übungs-Rekord (Entscheidung des Menschen: live):** Maß Volumen / Gesamt-Wdh / Gesamtzeit der Übung je
  Training (Arbeitssätze); strikt größer als jedes frühere Training, das erste zählt nie. Taucht eine Übung zweimal in
  einem Training auf, zählt die Summe. Bei Stufen-Geräten ohne kg heißt das Maß „Stufe × Wdh“. Die Satz-Rekorde
  (Label am Satz) entfallen im Training, im Verlauf und in der Zusammenfassung; der Tab Rekorde zeigt weiter die
  Bestwerte je Satz. Vibration einmal 400 ms beim Satz, der den Rekord überschreitet (Ausnahme zur Regel „nur Timer
  vibrieren“ aus 1.3.1, so gewählt).
- **1.6.3 Steigerung (Entscheidung des Menschen):** Alle Arbeitssätze gleich (Gewicht und Wdh bzw. Dauer, > 0) →
  ein Schritt mehr, auch ohne Ziel und auch unter dem Ziel; sonst wie bisher „alle Ziel-Wdh erreicht“. Mindestens so
  viele Sätze wie geplant. Die Begründung steht unter dem Vorschlag.
- **1.6.3 Vibrationsstärke:** 0–100 % in 10er-Schritten, Standard 100 %; alle Vibrationen (Pausenende, Zeit um,
  Warnung, Rekord, Alarm im Hintergrund) nutzen die Amplitude 255 × Stärke. Handys ohne Amplitudensteuerung
  vibrieren immer gleich stark (nur 0 = aus wirkt). Schema 10 fügt `app_settings.vibration_strength` hinzu (aus →
  0 %, an → 100 %); `vibration_enabled` wird mitgeführt (für ältere Backups/Versionen). Backup-Format 10.
- **1.6.2 Installieren der Update-APK (Entscheidung des Menschen):** Android fragt die App, die die Installation
  startet. Die System-Benachrichtigung „Download abgeschlossen“ startete sie über den Medienspeicher
  (`com.android.providers.media`), dem man das nicht erlauben kann. Deshalb zeigt der Download-Manager nur noch den
  Fortschritt; am Ende zeigt GymLog eine eigene Benachrichtigung „Update geladen“ (Empfänger für
  `DOWNLOAD_COMPLETE`, nur vom System-Download-Dienst zustellbar), die – wie „Ordner GymLog öffnen“ – den Ordner
  `Download/GymLog` in der System-App „Dateien“ öffnet (sie zeigt den Unterordner direkt; Files by Google kann das
  nicht, vom Menschen getestet, daher weggelassen), ohne sie die Download-Liste. Dafür stehen beide Ansichten unter
  `<queries>` im Manifest (keine Berechtigung). Kachel- oder Listenansicht stellt der Nutzer in „Dateien“ ein. Der Dateimanager muss das Installieren einmal erlauben; ein Satz auf der Update-Seite sagt das (der
  eigene Einstellungs-Knopf entfiel auf Wunsch).
- **1.6.2 Dateiname der Update-APK:** `gymlog-<Version>.apk` (z. B. `gymlog-1.6.2-dev.53.apk`). Ein vorhandener
  Download zählt nur als „schon da“, wenn URL **und** Name passen – die DEV-Release hat immer dieselbe URL, deshalb
  hielt GymLog die alte `gymlog-dev.apk` für die neue (Fund am Handy). Alte Downloads mit anderem Namen werden vor dem
  neuen gelöscht.
- **1.6.2 Alte APK unter neuem Namen (Fund am Handy):** `gymlog-1.6.2-dev.56.apk` enthielt noch dev.55. Ursache:
  Die feste Adresse der DEV-APK (`…/releases/download/dev/gymlog-dev.apk`) lieferte nach einem neuen Upload noch eine
  Weile die vorige Datei (Cache bei GitHub), während die API schon dev.56 meldete. Jetzt lädt GymLog über die
  Asset-Adresse der API (`api.github.com/repos/…/releases/assets/<id>`, mit `Accept: application/octet-stream`; neu für
  jeden Upload). Zusätzlich liest GymLog nach dem Download die Version aus der APK (Kopie im Cache,
  `getPackageArchiveInfo`); passt sie nicht, wird die Datei gelöscht und die Seite bzw. eine Benachrichtigung sagt
  „GitHub hat noch die vorige Version geliefert, in ein paar Minuten erneut versuchen“. „Erneut versuchen“ fragt
  GitHub dann neu. Der Browser-Download nutzt weiter die feste Adresse.
- **1.6.2 Info zum Boxplot:** Ausnahme von den kurzen Info-Texten – auf Wunsch ausführlicher (Kasten, Median,
  Whisker, Ausreißer, min./max., Vergleich). Die Texte der Benachrichtigung kommen beim Start des Downloads aus Dart (`strings_de.dart`).
- **1.6.2 Boxplot:** Kasten = 1. bis 3. Quartil der Zeit, Strich = Median, Whisker bis zum letzten Wert innerhalb von
  1,5 Kastenlängen, Werte darüber hinaus als Ausreißer-Punkte; „min./max.“ beschriftet (max. des Trainings rot).
  Rechts dasselbe für den Durchschnitt der früheren Trainings des Plans (Min/Max über alle zusammen).
- **1.6.2 Auswahlknöpfe:** Die gewählte Option ist überall blau (Primärfarbe) statt im fast grauen Standard; im Thema
  gesetzt, gilt also auch für Zeitraum, Design, Gewichtsschritte usw.
- **1.6.1 Zonen nach Laktatschwelle (Entscheidung des Menschen):** Statt des Maximalpulses wird der
  Laktatschwellen-Puls (LSHF) eingetragen; Zonen wie Garmin „%LSHF“: Untergrenzen 57/67/79/90/101 %, Zone 5 bis 113 %,
  gerundet, Obergrenze = nächste Untergrenze − 1; überall „Zone“. Schema 9 fügt nur `app_settings.hr_threshold` hinzu;
  `hr_max` bleibt ungenutzt stehen (keine destruktive Migration). Die LSHF lässt sich nicht aus dem Maximalpuls ableiten
  und muss nach dem Update einmal eingetragen werden; bis dahin keine Zonen, Belastung oder Zonen-Pulsziele. Die
  Spalte `exercises.hr_target_range` und der Backup-Schlüssel `hrTargetRange` behalten ihren Namen (bedeuten jetzt die
  Zone). Backup-Format 9.
- **1.6.1 Vorschläge:** Warnung 107 % der LSHF (≈ 95 % des Maximalpulses), Pause „endet wenn Puls unter“ = Ende Zone 1
  (66 %). Werden beim Eintippen der LSHF direkt eingetragen und folgen einer geänderten LSHF, solange sie nicht von Hand
  geändert wurden. Eine Pause gleich dem Vorschlag wird nicht gespeichert (folgt der LSHF).
- **1.6.1 Erholungspuls:** Eine Uhr am Handgelenk misst verzögert; −6 bpm entstand, weil der Puls eine Minute nach dem
  Satz noch höher war. Jetzt: Spitze bis 45 s nach dem Satz gesucht, nur Sätze ab Zone 3, nicht wenn der nächste Satz
  innerhalb der Minute beginnt, und nicht wenn der Puls nach 60 s höher ist als die Spitze. Bereits gespeicherte Werte
  bleiben (die Reihe ist gelöscht).
- **1.6.1 Pausen-Alarm nach dem Beenden:** Ursache: Die Pausen wurden erst nach dem Beenden gestoppt, wenn die
  Trainingsseite schon weg sein konnte; die verdeckte Pausenleiste meinte dann beim Wechsel in den Hintergrund, die
  Pause laufe noch. Jetzt werden Pausen, Alarm und Sperrbildschirm-Countdown vor dem Beenden gestoppt, und ein Alarm
  wird nur gestellt, wenn laut Datenbank ein Training läuft.
- **1.6.1 Update-Download (auf Wunsch des Menschen, CLAUDE.md Regel 6 angepasst):** Androids Download-Manager lädt die
  APK von github.com nach `Download/GymLog`; Fortschritt in der App, Benachrichtigung „Download abgeschlossen“. Vor
  einem neuen Download werden alle früheren APK-Downloads von GymLog samt Datei entfernt, beim App-Start ohne neuere
  Version ebenso. Installieren macht der Nutzer durch Antippen (Benachrichtigung oder „Downloads öffnen“) – kein
  `REQUEST_INSTALL_PACKAGES`, kein Speicher-Recht. Die Hänger bei 25/25 MB kamen vom Browser; ob der Download-Manager sie
  vermeidet, zeigt der Test am Handy. Fehlschlag → „Erneut versuchen“ oder wie bisher im Browser. Vor Android 10 landet
  die Datei im App-Ordner (Anzeige nennt trotzdem Download/GymLog; das Handy des Menschen hat Android 12+).
- **1.6.1 Backup:** „Backup erstellen“ speichert ohne Rückfrage per MediaStore in `Download/GymLog`
  (`gymlog-backup-….json`, bleibt bei einer Deinstallation erhalten) und sagt, wo die Datei liegt. „Backup teilen oder
  anderswo speichern“ bietet Teilen und „Speichern unter …“. Alte Backups werden nicht gelöscht (klein, mehrere Stände
  sind sicherer). CSV-Export: Auswahl mit „In Downloads speichern“ zusätzlich.
- **1.6.1 Körper:** Die Einträge stehen auf einer eigenen Seite (Kachel „N Einträge“ unter den Kennzahlen); dort Tippen
  = bearbeiten, Wischen = löschen mit Rückgängig.
- **1.6.1 Changelog:** 1.6.0 wurde nie veröffentlicht; ihr Inhalt (mit 1.5.0/1.5.1) steht in [1.6.1].
- **1.6.0 Entscheidungen des Menschen:** keine RR-Intervalle von der Uhr, HRV entfällt; Warnung im Puls-Profil (Körper),
  rot + Vibration höchstens alle 2 min; Pause nach Puls: Puls oder Zeit, was zuerst kommt, Grenze im Profil (Ende
  Bereich 1); Cardio: Bereich = innerhalb, bpm = mindestens; Erholungspuls, Wochenbelastung und Kalorien in
  Zusammenfassung/Verlauf und Statistik, mit Info-i. „Bereich“ statt „Zone“ (Garmin-Bereiche = % des Maximalpulses,
  klassische Zone 2 = unter der ersten Laktatschwelle, individuell; kurz recherchiert).
- **1.6.0 Cardio ohne eigenen Typ:** Typ und Kategorie der Übungen sind in der Datenbank per CHECK auf feste Werte
  begrenzt; ein neuer Wert ginge nur mit neu angelegter Tabelle (Regel 4). Daher: Zeitübung mit Pulsziel.
- **1.6.0 Pulsbereiche:** Garmins Standard (50/60/70/80/90 % des Maximalpulses), gerundet; die Obergrenze eines
  Bereichs ist die Untergrenze des nächsten minus 1. Unter 50 % = „unter Bereich 1“. Andere Garmin-Einstellungen
  (Herzfrequenzreserve, Laktatschwelle) werden nicht nachgebildet.
- **1.6.0 Pause nach Puls:** Wirkt nur im Vordergrund (die Pausenleiste prüft den Live-Puls); im Hintergrund vibriert der
  Alarm zur normalen Pausenzeit. Mindestpause 30 s, damit der Puls direkt nach dem Satz nicht zählt.
- **1.6.0 Erholungspuls:** Je Satz Spitzenpuls im Satzfenster, dann der Wert ±6 s um 60 s später; nur Sätze ab 70 % des
  Maximalpulses (ohne Profil alle). Beim Beenden aus dem Puffer berechnet und gespeichert (später nicht mehr möglich,
  weil die Reihe gelöscht wird).
- **1.6.0 Kalorien und Belastung:** Werden bei der Anzeige aus den gespeicherten Zusammenfassungen und dem aktuellen
  Profil berechnet (ändert man den Maximalpuls, ändern sich Bereiche und TRIMP rückwirkend). Kalorien brauchen
  Körpergewicht (Eintrag am nächsten zum Trainingstag), Geburtsjahr und Geschlecht; Keytel ist für Ausdauer ermittelt
  und beim Krafttraining nur ein Richtwert.
- **1.6.0 Warnung:** Vibration nur im Vordergrund und nur mit eingeschalteter Vibration; die rote Anzeige immer.
- **1.6.0 Wiederherstellen eines Backups:** Der gespeicherte Pulsmesser (Gerätezustand) bleibt erhalten.
- **1.6.0 Changelog:** 1.5.0 und 1.5.1 wurden nie veröffentlicht; ihr Inhalt steht in [1.6.0].
- **1.5.1 Entscheidungen des Menschen:** Puls rechtsbündig vor dem Griff der aktiven Übung; nur Zusammenfassungen
  speichern, während des Trainings ein Puffer in der Datenbank, der am Ende gelöscht wird; kompakte Kurve (1 Wert/min)
  bleibt; Violinplot gegen den Durchschnitt desselben Plans; HRV entfällt (Annahme: keine oder ungenaue RR-Intervalle),
  nur der Hinweis beim Testen; Zonen, Maximalpuls, Cardio-Typ, Pause nach Puls, Erholungspuls, Wochenbelastung,
  Kalorien und Warnung folgen in 1.6.0 (Roadmap). Statistik-Tabs „Gesamt | Übung | Rekorde“.
- **1.5.1 Satzfenster:** Ein Satz hat keine Startzeit. Angenommen: bei Zeitübungen die Dauer, sonst die Minute vor
  „Satz speichern“, aber nicht vor dem vorigen Satz derselben Übung. Ø über den Satz, Spitze bis 20 s danach (der Puls
  steigt nach dem Satz noch). Je Übung vom Beginn des ersten bis 20 s nach dem letzten Satz.
- **1.5.1 Zusammenfassung:** Zeitgewichtet: jeder Wert zählt bis zum nächsten, höchstens 5 s (längere Lücken =
  Verbindung weg). Verteilung als Sekunden je bpm, Kurve als Mittel je Minute seit Trainingsbeginn; beide als kurzer
  Text gespeichert (`"100:10,120:9"`, `"107,,150"`). Werte nach dem Trainingsende zählen nicht.
- **1.5.1 Puffer:** Alle 10 s gesammelt geschrieben (höchstens 10 s gehen verloren, wenn die App hart beendet wird);
  Werte, die nach dem Beenden eintreffen, werden verworfen. Ein laufendes Training behält seinen Puffer auch im Backup.
- **1.5.1 Migration (Schema 7):** Die Zeitreihen der beendeten Trainings aus 1.5.0 werden beim Update in
  Zusammenfassungen umgerechnet und gelöscht – ausdrücklich gewünscht, nur abgeleitete Werte; der Puffer eines laufenden
  Trainings bleibt.
- **1.5.1 Vergleich im Violinplot:** Jedes frühere Training zählt gleich viel (Verteilungen erst normiert, dann
  gemittelt), egal wie lang es war.
- **1.5.1 Changelog:** 1.5.0 wurde nie veröffentlicht; sein Abschnitt steht in [1.5.1].
- **1.5.0 Weg zum Puls:** Bluetooth-Übertragung der Uhr (Standard-Herzfrequenzdienst), entschieden vom Menschen nach dem
  Test, dass seine Garmin als Pulsmesser erscheint. Live, offline, ohne Garmin-Konto; nur Herzfrequenz. Funktioniert
  genauso mit Brustgurten. Health Connect und Connect IQ bleiben spätere Möglichkeiten.
- **1.5.0 Android 12+:** Vorher bräuchte Bluetooth-Suche die Standort-Berechtigung; die will GymLog nicht. Auf älteren
  Handys erklärt die Seite das, der Rest der App läuft wie bisher. Die Android-Version kommt über einen kleinen Kanal
  aus `MainActivity` (`de.gymlog.app/device`).
- **1.5.0 Aufzeichnung:** Nur während eines laufenden Trainings und nur mit gespeichertem Pulsmesser. Ein Wert wird sofort
  gespeichert, danach höchstens alle 5 s (eine Stunde ≈ 720 Zeilen, das Backup bleibt klein). Werte mit „kein
  Hautkontakt“ und außerhalb 20–255 werden verworfen. Verbindung verloren → neuer Versuch alle 5 s, solange das Training
  läuft. Läuft GymLog im Hintergrund weiter (Display aus), wird weiter aufgezeichnet, solange Android den Prozess lässt;
  einen Vordergrunddienst (weiteres Recht) gibt es dafür nicht. Während eines Trainings sind Suche und Test gesperrt,
  damit nur eine Verbindung zur Uhr besteht.
- **1.5.0 Gespeicherter Pulsmesser:** Bluetooth-Adresse und Name in den Einstellungen (Schema 6), wie „Berechtigung
  gefragt“ Gerätezustand: nicht im Backup. Pulswerte sind Nutzerdaten: im Backup (Format 6) und im CSV-Export.
- **1.5.0 Anzeige:** Ø/Max und Kurve auf eine Minute genau gemittelt (höchstens 150 Punkte); keine Auswertung pro Satz
  (die Zeitfenster der Sätze sind nicht eindeutig) – das ginge später.
- **1.5.0 Release-Build:** Das Plugin bringt keine eigenen R8-Regeln mit; es nutzt aber nur direkt referenzierten Code
  (Pigeon, keine Reflexion). Die DEV-App wird nicht verkleinert und kann das nicht prüfen – daher steht der Puls in der
  echten App auf der Testliste.
- **1.4.0 Entscheidungen des Menschen:** Gruppen in Klammern sind frei benannt (FitNotes kennt nur Supersets und wurde
  für Wechsel „zweckentfremdet“): enthält der Name „Rotate“ → Wechsel (Rotation) mit allen Übungen derselben Gruppe,
  „Set“ → Superset, sonst keine Gruppe. Das Training wird zusätzlich als beendetes Training importiert, damit die Gewichte
  vorbefüllt sind. Vorschau mit Zuordnung je Übung. Sätze mit 0 Wiederholungen werden weggelassen.
- **1.4.0 Datei:** Genau ein Training pro Datei (FitNotes „Training teilen“ als Text); mehrere oder keine Kopfzeile →
  Hinweis statt Import. Datum aus der Kopfzeile (englische und deutsche Monatsnamen, „2nd“/„2.“); unlesbares Datum → das
  Training wird heute importiert. Satzzeilen: „52.5 kgs x 12 reps“, „12 reps“, „00:30“ bzw. „1:02:03“, „20 kgs x 01:00“;
  lbs → kg (auf 0,01 gerundet). Andere Zeilen werden gezählt und in der Vorschau genannt. Dieselbe Übung zweimal →
  eine Übung mit allen Sätzen. Typ: Zeit → Zeitübung, Gewicht → Gewicht × Wdh, nur Wdh → Körpergewicht; Sätze, die nicht
  zum Typ passen, fallen weg.
- **1.4.0 Planziele:** Sätze = Anzahl der Sätze, Wdh./Zeit = häufigster Wert (bei Gleichstand der erste), z. B.
  52,5 × 12, 12, 9 → 3 × 12. Pausen bleiben beim Standard. Gewichte stehen nicht im Plan, sondern kommen über das
  importierte Training („Letztes Mal“, Vorbefüllung).
- **1.4.0 Zuordnung:** Vorgeschlagen wird eine vorhandene Übung mit gleichem Namen, sonst über eine kleine Tabelle
  bekannter FitNotes-Namen (z. B. „Flat Barbell Bench Press“ → „Bankdrücken“, „Cable Crunch“ → „Crunches am Kabel“) –
  nur wenn die Sätze passen (gleicher Typ; Gewicht × Wdh auch als Zusatzgewicht einer Körpergewichtsübung; keine Stufen
  ohne kg; nicht archiviert) und nie zweimal. Neue Übungen heißen wie in FitNotes; ist der Name in GymLog schon vergeben
  (z. B. anderer Typ), mit „(FitNotes)“. Die Kategorie wird aus englischen/deutschen Wörtern im Namen geraten und lässt
  sich in Einstellungen → Übungen ändern.
- **1.4.0 Training:** Am Tag der Datei um 18:00 (lokal), alle 2 Minuten ein Satz (die Datei hat keine Uhrzeiten); liegt
  das nach jetzt (Export von heute), endet es jetzt. Gehört zum neuen Plan; beim Beenden rücken Wechsel wie nach einem
  echten Training weiter (wer z. B. Bankdrücken gemacht hat, hat beim nächsten Mal die nächste Übung des Wechsels).
  Läuft gerade ein Training, lässt sich nur der Plan importieren. Alles in einer Transaktion: bei einem Fehler wird
  nichts gespeichert. Der Plan steht danach ohne Trainingstage da; die Plan-Seite öffnet sich zum Eintragen.
- **1.3.1 Benachrichtigungen der echten App:** Nicht der Kanal: In der Release-APK (geprüft an `dist/gymlog-1.2.2.apk`)
  fehlte das Symbol `ic_notification` ganz – die Ressourcen-Verkleinerung des Release-Builds entfernt alles, was der
  native Code nicht nennt, und das Symbol wird nur aus Dart beim Namen genannt. Ohne gültiges Symbol lehnt Android jede
  Benachrichtigung ab; GymLog fängt den Fehler ab, daher still. Betroffen waren alle Benachrichtigungen der echten App seit
  1.2.1 (Erinnerungen, Update, Sperrbildschirm-Timer); die DEV-App wird nicht verkleinert und hatte das Symbol.
  Abhilfe: `android/app/src/main/res/raw/keep.xml`; ein Test verlangt jedes aus Dart genannte `ic_…` dort, und
  `scripts/release-build.sh` bricht ab, wenn das Symbol in der APK fehlt. Den DEV-Build genauso zu verkleinern, scheitert
  daran, dass Flutter die Verkleinerung des Build-Typs `beta` auf die Plugin-Module überträgt (deren Klassen fehlen dann).
- **1.3.1 Vibration:** Nur noch am Ende von Pause und Countdown einer Zeitübung (der Countdown zählt als Timer; ohne
  Vibration wäre sein Ende bei gesperrtem Display nicht zu bemerken). 3 × 300 ms bei voller Stärke mit 250 ms Pause.
- **1.3.1 Verlauf:** Das Etikett vergleicht wie die Zusammenfassung das Volumen mit dem vorherigen beendeten Training
  desselben Plans; freie Trainings, das erste Training eines Plans und Trainings nach einem ohne Volumen haben keins.
- **1.3.1 Trainingsvolumen:** Ein Balken pro Training im gewählten Zeitraum, gleich breit nebeneinander; Trainings ohne
  Volumen (nur Körpergewicht/Zeit) fehlen, sonst stünden dort leere Lücken.
- **1.3.0 Countdown für Zeitübungen:** Die Richtung (Pfeil ↑ Hochzählen / ↓ Countdown) gilt pro Übung und wird gemerkt
  (Schema 5, additiv: `exercises.timer_countdown`, Standard Hochzählen; Backup-Format 5, ältere Backups → Hochzählen); so
  ist sie für jeden Satz umschaltbar und beim nächsten Training schon richtig eingestellt. Während der Timer läuft, ist
  der Pfeil gesperrt. Die „Standardzeit“ des Countdowns ist der Wert des Dauer-Steppers, also wie bisher vorbefüllt
  (letzter Satz, sonst letztes Training, sonst Planziel); ohne Wert 60 s. Bei 0 stoppt er (keine Überzeit), vibriert wie
  das Pausenende und übernimmt die volle Dauer; „Stopp“ vorher übernimmt die gelaufene Zeit. Gespeichert wird weiter erst
  mit „Satz speichern“. „Start“ beendet eine noch laufende Pause (sonst kämen zwei Alarme in die Quere).
- **1.3.0 Vibration:** Pausenende/Countdown-Ende 500 – 250 – 500 – 250 – 800 ms bei voller Stärke (vorher 3 × 150 ms),
  im Vordergrund und über den Hintergrund-Alarm gleich. „Satz speichern“ 90 ms und Rekord zwei Stöße, jeweils mit dem
  Vibrationsmotor bei voller Stärke statt der Systemhaptik (die hängt von der Haptik-Einstellung des Handys ab und war
  kaum spürbar).
- **1.3.0 Sperrbildschirm:** Ursache, dass der Pausen-Countdown dort fehlte: Der Kanal „Pause“ (1.2.0) war „niedrig“, also
  lautlos, und Android blendet lautlose Benachrichtigungen auf dem Sperrbildschirm standardmäßig aus. Die Wichtigkeit
  eines Kanals lässt sich nicht nachträglich ändern; daher neuer Kanal „Pause und Zeit“ (Standard-Wichtigkeit, ohne Ton
  und Vibration, öffentlich sichtbar), der alte wird beim Start gelöscht. Am Ende eines Countdowns kommt auf dem Kanal
  „Pause vorbei und Zeit um“ (hoch, öffentlich, lautlos – vibriert wird über den Alarm) „Pause vorbei“ bzw. „Zeit um“.
  Beides steuert der bisherige Schalter, jetzt „Timer auf dem Sperrbildschirm“; die Benachrichtigungen kommen auch bei
  ausgeschalteter Vibration. Zurück in der App werden sie entfernt.
- **1.3.0 Scrollen:** Immer wenn während des Trainings eine andere Übung aktiv wird (angetippt, „Wieder öffnen“ oder
  automatisch die nächste), scrollt die Liste ihren Anfang nach oben; beim Öffnen des Trainings nicht. Die letzten
  Übungen der Liste können nicht weiter als bis zum Listenende scrollen, sind dann aber ganz sichtbar.
- **1.2.2 Versionsnummer:** „DEV-App und Updates über GitHub“ als 1.2.2, damit die geplanten 1.3.0 (Automatische Buchung)
  und 1.4.0 ihre Nummern behalten.
- **1.2.2 DEV-Build für GitHub:** Eigener Build-Typ `beta` (Release-Modus, schnell wie die echte App, aber Paket
  `de.gymlog.app.dev`, gelbes Icon, Debug-Schlüssel des Containers, ohne R8-Verkleinerung, weil Flutter seine R8-Regeln
  nur für `release` einträgt). Der Release-Schlüssel aus `.secrets/` wird dafür nie benutzt. Debug- und Beta-Build haben
  denselben Schlüssel und dieselbe Nummerierung (`X.Y.Z-dev.N`, Build `100000 + N`), also gehen Kabel-Installation und
  Update über GitHub in beide Richtungen; 100000 liegt über allen alten DEV-Build-Nummern.
- **1.2.2 Vorab-Release:** Genau eine Release mit Tag `dev`, `prerelease`, nie „Latest“; `release-dev.sh` löscht die
  alte Release und den Tag und legt beide neu an (der Tag zeigt auf den gepushten Commit). `release.sh` und
  `release-dev.sh` holen nur `main` und `v*`-Tags, damit der wandernde Tag nicht stört. Der GitHub-Token
  (fine-grained, nur dieses Repository, Contents: Read and write) liegt auf dem PC unter `~/.config/gymlog/github-token`,
  außerhalb des Projektordners und damit außerhalb des Containers. Derselbe Token dient seit 1.2.2 auch `release.sh`
  (Wunsch des Menschen): Release erst als Entwurf anlegen, APK hochladen, dann veröffentlichen – so sieht weder ein
  Mensch noch die Update-Suche eine Release ohne APK; scheitert ein Schritt, wird der Entwurf gelöscht und `release.sh`
  öffnet wie früher die vorausgefüllte Seite im Browser.
- **1.2.2 Testliste in der DEV-Release:** Der erste `###`-Abschnitt unter „Manuelle Tests am Handy“ in dieser Datei, also
  die neueste Testliste; dazu der oberste Changelog-Abschnitt, solange er „unveröffentlicht“ ist.
- **1.2.2 Update-Suche:** Bei jedem Start der App immer, beim Zurückkehren höchstens einmal pro Minute (die erste
  Fassung mit 15 Minuten fand ein frisch veröffentlichtes DEV-Update beim Öffnen nicht). GitHub erlaubt ohne Konto
  60 Anfragen pro Stunde; deshalb fragt GymLog mit dem ETag der letzten Antwort, und „unverändert“ (304) zählt nicht.
  Abschaltbar wie bisher. Ein bekanntes Update zeigt sich als blauer Punkt am Zahnrad (jeder Tab) und bei „Über“. Die DEV-App vergleicht nur den Zähler N; Versionen ohne Zähler (z. B.
  `flutter run`) bekommen kein Update angeboten. Neu gefundene Version: einmal Benachrichtigung und einmal die
  Update-Seite – aber nicht während eines laufenden Trainings (dann nur Benachrichtigung und Hinweis in den
  Einstellungen). Release-Text und APK-Adresse bleiben nur im Speicher (keine Schemaänderung).
- **1.2.2 Kein Selbst-Installieren:** Die erste Fassung lud das Update selbst und installierte es
  (`REQUEST_INSTALL_PACKAGES`, FileProvider). Play Protect blockierte diese DEV-App beim Installieren aus dem Browser als
  schädlich – das Muster „lädt APKs aus dem Internet und installiert sie“ ist typisch für Dropper, zumal ohne Play Store
  und mit unbekanntem Schlüssel. Daher ausgebaut: „APK herunterladen“ öffnet die APK-Adresse im Browser, der Browser lädt
  sie, der Nutzer tippt die Datei an. Die App hat wieder genau die Rechte von 1.2.1 und nutzt das Internet nur für die
  Abfrage. Fehlt in der Release die APK, gibt es nur „Auf GitHub ansehen“.
- **1.2.2 Release-Text in der App:** Eigener kleiner Markdown-Leser (Domain, getestet) statt eines Pakets: Überschriften,
  Listen, Testlisten-Kästchen, fett, Code, Links als Text. Weggelassen werden die Commit-Liste (`<details>`) und alles
  nach `---` (Installationsanleitung der Release-Seite).

<!-- Entscheidungen, die die Spezifikation offenlässt: Was wurde angenommen, warum? -->

**M0**
- **Build-Typ `profile` ist ebenfalls eine DEV-App** (`.dev`, „GymLog DEV“, Debug-Signatur). Das Flutter-Gradle-Plugin legt
  `profile` per `initWith(debug)` an, *bevor* `build.gradle.kts` den Debug-Suffix setzt – ohne explizite Konfiguration hätte
  ein Profile-Build die ID der echten App `de.gymlog.app` bekommen.
- **Release-Signatur:** Eigene Task `verifyReleaseSigning` hängt vor `:app:preReleaseBuild` und bricht ohne
  `.secrets/key.properties` mit „Signaturschlüssel fehlt – siehe README, Schritt 4“ ab; kein Fallback auf den Debug-Key.
  Verdrahtung per `assembleRelease --dry-run` geprüft. Ein echter Release-Build wurde nicht ausgeführt (`.secrets/` tabu).
- **`INTERNET`** steht nur im Debug-/Profile-Manifest der Flutter-Vorlage (für Hot Reload/Debugger nötig). Das zusammengeführte
  Release-Manifest enthält nur `VIBRATE` und `de.gymlog.app.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (automatisch von
  AndroidX Core, interne Signatur-Permission, keine Nutzer-Berechtigung). Ein Test sichert das Haupt-Manifest ab.
- **Version:** `0.x` bis M9 (dann `1.0.0`), Build-Nummer +1 je Meilenstein. M0 = `0.1.0+1`.
- `cupertino_icons` aus der Vorlage entfernt (nur Android, ungenutzt).
- **Farben:** `ColorScheme` hell/dunkel von Hand. Im Dunkelmodus ist `primary` ein helleres Blau (`#82AEF0`) für Text/Icons;
  Hauptaktionen (`FilledButton`) sind in beiden Modi Scheibe Blau `#1F5FBF` mit Weiß. Zusätzliche Semantikfarben
  (Erledigt, Pause, Rekord, aktive Kante) als `ThemeExtension` `GymColors`. Alle Paare per Test auf WCAG-Kontrast geprüft.
- **Weiß auf Scheibe Grün** hat nur 4,25:1 → auf grünen Flächen nur große bzw. fette Schrift (≥ 3:1-Regel), z. B. „Pause vorbei“.
- **Schriften:** Barlow 400/500/600/700, Barlow Semi Condensed 500/600/700 (aus `google/fonts`, OFL). Beide haben `tnum`;
  ein Test misst, dass alle Ziffern gleich breit sind. Lizenz unter `assets/fonts/OFL.txt`, auch in der Lizenzseite registriert.
- `themeMode` ist bis zur Einstellungs-Zeile (M1) fest „System“.
- Zahleneingabe (`parseDecimal`) akzeptiert Komma und Punkt, aber keine Tausendertrennzeichen.
- Analyzer zusätzlich mit `strict-casts`, `strict-inference`, `strict-raw-types` und einigen strengeren Lints.
- Unterscheidbares DEV-Launcher-Icon: erledigt in M10 (gelb mit „DEV“).
- Beim App-Start zeigte das Startbild-Theme der Vorlage (`LaunchTheme`) kurz weiße Statusleisten-Symbole auf hellem
  Grund, bis Flutter übernimmt. Erledigt in M10.
- **USB-Debugging im Container:** `/dev/bus/usb` als Bind-Mount plus `device_cgroup_rules: c 189:* rmw` statt `devices:`,
  weil Android sich bei jedem Einstecken mit neuer Gerätenummer anmeldet. Zugriffsrechte über eine udev-Regel auf dem Host
  (`scripts/host-setup-usb.sh`, Gruppe = Host-GID = Container-GID).

**M1**
- **Domain-Modelle sind die drift-Zeilen** (`@UseRowClass`, reines Dart in `lib/domain/models`): kein doppeltes Modell,
  kein Mapping-Code. Enums werden mit den Codes aus §5 gespeichert (`weight_reps`, `full_body` …).
- **Zeitpunkte:** ISO-8601-Text in UTC mit genau Millisekunden (`2026-11-03T17:20:00.000Z`). drift schreibt sonst je nach
  Mikrosekunden unterschiedlich lange Texte, und SQL sortiert dann falsch. Alle Schreibwege gehen über `storageTime()`,
  die `SystemClock` liefert schon Millisekunden.
- **Haltbarkeit:** `foreign_keys = ON`, `journal_mode = WAL`, `synchronous = FULL`; jede Änderung in einer Transaktion.
- **Höchstens eine aktive Session:** Repository prüft (`ActiveSessionExistsException`), zusätzlich eindeutiger Teil-Index
  `sessions_single_active` als letzte Absicherung in SQLite.
- **Eindeutige Namen** (Übungen und Pläne): Leerraum wird bereinigt, max. 60 Zeichen, Vergleich ohne Groß-/Kleinschreibung
  **inkl. Umlaute** im Repository (`nameKey`). Der SQLite-Index `COLLATE NOCASE` faltet nur ASCII und ist nur Absicherung.
  Archivierte Übungen blockieren ihren Namen weiter (sonst Kollision beim Wiederherstellen).
- **Sortierung** von Übungsnamen nach DIN 5007-1 (ä = a, ß = ss), sonst stünde „Übung“ hinter „Zug“.
- **Übung löschen/archivieren** entfernt sie in beiden Fällen aus allen Plänen; mit Trainingshistorie wird archiviert,
  sonst gelöscht. „Wiederherstellen“ fügt sie nicht wieder in Pläne ein. (UI-Hinweis darauf folgt in M2.)
- **Ziel-Sätze:** im Plan 1–10 (§5); in der Session nur ≥ 1, weil „+1 Satz“ (M3) über 10 hinausgehen kann.
- **Sätze:** Gespeichert werden nur die Felder des Typs (`weight_reps`: Gewicht + Wdh; `bodyweight`: Zusatzgewicht,
  Standard 0, + Wdh; `timed`: Dauer + optionales Gewicht). Löschen eines Satzes nummeriert die folgenden neu (1..n).
  Neue Sätze nur in der laufenden Session; Bearbeiten im Verlauf kommt mit M5.
- **Körpergewicht:** 20–400 kg, auf eine Nachkommastelle gerundet, kein Datum in der Zukunft. Gleicher Tag überschreibt
  den Eintrag (gleiche id, `createdAt` bleibt).
- **Einstellungen:** Standard-Sätze 1–10, Pause 0–3600 s, Backup-Erinnerung 0–365 Tage. `lastSelectedPlanId` und
  `sessions.planId` werden beim Löschen des Plans per Fremdschlüssel auf `null` gesetzt. Das Theme folgt jetzt `themeMode`
  (Einstellung dafür in M8).
- **Kein `onUpgrade` in v1:** drift bricht bei unbekannten Upgrades ab, statt Daten anzufassen.
- **Schema-Dump:** `drift_schemas/gymlog/drift_schema_v1.json`. CHECK-Listen der Enum-Codes stehen absichtlich als
  Literale in `tables.dart`, damit alte Dumps eingefroren bleiben; ein Test prüft, dass sie zu den Enums passen.
  `test/data/db/schema_test.dart` vergleicht das Code-Schema mit dem Dump und schlägt fehl, wenn Tabellen ohne Migration
  geändert werden. Generierte Helfer unter `test/data/db/migrations/gymlog/generated/` (und `lib/data/db/database.steps.dart`) sind von der Analyse ausgenommen.
- **Demo-Daten** (deterministisch, Seed 42): 13 Übungen aller Typen (davon „Butterfly“ archiviert, mit Historie), Pläne
  „Oberkörper“/„Unterkörper“, ca. 20 % freie Trainings, 2 ausgelassene Wochen, gelegentlich übersprungene Übungen und
  Session-Notizen, Körpergewicht 82 → ca. 80,5 kg. „Demo-Daten erzeugen“ **ersetzt alle Daten** (auch eine laufende
  Session), Einstellungen bleiben. „Alle Daten löschen“ setzt auch die Einstellungen zurück. Parameter `weeks` (52) für
  den Performance-Check in M9.
- **Dev-Build-Erkennung:** `isDevBuild = !kReleaseMode` (debug und profile sind die DEV-App). `DevTools` verweigert in der
  Release-App zusätzlich selbst den Dienst (`StateError`), nicht nur die UI blendet aus.
- **SQLite-Bibliothek:** `sqlite3` 3.x bindet über einen Build-Hook eine vorkompilierte, per SHA-256 geprüfte
  `libsqlite3.so` beim **Build** ein (im APK für arm64/armv7/x86_64 geprüft). Zur Laufzeit wird nichts geladen.
- `build_runner` 2.17 ignoriert `--delete-conflicting-outputs` (Hinweis beim Lauf); der Befehl aus CLAUDE.md funktioniert trotzdem.
- `scripts/install-dev.sh` weckt das Display nicht: Bei gesperrtem Handy zeigen Screenshots den Sperrbildschirm und sind
  für die Prüfung unbrauchbar. Solche Screenshots werden sofort gelöscht (persönliche Benachrichtigungen).

**M2**
- **„Training starten“ schon in M2** (§6.1 gehört dazu): legt die Session nach Spezifikation an. Bis M3 zeigt der Tab
  eine schlichte Übersicht der laufenden Session (`active_session_placeholder.dart`, wird in M3 ersetzt). „Beenden“ dort
  verhält sich wie §6.3 ohne Sätze: „Keine Sätze erfasst. Training verwerfen?“ → löscht die Session.
- **Ziele beim Hinzufügen aus der Bibliothek:** Sätze = Standard-Satzanzahl, ohne Ziel-Wdh/-Dauer („3 Sätze“); anpassen per
  Tap → „Im Plan bearbeiten“. „Neue Übung anlegen“ fragt die Ziele direkt mit ab (§6.1).
- **Pause:** Im Übungsformular ist sie die Pause der Übung (gilt überall). In „Im Plan bearbeiten“ ist sie die
  plan-spezifische Abweichung, mit „Standard verwenden“ zurück auf die Übung/Einstellung.
- **Optionale Ziele per Stepper** statt Tastatur: „–“ = ohne Ziel; Ziel-Wdh 1–100 (Start 10), Ziel-Dauer in 5-s-Schritten
  (Start 30 s), Pause in 15-s-Schritten 0–10 min. Änderungen im Sheet werden sofort gespeichert (kein „Speichern“-Knopf).
- **„Zuletzt: …“** = Arbeitssätze der letzten abgeschlossenen Session, in der die Übung mindestens einen Satz hatte (egal
  welcher Plan). Formate: `60 kg × 10, 10, 8` (gleiches Gewicht), `60 × 10, 62,5 × 8` (wechselnd), `10, 9 Wdh`
  (Körpergewicht ohne Zusatz), `+10 kg × 8, 7`, `45, 40 s`, `1:30, 1:25 min`.
- **Übungsauswahl:** „Zuletzt verwendet“ = bis zu 6 nicht archivierte Übungen der jüngsten Sessions; enthaltene Übungen
  sind dort und in den Kategorien markiert und gesperrt. Kategorien in der Reihenfolge von §5, danach „Ohne Kategorie“.
  Suche ignoriert Groß-/Kleinschreibung und Umlaute (ü = u). Der Suchtext wird als Name in „Neue Übung anlegen“ übernommen.
- **Typ einer Übung mit Trainingshistorie ist gesperrt** (Formular + Repository), sonst passten alte Sätze nicht mehr zum Typ.
- **Löschen/Archivieren einer Übung** fragt nach und nennt, aus wie vielen Plänen sie entfernt wird.
- **Plan duplizieren** wählt die Kopie aus; wird der ausgewählte Plan gelöscht, ist „Frei“ ausgewählt.
- **Wischen zum Entfernen:** Der Eintrag verschwindet sofort aus der Liste (lokal), die Datenbank folgt; „Rückgängig“ setzt
  ihn mit gleicher id, Zielen und Position wieder ein. Die freie Liste lebt nur im Speicher und wird beim Start geleert.
- `ReorderableListView.onReorder` ist in Flutter 3.47 veraltet → `onReorderItem` (Index bereits korrigiert).
- Screenshots vom Handy werden vor dem Ansehen automatisch geprüft (Hintergrundfarbe der App); alles andere, z. B. der
  Sperrbildschirm, wird ungesehen gelöscht.

**M3**
- **Vorbefüllung §7.1 wörtlich:** Ab Satz 2 gelten immer die Werte des vorherigen Satzes *dieser* Session (Regel 1), auch
  wenn die letzte Session für Satz n andere Werte hatte. Nur Satz 1 kommt aus der letzten Session (Regel 2).
- **Leere Werte** (Gewicht bei `weight_reps` ohne Historie, Wdh/Dauer ohne Ziel): −/+ und „Satz speichern“ öffnen direkt
  die Zahleneingabe statt einer Fehlermeldung. Zahleneingabe: Komma oder Punkt; Dauer als Sekunden („90“) oder „1:30“.
- **Stepper:** Gewicht in Schritten von `incrementKg` (≥ 0; Körpergewicht bis −500 kg Unterstützung), Wdh 1–999, Dauer
  ±5 s. Werte werden sofort im Eingabefeld geführt, damit schnelle Doppel-Taps nicht verloren gehen.
- **Statuslogik:** Speichern in eine offene Übung macht sie aktiv. Ziel erreicht → `done` (+ ggf. `autoActivateNext`).
  „Überspringen“ ist immer möglich und behält vorhandene Sätze. „Übung beenden“ ab 1 Satz. „Wieder öffnen“ → aktiv; ist
  das Ziel schon erreicht, schließt der nächste Satz die Übung wieder (dafür gibt es „+1 Satz“). Satz löschen ändert den
  Status nicht; „Rückgängig“ (5 s) stellt dagegen alle Status exakt wieder her.
- **Als Nächstes:** Ohne aktive Übung wird die erste offene Übung nach der zuletzt abgeschlossenen markiert (blauer Rand +
  „Als Nächstes“), am Ende wieder von vorn.
- **Reorder in der Session:** Erledigte/übersprungene Kacheln haben keinen Griff und behalten ihren Platz; verschobene
  offene Übungen füllen die übrigen Plätze (Regel in `domain/session_rules.dart`, im Repository erneut geprüft).
- **Beenden:** Ohne Sätze → „Keine Sätze erfasst. Training verwerfen?“ (löscht). Mit offenen/aktiven Übungen →
  „N Übungen sind nicht abgeschlossen …“. Beim Beenden: ohne Sätze → `skipped`, offen/aktiv mit Sätzen → `done`.
- **AppBar der Session:** Planname, Timer (32 sp, ohne zusätzliche Systemschrift-Skalierung) und „Beenden“; kein Zahnrad
  (kein Platz auf 360 dp – Einstellungen über die anderen Tabs). Name und Timer teilen sich den Titel, damit auch ein
  13-h-Timer nicht überläuft. Die laufende Session zeigt auf anderen Tabs die Leiste „Training läuft – 42:13“
  (unter 1 h `m:ss`, sonst `h:mm:ss`) und einen Punkt am Training-Symbol.
- **Vergessene Session (> 12 h):** Abfrage beim App-Start und bei Rückkehr in den Vordergrund. „Fortsetzen“ fragt bis zum
  nächsten App-Start nicht erneut. „Beenden“ → Ende = letzter Satz + 5 min (ohne Sätze: Startzeit) → Zusammenfassung.
  „Verwerfen“ mit zweiter Bestätigung.
- **Zusammenfassung:** Übungen = Übungen mit mindestens einem Satz; Volumen gerundet auf ganze kg; Vergleich ±% mit der
  vorherigen beendeten Session **desselben Plans** (fehlt ohne Vorgänger oder bei Vorgänger-Volumen 0). Notiz wird beim
  Tippen (0,6 s verzögert) und bei „Fertig“ gespeichert; Systemzurück = „Fertig“.
- **Plan übernehmen:** Schalter nur, wenn sich Reihenfolge geändert hat oder Übungen hinzukamen. Übernimmt die Reihenfolge
  der Session; neue Übungen mit ihren Session-Zielen (Sätze auf 1–10 begrenzt); bisherige Ziele bleiben.
- **Als Plan speichern** (freies Training): neuer Plan mit den Übungen und Zielen der Session; die Session selbst bleibt im
  Verlauf ein freies Training. Der neue Plan wird für das nächste Training ausgewählt.
- Haptik nach „Satz speichern“ ist best effort; ein Fehler der Vibration zeigt nie eine Fehlermeldung (Satz ist gespeichert).
- Display anlassen, Pausentimer, Vorschlags-Chip, Rekorde und Übungsnotiz in der Kachel folgen mit M4.

**M4**
- **Pausentimer:** gilt nach dem zuletzt gespeicherten Satz der Session (egal welche Übung); Dauer = Pause der
  Session-Übung → der Übung → Standard. Ende = Zeitpunkt des Satzes + Dauer + ±15-s-Anpassungen. Die Anpassungen und
  „Überspringen“ leben nur im Speicher; nach einem Neustart läuft der Timer ohne Anpassungen aus der gespeicherten Zeit
  weiter. Die Leiste liegt über der Tableiste und ist auf allen Tabs sichtbar. Vibration (3 × kurz) nur, wenn die Pause
  in dieser App-Sitzung laufend gesehen wurde, die App im Vordergrund ist und `vibrationEnabled` gilt; „Pause vorbei“
  (grün) 10 s, Tippen blendet sie aus. Anzeige zählt aufgerundet herunter (1:30 … 0:01).
- **Display anlassen:** `wakelock_plus` während einer laufenden Session, wenn `keepScreenOn` gesetzt ist; sonst und beim
  Ende wird es freigegeben.
- **Steigerungsvorschlag:** „alle erfassten Arbeitssätze der letzten Session erreichen das Ziel und es sind mindestens
  `targetSets`“. Grundlage sind die Ziele der aktuellen Session-Übung. Der Vorschlag wird auf die vorbefüllten Werte
  angewendet (Gewicht + Steigerung, +1 Wdh, +5 s) und verschwindet nach Übernehmen oder „×“.
- **Rekorde:** chronologisch nach `completedAt` über alle Sessions; „strikt größer“ als alle früheren Arbeitssätze, auch
  derselben Session; in der Session mit dem ersten Satz der Übung nie. Beim Körpergewicht zählt jede Erhöhung des
  Zusatzgewichts (auch weniger Unterstützung, z. B. −20 → −10 kg). Die Rekord-Labels werden aus der Datenbank berechnet
  (bleiben nach Neustart, verschwinden bei „Rückgängig“). Zusammenfassung: je Übung und Rekordart der beste Wert der Session.
- **Übungsnotiz** in der aktiven Kachel: einzeilig; Tippen öffnet einen Dialog; gespeichert wird an der Übung (gilt überall).
- Geräte-Dienste (`lib/core/device.dart`) sind injizierbar; Tests nutzen Fakes und prüfen Vibration/Haptik/Display-an.

**M5**
- **Verlaufsliste:** nur beendete Sessions, neueste zuerst, Monatsgruppen nach lokalem Startdatum. Sätze = Arbeitssätze
  aller Übungstypen; Volumen nach §7.6 (nur `weight_reps`). Rekord-Pokal, wenn mindestens ein Satz der Session nach §7.7
  ein Rekord war (gleiche chronologische Berechnung wie live; die Markierung kann sich ändern, wenn ältere Sätze
  bearbeitet werden – sie wird immer aus den aktuellen Daten berechnet).
- **Datumsformat** „Di, 3.11.“ wie in §6.4 (intl liefert den Wochentag ohne Punkt).
- **Zeiten ändern:** Start und Ende per Datums- und Uhrzeitauswahl; Ende muss nach dem Start und nicht in der Zukunft
  liegen (Dialog und Repository prüfen). Sätze außerhalb der neuen Zeitspanne bleiben unverändert.
- **Detail:** Sätze antippen → derselbe Ändern/Löschen-Dialog wie in der Session; Löschen nummeriert die folgenden Sätze
  neu. „Aus Training entfernen“ (⋮ je Übung) löscht die Übung samt Sätzen aus dieser Session, mit Rückfrage.
  Notiz wird beim Tippen (0,6 s verzögert) und beim Verlassen gespeichert. Session löschen fragt mit Datum und Planname.

**M6**
- **Zeiträume:** 4 W = heute und die 27 Tage davor; 3 M / 1 J = gleicher Kalendertag 3 bzw. 12 Monate zurück + 1 Tag
  (am Monatsende begrenzt); „Alles“ ohne Grenze. Standard 3 M; die Auswahl wird nicht gespeichert.
- **Kennzahlen:** „Aktuell (Ø 7 Tage)“ = gleitender Durchschnitt am neuesten Eintrag (§7.8); „30 Tage“ = dieser Wert minus
  der Durchschnitt am letzten Eintrag, der mindestens 30 Tage vor dem neuesten liegt (fehlt sonst); Min/Max über die
  Messwerte im gewählten Zeitraum. Der Durchschnitt nutzt immer die ganze Historie.
- **Eingabe:** vorbefüllt mit dem neuesten Wert (eine Nachkommastelle, Komma oder Punkt), 20–400 kg, gerundet auf 0,1.
  Der Datum-Chip zeigt „Heute“ oder das gewählte Datum; die Auswahl erlaubt keine Zukunft und springt nach dem Speichern
  auf „Heute“ zurück. Gibt es für den Tag schon einen Eintrag: „Eintrag vom 3.11. überschreiben?“.
- **Liste:** neueste zuerst; Wischen löscht sofort mit „Rückgängig“ (Eintrag kommt mit gleicher id zurück); Tippen öffnet
  die Zahleneingabe für das Gewicht dieses Tages (das Datum bleibt).
- **Diagramm:** Messpunkte als Punkte, Ø 7 Tage als Linie (Scheibe Blau); mindestens zwei Einträge im Zeitraum, sonst ein
  Hinweis. Achsenbeschriftung nur an Intervallpunkten. Tooltip mit Datum und Wert.

**M7**
- **Performance:** Alle Statistiken zusammen (Kraftindex, Wochenvolumen, Heatmap, Serie, Kategorien, Rekorde und jede
  Übung × Metrik) brauchen mit 1 Jahr Demo-Daten **8,6 ms** pro Durchlauf (Debug/JIT im Test gemessen,
  `test/data/repositories/stats_repository_test.dart` prüft < 50 ms). Daher kein Isolate (`compute`) nötig.
- **Effektive Last (§7.3):** nächstgelegener Körpergewicht-Eintrag zum lokalen Session-Datum, davor oder danach; bei
  gleichem Abstand der frühere. Effektives 1RM ist nur definiert, wenn Körpergewicht + Zusatzgewicht > 0.
- **Kraftindex (§7.5):** Baseline = P der ersten Session (mit definiertem P > 0) der Übung; je ISO-Woche der beste P;
  Fortschreiben bis einschließlich 8 Wochen nach dem letzten Wert, danach fällt die Übung heraus, bis sie wieder trainiert
  wird. Wochen ohne einbezogene Übung werden ausgelassen. Der Zeitraum schneidet nur die Anzeige zu.
- **Übung-Tab:** Auswahl nur aus Übungen mit Daten, vorausgewählt die zuletzt trainierte. Kennzahlen beziehen sich auf den
  gewählten Zeitraum: Bestwert = höchster Punkt, Veränderung = letzter − erster Punkt (+ %), Trainings = Punkte.
  Rekordpunkte (rot) = Wert strikt größer als alle früheren Punkte dieser Metrik (gesamte Historie). Tabelle: die letzten
  10 Trainings im Zeitraum, neueste zuerst. Die gewählte Metrik wird je Übung gemerkt (nur im Speicher).
- **Gesamt-Tab:** Kraftindex und Körpergewicht teilen sich die Zeitachse (Zeitraumbeginn bzw. erste Trainingswoche bis
  heute); Körpergewicht als Ø-7-Linie. Wochenvolumen als Balken (Wochen ohne Training = 0). Heatmap immer die letzten 26
  Wochen, Farbintensität relativ zum höchsten Tag. „Ø Trainings pro Woche“ über den Zeitraum (ab Zeitraumbeginn oder
  erstem Training bis zur aktuellen Woche). Serie: Wochen in Folge mit Training bis jetzt; die laufende Woche ohne Training
  unterbricht sie noch nicht. Trainingsdauer als Punkte je Training; Sätze pro Kategorie als horizontale Balken
  (absteigend, inkl. „Ohne Kategorie“).
- Achsen zeigen nur Intervallbeschriftungen (keine zusätzlichen Min/Max-Labels, die sich sonst überlappen).

**M8**
- **CSV (§8.1):** UTF-8 ohne BOM, CRLF-Zeilenenden, Komma, Punkt als Dezimalzeichen (max. 2 Nachkommastellen, ganze Zahlen
  ohne „.0“), Booleans als `true`/`false`, Enum-Codes aus §5. `exercise_position` 1-basiert; `e1rm_kg` nur für
  `weight_reps` (Epley). `sessions.csv`: `n_exercises` = Übungen mit mindestens einem Arbeitssatz, `n_sets` = Arbeitssätze,
  `volume_kg` nach §7.6. Nur beendete Sessions. Dateiname mit lokalem Datum.
- **JSON-Backup (§8.2):** Feldnamen wie die Modellfelder (camelCase), Zeitpunkte als UTC-ISO-8601 („…Z“), `exportedAt`
  lokal mit Offset wie im Beispiel. Einstellungen werden mit gesichert **und beim Import wiederhergestellt**.
- **Validierung beim Import:** JSON-Objekt, `format`, `formatVersion` 1…unterstützt, alle Felder mit richtigem Typ,
  Enum-Codes, Datumsangaben, eindeutige ids, Namen (Groß-/Kleinschreibung inkl. Umlaute), Körpergewicht-Daten und
  Übung-je-Plan/Session, alle Verweise, höchstens eine laufende Session. Weitere Regeln (z. B. Ziel-Sätze 1–10) prüfen die
  CHECK-Constraints der Datenbank; dann wird die Transaktion vollständig zurückgerollt.
- **Import:** gesperrt während einer Session (auch im Dienst geprüft); vorher Sicherheitskopie des aktuellen Stands als
  Backup-JSON in `Dokumente/safety-copies/` (die 3 neuesten bleiben); danach `replaceAll` in **einer** Transaktion.
  Dateiauswahl ohne Typfilter (manche Android-Dateimanager kennen `.json` nicht); der Inhalt wird geprüft.
- **„Letztes Backup“** wird gesetzt, wenn das Teilen-Menü nicht abgebrochen wurde (Android meldet oft nur „unbekannt“)
  bzw. „Speichern unter …“ eine Datei geschrieben hat. CSV-Export zählt nicht.
- **Backup-Hinweis** in der Zusammenfassung, wenn die Erinnerung > 0 ist und das letzte Backup mehr als so viele Tage
  zurückliegt oder es noch keins gibt („Noch kein Backup erstellt“).
- **Einstellungen:** Standard-Pause in 15-s-Schritten (0–10 min), Backup-Erinnerung 0–365 Tage (0 = aus). Unter „Über“
  zusätzlich „Lizenzen“ (Flutter-Lizenzseite inkl. OFL der Schriften).
- Teilen/Speichern/Datei wählen/Dokumentenordner liegen hinter `FileGateway` (Fake in Tests). Das zusammengeführte
  Release-Manifest enthält weiterhin nur `VIBRATE` (+ interne AndroidX-Berechtigung), geprüft nach Aufnahme der Plugins.

- **M9 – Entscheidungen des Nutzers:** Superset-Sätze **abwechselnd** (A1 → B1 → Pause → A2 → B2 …); Rotation rückt
  **nur weiter, wenn die fällige Übung im beendeten Training mindestens einen Arbeitssatz hatte**; **keine
  Verschachtelung** (eine Übung ist entweder einzeln, im Superset oder in einer Rotation); Supersets **überall**
  (Plan, freie Liste, laufende Session), Rotationen nur in Plänen.
- **M9 Superset-Ablauf:** Nach jedem Satz wird immer die nächste Übung des Supersets aktiv, die den Satz dieser Runde
  noch nicht hat (unabhängig von „Nächste Übung automatisch aktivieren“); nach der letzten Übung einer Runde wieder die
  erste mit offenen Sätzen. Haben Übungen unterschiedlich viele Sätze, läuft die längere am Ende allein (mit Pause
  nach jedem Satz). „Überspringen“/„Übung beenden“ springen zur nächsten Übung mit offenen Sätzen. Ist das ganze
  Superset fertig, gilt wieder die normale Regel (Einstellung `autoActivateNext`). „Rückgängig“ stellt auch die aktive
  Übung wieder her.
- **M9 Pausentimer im Superset:** Pause nur nach dem letzten Satz einer Runde; Dauer = Pause des Supersets, ohne eigene
  Einstellung die Pause der Übung, die die Runde beendet (Session-Übung → Übung → Standard). Weiterhin aus der
  gespeicherten Satzzeit berechnet, also nach Neustart korrekt.
- **M9 Rotation:** Gespeichert sind fällige Übung (`rotationExerciseId`, ohne Fremdschlüssel: ungültig = erste Übung)
  und Zähler. Ins Training kommt nur die fällige Übung; die anderen sind ausgegraut („Später“). „Wechsel nach N
  Trainings“ 1–10. „Als Nächstes trainieren“ (Kachel antippen oder Menü) setzt den Zähler zurück. Freie Trainings und
  Trainings anderer Pläne bewegen die Rotation nicht. Gelöschte Trainings drehen die Rotation nicht zurück.
- **M9 Gruppen bearbeiten:** Neue Gruppe aus mindestens zwei Übungen der Liste, die noch in keiner Gruppe sind; die
  Übungen rücken an die Stelle der ersten und behalten ihre Reihenfolge. „Übung hinzufügen“ im Gruppenmenü fügt eine
  neue Übung aus der Bibliothek ans Ende der Gruppe (bereits enthaltene Einzelübungen: Gruppe auflösen und neu bilden).
  „Aus Superset/Rotation nehmen“ setzt die Übung direkt hinter die Gruppe; bleibt weniger als zwei Übungen übrig,
  wird die Gruppe aufgelöst. Wischen entfernt die Übung wie bisher aus dem Plan (mit „Rückgängig“); eine dabei leer
  gewordene Gruppe wird gelöscht, beim Rückgängig kommt die Übung dann einzeln zurück.
- **M9 Reihenfolge in der Session:** Ein Superset ist als Block verschiebbar, solange keine seiner Übungen erledigt
  oder übersprungen ist; innerhalb des Supersets gelten die bisherigen Regeln (nur offene/aktive verschiebbar). Ein
  Superset in der Session kann nur aus offenen Übungen gebildet werden.
- **M9 Plan übernehmen:** Reihenfolge, Supersets (inkl. Pause) und neue Übungen werden übernommen; Rotationen bleiben
  unverändert an der Stelle ihrer Übung. Plan-Übungen, die in der Session fehlen, rutschen ans Ende – dadurch zeigt die
  Zusammenfassung den Schalter dann auch an (vorher nicht). „Als Plan speichern“ übernimmt Supersets.
- **M9 Backup/CSV:** Backup-Format 2 mit `planGroups`, `sessionSupersets`, `groupId`, `supersetId`; Format-1-Dateien
  werden weiterhin gelesen (ohne Gruppen). Der CSV-Export bleibt wie in §8.1 (keine Gruppenspalten).
- **M9 Verlauf/Statistik:** Sätze werden weiter je Übung gezählt, Supersets/Rotationen ändern keine Kennzahl. Die
  Verlaufsdetails zeigen Supersets nicht als Rahmen.
- **M9 Kraftindex:** wird wie bisher bei jedem Öffnen aus der gesamten Historie berechnet. Wer „Im Kraftindex
  berücksichtigen“ abschaltet, nimmt die Übung damit auch rückwirkend heraus (Info-Text im Formular).
- **M9 Plan-Chips:** Auswahl wird sofort angezeigt und im Hintergrund gespeichert; die Liste zeigt beim Wechsel keinen
  kurzzeitigen Leerzustand mehr. Keine Bestätigungs-Snackbars beim Bilden/Auflösen von Gruppen (sie würden „Training
  starten“ verdecken; der Rahmen zeigt das Ergebnis).
- **M9 Farben:** Superset Orange (hell `#9E420A` auf `#FCE7D8`, dunkel `#F5A066` auf `#3B2A1E`), Rotation Grün
  (Platten-Grün-Familie); Kontraste per Test ≥ 4,5:1. Symbole: Kette (Superset), Kreispfeile (Rotation).
- **Ab 1.0:** Neue Funktionen sammelt der Nutzer in `docs/ROADMAP.md` (Versionen mit Status PLANNED/IN PROGRESS/
  FINISHED); umgesetzt wird eine Version erst auf ausdrücklichen Auftrag. Die Release-App war vor 1.0 nie installiert.
- **Skripte umbenannt (nach 1.0):** `host-setup.sh`, `host-setup-usb.sh` (PC), `phone-connect-wifi.sh`,
  `phone-connect-usb.sh`, `install-dev.sh`, `install-release.sh`, neu `build-release-apk.sh` (APK nach `dist/`).
- **Meilensteine:** Auf Wunsch eingeschoben als M9; der bisherige M9 (Feinschliff, 1.0.0) heißt jetzt M10.

- **M10 Startbild:** `LaunchTheme`/`NormalTheme` mit App-Hintergrund (`#E9ECEF` hell, `#1B1E21` dunkel) als Fenster-,
  Status- und Navigationsleistenfarbe und passend hellen/dunklen Systemsymbolen; Android 12+ zeigt das App-Icon auf
  einem Kreis in Icon-Farbe (sonst wäre die weiße Hantel auf Hellgrau unsichtbar). Kein eigenes Splash-Bild.
- **M10 Launcher-Icons:** eigenes Motiv (Hantel, „Platten und Eisen“). Release: weiß auf Plate Blue; DEV-App
  (debug und profile): Eisen auf Plate Yellow mit Schriftzug „DEV“ – die DEV-Ressourcen liegen in
  `android/app/src/debug/res` und `…/profile/res` und überschreiben nur Icon und Icon-Farbe. Adaptives Icon
  (Android 8+), themed Icon (Android 13+, `mipmap-anydpi-v33`), PNG für Android 7. Erzeugt mit dart:ui ohne
  zusätzliches Paket: `flutter test tool/icons/generate_launcher_icons_test.dart` (außerhalb von `test/`, läuft nicht in
  `check.sh`). `applicationId`, Signatur und Manifest unverändert. Die Release-APK konnte ich nicht bauen (Signatur
  aus `.secrets/`); geprüft per `aapt2` an der DEV-APK.
- **M10 Schriftskalierung:** Android erlaubt bis 200 %. Ziel: bis 200 % kein Überlauf, keine mitten im Wort
  umbrochenen Texte. Ausnahmen bewusst gedeckelt: Statistik-Tabs bei 150 % (drei kurze Wörter), Zahlen der großen
  Stepper/Timer waren schon fest (`NumberStyles`). Bei großer Schrift steht „Rückgängig“ in der Snackbar in einer
  eigenen Zeile (Flutter misst die Aktion ohne Skalierung). Der Test lädt die echten Barlow-Schriften; mit der breiten
  Standard-Testschrift würden Überläufe gemeldet, die es am Handy nicht gibt.
- **M10 Performance** (1 Jahr Demo-Daten, ~170 Trainings, Datenbankdatei mit WAL/`synchronous=FULL`, Container-CPU):
  Satz speichern inkl. Rekordprüfung Median 6 ms (max. 9 ms), Training starten 17 ms, beenden inkl. Rotation 4 ms,
  Session-Ansicht (Details + Rekordlabels) 10 ms, Zusammenfassung 11 ms, Verlaufsliste 40 ms, Statistik laden 38 ms
  + Berechnung 9 ms, „Zuletzt“ 2 ms, Backup laden/kodieren/prüfen 39 ms, CSV 22 ms, Import aller Daten 280 ms. Am Handy
  ist mit dem 3–5-Fachen zu rechnen; alles bleibt unter ~200 ms, Satz speichern unter ~50 ms. Kein Isolate nötig.
  Beobachtung: Verlauf und Statistik rechnen nach jedem gespeicherten Satz im Hintergrund neu, sobald ihr Tab einmal
  geöffnet war (Tabs bleiben erhalten) – mit ~40 ms unkritisch, sonst wäre das der erste Hebel.
- **M10 Leerzustände:** Neu „Noch keine Übungen in diesem Training …“ (leeres freies Training) und „Dieses Training
  enthält keine Übungen mehr.“ (Verlaufsdetail); alle übrigen bestanden schon und sind jetzt gemeinsam getestet.
- **1.0.0 Übungsbibliothek:** Die Liste steht als reines Dart in `lib/domain/exercise_library.dart` (Daten, keine
  UI-Texte, daher nicht in `strings_de.dart`; der Schriftzeichen-Test prüft die Namen mit). Nur eine **neu angelegte**
  Datenbank startet damit (`onCreate`); eine bestehende wird beim Öffnen nie verändert – also auch nicht die DEV-App
  auf dem Handy. Dafür gibt es in Einstellungen → Übungen das Symbol „Standardübungen hinzufügen“: fügt nur Übungen
  hinzu, deren Name noch nicht vergeben ist (Groß-/Kleinschreibung egal, archivierte zählen mit), eigene Übungen
  bleiben unverändert. Keine Schemaänderung, keine Migration. „Alle Daten löschen“ (DEV) leert auch die Bibliothek,
  „Backup wiederherstellen“ und „Demo-Daten erzeugen“ ersetzen sie wie bisher vollständig.
- **1.0.0 Bibliotheksinhalt:** Namen so, wie man sie im deutschen Studio sagt (teils englisch: „Hip Thrust“, „Face
  Pulls“), Gerät in Klammern, wo es mehrere Varianten gibt. Kategorien: Kreuzheben → Rücken, Rumänisches Kreuzheben,
  Hip Thrust und Kickbacks → Beine, Dips → Brust (Bankdips/Trizeps-Dips → Arme), Face Pulls/Reverse Butterfly →
  Schultern, Shrugs → Rücken, Ausdauergeräte (Laufband, Crosstrainer, Ergometer, Rudergerät, Stepper, Seilspringen)
  als Zeitübungen → Sonstiges. Unterstützte Klimmzüge/Dips am Gerät sind keine eigene Übung: Körpergewicht-Übung mit
  negativem Zusatzgewicht. Gewichtsschritte: Langhantel/SZ 2,5 kg, Kurzhantel 2 kg, Maschine 5 kg, Kabel 2,5 kg,
  Kettlebell 4 kg (je Übung änderbar). Keine eigene Pause, keine Notizen; Kraftindex nach Standardregel (Zeitübungen
  nicht). Ungenutzte Übungen beeinflussen Statistik und Kraftindex nicht.
- **Releases auf GitHub (ab 1.0.0):** Entscheidungen des Menschen (2026-11-05): lokal bauen und signieren (Schlüssel
  verlässt den PC nicht, kein GitHub Actions), nur 64-Bit-ARM-APK, Changelog deutsch für Nutzer plus automatische
  Commit-Liste, nur finale Releases, **GitHub-Zugang nur auf dem PC** (nicht im Container, Claude Code kann kein Release
  auslösen). `scripts/release.sh` läuft auf dem PC (bricht im Container ab, erkennt ihn an `/.dockerenv`) und nutzt
  dort git und `gh` des Menschen. Es prüft Branch `main`, sauberen Stand, Stand von GitHub, neue Version/Build-Nummer,
  Roadmap-Status `FINISHED` und den Changelog-Abschnitt, ruft dann per `docker compose exec` im Container
  `scripts/release-build.sh` auf (check.sh, APK bauen, Paket/Version/Architektur/Signatur prüfen). Beim ersten Release
  wird der Fingerabdruck des Zertifikats in `.github/signing-certificate.sha256` gespeichert (öffentlich unbedenklich,
  steht in jeder APK); später bricht der Build bei einem anderen Schlüssel ab. Erst nach „ja“: Changelog-Datum +
  Commits, Commit `chore(release): vX.Y.Z`, annotierter Tag, `git push --atomic` per SSH (`git@github.com:…`, unabhängig
  von der HTTPS-Adresse von origin). Die Release selbst legt der Mensch im Browser an (2026-11-07, Wunsch: nur SSH-Schlüssel,
  keine GitHub CLI): Das Skript öffnet `releases/new` mit Tag, Titel und – bis 6000 Zeichen Adresslänge – dem Text, sonst
  liegt der Text in der Zwischenablage (`wl-copy`/`xclip`) bzw. in `dist/`; die APK wird hineingezogen. Die
  Release-Schnittstelle von GitHub akzeptiert keine SSH-Schlüssel, nur Tokens. Die APK mit
  `--target-platform android-arm64` behält den `versionCode` (anders als `--split-per-abi`); geprüft an einer Debug-APK.
  `release-notes.sh` ist lesend und von Claude Code getestet; `release.sh` und `release-build.sh` darf Claude Code nicht
  ausführen, beide sind nur auf Syntax geprüft. GitHub zeigt Zeilenumbrüche im Release-Text an, daher stehen
  Changelog-Einträge in einer Zeile.
- **1.0.1 Versionen:** 1.0.0 wurde nie veröffentlicht; erste GitHub-Release ist 1.0.1 (Entscheidung des Menschen). Der
  Changelog-Abschnitt [1.0.1] enthält deshalb die komplette Funktionsübersicht plus „Geändert nach dem Test der
  Vorabversion 1.0.0“; einen eigenen Abschnitt [1.0.0] gibt es nicht.
- **1.0.1 Snackbars:** Regel: keine Bestätigung für etwas, das man ohnehin sieht. Geblieben: Fehler, „Alle
  Standardübungen sind schon vorhanden“, „Backup wiederherstellen“ während eines Trainings gesperrt, und Löschen mit
  „Rückgängig“ (Körpergewicht, Übung aus Plan/freier Liste, Training im Verlauf). Entfernt: „Satz gespeichert“ samt
  Rückgängig (Sätze sind jederzeit änderbar; `undoSave` bleibt im Repository), „Gespeichert.“, „Training verworfen.“,
  „Satz gelöscht.“, „… entfernt.“, „Plan … gelöscht.“, „… gelöscht/archiviert.“ (der Dialog sagt es vorher),
  „wiederhergestellt“, „Backup erstellt.“, „Export erstellt.“, „Backup wiederhergestellt.“, „N Übungen hinzugefügt.“.
  Löschen mit Bestätigungsdialog (Satz, Übung aus Training, Plan, Übung) hat keinen Rückgängig-Hinweis; nur das Training
  im Verlauf bekommt zusätzlich zum Dialog „Rückgängig“ (ausdrücklich gewünscht): `SessionRepository.delete` liefert
  alles Gelöschte, `restoreDeleted` fügt es mit denselben ids wieder ein (ein inzwischen gelöschter Plan wird entfernt,
  der Planname bleibt). Ursache für „muss man wegwischen“: Flutter hält Snackbars mit Aktion standardmäßig offen
  (`persist`); jetzt immer `persist: false`, 5 s.
- **1.0.1 „+ Plan“:** Der gelb-schwarze Streifen war Flutters Überlaufmarkierung (nur in der DEV-App sichtbar): Die
  Tastatur des Namensdialogs schrumpfte die Trainingsseite dahinter auf ~126 dp, zu wenig für Plan-Chips und „Training
  starten“. Die Seite hat kein eigenes Textfeld und passt sich der Tastatur nicht mehr an (`resizeToAvoidBottomInset:
  false`); Test mit schrittweise einfahrender Tastatur.
- **1.0.1 Ziehen von Gruppen:** Flutter entscheidet beim Ziehen über Ober- und Unterkante des gezogenen Elements; bei
  einem hohen Superset liegen die in verschiedenen Übungen, der Platz springt hin und her bzw. zurück. Lösung ohne
  eigene Liste: Beim Berühren des Gruppengriffs zeigt die Gruppe nur eine Zeile („Curls Hantel · Curls Seil“); Flutter
  misst das Element erst, wenn sich der Finger etwas bewegt hat, also klein – sie verhält sich dann wie eine einzelne
  Übung. Nach dem Loslassen wieder voll. Test zeigt: ohne die Änderung landet die Gruppe wieder an der alten Stelle.
- **1.0.1 Pausen-Vibration im Hintergrund:** Android lässt Apps im Hintergrund nur für Alarme, Anrufe und
  Benachrichtigungen vibrieren; ein Dart-Timer läuft im Hintergrund außerdem nicht verlässlich. Umsetzung ohne Paket und
  ohne Benachrichtigung: `android/.../RestAlarm.kt` (MethodChannel `de.gymlog.app/rest_alarm`, `AlarmManager.
  setExactAndAllowWhileIdle`, `BroadcastReceiver` vibriert mit Nutzung „Alarm“, gleiches Muster 3 × kurz). Die App plant
  den Alarm nur, wenn sie während einer laufenden Pause in den Hintergrund geht (Vibration und Pausentimer an), und
  hebt ihn beim Zurückkommen auf; war die Pause dann schon vorbei, vibriert die App nicht ein zweites Mal. Permissions:
  `USE_EXACT_ALARM` (Android 13+, bei Installation erteilt, keine Abfrage) und `SCHEDULE_EXACT_ALARM` nur bis
  Android 12 (`maxSdkVersion="32"`); hat der Nutzer exakte Alarme entzogen, kommt ein ungenauer Alarm. CLAUDE.md Regel 6,
  SPEC §3 und der Architekturtest sind angepasst. Wird die App im Hintergrund beendet, vibriert der Alarm trotzdem.
  Nur am Handy prüfbar; Dart-Seite mit Fake getestet.
- **1.0.1 Pause nach „Beenden“:** Riverpod 3 pausiert Provider-Updates für verdeckte Seiten (`TickerMode`). Die
  Zusammenfassung verdeckt die Hauptseite; kam die Meldung „Training beendet“ aus der Datenbank erst danach an (am
  Handy langsamer als im Test), lief die Pausenleiste unsichtbar weiter und vibrierte. Jetzt beendet „Beenden“ bzw.
  „Verwerfen“ die Pausen aller Sätze direkt im Timer-State, und die Vibration prüft diesen State frisch. Test: Pause
  läuft, Seite verdeckt, Pause beendet → keine Vibration (ohne Änderung: eine).
- **1.0.1 Backup-Erinnerung:** Hinweiskarte jetzt in Einstellungen → Daten (gleiche gelbe Karte mit „Backup
  erstellen“), nicht mehr in der Zusammenfassung. Standard 30 Tage nur in `AppSettings.defaults`; die SQL-Spalte behält
  ihren Default 14, weil eine Änderung eine Schemamigration wäre und alle Zeilen ohnehin mit den App-Standards angelegt
  werden. Bestehende Installationen (DEV-App) behalten ihren Wert.
- **1.0.1 Serie:** Logik unverändert (Wochen Mo–So mit mindestens einem Training; eine noch leere laufende Woche bricht
  die Serie nicht, eine ganz ausgefallene schon). Neu: eigene Karte mit großer Zahl und Flammensymbol, „Keine aktive
  Serie“, Hinweis „Trainiere diese Woche, um sie zu halten/eine neue zu starten.“, „Längste Serie: N Wochen · nicht
  aktiv“ bzw. „Deine längste Serie bisher“; `longestStreak` in der Domain. Reihenfolge: Kraftindex, Serie,
  Körpergewicht (immer), Wochenvolumen, Kalender, Dauer, Kategorien.
- **1.0.1 Automatisches Drehen:** Das Hochformat ist nur im Manifest festgelegt (`screenOrientation="portrait"`); eine
  App kann die System-Einstellung „Automatisch drehen“ ohne Sonderrechte gar nicht ändern, GymLog tut es nicht. Vermutlich
  wurde der Drehen-Knopf getippt, den Android in der Navigationsleiste anbietet, wenn das Handy gedreht wird. Keine
  Änderung; bei erneutem Auftreten bitte notieren, wann.
- **1.0.1 Systemschrift:** Läuft laut Handytest; der automatische Test bleibt, weitere Arbeit daran ist nicht geplant.
- **1.1.0 lbs-Scheiben:** Die Werte vom Menschen (38, 45, 59, 66, 100 kg) und seine Vorgaben (lbs-Werte ganzzahlig und
  durch 5 teilbar, kg ohne Komma, 15 lbs pro Scheibe) passen am besten zu: lbs-Werte 10, 25, 40, 55 … (+15), kg = auf
  ganze kg gerundet (85 → 39, 100 → 45, 115 → 52, 130 → 59, 145 → 66, 220 → 100). Vier der fünf Werte stimmen exakt; für
  38 gibt es keine Regel, die zugleich 66 trifft (38 braucht Abschneiden, 66 Runden) – der Mensch prüft die Scheibe
  am Gerät. Ein Grundgewicht ist nicht nötig: Die App bestimmt aus dem kg-Wert die nächste 5-lbs-Zahl und geht von dort
  15 lbs weiter; ein Wert zwischen zwei Scheiben springt zur nächsten echten. Gespeichert wird der angezeigte kg-Wert.
- **1.1.0 Standard-Steigerung:** 15 lbs für alle (neue Installationen und Bestand), weil es die App des Menschen ist;
  Freunde in anderen Studios stellen es an einer Stelle um. Neue Übungen bekommen „Standard“. Schritte in den
  Einstellungen: 0,5 kg bzw. 5 lbs; beim Umschalten der Einheit bleibt die Zahl.
- **1.1.0 Bestand (Entscheidung des Menschen):** Nur Standardübungen an Geräten und Kabeln werden auf „Standard“
  umgestellt (fest hinterlegte Namensliste `lib/domain/legacy_steps.dart`, gleiche Liste in der Bibliothek, per Test
  abgeglichen; Groß-/Kleinschreibung egal, nur Typ Gewicht × Wdh). Nicht: Lang-/Kurzhantel, Kettlebell, Eigengewicht,
  Hackenschmidt (meist Scheiben zum Auflegen), selbst angelegte Übungen. Bizepscurls, Trizepsdrücken und Trizepsdrücken
  über Kopf am Kabel: Stufen × 4,5 kg. Beinpresse gilt als Gerät mit Steckgewicht – falls sie im Studio Scheiben zum
  Auflegen hat, in der Übung auf „Eigene, kg“ stellen. Alte Backups (Format < 3) bekommen beim Wiederherstellen
  dieselbe Zuordnung.
- **1.1.0 Gespeicherte Sätze (Entscheidung des Menschen):** Beim Umstellen bleiben die kg-Werte unverändert; eine alte
  „40 kg“ erscheint bei Stufen à 4,5 kg als „Stufe 8,9 (40 kg)“, + und − springen zur nächsten ganzen Stufe. Ändert man
  später die kg pro Stufe, bleiben die kg ebenfalls. Nur bei „Stufen ohne kg“ steht die Stufennummer im Satz; der
  Wechsel zu oder von diesem Modus rechnet nach Rückfrage um (× bzw. ÷ kg pro Stufe) und wird ohne kg-Angabe
  abgelehnt. Stufen ohne kg zählen nicht zum Volumen (Verlauf, Zusammenfassung, Wochenvolumen, CSV `volume_kg`), ihre
  Statistik und Rekorde zeigen „Stufe“ statt kg; `e1rm_kg` im CSV bleibt dort leer.
- **1.1.0 Stufen nur für Gewicht × Wdh:** Bei Körpergewicht und Zeit ergibt „Stufe“ keinen Sinn; dort gibt es Standard
  und Eigene.
- **1.2.0 Entscheidungen des Menschen:** Update-Prüfung mit Link im Browser (kein Herunterladen in der App, keine
  Installationsrechte); Berechtigungen `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `INTERNET` (nur Update-Abfrage);
  alle vier Zusatz-Benachrichtigungen (Pause auf dem Sperrbildschirm, Training noch offen, Backup, Serie in Gefahr);
  Buchungslink in den Einstellungen, vorbelegt mit der optioffice-Seite des Studios, „Slot buchen“ öffnet sie.
- **1.2.0 Umsetzung Erinnerungen:** `flutter_local_notifications` 22.3.3 (23.x verlangt compileSdk 37, im Container ist
  SDK 36). Geplant wird mit absoluten UTC-Zeitpunkten (keine Zeitzonen-Datenbank nötig), jeweils für die nächsten 14 Tage;
  `ReminderSync` plant nach jeder relevanten Änderung (Pläne, Trainingstage, Einstellungen, Training, Sätze, Verlauf) und
  bei jeder Rückkehr in die App alles neu (alte geplante Erinnerungen im eigenen Id-Bereich werden vorher gelöscht). Nach
  einem Neustart stellt das Paket die geplanten Benachrichtigungen selbst wieder her. Die Logik ist reines Dart
  (`lib/domain/reminders.dart`) und getestet. Die Berechtigung fragt GymLog einmal beim ersten Start mit 1.2.0.
  Desugaring (`desugar_jdk_libs`) ist für das Paket nötig.
- **1.2.0 Regeln der Erinnerungen:** Abend vorher zur eingestellten Uhrzeit am Vortag; „vor dem Training“ X Minuten vorher,
  nicht wenn heute schon ein Training läuft; mehrere aktive Pläne am selben Tag erinnern jeweils einzeln; nur Zeitpunkte in
  der Zukunft. „Training noch offen“ 3 h nach dem letzten Satz (ohne Satz nach dem Start). Backup: 19 Uhr am Tag, an dem
  die Erinnerung fällig wird; schon überfällig → sonntags 19 Uhr (einmal pro Woche); ohne Trainings keine Erinnerung,
  ohne jedes Backup noch am selben Abend. Serie: Samstag 18 Uhr, wenn eine Serie läuft und diese Woche noch kein Training
  war. Die Motivationssprüche (32, deutsch/englisch, mit Robotik-/KI-/Software-Witzen) wechseln je Tag und Plan.
- **1.2.0 Pause auf dem Sperrbildschirm:** Geht die App während einer Pause in den Hintergrund, erscheint eine stille,
  feste Benachrichtigung mit Android-Countdown bis zum Pausenende; sie verschwindet 15 s danach von selbst bzw. beim
  Zurückkehren. Die Vibration kommt weiter vom Alarm aus 1.0.1 (funktioniert auch ohne Benachrichtigungsrecht).
- **1.2.0 Update-Prüfung:** Einmal pro 24 h beim Öffnen bzw. Zurückkehren eine GET-Anfrage an
  `api.github.com/repos/…/releases/latest` (nur `tag_name` wird gelesen, kein Konto, keine Daten). Neuere Version →
  einmal pro Version eine Benachrichtigung und dauerhaft ein Hinweis unter Einstellungen → Über mit „Herunterladen“
  (öffnet die Release-Seite im Browser). Offline oder Fehler → still, nächster Versuch beim nächsten Öffnen.
- **1.2.0 Trainingstage:** Neu angehakte Tage übernehmen die zuletzt gesetzte Uhrzeit (sonst 18:00). Beim Duplizieren
  werden Trainingstage nicht kopiert (sonst doppelte Erinnerungen). Inaktive Pläne bleiben auswählbar, nur ausgegraut.
  Backup-Format 4 enthält Trainingstage, „aktiv“ und die Benachrichtigungs-Einstellungen; Gerätezustand (Berechtigung
  gefragt, letzte Update-Prüfung) nicht.
- **1.2.0 Tests:** Das Synchronisations-Widget ist in den allgemeinen Oberflächentests abgeschaltet
  (`reminderSyncEnabledProvider`), weil echte Datei-Ein-/Ausgabe und simulierte Zeit sonst ineinandergreifen; eigene Tests
  prüfen es eingeschaltet.
- **1.2.1 Entscheidungen des Menschen:** ein gemeinsames Release 1.2.1 (1.2.0 nie veröffentlicht, Changelog-Abschnitt
  zusammengeführt); Einstellungen als Startseite mit Unterseiten; überall dieselbe Plan-Seite (auch langes Drücken auf
  einen Chip); „Frei“ abschaffen.
- **1.2.1 „Frei“:** Ausgewählt ist der zuletzt gewählte Plan, sonst (nie gewählt oder gelöscht) der erste. Ohne Pläne
  zeigt der Training-Tab einen Hinweis mit „Plan anlegen“ (scrollbar, damit nichts hinter der Tastatur überläuft – der
  Tastatur-Test hat das gefunden). Ein laufendes freies Training aus 1.2.0 und alte freie Trainings funktionieren
  weiter (Session, Verlauf, Statistik, „Als Plan speichern“ in der Zusammenfassung). Die Datenbank kennt Sessions ohne
  Plan weiterhin; nur die Oberfläche legt keine mehr an. `lastSelectedPlanId = null` bedeutet jetzt „erster Plan“.
- **1.2.1 Plan-Seite:** Eigene Route `/plan/:id` über allem, damit Einstellungen → Pläne und der Training-Tab dieselbe
  Seite öffnen. „Duplizieren“ ersetzt die Seite durch die der Kopie; „Löschen“ schließt sie. Nach dem Anlegen öffnet sich
  die Seite des neuen Plans (vorher ein Blatt nur mit Trainingstagen). Das Plan-Menü und das Drei-Punkte-Menü entfallen.
- **1.2.1 Einstellungen:** Abschnittsüberschriften größer, fett, in der Primärfarbe, mit Trennlinie. Stepper in den
  Einstellungen mit normaler Beschriftung (wie Schalter), im Übungsformular und in Dialogen weiter fett. Die gelbe
  Backup-Karte steht auf der Startseite und unter „Daten“, aber erst, wenn es Trainings gibt (vorher erschien „Noch kein
  Backup erstellt“ auch bei einer leeren App). Ein bekanntes Update steht als Untertitel von „Über“ in der Primärfarbe.
- **1.2.1 Update-Suche:** „Nach Updates suchen“ prüft bei jedem Antippen sofort (ohne 24-h-Grenze und auch, wenn die
  automatische Suche aus ist), ohne Benachrichtigung; Ergebnis: neueste Version / neue Version mit „Zur Release-Seite“ /
  keine Verbindung. Auch die Benachrichtigung führt zur Release-Seite („Tippe, um die Neuerungen anzusehen“); der Download
  bleibt Sache des Nutzers.

## Datenbank-Migrationen (ab Schema 2)

1. Tabellen in `lib/data/db/tables.dart` ändern, `AppDatabase.currentSchemaVersion` + 1.
2. `dart run build_runner build`
3. `dart run drift_dev make-migrations` → neuer Dump in `drift_schemas/gymlog/`, Schritt-Datei und Tests unter
   `test/data/db/migrations/`.
4. In `AppDatabase.migration` `onUpgrade: stepByStep(from1To2: …)` ergänzen – nur additiv, nie Drop/Recreate von Tabellen
   mit Nutzerdaten; Datenintegritätstest für den Schritt schreiben.
5. `dart format test/data/db/migrations`, dann `./scripts/check.sh`.

## Abhängigkeiten außerhalb von SPEC §2

| Paket | Zweck | Begründung | seit |
|---|---|---|---|
| `package_info_plus` | App-Version und Build-Nummer für „Über“ und das Backup-Feld `appVersion` | Version steht nur im Manifest; Flutter Community Plus, aktiv gepflegt, war bereits indirekt über `share_plus` enthalten | M8 |
| `flutter_local_notifications` 22.x | Erinnerungen und Pausen-Countdown als Android-Benachrichtigungen | Verbreitetes, aktiv gepflegtes Paket; offline, keine Analytics; 22.x, weil 23.x compileSdk 37 verlangt | 1.2.0 |
| `timezone` | Zeitpunkte für geplante Benachrichtigungen | Wird von flutter_local_notifications verlangt; genutzt nur als UTC | 1.2.0 |
| `url_launcher` | Buchungsseite und Release-Seite im Browser öffnen | Offizielles Flutter-Paket; GymLog selbst lädt dabei nichts | 1.2.0 |
| `universal_ble` | Bluetooth-Pulsmesser (Suche, Verbindung, Herzfrequenz-Werte) | BSD-3, aktiv gepflegt (Version vom 10.11.2026), Android über die offiziellen Bluetooth-Rechte ohne Standort; `flutter_blue_plus` scheidet aus, weil seine Lizenz Telemetrie beim Bauen erlaubt (CLAUDE.md: keine Analytics) | 1.5.0 |
| `flutter_localizations` (SDK) | Deutsche Material-Texte (DatePicker, Tooltips wie „Zurück“) | Für Locale `de_DE` in `MaterialApp` nötig, Teil des Flutter-SDK | M0 |
| `qr` 4.x | Robotercode als QR-Code zeichnen | Reines Dart, BSD-3, aktiv gepflegt (kevmoo); keine Berechtigung, kein Netz | 2.0.0 |
| `web` 1.1 | IndexedDB, Download und `navigator.storage` in der Web-App (2.2.0) | Offizielles Dart-Paket für Browser-APIs, war schon indirekt über drift, share_plus und file_picker enthalten | 2.2.0 |
| `sqlite3.wasm` (Datei, sqlite3 3.8.0) und `drift_worker.js` | SQLite im Browser für drift (2.2.0) | Aus der GitHub-Release von sqlite3.dart bzw. aus drift gebaut, selbst gehostet (`tool/web/update-db-assets.sh`, Prüfsummen in `web/db-assets.txt`) | 2.2.0 |
| `puppeteer` 3.29 (nur Entwicklung) | Browser-Tests der Web-App in Chromium (`tool/web/browser_test.dart`) | Reines Dart, aktiv gepflegt, steuert Chrome direkt (kein Treiber, kein Node); kommt nicht in die App | 2.2.0 |
| Chromium (Debian-Paket im Container-Image) | Browser für `scripts/test-web.sh` | Wunsch des Menschen (10.12.2026); nur im Dev-Container, ohne Fenster | 2.2.0 |
| Roboto Regular (Schrift, Apache 2.0) | Letzte Ersatzschrift der Web-App (2.2.0) | Ohne eine Familie „Roboto“ lädt Flutters Web-Engine sie von fonts.gstatic.com (Regel 6); Datei aus dem Flutter-SDK, Lizenz unter „Lizenzen“ | 2.2.0 |
| `play-services-code-scanner` 16.1 (Android) | QR-Code des anderen Handys lesen | Google-Code-Scanner: die Play-Dienste zeigen die Kamera selbst, GymLog braucht kein Kamera-Recht; Modul laden die Play-Dienste beim ersten Mal (vom Menschen freigegeben). Seine Berechtigung `ACCESS_NETWORK_STATE` wird per `tools:node="remove"` entfernt | 2.0.0 |

## Manuelle Tests am Handy

<!-- Pro Meilenstein eine kurze Checkliste, was der Mensch in der DEV-App ausprobieren soll. -->

### 2.2.1 Fix QR-Code scannen
Die Meldungen und ihre Gründe prüfen die Tests; am Handy nur, was der echte Google-Scanner macht.
- [ ] **Echte App** nach `release.sh` 2.2.1 (DEV ging schon immer): Kämpfen → QR-Code → „Scannen“: Kamera der
      Play-Dienste geht auf, Code vom zweiten Handy (oder ein Bild des QR-Codes) wird gelesen → Vorschau des Gegners.
- [ ] Falls stattdessen eine Meldung kommt: Wortlaut notieren (bei „Fehler …“ die Nummer); Kamera-Meldung → Recht in den
      Einstellungen erlauben → erneut „Scannen“ geht.
- [ ] Erst seit 2.2.1: beim allerersten Mal ggf. „Google lädt den Scanner gerade“ → nach kurzer Zeit erneut tippen geht.
- [ ] Echte App nach dem Update: Daten da, Pulsmesser-Suche, eine Benachrichtigung (Erinnerung testen) wie bisher.

### 2.2.0 Web-App fürs iPhone (Gesamt-Testliste, Etappen 1–4) – am iPhone abgearbeitet (Mensch, 11.12.2026), alles ok
Nur, was Chromium im Container nicht prüfen kann (Safari, Touch, Tastatur, Home-Bildschirm, Ton, Teilen-Menü). Start,
Speicher, Neuladen, offline, Update, Ränder, Querformat, ausgeblendete Einstellungen, Backup → Wiederherstellen und
„keine fremden Anfragen“ prüft `./scripts/test-web.sh` automatisch.
Vorher am PC: `./scripts/release-dev.sh`, danach einmalig auf GitHub → Settings → Pages → „Deploy from a branch“,
Branch `gh-pages`, Ordner `/ (root)` → Save. Nach 1–2 Minuten: `https://andreaszachariae.github.io/fitness_tracker_app/dev/`.
- [x] Safari: Adresse öffnen → Teilen → „Zum Home-Bildschirm“: gelbes Roboter-Symbol mit „DEV“, Name body.dev().
- [x] Vom Symbol starten: kein weißes Aufblitzen, Uhr/Akku oben lesbar, App beginnt darunter, die Tab-Leiste liegt über der Home-Leiste.
- [x] Einstellungen → „Version, Updates und Feedback“ → „Speicher im Browser“: bitte die Zeilen genau so schicken (wichtig: OPFS oder IndexedDB).
  Ergebnis (iOS 18.7, DEV 2.2.0-dev.125, 11.12.2026): OPFS, bleibt erhalten, `opfsLocks · isolated · -dedicatedWorkersInSharedWorkers`.
- [x] Training starten, zwei Sätze speichern, App ganz schließen (hochwischen) und neu öffnen: Training und Sätze da; ebenso nach einem Neustart des iPhones.
- [x] Flugmodus an → vom Symbol starten: App öffnet mit allen Daten.
- [x] Gewicht antippen und eintippen: Tastatur mit Komma, das Feld bleibt sichtbar; ebenso Körpergewicht eintragen.
- [x] Bildschirm bleibt während eines Trainings an (länger als die Auto-Sperre warten).
- [x] iPhone quer drehen: Hinweis „Bitte das iPhone ins Hochformat drehen“; zurück drehen → Training unverändert.
- [x] Roboter-Tab: Kampf gegen die Rostlaube läuft flüssig.
- [x] Beim nächsten `release-dev.sh`: App öffnen (ohne laufendes Training) → nach kurzer Zeit „Neue Version bereit“ → „Neu laden“ → neue Version unter „Über“.
- [x] Ton: Training, Satz speichern, App offen lassen → am Pausenende drei Töne (Lautlos-Schalter aus); Einstellungen → Training → „Ton am Pausenende“ leiser/lauter.
- [x] Einstellungen → Daten → „Backup erstellen“ → „Teilen“ → „In Dateien sichern“ (iCloud Drive): Datei liegt dort; danach „Letztes Backup“ mit Uhrzeit.
- [x] Umzug: In der Android-App ein Backup erstellen, aufs iPhone bringen (z. B. AirDrop/iCloud/Mail) → Web-App → „Backup wiederherstellen“ → Datei wählen: alle Trainings, Pläne und der Roboter sind da.
- [x] Roboter → Kämpfen → QR-Code: „Teilen“ öffnet das Teilen-Menü mit dem Roboter-Bild; ein Code vom Android-Handy eingetippt/eingefügt → Kampf.
- [x] Feedback → „Im Browser senden“: Safari öffnet das Formular ausgefüllt (mit iOS-Version); dort senden.
- [x] Einstellungen → „Version, Updates und Feedback“: Adresse der Web-App antippen → kopiert; an ein anderes iPhone schicken und dort öffnen.
- [x] Android, DEV-App nach dem Update: Ansicht unverändert, ein Satz speichern, Backup wiederherstellen klappt.
- [ ] Nach dem Release (`release.sh`): die Release-Seite zeigt unter „iPhone“ den Link; `…/fitness_tracker_app/` öffnet body.fit() mit blauem Symbol, `…/dev/` weiter body.dev().

### 2.0.0 Release der echten App body.fit() (Gesamt-Testliste)
Nur, was live in der echten App ausprobiert werden muss; alles andere haben die DEV-Tests und die automatischen Tests
abgedeckt. Vorher ein Backup in der alten App 1.8.1 anlegen (Einstellungen → Daten).
- [ ] Update über die alte App installieren (nicht deinstallieren): Die App heißt „body.fit()“ mit blauem Hantel-Roboter; Name im Launcher ganz lesbar.
- [ ] Alle Trainings, Pläne, Übungen, Körperwerte und Einstellungen sind da (Datenbank 11 → 15 in einem Schritt).
- [ ] Statistik → „Verlauf“ zeigt alle Trainings; Antippen öffnet die Details.
- [ ] Einstellungen → Übungen: Laufband, Rudergerät & Co. stehen unter „Cardio“, eigene Übungen in ihrer alten Kategorie.
- [ ] Roboter-Tab: Roboter, Werte, Programm-Kacheln und Knöpfe passen ohne Scrollen auf den Bildschirm; Tab-Symbol in Icon-Höhe.
- [ ] Ein Training beenden: Die Benachrichtigung „Ein Herausforderer wartet“ erscheint mit dem Robotergesicht (prüft, dass die verkleinerte Release-APK das Bild enthält).
- [ ] Eine Erinnerung oder der Pausen-Timer zeigt ebenfalls das Robotergesicht.
- [ ] Kämpfen gegen den Herausforderer und einen Übungsgegner; die Bilanz zählt nur den Herausforderer.
- [ ] Optional mit einem zweiten Handy (DEV- oder echte App derselben Version): NFC und QR-Code-Kampf.
- [ ] Android 13+: Designsymbole an → einfarbige Roboter-Silhouette.
- [ ] Einstellungen → „Version, Updates und Feedback“: Version 2.0.0; die Update-Prüfung meldet „neueste Version“.
- [ ] Ein neues Backup anlegen und in der Datei nachsehen, dass „robot“ und „robotBattles“ enthalten sind.

### 2.1.1 Bugfixes und Balancing
Nur, was live ausprobiert werden muss; Regeln, Texte und Sortierung sind automatisch getestet.
- [ ] Update laden → „Zum Ordner“: öffnet Download/GymLog; bei einem Freund mit Files by Google bzw. Samsung prüfen.
- [ ] Backup wiederherstellen: Die Auswahl startet in Download/GymLog.
- [ ] Automatisches Backup: nach dem Update (letztes Backup > 14 Tage) liegt eine `gymlog-auto-…json` in Download/GymLog; keine Backup-Benachrichtigung mehr.
- [ ] Einstellungen: Trainingsansicht unter Darstellung; Schalter „Roboterkampf“ aus → nach einem Training keine Herausforderer-Benachrichtigung, der Herausforderer ist trotzdem da.
- [ ] Shop: Rahmen um die Liste passt zu den Reitern, hell und dunkel; beim Wischen wechselt der Reiter sofort.
- [ ] Update installieren (nicht deinstallieren): Leben und Präzision bei Akku 2/4 jetzt −1 / −10 %; Blätter zu Leben, Präzision und Akku verständlich?
- [ ] Shop: Reiter mit Linie statt grauem Kasten, gekaufte Module farbig mit Rahmen – hell und dunkel gut abgegrenzt?
- [ ] Münzwurf: Chancen als Anteil der Summe (z. B. 80 gegen 80 = 50 : 50) – intuitiv?
- [ ] Mit einem Freundeshandy auf 2.1.0: Kampf geht, mit Hinweis auf andere Regeln; nach dem Update beider ohne Hinweis.

### 2.1.0 Einfacher Kampfstart (fünfzehnter Handytest)
Nur, was live ausprobiert werden muss; der Rest ist automatisch getestet.
- [ ] NFC mit zweitem Handy: eine Berührung → beide sehen Gegner und denselben Münzwurf, „Kämpfen“ → derselbe Kampf auf beiden.
- [ ] Münzwurf-Animation: Zeiger läuft über die ganze Breite, wird langsamer, bleibt im Balken; Chancen und Initiative-Werte verständlich?
- [ ] Kampflog: Einträge gleich hoch, Schild rechts, „Replay“/„Üben“ einzeilig; drei Filter in einer Reihe.
- [ ] Shop: Punkte-Kasten oben, Reiter deutlich; Upgrade-Steckplatz-Auswahl wie bei den Kampfmodulen.
- [ ] Gelbe „1“ hinter „Kämpfen“ bei wartendem Herausforderer – passt sie zum Blau, auch im Dunkelmodus?

### 2.1.0 Upgrades statt Hotswap (vierzehnter Handytest)
Nur, was live ausprobiert werden muss; Regeln, Code, Speicherung, Umbenennungen und „passt ohne Scrollen“ sind automatisch getestet.
- [ ] Update installieren (nicht deinstallieren): gekaufte Hotswaps und Glückstreffer sind weg, ihre Skillpunkte wieder frei; eine gekaufte Reparaturdrohne lässt sich als Upgrade stecken, Energieschild/Überladung/Zielerfassung als Kampfmodul.
- [ ] Roboter-Tab: Brust, Arme, Beine … wieder groß mit Symbol; Rahmen umschließt Programm und Upgrades, die Knöpfe stehen klar abgesetzt.
- [ ] Roboter wieder so groß wie vorher, Beschriftungen unverändert groß, nichts überlappt am Rand.
- [ ] Kampfprogramm: alles auf einem Bildschirm, alle Attacken gleich hoch, Modul-Feld rechts; die Auswahl zeigt belegte Module grau mit „Platz n“ rechts – gut erkennbar, auch im Dunkelmodus?
- [ ] Upgrades: zwei Reiter „Upgrades“ / „Kampfmodule“ wechseln sich gut.
- [ ] Gegnerkarte nach QR-Scan: großer Roboter, Werte als Tabelle, beide Programme gleich breit, beide Knöpfe gleich hoch.
- [ ] QR-Code- und NFC-Seite: runder Pfeil leert das Code-Feld; NFC mit einem zweiten Handy wie bisher.
- [ ] Kämpfen: Bilanz bricht nur zwischen den Einträgen um.

### 2.1.0 Balancing, Kampfmodule, Kampfsystem (elfter und zwölfter Handytest)
Nur, was live ausprobiert werden muss; Regeln, Code, Speicherung, Balancing und „passt ohne Scrollen“ sind automatisch getestet.
- [ ] Update über die App installieren (nicht deinstallieren): Daten, Roboter, Skillpunkte und Module sind da; eine gekaufte Speichererweiterung heißt jetzt „Hotswap“.
- [ ] Roboter-Tab: sechs Programm-Kacheln mit Schaden, Kampfmodule als kleines oranges Abzeichen; Stärke-Punkte nach Rang (zwei 3, zwei 2, zwei 1, ohne Sätze 0).
- [ ] Kampfprogramm: Attacken nur verschieben; unter jeder Attacke „+ Modul“ → Modul wählen (ein schon gestecktes zeigt „Steckt in Platz …“); oranger Knopf = Hotswap mit aktivem Modul und zurück. Orange gut lesbar im Dunkelmodus?
- [ ] Upgrades: Gruppe „Kampfmodule“ mit sechs „Standard“ und drei zu kaufen; ein gekauftes erscheint in der Modulauswahl.
- [ ] Übungsgegner und Herausforderer: erst die Vorschau mit Münzwurf-Animation; fängt der Gegner an, „Programm anpassen“; „Nochmal“ führt wieder zum Münzwurf.
- [ ] Kampflog: Filter Herausforderung, NFC, QR-Code, Übung einzeln ein/aus, Übung anfangs aus; „Replay ansehen“ zeigt denselben Kampf, „Nochmal kämpfen“ bei jedem Gegner; die Bilanz zählt keine Übung.
- [ ] Kurzansicht (Roboter-Tab, Vorschau, Teilen-Bild, großes Widget, Kampf): Modul-Abzeichen sauber oben rechts in der Kachel, Endwert darunter; Hotswap orange, Kampfmodule grün – auch im Dunkelmodus angenehm?
- [ ] Neben jedem Körperbereich am Roboter das Symbol seiner Attacke; alle Namen gleich groß.
- [ ] Mit einem zweiten Handy (beide 2.1.0) per NFC: 1. Berührung → beide sehen Gegner und denselben Münzwurf; wer nicht anfängt, hat 1 Minute (Countdown, „Fertig“); 2. Berührung → beide sehen denselben Kampf, er zählt. Berührt man zu früh, passiert nichts.
- [ ] Per QR-Code/Code: Vorschau, anpassen, Kampf wie bisher.
- [ ] Info-Blätter: Leben, Präzision, Akku (Tabelle der Ladungen), ein Körperbereich – kurz, eine Zeile je Punkt, mit Symbolen.
- [ ] Teilen-Bild und Widgets: höchstens sechs Programm-Symbole, Module orange.

### 2.0.0 Roboter teilen und Startbildschirm-Widgets (neunter Handytest)
Nur, was live ausprobiert werden muss; Bild, Code-Feld und Widget-Inhalte sind automatisch getestet.
- [ ] Kämpfen → QR-Code → „Teilen“ → WhatsApp: Bild wie vorher, unten rechts „Code einfügen: Kämpfen → QR-Code“; der Text ist nur der Code.
- [ ] Auf dem zweiten Handy den Code kopieren und unter „Kämpfen“, „QR-Code“ einfügen → der Kampf startet.
- [ ] Widget-Liste: kurze Titel, darunter die Beschreibung ohne Wiederholung.
- [ ] Alle drei Widgets ablegen, App öffnen und verlassen: Kacheln ohne freien Rand; Roboter bzw. Gesicht groß; unten das nächste Training; im großen Werte, Programm, Module und darüber die Bilanz.
- [ ] Mittleres Widget: großer Roboter in der Mitte, darunter Leben, Akku, Serie, Präzision in zwei Reihen.
- [ ] Großes Widget: Planname im Termin nicht abgeschnitten (bei normal langen Namen), Bilanz über dem Termin.
- [ ] Großes Widget: Name mit 20 Zeichen ist ganz zu sehen.
- [ ] Dunkelmodus umschalten; Widget antippen öffnet den Roboter-Tab.
- [ ] Upgrades: Die blaue Karte endet mit „… dreimal trainiert wurde.“, darunter direkt „Passive Module“.

### 2.0.0 Kampflog und Erweiterungen (siebter Handytest)
Nur, was live ausprobiert werden muss; Regeln und Speicherung sind automatisch getestet.
- [ ] „Kämpfen“: neben der Bilanz der Knopf zum Kampflog; drei Abschnitte (Herausforderung, Gegen Freunde, Übungsgegner) mit gleicher grauer Überschrift.
- [ ] Kampflog: nur Herausforderer- und Freundeskämpfe; „Replay ansehen“ zeigt denselben Kampf, „Nochmal üben“ kämpft mit deinem aktuellen Programm neu und ändert die Bilanz nicht.
- [ ] Upgrades: drei Gruppen (Passive Module, Aktive Module, Erweiterungen); Speichererweiterung zweimal kaufen → 6, dann 7 Aktionen.
- [ ] Wer die Speichererweiterung schon in einem Steckplatz hatte: Sie steckt dort nicht mehr, das Programm hat trotzdem 6 Aktionen.

### 2.0.0 Ein Kampf je Herausforderer, Bilanz (sechster Handytest)
Nur, was live ausprobiert werden muss; Regeln und Speicherung sind automatisch getestet.
- [ ] „Kämpfen“: oben die Bilanz, darunter der Herausforderer mit Programm-Symbolen, „Programm“ und „Kämpfen“.
- [ ] „Programm“ öffnet das eigene Kampfprogramm; anpassen, zurück und kämpfen.
- [ ] Nach dem einen Kampf: kein „Nochmal“, die Karte ist grau mit „Sieg!“, „Niederlage“ oder „Unentschieden“, die „1“ am Knopf ist weg.
- [ ] Übungsgegner: die Zeile öffnet ein Blatt mit den fünf Gegnern; Übungskämpfe ändern die Bilanz nicht.
- [ ] Ein Kampf gegen ein Freundeshandy zählt in der Bilanz.

### 2.0.0 Herausforderer und Seite „Kämpfen“ (fünfter Handytest)
Nur, was live ausprobiert werden muss; Generator, Regeln und Migration sind automatisch getestet.
- [ ] Update der DEV-App (Schema 14 → 15): Roboter, Module und Tagebuch sind noch da.
- [ ] Ein Training beenden: Es kommt die Benachrichtigung „Ein Herausforderer wartet“; Antippen öffnet „Kämpfen“.
- [ ] Am Knopf „Kämpfen“ steht eine „1“; die Seite zeigt oben den Herausforderer mit „Offen“, seinen Symbolen und „Kämpfen“.
- [ ] Gegen ihn kämpfen, bis ein Sieg gelingt: Danach ist er ausgegraut („Besiegt“), die „1“ ist weg, das Tagebuch zeigt „Herausforderung“.
- [ ] Im Kampf stehen in beiden Lebenskästen Programm und Module als Symbole, die laufende Aktion farbig; die Symbole sind gut erkennbar.
- [ ] Attacken machen spürbar mehr Schaden (Stufe 1 → 2 … Stufe 3 → 4); Kämpfe enden öfter durch K.O.
- [ ] Upgrades: Modulerweiterung zweimal kaufen → 3, dann 4 Steckplätze; sie selbst steckt in keinem Platz.
- [ ] „Nochmal“ gegen einen Übungsgegner, danach das Kampf-Tagebuch öffnen: kein Absturz.

### 2.0.0 Stärke 1–3 und neue Module (vierter Handytest)
Nur, was live ausprobiert werden muss; Regeln, Werte und Balancing sind automatisch getestet.
- [ ] Unter jedem Körperbereich stehen drei Punkte; die Stufe passt zur Grafik (dünn / stabil / massiv) und zum Schaden.
- [ ] Keine Trennlinie mehr zwischen Roboter und Kampfprogramm.
- [ ] Leben antippen: „+1 je Training in den letzten 7 Tagen (max. +3)“.
- [ ] Upgrades: Modulerweiterung freischalten und einsetzen → vier kleine Steckplätze in einer Reihe, Namen lesbar.
- [ ] Zielsensor zeigt +10 %, Turbolüfter +20 %, Störsender ist passiv (Steckplatz) und nicht mehr im Kampfprogramm wählbar.
- [ ] Kampfprogramm → Aktion antippen: umrandete Kacheln, die aktuelle farbig mit Haken.
- [ ] Ein vorher gespeichertes Programm mit Störsender zeigt an dieser Stelle „Abwarten“.

### 2.0.0 Kategorie Cardio und Serie
Nur, was live ausprobiert werden muss; Migration, Werte und Texte sind automatisch getestet.
- [ ] Update der DEV-App (Schema 13 → 14): Laufband, Rudergerät & Co. stehen jetzt unter „Cardio“, eigene Übungen behalten ihre Kategorie; alle Trainings sind noch da.
- [ ] Einstellungen → Übungen: Filter „Cardio“; eine eigene Übung auf „Cardio“ stellen und speichern.
- [ ] Ein Training mit Laufband: Die Initiative oben steigt (z. B. 20 min → 56 %).
- [ ] Statistik „Sätze je Kategorie“ zeigt Cardio als eigenen Balken.
- [ ] Oben rechts steht die Serie mit Flamme („x Wo.“), Antippen erklärt sie.

### 2.0.0 Feinschliff (dritter Handytest)
Nur, was live ausprobiert werden muss; Werte und Regeln sind automatisch getestet.
- [ ] Update der DEV-App (Schema 12 → 13): Roboter, Name, Module und Kampf-Tagebuch sind noch da.
- [ ] Schraubenschlüssel: einen Namen mit 20 Zeichen speichern; er steht ganz in der Kopfzeile und im Kampf. Der Knopf „Speichern“ ist so hoch wie das Feld.
- [ ] Ist der Akku nicht voll, sind die Stärke-Punkte darüber grau und rot durchgekreuzt.
- [ ] Werte oben: Leben „x/8“, Initiative „50 %“ ohne Cardio; Glück steigt um 10 % je Rekord.
- [ ] „Kämpfen“ zeigt gekreuzte Schwerter.
- [ ] Kampfprogramm → Aktion wählen: Presse und Seilwinde brechen nach dem Doppelpunkt um, kein Aufzählungspunkt, Sixpack-Akku ohne doppelte Zeile.
- [ ] Upgrades: Name ohne „passiv/aktiv“, darunter rechts ein kleiner Tag „Passiv“/„Aktiv“.
- [ ] Ein Kampf endet öfter durch K.O.
- [ ] Kampf zwischen zwei Handys nur mit dieser Version (ältere Codes: „ältere Testversion“).

### 2.0.0 Akku und Überhitzung (zweiter Handytest)
Nur, was live ausprobiert werden muss; Regeln, Werte und Balancing sind automatisch getestet.
- [ ] Tab-Leiste: Das Roboter-Symbol ist samt Antenne so hoch wie die anderen Symbole.
- [ ] Roboter-Tab: Der Roboter ist etwas größer, die Linien zeigen auf die richtigen Körperteile, alles passt ohne Scrollen.
- [ ] Akku-Leiste oben zeigt vier Viertel und „x/4“; Antippen erklärt Laden, Obergrenze der Stärke und die Abzüge auf Akku.
- [ ] Einen Körperbereich antippen: Schaden mit Symbol; ist der Akku nicht voll, steht dort, welche Stärke er erlaubt.
- [ ] Kampfprogramm: zwei Attacken hintereinander zeigen „überhitzt −1“, eine Heilung dazwischen setzt zurück; Werte können 0 werden.
- [ ] Ein Kampf mit überhitzter Attacke zeigt „Überhitzt – kein Schaden.“
- [ ] Upgrades: kleine Einträge, rechts neben dem Namen nur Schloss und Kosten.
- [ ] Nach einer Woche ohne Training (später im Alltag): Akku ¾, „Auf Akku“, etwas Rost, weniger Präzision und Leben.
- [ ] Ein Kampf gegen das andere Handy klappt nur, wenn beide diese Version haben (alte Codes: Hinweis „ältere Testversion“).

### 2.0.0 Roboter-Tab nach dem ersten Handytest
Nur, was live ausprobiert werden muss; Werte, Seiten und Texte sind automatisch getestet.
- [ ] Startbildschirm und „Zuletzt verwendet“: Die DEV-App heißt „body.dev()“ und ist ganz lesbar.
- [ ] Tab-Leiste: Der Roboterkopf ist so groß wie die anderen Symbole, die Antenne ragt darüber; grau, wenn nicht ausgewählt.
- [ ] Roboter-Tab passt ohne Scrollen auf den Bildschirm: Werte oben, Roboter, Kampfprogramm-Kacheln, zwei Steckplätze, „Kämpfen“ und „Upgrades“ mit Skillpunkten.
- [ ] Werte antippen (Leben, Akku, Präzision, Glück, Initiative) und eine Körperregion antippen: Die Erklärung ist verständlich und kurz.
- [ ] „Upgrades“: ein Modul freischalten; dann auf „+ Modul einsetzen“ tippen und es einsetzen; nochmal antippen und den Steckplatz leeren.
- [ ] Kampfprogramm-Kacheln antippen: Die Seite „Kampfprogramm“ öffnet sich, Ziehen und Ändern klappt.
- [ ] Schraubenschlüssel: Namen ändern und Lackierung wählen.
- [ ] Ein Kampf gegen die Rostlaube: Beide Roboter wippen und blinken, die Texte zeigen die Symbole (z. B. Herz bei Schaden).
- [ ] „Kämpfen“ → „QR-Code“: einen Code aus dem Messenger ins Feld „Code eingeben“ einfügen und kämpfen.
- [ ] Eine Benachrichtigung (Pause oder Erinnerung) zeigt rechts das farbige Robotergesicht.
- [ ] Auf der Update-Seite steht bei der nächsten DEV-Version „Vorab-Version zum Testen: body.dev() …“.

### 2.0.0 E7 Name und Icon (Abschluss von 2.0.0)
Nur, was live ausprobiert werden muss; alles andere ist automatisch getestet.
- [ ] Startbildschirm: Die DEV-App heißt „body.dev()“ mit gelbem Hantel-Roboter; der Name ist ganz lesbar (nicht abgeschnitten).
- [ ] Android 13+: „Designsymbole“ (Themen-Icons) einschalten – das Icon erscheint als einfarbige Roboter-Silhouette.
- [ ] Eine Benachrichtigung auslösen (z. B. Pause oder Erinnerung): In der Statusleiste steht der kleine Roboterkopf.
- [ ] „Zuletzt verwendet“ und Einstellungen → „Version, Updates und Feedback“ zeigen den neuen Namen.
- [ ] Nach dem Release: die echte App heißt „body.fit()“ mit blauem Icon, alle Daten sind noch da.

### 2.0.0 E6 Kampf zwischen zwei Handys (zweites Android-Handy mit der DEV-App nötig)
Nur, was live ausprobiert werden muss; Codes, Fehler und „gleicher Kampf auf beiden Handys“ sind automatisch getestet.
- [ ] NFC an beiden Handys einschalten. Beide: Roboter → „Kämpfen“ → „Handys aneinander (NFC)“. Auf einem „Ich scanne“ tippen, Rücken an Rücken halten → auf beiden startet derselbe Kampf (gleicher Verlauf, gleicher Sieger aus Sicht beider).
- [ ] Wie lange muss man die Handys halten, klappt es zuverlässig? Funktioniert es auch umgekehrt (anderes Handy scannt)?
- [ ] NFC aus: Hinweis mit „NFC einschalten“; nach dem Einschalten und Zurückkehren ist das Handy bereit.
- [ ] QR: Handy A „QR-Code zeigen“, Handy B „QR-Code scannen“ → beim ersten Mal lädt Google den Scanner, danach Kamera ohne Rechte-Abfrage; Kampf startet. Scannt A danach B, sehen beide denselben Kampf.
- [ ] Code teilen (z. B. per Messenger an dich selbst), auf dem anderen Handy kopieren → „Code einfügen“ → Kampf.
- [ ] Während die NFC-Seite NICHT offen ist, reagiert das Handy an einem Kartenleser/Bezahlterminal wie bisher (GymLog antwortet nicht).

### 2.0.0 E5 Kämpfe gegen Übungsgegner, Tagebuch
Nur, was live ausprobiert werden muss; Regeln, Zufall, Codes und Balance sind automatisch getestet.
- [ ] „Kämpfen“ → Rostlaube: Wirkt der Kampfbildschirm (Roboter, Lebensbalken, Textkasten)? Antippen, „Automatisch“ und „Überspringen“ ausprobieren; Treffer blitzen auf, K.O. kippt den Roboter um.
- [ ] Nach einem Sieg ist der nächste Übungsgegner frei; „Nochmal“ bringt einen anderen Kampfverlauf.
- [ ] Fühlt sich die Schwierigkeit gut an (Rostlaube leicht, Stahlkoloss schwer)? Lohnt es sich, das Kampfprogramm anzupassen?
- [ ] Kampf-Tagebuch: Bilanz stimmt, Antippen spielt den Kampf genau gleich noch einmal ab.

### 2.0.0 E4 Kampfprogramm, Module, Name, Lackierung
Nur, was live ausprobiert werden muss; Speichern, Regeln, Migration und Backup sind automatisch getestet.
- [ ] Update von 2.0.0-dev.82 (Schema 11) auf die neue DEV-App: Trainings, Körper und Einstellungen sind unverändert da; der Roboter ist sofort da.
- [ ] Roboter benennen (Karte oben, später über den Stift); der Name steht in der Kopfzeile.
- [ ] Kampfprogramm: Slot antippen, Aktion wählen; per Griff ziehen zum Sortieren – fühlt sich das gut an? Dieselbe Aktion hintereinander zeigt „überhitzt“.
- [ ] Ein Modul mit den 2 Startpunkten freischalten, ein passives in einen Steckplatz setzen; Werte (Leben/Präzision) ändern sich passend. Lackierung wählen (gesperrte zeigen „ab N Trainings“).
- [ ] Backup erstellen und wieder einspielen: Roboter mit Name, Programm und Modulen ist danach gleich.

### 2.0.0 E3 Pixel-Roboter
Nur, was live ausprobiert werden muss; alle Stufen, Gesichter und Kombinationen sind automatisch geprüft.
- [ ] Roboter-Tab: Gefällt dir der Roboter (Größe, Schärfe der Pixel, Farben) in hell und dunkel? Passen die drei Stufen zu „dünn / stabil / massiv“?
- [ ] Beschriftungen und Linien gut lesbar, nichts überlappt; Antippen einer Region zeigt die Attacke mit Schaden.
- [ ] Leerlauf: Antenne blinkt, der Roboter wippt leicht – angenehm oder störend? Sprechblase: jeden Tag ein anderer Satz.

### 2.0.0 E2 Spielwerte (vorläufige Liste im Roboter-Tab)
Nur, was live ausprobiert werden muss; alle Formeln sind automatisch getestet.
- [ ] Roboter-Tab mit deinen echten Daten: Passen die Prozent der Regionen zu deiner letzten Woche? Fühlen sich Stärken und Stufen plausibel an?
- [ ] Akku, Serie, Präzision, Tempo, Leben, Glück: Stimmen die Werte mit deinem Gefühl überein (z. B. Tempo bei einem zügigen Training)? Die Info-i erklären jeden Wert kurz.
- [ ] Falls angezeigt: „Übungen ohne Kategorie“ → „Übungen öffnen“ führt zur Übungsliste.

### 2.0.0 E1 Navigation (Roboter-Tab, Verlauf in der Statistik)
Nur, was live ausprobiert werden muss; Navigation, Reiter und Rückweg sind automatisch getestet.
- [ ] Tableiste: zweiter Tab „Roboter“ mit Pixel-Kopf – wirkt das Symbol neben den anderen stimmig (umrandet, ausgewählt gefüllt)?
- [ ] Statistik: vier Reiter passen in eine Zeile; auf „Verlauf“ verschwindet die Zeitraum-Auswahl ruhig (kein Springen, das stört).
- [ ] Verlauf → ein Training öffnen → Zurück landet wieder im Verlauf; Wischen zwischen den Reitern fühlt sich normal an.

### 1.8.1 Bugfixes
- [ ] Gerät mit lbs-Scheiben (Standard-Steigerung): Von 32 kg mit „+“ auf 38 kg, weiter auf 45 kg; 66 → 72 → 79 kg – passend zum Aufdruck.
- [ ] Körper: Körperfett usw. auswählen – Linie „Ø 7 Tage“ wie beim Gewicht, Kennzahl „Aktuell (Ø 7 Tage)“.
- [ ] Erinnerung vor dem Training an den nächsten Tagen: jedes Mal ein anderer Spruch.

### 1.8.0 Feedback aus der App
Nur, was live ausprobiert werden muss; Felder, Senden, Fehlerfall und Entwurf sind automatisch getestet.
- [ ] Einstellungen → „Version, Updates und Feedback“ → „Feedback geben“: Bug bzw. Funktionswunsch eintippen und senden → „Danke!“; ein paar Sekunden später steht die Antwort in der Google-Tabelle (Version, Kanal, Android richtig). Danach mir Bescheid geben, dann teste ich „Werte das Feedback aus“.
- [ ] Flugmodus an, senden → Hinweis „hat nicht geklappt“, Text bleibt; App schließen und wieder öffnen → Text ist noch da; „Im Browser öffnen“ zeigt das ausgefüllte Formular.
- [ ] Danach die Test-Antworten in Formular und Tabelle löschen.

### 1.7.1 Bugfixes
- [ ] Körper → „Weitere Werte“ → z. B. Körperfett antippen: die Seite reicht bis direkt an die Tastatur, kein leerer Streifen darüber; scrollen über die ganze Höhe.
- [ ] Ebenso bei Notiz zur Übung, Gewicht-/Wdh-Dialog im Training und im Puls-Profil: hinter dem Dialog ist die Seite bis zur Tastatur zu sehen.
- [ ] Nach einem Update-Download heißt der Knopf „Zur APK“ und öffnet den Ordner mit der Datei.

### 1.7.0 Mehr Körperdaten, Ansicht für die Gerätehalterung
Nur, was live ausprobiert werden muss; Speichern, Umschalten, Reihenfolge und Backup sind automatisch getestet.
- [ ] Körper: „Weitere Werte“ aufklappen, Werte der Waage eintragen und speichern; Tastatur und Felder bequem (auch mit Komma). Die Chips über dem Diagramm zeigen Körperfett usw., Kennzahlen passen.
- [ ] Einstellungen → Training → Übungsansicht „Gerätehalterung“: Handy in die Halterung am Gerät – sind „Satz speichern“ und die Pause oben gut erreichbar, während der untere Rand verdeckt ist? Pausenende vibriert wie gewohnt (auch gesperrt).
- [ ] Zurück auf „Standard“: alles wie vorher.

### 1.6.3 Bugfixes: Berechtigung, Übungs-Rekord, Steigerung, Vibrationsstärke
Nur, was live ausprobiert werden muss; Rekord-, Steigerungs- und Vibrationslogik sind automatisch getestet.
- [ ] **Echte App** (nach dem Release): Einstellungen → Pulsmesser → „Pulsmesser suchen“ fragt nach „Geräte in der Nähe“. Falls früher abgelehnt: Hinweis mit „Einstellungen öffnen“ führt zu den Berechtigungen von GymLog.
- [ ] Training: In der aktiven Übung steht „Rekord … · noch …“; der Satz, der den Rekord überschreitet, leuchtet rot und vibriert einmal; danach „Neuer Rekord: … (vorher …)“. Zusammenfassung: „Neue Rekorde – Volumen: …“.
- [ ] Steigerungsvorschlag mit Begründung darunter, z. B. bei einer Übung, die letztes Mal 3 × gleich war (auch ohne Ziel im Plan).
- [ ] Einstellungen → Training → Vibration: Schieber bewegen, beim Loslassen ein kurzer Puls in der gewählten Stärke; 0 = aus. Pausenende (auch bei gesperrtem Display) vibriert spürbar schwächer bei z. B. 30 %.
- [ ] Garmin (optional): Krafttraining-Aktivität mit „HF während Aktivität übertragen“ statt „Herzfrequenz übertragen“ – kommen „Pause vorbei“-Benachrichtigungen dann auf der Uhr an?

### 1.6.2 Boxplot, Geschlecht, APK installieren
Am Handy bestätigt (2026-11-12). Nur, was live ausprobiert werden muss; Boxplot-Werte, Farben und die Download-Seite sind automatisch getestet.
- [x] Puls-Profil: Das gewählte Geschlecht ist blau hervorgehoben (ebenso Zeitraum in Körper/Statistik).
- [x] Zusammenfassung: Pulsverteilung als Boxplot – Kasten, Median, Whisker, evtl. Ausreißer-Punkte, „max.“ (rot) und „min.“ passend zu Kurve und Ø/Max; daneben „Ø bisher“. Ausführlicher i-Text verständlich?
- [x] Update (nach dem nächsten DEV-Release): Download läuft mit Fortschritt; am Ende Benachrichtigung „Update geladen“ – Antippen öffnet den Ordner GymLog in „Dateien“; „Ordner GymLog öffnen“ in der App ebenso. Kein großer Einstellungs-Knopf mehr, nur der Hinweis.
- [x] Direkt nach einem neuen DEV-Release (innerhalb weniger Minuten) laden: Die APK enthält die neue Version (nach dem Installieren zeigt „Über“ sie, kein blauer Punkt mehr). Falls GitHub noch die alte liefert: Meldung „noch die vorige Version“ statt einer falschen Datei.
- [x] Zwei DEV-Updates nacheinander: Jedes lädt neu herunter (Name mit Version, z. B. `gymlog-1.6.2-dev.54.apk`), im Ordner liegt danach nur die neueste APK.
- [x] APK antippen: Android fragt einmal, ob „Dateien“ installieren darf → erlauben → Installation klappt, Trainings bleiben erhalten. Keine Meldung „unbekannte Quelle com.android.providers.media“ mehr.

### 1.6.1 Bugfixes und Laktatschwellen-Zonen
Nur, was live ausprobiert werden muss; Zonen, Vorschläge, Speichern, Backup-Ablauf und Download-Anzeige sind automatisch getestet.
- [ ] Körper → Puls-Profil → Eintragen: LSHF über den Weg im i (am Feld) in Garmin Connect finden und eintragen; Warnung und Pause erscheinen sofort, nichts verspringt; Geschlecht antippen hebt die Auswahl hervor; Speichern klappt auch ohne Geburtsjahr.
- [ ] Auf der Uhr „Basiert auf: %LSHF“ einstellen: Die Zonen in GymLog stimmen mit denen der Uhr überein, die Pulsfarbe im Training auch.
- [ ] Training mit laufender Pause beenden, App verlassen und warten: Es vibriert nichts mehr, keine Pausen-Benachrichtigung.
- [ ] Zusammenfassung: Pulskurve und Pulsverteilung so breit wie die Kacheln darüber; rote „max.“-Linie im Violinplot; Erholungspuls nach ein paar harten Sätzen plausibel (positiv).
- [ ] Info-i: Texte kurz genug? (Stichproben: Puls, Pulsverteilung, Zonen, Kraftindex)
- [ ] Körper: Keine Liste mehr auf der Seite; „N Einträge“ öffnet die Liste.
- [ ] Einstellungen → Automatische Buchung: Knopf neben der Adresse öffnet die Seite im Browser.
- [ ] Update (DEV-App, sobald eine neuere DEV-Version veröffentlicht ist): „APK herunterladen“ zeigt den Fortschritt bis zum Ende (kein Hänger bei 25/25 MB?), danach „Gespeichert: Download/GymLog/…“; Datei über die Benachrichtigung oder „Downloads öffnen“ antippen und installieren. Play Protect meldet nichts. Beim nächsten Update liegt nur noch eine APK im Ordner.
- [ ] Einstellungen → Daten → „Backup erstellen“: kein Dialog, Meldung mit dem Ort; Datei liegt in Download/GymLog (Dateien-App). „Backup teilen oder anderswo speichern“ funktioniert wie bisher.

### 1.6.0 Pulsbereiche, Cardio und Auswertungen
Nur, was live ausprobiert werden muss; Rechnen, Speichern und Abläufe sind automatisch getestet.
- [ ] Körper → Puls-Profil: Maximalpuls aus Garmin Connect eintragen (stimmt der Hinweis im i?); die Bereiche passen zu denen der Uhr.
- [ ] Training: Die Pulsfarbe wechselt passend zu den Bereichen der Uhr (grau, blau, grün, orange, rot).
- [ ] Warnung testweise niedrig setzen (z. B. 100): Anzeige rot, Handy vibriert 2 × lang, nicht öfter als alle 2 Minuten.
- [ ] Übung mit „Pause nach Puls“: Die Pausenleiste zeigt „♥ < …“, die Pause endet, sobald der Puls darunter fällt; Vibration wie gewohnt.
- [ ] Aufwärm-Übung (Zeit, Pulsziel Bereich 2 für 2–3 min): Der Timer zählt nur im Ziel, „Ziel erreicht“ mit Vibration; im Verlauf steht „im Ziel …“.
- [ ] Zusammenfassung: Zeit in Pulsbereichen, Erholungspuls und Kalorien plausibel; Statistik → Gesamt: Erholungspuls, Wochenbelastung, Kalorien je Woche.

### 1.5.1 Puls: Verbesserungen
Nur, was live ausprobiert werden muss; Speichern, Zusammenfassen und Rechnen sind automatisch getestet.
- [ ] Einstellungen → Pulsmesser → Testen: zeigt den Puls und „RR-Intervalle: ja/nein“ – bitte melden, was deine Garmin liefert.
- [ ] Training: Der Puls steht groß rechts in der aktiven Übung vor dem Griff, auch bei langen Übungsnamen gut lesbar; oben in der Kopfzeile nicht mehr.
- [ ] Nach einem Satz zeigt die Satzzeile „♥ …“ (Spitze), plausibel zur Uhr.
- [ ] Training beenden: Zusammenfassung mit Kurve, Pulsverteilung (Violinplot, ab dem zweiten Training des Plans mit „Ø bisher“) und Spitzenpuls je Übung; im Verlauf dasselbe. Wirkt der Violinplot verständlich?
- [ ] Statistik öffnet auf „Gesamt“ (Reihenfolge Gesamt | Übung | Rekorde) und zeigt „Trainingspuls“; unter Übung „Puls bei dieser Übung“.
- [ ] Ein Training aus 1.5.0 mit Puls: nach dem Update weiter Kurve und Werte im Verlauf.

### 1.5.0 Herzfrequenz per Bluetooth
Nur, was live ausprobiert werden muss; Aufzeichnung, Speichern und Anzeige sind automatisch getestet.
- [ ] Garmin-Uhr „Herzfrequenz übertragen“ einschalten; Einstellungen → Pulsmesser → „Pulsmesser suchen“: Android fragt einmal nach „Geräte in der Nähe“ (nicht nach dem Standort), die Uhr erscheint in der Liste, antippen speichert sie.
- [ ] „Testen“ zeigt nach wenigen Sekunden „Aktuell: … bpm“, passend zur Uhr.
- [ ] Training starten: Kopfzeile zeigt das Herz und den Puls; Uhr kurz weit weg bzw. Übertragen aus und wieder an – „–“, dann verbindet GymLog sich von selbst wieder.
- [ ] Display für ein paar Minuten sperren: Danach ist die Kurve in dieser Zeit nicht leer.
- [ ] Training beenden: Zusammenfassung zeigt „Puls“ mit Ø/max und Kurve; im Verlauf dasselbe. Die Uhr zeigt kein verbundenes Gerät mehr.
- [ ] Mit „Bei Aktivität übertragen“ auf der Uhr: Krafttraining auf der Uhr starten, GymLog-Training starten – verbindet sich ohne weiteres Zutun.
- [ ] **Echte App nach dem Release von 1.5.0:** dasselbe einmal kurz (der Release-Build wird anders verkleinert als die DEV-App).

### 1.4.0 Import aus FitNotes
Nur, was live ausprobiert werden muss; Einlesen, Zuordnen und Speichern sind automatisch getestet.
- [ ] In FitNotes ein Training teilen und als Textdatei aufs Handy speichern; in GymLog DEV unter Einstellungen → Pläne „Plan aus FitNotes importieren“ → die Datei lässt sich im Dateiauswahl-Dialog finden und öffnen.
- [ ] Vorschau: Übungen, Sätze, Wechsel/Superset und Zuordnungen stimmen mit FitNotes überein; eine Zuordnung per Antippen ändern.
- [ ] Nach „Importieren“: Plan-Seite öffnet sich, Trainingstage eintragen; Plan im Training-Tab starten – Gewichte stehen unter „Letztes Mal“ vorbefüllt, Wechsel und Superset wirken wie erwartet.
- [ ] Verlauf: das importierte Training steht am Datum der Datei.

### 1.3.1 Fehlerbehebungen
Nur, was live ausprobiert werden muss; Abläufe sind automatisch getestet.
- [ ] DEV-App: „Satz speichern“ und ein Rekord vibrieren nicht mehr; das Pausenende vibriert 3 × kurz (300 ms) und ist gut spürbar.
- [ ] DEV-App: Neues DEV-Update – nur Benachrichtigung und blauer Punkt, keine Update-Seite von selbst.
- [ ] DEV-App: Verlauf zeigt bei Trainings eines Plans „+… %“ bzw. „−… %“; Statistik zeigt „Trainingsvolumen“ mit einem Balken pro Training.
- [ ] **Echte App nach dem Release von 1.3.1:** Erinnerung „Abend vorher“ und „Vor dem Training“ kommen an (z. B. Trainingstag morgen bzw. in ~1 h einstellen), ebenso der Pausen-Countdown auf dem Sperrbildschirm.

### 1.3.0 Verbesserungen während des Trainings
Nur, was live ausprobiert werden muss; Abläufe sind automatisch getestet.
- [ ] Vibration deutlich stärker: nach „Satz speichern“, bei einem Rekord, am Pausenende in der App und bei gesperrtem Display.
- [ ] Pause läuft, Display sperren: Der Countdown steht auf dem Sperrbildschirm; am Ende vibriert es und „Pause vorbei“ erscheint dort.
- [ ] Zeitübung: Pfeil neben „Start“ auf ↓ stellen, Countdown starten, Display sperren: Countdown auf dem Sperrbildschirm, am Ende Vibration und „Zeit um“. Beim nächsten Satz/Training steht der Pfeil noch auf ↓.
- [ ] Zeitübung mit ↑ (Hochzählen), Display sperren: die laufende Zeit steht auf dem Sperrbildschirm.
- [ ] Eine weiter unten liegende Übung antippen: Die Liste scrollt, bis ihr Anfang oben steht; alles fühlt sich ruhig an (kein Springen).

### 1.2.2 DEV-App und Updates über GitHub
Nur, was live ausprobiert werden muss. Einmalig vorher: Token anlegen (README, „Einmalig: GitHub-Token“).
- [ ] PC: `./scripts/release-dev.sh` läuft durch; auf GitHub gibt es genau eine Vorab-Release „GymLog DEV …“, „Latest“
  bleibt 1.2.1.
- [ ] Handy: `gymlog-dev.apk` aus dieser Release im Browser laden und über die bisherige DEV-App installieren (klappt ohne
  Deinstallieren); Über zeigt die Version `1.2.2-dev.…` und unter „Testliste und Änderungen (DEV)“ diese Liste.
- [ ] Play Protect blockiert diese DEV-App nicht mehr als schädlich (höchstens der Hinweis „unbekannter Entwickler“).
- [ ] Update testen: auf dem PC `git commit --allow-empty -m "chore: test dev update"` und
  `./scripts/release-dev.sh --quick`. DEV-App öffnen (auch aus dem Hintergrund): Benachrichtigung und Update-Seite
  erscheinen; danach blauer Punkt am Zahnrad und bei „Über“.
- [ ] „APK herunterladen“: Browser lädt die APK, Datei antippen, Android installiert; DEV-App startet mit neuer Version,
  Daten sind noch da, der blaue Punkt ist weg.
- [ ] „Auf GitHub ansehen“ öffnet die Release im Browser; die Seite wirkt auch im Dunkelmodus gut lesbar.
- [ ] Release 1.2.2 mit `./scripts/release.sh`: Release erscheint ohne Browser mit Text und APK als „Latest“.
- [ ] Echte App: 1.2.2 wie gewohnt installieren; Play Protect blockiert nicht.

### 1.2.1 Verbesserungen
Nur, was am Handy angesehen werden muss; Abläufe sind automatisch getestet.
- [ ] Einstellungen: Startseite und Unterseiten wirken übersichtlich, Abschnitte klar getrennt (auch im Dunkelmodus).
- [ ] Langes Drücken auf einen Plan-Chip öffnet die Plan-Seite; „Frei“ ist weg.
- [ ] Über → „Nach Updates suchen“: zeigt „Du hast die neueste Version“ bzw. nach dem nächsten Release „Neue Version …“;
  „Zur Release-Seite“ öffnet GitHub im Browser.

### 1.2.0 Benachrichtigungen
Nur, was am Handy geprüft werden muss; Zeitpunkte, Texte, Einstellungen und Synchronisierung sind automatisch getestet.
- [ ] Erster Start nach dem Update: Android fragt einmal nach Benachrichtigungen → „Zulassen“.
- [ ] Einen Plan auf einen Trainingstag morgen stellen, Abend-Erinnerung in den Einstellungen auf in 2–3 Minuten setzen:
  Benachrichtigung „Morgen um …“ kommt pünktlich; „Slot buchen“ öffnet die Buchungsseite im Browser.
- [ ] „Vor dem Training“ mit Trainingstag heute in ~20 Minuten und Vorlauf 15 min: Benachrichtigung mit Spruch kommt.
- [ ] Handy neu starten, dann eine dieser Erinnerungen abwarten: kommt trotzdem.
- [ ] Satz speichern, App in den Hintergrund / Display sperren: Countdown „Pause“ auf dem Sperrbildschirm, Vibration am
  Ende, Benachrichtigung verschwindet kurz danach.
- [ ] Update-Hinweis (erst mit der nächsten Version prüfbar, weil 1.1.0 noch nicht nachsieht): Nach dem Release von
  1.2.1/1.3.0 die Release-App 1.2.0 öffnen → Benachrichtigung „GymLog … ist da“, Tippen öffnet die Release-Seite.

### 1.1.0 Gewichtseinstellungen
Nur, was sich am Handy bzw. im Studio prüfen lässt; Rechnung, Migration, Formular und Anzeige sind automatisch getestet.
- [ ] Nach dem Update der DEV-App (Migration auf Schema 3): Verlauf und Statistik unverändert; Latzug & Co. stehen in der
  Übung auf „Standard“, Bizepscurls am Kabel auf „Stufen“ mit 4,5.
- [ ] Im Studio an einem 15-lbs-Gerät: + und − ergeben genau die Zahlen auf den Scheiben (z. B. 45 → 52 → 59 → 66).
  Besonders prüfen: Steht auf der 85-lbs-Scheibe 38 oder 39, und bei 160 lbs 72 oder 73? Beinpresse: Steckgewicht?
- [ ] Am Seilzug mit Stufen: „Stufe 10 · 45 kg“ passt zur Scheibe 10; antippen der Zahl → „Stufe eingeben“.

### 1.0.1 Bugfixes (vor dem ersten Release)
In der **DEV-App** (nach `./scripts/install-dev.sh`). Die DEV-App behält ihre Daten und ihre Backup-Erinnerung.
- [ ] Pausen-Vibration im Hintergrund: Satz speichern, App wechseln (z. B. Startbildschirm) → zum Pausenende 3 × kurz.
  Dasselbe mit gesperrtem Display. Zurück in GymLog nach dem Ende: „Pause vorbei“, aber keine zweite Vibration.
- [ ] Zurück in GymLog **vor** dem Ende: die App vibriert wie bisher genau einmal.
- [ ] Vibration in den Einstellungen aus: auch im Hintergrund keine Vibration.
- [ ] Letzten Satz speichern, gleich „Beenden“: auf der Zusammenfassung keine Pausenleiste und keine Vibration, auch
  nicht nach Ablauf der Pause.
- [ ] Keine Hinweise mehr bei Satz speichern, Satz löschen, Training verwerfen, Körpergewicht speichern, Plan löschen,
  Backup/Export. Körpergewicht wegwischen → Hinweis mit „Rückgängig“, verschwindet nach ~5 s von selbst.
- [ ] Verlauf: Training löschen (Rückfrage) → Hinweis „Training gelöscht“ mit „Rückgängig“ → Training mit allen Sätzen
  wieder da.
- [ ] „+ Plan“: kein gelb-schwarzer Streifen hinter dem Dialog.
- [ ] Superset/Rotation am Griff oben rechts anfassen: Rahmen schrumpft auf eine Zeile mit den Übungsnamen; zwischen
  zwei einzelne Übungen schieben → landet dort; danach wieder vollständig. Kurz antippen ändert nichts.
- [ ] Superset: Untertitel „Pause wie bei letzter Übung“ in einer Zeile; ⋮ → „Pause einstellen“ → Dialog „Pause nach
  jeder Runde“ mit „wie bei letzter Übung“; +/− ändert die Größe des Dialogs nicht.
- [ ] Rotation: ⋮ → „Wechsel einstellen“ → kompakt „[−] 1 [+] Training“, bei 2 „Trainings“.
- [ ] Zusammenfassung ohne Backup-Hinweis. Einstellungen → Daten: gelbe Karte „Letztes Backup vor … Tagen“, wenn die
  Erinnerung fällig ist (DEV-App: dein bisheriger Wert); „Backup erstellen“ dort → Karte verschwindet.
- [ ] Statistik → Gesamt: Serie als zweite Karte (Flamme, „N Wochen in Folge“ bzw. „Keine aktive Serie“, längste Serie
  „nicht aktiv“); Körpergewicht direkt darunter ohne Schalter.
- [ ] „Über“: Version 1.0.1, Build 13.

**Danach: erstes Release** (auf dem PC, README „Neue Version veröffentlichen“) und echte App installieren
- [ ] Release 1.0.1 auf GitHub mit APK; Text = Changelog 1.0.1 mit Installationshinweisen.
- [ ] Release-App: Icon blau „GymLog“; Start ohne Trainings und Pläne, mit den 94 Standardübungen; Einstellungen ohne
  Entwickler-Bereich; Backup-Erinnerung 30 Tage; „Über“ zeigt 1.0.1. Ein Backup aus der DEV-App lässt sich hier
  wiederherstellen.

### Gesamt-Testliste Version 1.0 (am Handy abgearbeitet, 2026-11-06; Anmerkungen → 1.0.1)
Zuerst in der **DEV-App** (gelbes Icon „GymLog DEV“). Die Release-App war noch nie installiert und startet daher ohne
Daten (keine Migration nötig); sie wird erst nach bestandener Liste installiert.

**Installation und Aussehen**
- [ ] Launcher: „GymLog DEV“ gelb mit dunkler Hantel und „DEV“, neben „GymLog“ (blau, weiße Hantel); Android 13+ mit
  „Designsymbole“: beide einfarbig, DEV mit „DEV“.
- [ ] Start hell: kein weißer Blitz, Statusleisten-Symbole dunkel; Start dunkel: dunkler Hintergrund, helle Symbole.
- [ ] Hell/Dunkel/System in den Einstellungen wirkt sofort; große Systemschrift (auch Maximum): nichts überlappt,
  keine mitten im Wort getrennten Texte.
- [ ] Hochformat bleibt; Schrift ist Barlow; Zahlen springen beim Zählen nicht.

**Leerer Start** (Einstellungen → „Alle Daten löschen“)
- [ ] Training „Füge Übungen hinzu oder starte direkt.“, Verlauf/Statistik/Körper mit Hinweistexten; leeres freies
  Training starten → Hinweis, „Beenden“ → „Keine Sätze erfasst. Training verwerfen?“.
- [ ] Einstellungen → Übungen/Archiv/Pläne leer mit Hinweis; „+ Übung hinzufügen“ → „Noch keine Übungen …“ + „Neue
  Übung anlegen“.
- [ ] Einstellungen → Übungen → Symbol „Standardübungen hinzufügen“ (oben, neben dem Archiv) → „94 Übungen …“ →
  „Hinzufügen“: Liste gefüllt, Kategorie-Filter zeigen jeweils passende Übungen; erneut antippen → „Alle
  Standardübungen sind schon vorhanden“.

**Mit Demo-Daten** („Demo-Daten erzeugen“)
- [ ] Pläne: Chips ohne Haken, sofortiger Wechsel; Reihenfolge ziehen, wischen + Rückgängig, „Im Plan bearbeiten“,
  Long-Press-Menü (Umbenennen/Duplizieren/Löschen), „+ Plan“.
- [ ] Superset (orange) und Rotation (grün) in „Oberkörper“: verschieben, innen umsortieren, ⋮-Menü, ⓘ, „Als Nächstes
  trainieren“, neue Gruppen erstellen und auflösen.
- [ ] Training „Oberkörper“: Timer, Vorbefüllung, „Letztes Mal“, Vorschlag-Chip, Satz speichern (Vibration, Snackbar,
  Rückgängig), Rekord (rotes Aufleuchten), Superset-Wechsel ohne Pause, Pausenleiste nach der Runde (−15/+15,
  Überspringen, „Pause vorbei“ mit Vibration), Display bleibt an, Notiz zur Übung, Stoppuhr bei Plank.
- [ ] Andere Übung antippen, Reihenfolge ändern, „+1 Satz“, „Überspringen“, „Übung beenden“, „Wieder öffnen“,
  Satz ändern/löschen, „+ Übung hinzufügen“, Superset in der Session bilden.
- [ ] App wegwischen und neu öffnen: gleiche Session, aktive Übung, Pausenrest.
- [ ] „Beenden“ → Zusammenfassung: Dauer, Sätze, Volumen ±%, Rekorde, Plan übernehmen, Notiz, Backup-Hinweis →
  „Fertig“; die Rotation ist danach weitergerückt.
- [ ] Verlauf: Monate, Rekord-Pokal, Detail (Zeiten ändern, Notiz, Sätze ändern, Übung entfernen, Training löschen).
- [ ] Statistik: Zeitraum, Übung mit Metriken + ⓘ + Rekordpunkten + Kennzahlen, Gesamt (Kraftindex, Körpergewicht
  einblenden, Wochenvolumen, Kalender, Dauer, Kategorien), Rekorde → Tippen öffnet Übung; Tab öffnet ohne Verzögerung.
- [ ] Körper: Eintrag mit Komma, Überschreiben-Rückfrage, Diagramm mit Ø 7 Tage, Kennzahlen, wischen + Rückgängig.
- [ ] Übung bearbeiten (Typ gesperrt nach Training, ⓘ Kraftindex), archivieren/wiederherstellen, löschen.

**Daten**
- [ ] CSV exportieren (Teilen und „Speichern unter …“), Backup erstellen → „Letztes Backup“, „Alle Daten löschen“ →
  Backup wiederherstellen (Vorschau) → alles inkl. Supersets/Rotationen zurück; fremde Datei → Meldung, nichts ändert
  sich; während eines Trainings gesperrt.
- [ ] „Über“: Version 1.0.0, Build 12, Schemaversion 2, Lizenzen.

**Erste Installation der Release-App** (nach bestandener Liste, durch dich mit `scripts/install-release.sh`)
- [ ] Icon blau „GymLog“ neben „GymLog DEV“; Start ohne Trainings und Pläne, aber mit den 94 Standardübungen
  (Einstellungen → Übungen, „+ Übung hinzufügen“); Einstellungen ohne Entwickler-Bereich; „Über“ zeigt
  Version 1.0.0. Ein Backup aus der DEV-App lässt sich hier wiederherstellen (z. B. selbst angelegte Übungen/Pläne).

### 1.0.0 Übungsbibliothek (Nachtrag)
Die DEV-App hat schon eine Datenbank und bekommt die Bibliothek deshalb nicht automatisch.
- [ ] Mit deinen bisherigen DEV-Daten: Einstellungen → Übungen → „Standardübungen hinzufügen“ → Dialog nennt die Zahl
  der fehlenden Übungen → „Hinzufügen“ → Snackbar „… Übungen hinzugefügt.“; eigene Übungen mit gleichem Namen
  (z. B. „Bankdrücken“) sind nicht doppelt und unverändert; archivierte tauchen nicht wieder auf.
- [ ] Kategorien durchklicken (Brust … Sonstiges): Zuordnung und Typ-Symbol (Gewicht/Körpergewicht/Uhr) passen; fehlt
  dir eine Übung oder heißt sie im Studio anders, einfach melden oder selbst umbenennen.
- [ ] „+ Übung hinzufügen“ im Plan: Suche „curl“ findet alle Curl-Varianten; „Plank“ startet mit Stoppuhr,
  „Laufband“ ebenso.
- [ ] Eine Standardübung bearbeiten (z. B. Gewichtsschritt 1,25 kg) und eine ungenutzte löschen → „Standardübungen
  hinzufügen“ bietet genau diese eine wieder an.

### M10 Feinschliff
- [ ] Siehe Gesamt-Testliste; zusätzlich gezielt: Start hell/dunkel, beide Icons, Systemschrift auf Maximum
  (Training mit Pausenleiste, Statistik → Gesamt, Verlaufsdetail mit übersprungener Übung, Snackbar „Rückgängig“).


### M0 Grundgerüst
Am Pixel 4a (5G) per USB geprüft (`install-dev.sh` + Screenshot): Training-Tab im hellen Design, Barlow, Statusleiste lesbar.
Handy verbinden: per USB `./scripts/phone-connect-usb.sh` (einmalig vorher `./scripts/host-setup-usb.sh` auf dem Host),
per WLAN `./scripts/phone-connect-wifi.sh`; danach `./scripts/install-dev.sh`.
- [ ] App heißt im Launcher **„GymLog DEV“** und ist eine eigene App neben „GymLog“ (falls installiert, bleibt diese unberührt).
- [ ] Vier Tabs unten: Training, Verlauf, Statistik, Körper. Jeder zeigt Titel + Leerzustand; Wechsel ist sofort.
- [ ] Zahnrad oben rechts öffnet „Einstellungen“ ohne Tableiste; Zurück (Pfeil und Systemgeste) führt zum vorherigen Tab.
- [ ] Erneutes Tippen auf den aktiven Tab ändert nichts Sichtbares (springt zur Startseite des Tabs).
- [ ] Drehen des Handys: App bleibt im Hochformat.
- [ ] System auf Dunkelmodus umstellen: Hintergrund Eisen (fast schwarz), Tableiste etwas heller, aktiver Tab blau hinterlegt.
  Hellmodus: Hintergrund Stahl (hellgrau).
- [ ] Schrift ist Barlow (schmal, technisch – nicht die Standard-Roboto).
- [ ] Systemschrift auf groß stellen: nichts wird abgeschnitten.

### M1 Datenbank
Daten sind in den Tabs noch nicht sichtbar (ab M2). Geprüft wird, dass die Datenbank auf dem Handy funktioniert.
Vorher: Handy entsperren, dann `./scripts/phone-connect-usb.sh` und `./scripts/install-dev.sh`.
- [ ] App startet wie bisher im Training-Tab, ohne Fehlermeldung oder Absturz.
- [ ] Zahnrad → Einstellungen zeigt den Abschnitt „Entwicklung (nur GymLog DEV)“ mit „Demo-Daten erzeugen“ und
  „Alle Daten löschen“ (rot).
- [ ] „Demo-Daten erzeugen“ → Dialog → „Abbrechen“: nichts passiert.
- [ ] „Demo-Daten erzeugen“ → „Erzeugen“: nach höchstens ein bis zwei Sekunden Snackbar
  „Demo-Daten erzeugt: 42 Trainings, 586 Sätze, 60 Körpergewicht-Einträge.“ (am 3.11.; an anderen Tagen leicht anders).
- [ ] App komplett schließen (aus der Übersicht wischen), neu öffnen, erneut „Demo-Daten erzeugen“: gleiche Zahlen
  (Daten werden ersetzt, nicht verdoppelt).
- [ ] „Alle Daten löschen“ → Dialog mit rotem „Löschen“ → Snackbar „Alle Daten gelöscht.“

### M2 Übungen und Pläne
Vorher: Handy entsperren, `./scripts/phone-connect-usb.sh`, `./scripts/install-dev.sh`, in den Einstellungen „Demo-Daten erzeugen“.
- [ ] Training-Tab: Chips „Oberkörper“, „Unterkörper“, „Frei“, „+ Plan“. Ein Tap wählt; nach App-Neustart ist dieselbe Auswahl aktiv.
- [ ] Plan-Kacheln zeigen Typ-Symbol, Name, Ziel („3 × 8“, „3 × 60 s“) und „Zuletzt: …“ mit sinnvollen Werten.
- [ ] Griff rechts ziehen → Reihenfolge ändert sich und bleibt nach Neustart erhalten.
- [ ] Kachel nach links wischen → verschwindet, Snackbar „… entfernt“ mit „Rückgängig“ → kommt an gleicher Stelle zurück.
- [ ] Kachel antippen → „Im Plan bearbeiten“: Sätze, Ziel-Wdh, Pause mit −/+; Werte stehen nach Schließen in der Kachel.
  „Übung bearbeiten“ öffnet das Übungsformular.
- [ ] „+ Übung hinzufügen“: Suche (z. B. „bank“), „Zuletzt verwendet“, Kategorien; schon enthaltene sind ausgegraut mit Haken.
- [ ] „Neue Übung anlegen“ aus der Suche: Name ist vorbefüllt; Typ „Zeit“ wählen → Ziel-Dauer statt Ziel-Wdh; Speichern
  → Übung steht unten im Plan.
- [ ] „+ Plan“ → Name „Test“ → neuer leerer Plan ist ausgewählt („Dieser Plan hat noch keine Übungen.“). Gleicher Name
  nochmal → Fehlermeldung im Dialog.
- [ ] Chip lange drücken → Umbenennen / Duplizieren (Kopie wird ausgewählt) / Löschen (mit Rückfrage → „Frei“ ausgewählt).
- [ ] „Frei“: „Füge Übungen hinzu oder starte direkt.“; Übungen hinzufügen, wischen, Rückgängig.
- [ ] „Training starten“ → Übersicht „Läuft seit … Uhr“ mit den Übungen (vorläufig bis M3). „Beenden“ → „Keine Sätze
  erfasst. Training verwerfen?“ → „Weiter trainieren“ bleibt, „Verwerfen“ zurück zur Planung.
- [ ] Einstellungen → Übungen: Suche, Kategorie-Chips, „Neue Übung“, Tippen öffnet das Formular. Bei „Kniebeuge“ (hat
  Trainings) ist der Typ gesperrt mit Hinweis.
- [ ] Übung löschen (Papierkorb oben): neue Übung ohne Trainings → „löschen?“; „Bankdrücken“ → „archivieren?“ mit Hinweis
  auf Pläne. Archiv (Symbol oben rechts mit Zahl) → „Wiederherstellen“.
- [ ] Einstellungen → Pläne: Anzahl Übungen je Plan, Ziehen ändert die Chip-Reihenfolge im Training-Tab; ⋮-Menü
  Umbenennen/Duplizieren/Löschen.
- [ ] Systemschrift groß: Stepper-Werte und Kacheln bleiben lesbar, nichts überlappt.

### M3 Session-Kern
Vorher: `./scripts/install-dev.sh`, in den Einstellungen „Demo-Daten erzeugen“, Plan „Oberkörper“ wählen, „Training starten“.
- [ ] AppBar: „Oberkörper“, Timer läuft (h:mm:ss, Ziffern springen nicht), „Beenden“.
- [ ] Erste Übung ist aufgeklappt mit blauer Kante: „Satz 1 von 3“, Punkte, „Letztes Mal (…): …“, Gewicht und Wdh sind
  aus dem letzten Training vorbefüllt.
- [ ] −/+ ändern Gewicht (in Steigerungsschritten) und Wdh; Tippen auf die Zahl öffnet die Zahlentastatur („62,5“ und „62.5“).
- [ ] „Satz speichern“: kurze Vibration, Snackbar „Satz gespeichert“ mit „Rückgängig“; Satzzeile erscheint („1   62,5 kg × 8“).
  „Rückgängig“ entfernt ihn wieder.
- [ ] Satzzeile antippen → ändern oder löschen.
- [ ] Nach dem letzten Ziel-Satz klappt die Kachel zu (Haken, „3 Sätze, bestes …“); die nächste Kachel ist „Als Nächstes“
  markiert, aber nicht automatisch geöffnet. Erledigte Kachel antippen → Sätze + „Wieder öffnen“.
- [ ] Andere offene Übung antippen → wird aktiv; die vorige behält ihre Sätze („1/3“).
- [ ] Griff ziehen: offene Übungen lassen sich verschieben, erledigte bleiben an ihrem Platz.
- [ ] „+1 Satz“, „Überspringen“, „Übung beenden“ (erst ab einem Satz sichtbar).
- [ ] „+ Übung hinzufügen“ → Plank: Start → läuft sichtbar → Stopp übernimmt die Dauer; „Gewicht hinzufügen“ klappt ein
  Zusatzgewicht auf.
- [ ] Anderen Tab öffnen: oben „Training läuft – …“, Punkt am Training-Symbol; Tippen auf die Leiste führt zurück.
- [ ] App komplett schließen (aus der Übersicht wischen) und neu öffnen: gleiche aktive Übung, Sätze und Timer.
- [ ] „Beenden“ mit offenen Übungen → Rückfrage → Zusammenfassung: Dauer, Übungen, Sätze, Volumen mit ±% zum letzten
  „Oberkörper“; Schalter „Reihenfolge … übernehmen“ (erscheint, wenn du umsortiert oder Übungen hinzugefügt hast); Notiz;
  „Fertig“ → zurück zur Planung.
- [ ] Freies Training mit 1–2 Sätzen → Beenden → „Als Plan speichern“ → Name → Plan ist danach im Training-Tab ausgewählt.
- [ ] Training starten, ohne Satz „Beenden“ → „Keine Sätze erfasst. Training verwerfen?“.
- [ ] (Optional, dauert 12 h) Training starten, liegen lassen, am nächsten Tag öffnen → „Das Training vom … läuft noch.“
- [ ] Systemschrift groß: Kacheln, Stepper und Zusammenfassung ohne Überlappung.

### M4 Komfort im Studio
- [ ] Nach „Satz speichern“ erscheint über der Tableiste die gelbe Leiste „Pause 1:30“ mit Fortschritt; −15 s/+15 s
  ändern die Zeit; „Überspringen“ blendet sie aus. Die Leiste ist auch auf den anderen Tabs sichtbar.
- [ ] Bei 0: 3 × kurze Vibration, Leiste wird grün „Pause vorbei“ und verschwindet nach 10 s.
- [ ] App während der Pause schließen und wieder öffnen: Restzeit stimmt.
- [ ] Display geht während des Trainings nicht aus; nach dem Beenden wieder normal.
- [ ] Hat das letzte Training alle Ziel-Sätze geschafft, zeigt Satz 1 „Vorschlag: +2,5 kg“ (Körpergewicht: „+1 Wdh“,
  Zeit: „+5 s“). Tippen übernimmt, „×“ verwirft.
- [ ] Ein Satz über dem bisherigen Bestwert (z. B. Vorschlag übernehmen): Kachel leuchtet kurz rot, mittlere Vibration,
  Satzzeile mit rotem „Rekord“; Zusammenfassung listet „Neue Rekorde“. Beim allerersten Training einer neuen Übung keine Rekorde.
- [ ] Aktive Kachel: „Notiz hinzufügen“ → Text → erscheint einzeilig; Tippen bearbeitet.

### M5 Verlauf
- [ ] Verlauf ohne Trainings: „Noch keine Trainings. Starte dein erstes im Tab Training.“
- [ ] Mit Demo-Daten: Monatsüberschriften („Oktober 2026“), Einträge „Fr, 30.10. · Unterkörper“ mit Dauer, Sätzen,
  Volumen; Pokal bei Trainings mit Rekord.
- [ ] Eintrag antippen → Datum, Plan, „18:04 – 19:09 · 1:05 h“, Notiz, Übungen mit Sätzen und „Rekord“-Labels.
- [ ] Zeiten antippen → Start/Ende ändern; Ende vor Start wird abgelehnt.
- [ ] Satz antippen → ändern/löschen; Werte in der Liste aktualisieren sich.
- [ ] ⋮ an einer Übung → „Aus Training entfernen“ mit Rückfrage.
- [ ] Papierkorb → „Training vom Di, 3.11. („Oberkörper“) löschen?“ → Eintrag verschwindet aus dem Verlauf.

### M6 Körper
- [ ] Ohne Einträge: „Trage dein Gewicht ein, um den Verlauf zu sehen.“; Gewicht eingeben (Komma oder Punkt) → „Speichern“.
- [ ] Gleicher Tag erneut → „Eintrag vom … überschreiben?“.
- [ ] Datum-Chip „Heute“ → Kalender ohne Zukunft; anderer Tag speichern.
- [ ] Mit Demo-Daten: Punkte + blaue Ø-7-Linie, Achsen gut lesbar; 4 W / 3 M / 1 J / Alles ändern Diagramm und Min/Max.
- [ ] Kennzahlen „Aktuell (Ø 7 Tage)“, „30 Tage“ (mit Vorzeichen), „Min / Max“.
- [ ] Eintrag nach links wischen → gelöscht, „Rückgängig“ holt ihn zurück; Eintrag antippen → Gewicht ändern.
- [ ] Diagramm antippen/ziehen → Tooltip mit Datum und Wert.

### M7 Statistik
Vorher: „Demo-Daten erzeugen“.
- [ ] Ohne Trainings: Hinweistext statt Diagrammen.
- [ ] Übung: zuletzt trainierte Übung vorausgewählt; Auswahl öffnet Liste mit Suche; Metrik-Chips je Typ
  (Gewicht: 1RM/Maximalgewicht/Volumen; Körpergewicht: Max. Wdh/Gesamt-Wdh/Max. Zusatzgewicht/Effektives 1RM;
  Zeit: Max. Dauer/Gesamtdauer). Linie mit roten Rekordpunkten; Antippen zeigt Datum, Wert und Sätze.
- [ ] Bestwert, Veränderung (mit %), Trainings; Tabelle der letzten Trainings. 4 W / 3 M / 1 J / Alles ändert Diagramm
  und Kennzahlen.
- [ ] Gesamt: Kraftindex in % mit gestrichelter 100-%-Linie, „Durchschnitt über N Übungen“; Schalter „Körpergewicht
  einblenden“ zeigt darunter das Körpergewicht auf derselben Zeitachse.
- [ ] Wochenvolumen-Balken (Lücken in ausgelassenen Wochen), Trainingskalender (26 Wochen, Mo–So), „Ø … Trainings pro
  Woche“, „Serie: … Wochen in Folge“, Trainingsdauer, Sätze pro Kategorie.
- [ ] Rekorde: alle Übungen mit Bestwerten und Datum; Tippen springt in „Übung“ mit dieser Übung.
- [ ] Statistik-Tab öffnet ohne spürbare Verzögerung, auch nach „Demo-Daten erzeugen“.

### M8 Daten und Einstellungen
- [ ] Einstellungen → Training: Standard-Satzanzahl/-Pause ändern (neue Übungen/Pläne übernehmen sie), Pausentimer,
  Vibration, Display anlassen, Nächste Übung automatisch aktivieren – jeweils im Training ausprobieren.
- [ ] Darstellung System/Hell/Dunkel wirkt sofort.
- [ ] „CSV exportieren“ → „Teilen“ (z. B. an dich selbst mailen) und „Speichern unter …“; ZIP enthält vier CSV-Dateien,
  die sich in einer Tabellenkalkulation öffnen lassen (Komma als Trenner, Punkt als Dezimalzeichen).
- [ ] „Backup erstellen“ → „Speichern unter …“ in „Downloads“; danach steht „Letztes Backup: …“ mit Datum und Uhrzeit.
- [ ] „Alle Daten löschen“ (Dev) → „Backup wiederherstellen“ → die gespeicherte Datei wählen → Vorschau mit Anzahl
  Trainings, Zeitraum und Körpergewicht-Einträgen → „Wiederherstellen“ → alles ist wieder da (Verlauf, Statistik, Pläne).
- [ ] Eine beliebige andere Datei wählen → verständliche Meldung, nichts ändert sich.
- [ ] Während eines Trainings ist „Backup wiederherstellen“ ausgegraut.
- [ ] Backup-Erinnerung auf 1 Tag, Training beenden → Zusammenfassung zeigt den gelben Hinweis mit „Backup erstellen“.
- [ ] „Über“: App-Version, Build-Nummer, Schemaversion 1, Lizenzen. (Ab M9: Schemaversion 2.)

### M9 Verbesserungen
Vorher: Version 0.9 mit echten Daten ist auf dem Handy? Die DEV-App hat eigene Daten; beim Installieren von 0.10 wird
ihre Datenbank von Schema 1 auf 2 migriert – vorhandene Trainings/Pläne müssen danach unverändert da sein.
- [ ] Nach dem Update: Verlauf, Statistik, Pläne und Körpergewicht sind unverändert; „Über“ zeigt Schemaversion 2.
- [ ] „Alle Daten löschen“ → „Demo-Daten erzeugen“: „Oberkörper“ zeigt ein **oranges Superset** (Schulterdrücken +
  Rudern am Kabel, „Pause 1:30 min nach jeder Runde“) und eine **grüne Rotation** (Bizepscurls/Hammercurls, eine
  „Ist dran“, die andere ausgegraut „Später“).
- [ ] Plan-Chips: kein Haken mehr, gewählter Chip blau gefüllt, Wechsel ist sofort und ruckelfrei, Liste flackert nicht.
- [ ] Superset am Griff oben rechts verschieben: wandert als Ganzes. Innerhalb über die Griffe der Übungen umsortieren.
- [ ] Unter „+ Übung hinzufügen“: „Superset erstellen“ → zwei Übungen ankreuzen → Rahmen erscheint an der Stelle der
  ersten. ⋮-Menü: Pause einstellen (wird im Untertitel angezeigt), Übung hinzufügen, Auflösen. ⓘ erklärt das Superset.
- [ ] „Rotation erstellen“ (nur in Plänen, nicht bei „Frei“) → zwei Übungen. Ausgegraute Übung antippen → „Als
  Nächstes trainieren“ → sie ist jetzt dran. ⋮-Menü → „Wechsel nach … Trainings“ = 2 → Untertitel ändert sich, „Ist dran
  · noch 2 Trainings“.
- [ ] Training „Oberkörper“ starten: nur die fällige Curl-Übung ist im Training. Superset-Rahmen mit „Runde 1 von 3“.
  Schulterdrücken Satz speichern → Rudern wird automatisch aktiv, **keine** Pausenleiste. Rudern Satz speichern →
  Schulterdrücken aktiv, gelbe Pausenleiste mit der Superset-Pause, Untertitel „Runde 2 von 3“.
- [ ] „Rückgängig“ nach einem Superset-Satz: Satz weg, vorherige Übung wieder aktiv.
- [ ] In der Session: „Superset erstellen“ aus zwei offenen Übungen (z. B. Dips + Curls) → Rahmen erscheint; ⋮ →
  „Aus Superset nehmen …“, „Auflösen“.
- [ ] Training beenden (die Curl-Übung hatte Sätze) → im Training-Tab ist jetzt die andere Curl-Übung „Ist dran“.
  Nächstes Training die Curl-Übung überspringen → Rotation bleibt stehen.
- [ ] Zusammenfassung nach geändertem Superset: Schalter „Reihenfolge, Supersets und neue Übungen … übernehmen“ → an →
  „Fertig“ → Plan zeigt die neue Gruppierung.
- [ ] Freies Training: zwei Übungen hinzufügen, „Superset erstellen“ (kein „Rotation erstellen“), starten → Superset in
  der Session.
- [ ] Statistik → Übung: ⓘ rechts neben den Metrik-Chips erklärt die gewählte Metrik (1RM mit Epley-Beispiel, Volumen
  = insgesamt bewegtes Gewicht …). Gesamt: ⓘ bei Kraftindex, Wochenvolumen, Trainingskalender. Rekorde: ⓘ oben rechts.
- [ ] „Veränderung“: Prozentwert steht immer vollständig in der zweiten Zeile, z. B. „+14,6 kg“ / „(+13 %)“.
- [ ] Übung anlegen/bearbeiten: ⓘ neben „Im Kraftindex berücksichtigen“ erklärt die rückwirkende Neuberechnung.
- [ ] Backup erstellen und wiederherstellen: Supersets, Rotationen (inkl. fälliger Übung) sind danach wieder da.
- [ ] Dunkelmodus und große Systemschrift: Rahmen, Untertitel und die beiden „… erstellen“-Buttons bleiben lesbar.

