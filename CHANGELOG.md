# Changelog

Alle Änderungen an GymLog, neueste Version oben. Format nach [Keep a Changelog](https://keepachangelog.com/de/1.1.0/), Versionsnummern nach [Semantic Versioning](https://semver.org/lang/de/).

Ablauf: Ist eine Version aus `docs/ROADMAP.md` umgesetzt, schreibt Claude Code hier einen Abschnitt `## [X.Y.Z] – unveröffentlicht` in Alltagssprache. `scripts/release.sh` ersetzt beim Veröffentlichen „unveröffentlicht“ durch das Datum, hängt die Liste der Commits an und übernimmt den Abschnitt als Text der GitHub-Release. Ein Eintrag pro Zeile, ohne Zeilenumbruch im Satz (GitHub zeigt jeden Umbruch an).

## [2.2.1] – 2026-12-11

### Behoben
- **QR-Code scannen:** Tippen auf „Scannen“ tat in der App nichts (in der DEV-App ging es). Die App enthält jetzt genau denselben Android-Code wie die getestete DEV-App. Geht der Scanner trotzdem einmal nicht auf, sagt die App warum, zum Beispiel wenn die Google Play-Dienste die Kamera nicht nutzen dürfen, mit dem Weg in die Einstellungen.

<details>
<summary>Commits seit v2.2.0 (für Entwickler)</summary>

#### Fehlerbehebungen
- QR scanner says why it does not open instead of doing nothing (`521eed5`)
- build the release app without R8, like the tested DEV app (2.2.1) (`4b8311d`)

#### Wartung
- prepare version 2.2.1 (QR scanner fix) (`9cc8bb9`)

</details>

## [2.2.0] – 2026-12-11

### Neu
- **body.fit() fürs iPhone:** Die App läuft jetzt auch als Web-App in Safari und sieht dort aus wie auf Android. Training, Pläne, Verlauf, Statistik, Körper und Roboter funktionieren wie gewohnt, alle Daten bleiben auf dem iPhone. Erinnerungen, Vibration, Pulsmesser, NFC und Widgets gibt es dort nicht. Adresse und Anleitung stehen unten unter „iPhone“; in der App unter Einstellungen → „Version, Updates und Feedback“ zum Weitergeben.
- **Auf dem iPhone:** Pausenende als Ton statt Vibration (bei offener App), Backup über das Teilen-Menü (z. B. iCloud) mit Erinnerung nach 14 Tagen, Roboter-Code teilen und eintippen, Feedback über das Formular in Safari.
- **iPhone-App vom Home-Bildschirm:** Eigenes Roboter-Symbol, startet ohne Netz im Studio, lässt Platz für Notch und Home-Leiste; neue Versionen kommen von selbst und starten erst nach Tipp auf „Neu laden“, nie mitten im Training.

<details>
<summary>Commits seit v2.1.1 (für Entwickler)</summary>

#### Features
- web app foundation for the iPhone, database in the browser (2.2.0) (`a3fdc39`)
- iPhone web app shell, offline and updates, browser tests (2.2.0) (`2562465`)
- iPhone web app without Android technology (2.2.0) (`7783cbe`)
- release the iPhone web app with each version (2.2.0) (`e2ccda9`)

#### Dokumentation
- plan the iPhone web app (2.2.0) in the roadmap (`8012a10`)
- record the iPhone test results for 2.2.0 (`1d25ede`)

</details>

## [2.1.1] – 2026-12-09

### Neu
- **Automatisches Backup:** Alle 14 Tage legt die App von selbst ein Backup in Download/GymLog ab, die letzten 5 automatischen bleiben liegen. Die Backup-Erinnerung und ihre Benachrichtigung entfallen dafür.
- **Roboterkampf-Benachrichtigungen:** Unter Einstellungen → Benachrichtigungen schaltet ein eigener Schalter alle Hinweise zum Roboter ein und aus, zum Beispiel den Herausforderer nach dem Training. Er ist anfangs an.

### Geändert
- Backup wiederherstellen: Die Dateiauswahl öffnet direkt den Ordner Download/GymLog, in dem die Backups liegen.
- Die Trainingsansicht (Standard oder Gerätehalterung) steht jetzt unter Einstellungen → Darstellung statt unter Training.
- Shop: Die Liste unter den Reitern hat wieder einen feinen Rahmen, der gewählte Reiter geht ohne Trennlinie in sie über, die Module sind etwas eingerückt. Beim Wischen wechselt der Reiter sofort mit, nicht erst, wenn die Seite ausgelaufen ist.
- Akku: Leben und Präzision richten sich jetzt immer nach der Ladung, auch während er sich auflädt – ½ kostet 1 Leben und 10 % Präzision, ¼ kostet 2 und 20 %. Ein Roboter ganz ohne Training bleibt ohne Abzug. Die Erklärungen zu Leben, Präzision und Akku sagen das jetzt dazu.
- Initiative: Die Startchance ist deine Initiative geteilt durch die Summe beider Roboter – 80 gegen 80 ergibt 50 : 50, 90 gegen 60 ergibt 60 : 40.
- Zielsensor gibt +15 % Präzision statt +10 %.
- Überladung: doppelter Schaden, kostet jetzt 2 Leben und 10 % Präzision je Einsatz und 3 Skillpunkte.
- Energieschild kostet 3 Skillpunkte statt 2. Wer Energieschild oder Überladung schon hat, zahlt den neuen Preis: dafür fehlt je ein freier Skillpunkt, bis neue Rekorde ihn ausgleichen.
- Präzise kann den Schaden einer Attacke auf 0 senken.
- Upgrades und Kampfmodule sind im Shop und in den Auswahllisten nach Preis sortiert, die günstigsten oben.
- Shop: Die Reiter brauchen keinen grauen Kasten mehr; gekaufte Module haben die Farbe ihrer Art und einen Rahmen.
- Upgrade-Steckplatz: statt des Knopfs zum Shop ein Hinweis „Weitere im Shop unter Upgrades“; bei den Kampfmodulen verweist der Hinweis auf „Kampfmodule“.
- Klarere Texte: Panzerplatten („Gegner macht mindestens 1“), Durchschlag („einmalig“), Korrosion („bis Kampfende“), Turbolüfter („+20 % Initiative“).

### Behoben
- Update laden: „Zum Ordner“ tat auf manchen Handys nichts. Die App probiert jetzt nacheinander die System-App „Dateien“, Samsungs „Eigene Dateien“, andere Datei-Apps und Files by Google und sagt Bescheid, wenn keine den Ordner zeigen kann.
- In der Akku-Tabelle verschob „eingerostet“ bei 0/4 die Zeile.
- Mit Zielsensor und langer Serie konnte die Präzision über 95 % steigen und der Robotercode war dann für andere Handys ungültig.

<details>
<summary>Commits seit v2.1.0 (für Entwickler)</summary>

#### Features
- automatic backups, folder fallbacks, robot notification switch (2.1.1) (`f2b3e4c`)

#### Fehlerbehebungen
- battery penalty by charge, initiative as share, module tuning (2.1.1) (`b574272`)
- shop tabs follow the swipe, open tab without a dividing line (2.1.1) (`d15e371`)

</details>

## [2.1.0] – 2026-12-08

### Neu
- **Kampfmodule:** Jede Attacke hat einen Steckplatz für ein Kampfmodul, jedes Modul gibt es nur einmal. Frei verteilen kannst du Risiko (+1 Schaden, −20 % Treffer), Präzise (+20 % Treffer, −1 Schaden), Durchschlag und Rekuperation (halber Schaden als Heilung). Im Shop gibt es Energieschild (blockt nach der Attacke den nächsten Treffer), Überladung (doppelter Schaden für 1 Leben), Zielerfassung (trifft immer), Korrosion und Funkenflug.
- **Upgrades:** Die passiven Module heißen jetzt Upgrades. Neu dabei ist die Reparaturdrohne: Fällt dein Roboter unter die Hälfte seiner Leben, heilt sie einmal 3. Die Modulerweiterung heißt jetzt Speichererweiterung und gibt weiter einen Upgrade-Steckplatz mehr.
- **Shop mit zwei Reitern:** „Upgrades“ und „Kampfmodule“ stehen getrennt, die Skillpunkte bleiben oben sichtbar.
- **Münzwurf:** Vor Kämpfen gegen Übungsgegner und Herausforderer siehst du den Gegner, dann entscheidet ein Münzwurf nach Initiative, wer anfängt. Die Animation zeigt die Startchancen beider Roboter und darunter ihre Initiative – je höher deine, desto öfter fängst du an.
- **NFC-Kampf:** Einmal Antippen genügt: Beide Handys sehen den Gegner und denselben Münzwurf, dann startet „Kämpfen“ auf beiden denselben Kampf.
- **Gegner-Vorschau:** Vor einem Kampf per QR-Code oder Code siehst du den anderen Roboter mit Werten, Kampfprogramm und Modulen und kannst dein Programm noch anpassen.
- **Kampflog:** zeigt jetzt alle Kämpfe, auch Übungskämpfe, jeweils mit einem Schild, woher der Kampf kam. Filter für Herausforderung, Freunde und Übung lassen sich einzeln ein- und ausschalten; Übung ist anfangs aus. Jeder Eintrag ist kompakt mit „Replay“ und „Üben“ gegen denselben Gegner; die Bilanz zählt weiter nur Herausforderer und Freunde.

### Geändert
- Kampfprogramm: Immer die sechs Attacken, jeder Körperbereich kommt genau einmal dran – du bestimmst die Reihenfolge. Alle Attacken sind gleich stark: Schaden = Stufe, ohne Training 0. Der Sixpack-Akku heißt jetzt Sixpack-Schock und macht Schaden statt zu heilen. Die Überhitzung entfällt.
- Aktive Module gibt es nicht mehr: Energieschild, Überladung und Zielerfassung sind Kampfmodule, die Reparaturdrohne ist ein Upgrade. Ranziehen, Wegdrücken und Glückstreffer sind weggefallen. Die Speichererweiterung aus 2.0.0 und ein gekaufter Glückstreffer werden zurückgenommen, die Skillpunkte bekommst du wieder.
- Das Kampfprogramm passt auf einen Bildschirm: Das Feld für das Kampfmodul steht rechts in jeder Attacke. Alle Attacken sind gleich hoch. In der Auswahl stehen nur deine Module, schon anderswo gesteckte sind ausgegraut und zeigen rechts ihren Platz.
- Kämpfe gehen immer bis zum K.O.: Das Programm läuft von vorn, sobald es durch ist. Zieht sich ein Kampf hin, wird die Arena heiß und jeder Treffer macht mehr Schaden.
- Stufen nach Rang: Die zwei meisttrainierten Körperbereiche der letzten 7 Tage bekommen Stufe 3, die zwei mittleren Stufe 2, die zwei kleinsten Stufe 1. Ein Bereich ganz ohne Sätze bleibt bei 0 und macht keinen Schaden.
- Akku: Die erste Woche ohne Training bleibt ohne Folgen. Danach kostet jedes fehlende Viertel 10 % Präzision (statt 15 %) und 1 Leben.
- „Kämpfen“ passt auf einen Bildschirm: Die Bilanz steht in einer eigenen Box, Freunde und Übungsgegner haben je einen Knopf, die Übungsgegner kommen in einem Blatt von unten.
- QR-Code und NFC haben je eine eigene Seite: oben groß dein QR-Code, darunter Scannen, Teilen, Kopieren und das Feld für einen Code; ein runder Pfeil leert das Feld auf einmal.
- Gegner-Vorschau: größerer Roboter, Name und Werte daneben wie eine kleine Tabelle, darunter die Upgrades; dein Programm ist genauso breit wie seins.
- Herausforderer bekommen genau deine Stufen, nur auf andere Körperbereiche verteilt.
- Neuer Robotercode: Kämpfe gegen Freunde gehen, sobald beide Handys 2.1.0 haben. Ein noch offener Herausforderer aus 2.0.0 verfällt, nach dem nächsten Training kommt ein neuer.
- Kurzansicht des Kampfprogramms: Jede Kachel zeigt den Endwert mit Modul (z. B. 4 Schaden mit Risiko, Heilung mit Rekuperation), das Modul als kleines grünes Abzeichen oben rechts; die sechs Attacken stehen immer in einer Reihe, die Upgrades orange in einer eigenen. Am Roboter steht neben jedem Körperbereich groß das Symbol seiner Attacke.
- Roboter-Tab: Kampfprogramm und Upgrades stehen in einem gemeinsamen Rahmen, klar getrennt von „Kämpfen“ und „Upgrades“. Ein wartender Herausforderer zeigt sich als gelbe „1“ hinter „Kämpfen“.
- Upgrade-Steckplätze: Die Auswahl sieht aus wie bei den Kampfmodulen – „Hier“, „Frei“ oder ausgegraut mit dem Platz, in dem das Upgrade schon steckt.
- Shop: Deine Skillpunkte stehen kompakt ganz oben, darunter zwei deutliche Reiter wie Karteikarten.
- Die Erklärungen zu den Werten, Körperbereichen und dem Akku sind kürzer, Zeile für Zeile und mit Symbolen; beim Akku zeigt eine kleine Tabelle, was jede Ladung bewirkt.

### Behoben
- Die Bilanz auf „Kämpfen“ bricht nicht mehr zwischen Zahl und Wort um.
- Wer eine Woche nicht trainiert hatte, bekam die Extra-Leben (und Glück und Cardio) noch aus den Trainings davor statt aus den letzten 7 Tagen.

<details>
<summary>Commits seit v2.0.0 (für Entwickler)</summary>

#### Features
- six-slot programs with hotswaps, battles until knockout (2.1.0) (`710a3b8`)
- combat modules in the attacks, uniform attacks (2.1.0) (`535372f`)
- coin flip before battles, two-touch NFC duel, full battle log (2.1.0) (`9fe27d7`)
- short info sheets with symbols and a battery table (2.1.0) (`7057cb8`)
- upgrades instead of hotswaps, one-screen program, QR and NFC pages (2.1.0) (`91c4a08`)
- simple battle start, one NFC touch, clearer flip, compact log (2.1.0) (`a7a730a`)

#### Fehlerbehebungen
- cleaner program tiles, rebalanced modules, calmer colours (2.1.0) (`7f6b298`)
- big robot again, even program rows, clearer module picker (2.1.0) (`8598433`)

</details>

## [2.0.0] – 2026-12-06

### Neu
- **body.fit():** GymLog heißt jetzt body.fit() und hat ein neues Icon – deinen Pixel-Roboter, der eine schwere Hantel stemmt. Alle Trainings, Einstellungen und Backups bleiben, wie sie sind.
- **Roboter:** Der zweite Tab gehört jetzt deinem eigenen kleinen Roboter. Er trainiert mit dir: Was du in den letzten 7 Tagen trainiert hast, bestimmt die Stärke seiner Körperbereiche, und Übungs-Rekorde geben Skillpunkte.
- **Kampfwerte:** Leben, Akku, Präzision, Glück, Initiative und deine Serie stehen mit eigenen Symbolen direkt über dem Roboter. Mehr Trainings geben mehr Leben, die Serie mehr Präzision, Rekorde mehr Glück und Cardio-Minuten eine bessere Chance anzufangen. Antippen erklärt jeden Wert und woraus er sich zusammensetzt.
- **Akku:** Jede Woche mit Training lädt den Akku deines Roboters um ein Viertel. Je voller er ist, desto stärker dürfen Arme, Beine und Co. werden. Lässt du eine Woche aus, läuft der Roboter auf Akku weiter – mit weniger Präzision und Leben, und seine Stärke sinkt Woche für Woche statt auf einen Schlag. Ist der Akku leer, rostet er ein. Was der Akku noch nicht erlaubt, ist an den Stärke-Punkten rot durchgekreuzt.
- **Pixel-Roboter:** Jeder Körperbereich hat drei Stufen von dünn bis massiv – unter 10 %, ab 10 % und ab 30 % deiner Sätze der Woche. Die Stufe ist zugleich der Schaden der Attacke, Aussehen und Stärke passen also immer zusammen.
- **Kampfprogramm und Module:** Das Kampfprogramm aus fünf Aktionen siehst du als kleine Kacheln und stellst es auf einer eigenen Seite zusammen. Mehrere Attacken oder Heilungen direkt hintereinander überhitzen und werden schwächer – mischen lohnt sich. Unter „Upgrades“ schaltest du mit Skillpunkten passive und aktive Module und Erweiterungen frei: jede Modulerweiterung bringt einen Steckplatz mehr, jede Speichererweiterung eine Aktion mehr. Name und Lackierung änderst du über den Schraubenschlüssel.
- **Kämpfe:** Dein Roboter tritt gegen fünf Übungsgegner an, von der Rostlaube bis zum Stahlkoloss. Der Kampf läuft wie in klassischen Handheld-Spielen ab: Aktion für Aktion mit Lebensbalken, kritischen Treffern und K.O., jede Wirkung mit ihrem Symbol; kleine Symbole zeigen Kampfprogramm und Module beider Roboter. „Kämpfen“ hat eine eigene Seite mit Herausforderer, Freunden und Übungsgegnern.
- **Herausforderer:** Nach jedem Training fordert dich ein neuer Roboter heraus – mit genauso vielen Stufen und Skillpunkten wie deiner, nur anders verteilt. Du siehst sein Kampfprogramm und seine Module vorher und kannst dich darauf einstellen, denn es gibt nur einen Kampf. Eine Benachrichtigung sagt Bescheid.
- **Bilanz und Kampflog:** Siege gegen Herausforderer und Freunde zählen für deine Bilanz; Übungskämpfe sind beliebig oft möglich und zählen nicht. Im Kampflog siehst du jeden Kampf noch einmal oder übst gegen denselben Gegner mit deinem aktuellen Programm.
- **Kampf gegen Freunde:** Haltet zwei Handys Rücken an Rücken (NFC) oder scannt den QR-Code des anderen Roboters – beide Handys zeigen denselben Kampf. Den Robotercode kannst du auch per Messenger teilen und auf der QR-Code-Seite eingeben. Dabei werden nur die Werte deines Roboters übertragen, keine Trainingsdaten.
- **Roboter teilen:** „Teilen“ schickt ein kleines Bild deines Roboters mit seinen Werten, seinem Kampfprogramm und seinen Modulen, dazu den Code als Text, z. B. in eine WhatsApp-Gruppe. Wer kämpfen will, kopiert den Code und fügt ihn unter „Kämpfen“, „QR-Code“ ein.
- **Widgets:** Dein Roboter auf dem Startbildschirm, in drei Größen, die ihre Kacheln ausfüllen – mit Akku, Serie, Leben, deinem nächsten Training und einem wartenden Herausforderer, im großen auch mit Kampfprogramm, Modulen und Bilanz. Antippen öffnet den Roboter. Die Widgets aktualisieren sich, wenn du die App benutzt hast.

### Geändert
- Neue Übungskategorie **Cardio** für Laufband, Rudergerät, Crosstrainer und Co. – die Geräte der Bibliothek wandern automatisch dorthin, deine eigenen Übungen behalten ihre Kategorie.
- Der Verlauf ist umgezogen: Du findest deine Trainings jetzt in der Statistik im Reiter „Verlauf“, Antippen öffnet wie gewohnt die Details.
- Benachrichtigungen zeigen neben dem Text das Gesicht deines Roboters.
- Neue Berechtigung „NFC“ – nur für Roboter-Kämpfe zwischen zwei Handys; das Handy antwortet nur, solange du den NFC-Kampf geöffnet hast.
- Das Backup enthält jetzt auch deinen Roboter (Name, Kampfprogramm, Module, Kämpfe). Ältere Backups lassen ihn beim Einspielen unverändert.

<details>
<summary>Commits seit v1.8.1 (für Entwickler)</summary>

#### Features
- robot tab replaces history, history moves into statistics (2.0.0 E1) (`3820bd7`)
- robot game values from the training history (2.0.0 E2) (`0f6a402`)
- pixel robot with stages, faces, rust and labelled regions (2.0.0 E3) (`9208345`)
- detailed 72x96 pixel robot with a real six-pack (2.0.0 E3) (`c103637`)
- battle program, modules, name and paint for the robot (2.0.0 E4) (`1566c73`)
- robot battles, practice robots, battle log and balancing (2.0.0 E5) (`e41df25`)
- robot battles between two phones via NFC, QR code and text code (2.0.0 E6) (`992f62b`)
- finer robot tab head and lifting pose for the app icon (2.0.0) (`626d766`)
- robot face as tab symbol, icon motif cut above the hips (2.0.0) (`a6e812f`)
- centre the robot's face in the app icon (2.0.0) (`3025f16`)
- new name body.fit() and the lifting robot icon (2.0.0 E7) (`21cbe61`)
- one-screen robot tab with stat symbols, body.dev() (2.0.0) (`22f9c7e`)
- four-quarter battery and overheating per kind of action (2.0.0) (`76d5085`)
- robot fine-tuning after the third phone test (2.0.0) (`e1dc16e`)
- exercise category cardio and the streak as a flame (2.0.0) (`c4d6ae6`)
- strength 1-3 like the stages, module rack, passive jammer (2.0.0) (`d75a3c6`)
- challengers after every training, fight page, loadout symbols (2.0.0) (`aa4c72b`)
- one battle per challenger, record of real battles (2.0.0) (`9fe0697`)
- battle log of real battles with practice rematch, extensions (2.0.0) (`080d09e`)
- share the robot as a picture, home screen widgets (2.0.0) (`c2ffba8`)
- code-only share text, bigger robots in the widgets (2.0.0) (`fd7c8ee`)

#### Fehlerbehebungen
- compact share card, widgets fill their cells (2.0.0) (`ff5e8f2`)
- big robot in narrow widgets, record above the next training (2.0.0) (`06f2108`)

#### Dokumentation
- plan version 2.0 (robot tab, body.fit()) (`3fc4db1`)
- collect ideas for future versions in the roadmap (`aaa08ce`)
- plan block-based battle programming in the roadmap (`2e5fe09`)

#### Wartung
- prepare release 2.0.0 (`b2a9303`)

#### Sonstiges
- Update Readme (`eb3469f`)

</details>

## [1.8.1] – 2026-12-02

### Geändert
- Körper: Auch Körperfett, Muskelanteil, Körperwasser und Knochenmasse zeigen jetzt wie das Gewicht eine Linie für den 7-Tage-Durchschnitt.
- Erinnerung vor dem Training: doppelt so viele Sprüche, und sie kommen der Reihe nach – jede Erinnerung ein neuer, auch wenn ein Training verschoben wurde.

### Behoben
- Geräte mit lbs-Scheiben: Die kg-Werte entsprechen jetzt genau dem Aufdruck am Gerät – z. B. 85 lbs = 38 kg und 160 lbs = 72 kg statt 39 bzw. 73 kg.
- Die Erinnerung vor dem Training zeigte fast immer denselben Spruch.

<details>
<summary>Commits seit v1.8.0 (für Entwickler)</summary>

#### Fehlerbehebungen
- printed kg of the lbs stack, 7-day averages, motivation in order (1.8.1) (`ca330c2`)
- next motivational line for every reminder (1.8.1) (`c8ee08e`)

</details>

## [1.8.0] – 2026-11-15

### Neu
- **Feedback geben:** Unter Einstellungen → „Version, Updates und Feedback“ kannst du jetzt direkt einen Bug melden oder dir eine Funktion wünschen – Text eintippen, „Senden“, fertig. Ohne Konto und ohne Anmeldung; mitgeschickt werden nur App-Version und Android-Version. Ohne Netz bleibt der Text gespeichert, bis er angekommen ist.

### Geändert
- Aus „Über“ wird „Version, Updates und Feedback“ – dort findest du jetzt auch „Feedback geben“, so bleiben die Einstellungen übersichtlich.

<details>
<summary>Commits seit v1.7.1 (für Entwickler)</summary>

#### Features
- feedback from the app to a Google form (1.8.0) (`b8537bd`)
- merge feedback into "Version, Updates und Feedback" (1.8.0) (`c7d9403`)

#### Dokumentation
- plan feedback via a Google Form (1.8.0, planned) (`847384a`)
- note the feedback form (1.8.0, planned) (`ecd3e37`)
- feedback CSV address in the ignored .local folder (1.8.0, planned) (`eb422ae`)
- feedback form fields and test run (1.8.0, planned) (`6bf7dd2`)
- feedback sent from the app, new response table (1.8.0, planned) (`1272fd1`)

</details>

## [1.7.1] – 2026-11-15

Enthält die nie einzeln veröffentlichten Versionen 1.6.3 und 1.7.0.

### Neu
- **Mehr Körperdaten:** Neben dem Gewicht lassen sich über „Weitere Werte“ Muskelanteil, Körperfett, Körperwasser und Knochenmasse von einer Körperwaage eintragen – alles freiwillig. Über dem Diagramm wählst du, welcher Wert angezeigt wird.
- **Ansicht für die Gerätehalterung:** In Einstellungen → Training → Übungsansicht gibt es „Gerätehalterung“: Die Pause steht oben unter der Zeit und „Satz speichern“ direkt unter dem Übungsnamen – praktisch, wenn der untere Rand des Handys in der Halterung verdeckt ist. Die Standard-Ansicht bleibt wie bisher.
- **Rekord für die ganze Übung:** Statt einzelner Sätze zählt jetzt die ganze Übung – das Volumen (Gewicht × Wdh), bei Körpergewicht die Wiederholungen, bei Zeitübungen die Gesamtzeit. Während des Trainings steht da, wie viel noch bis zum Rekord fehlt; der Satz, der ihn knackt, leuchtet rot und vibriert einmal.
- **Vibrationsstärke:** In Einstellungen → Training regelt ein Schieber die Stärke aller Vibrationen (0 = aus); beim Loslassen kommt ein kurzer Testpuls.

### Geändert
- Nach dem Update-Download heißt der Knopf jetzt „Zur APK“.
- **Steigerungsvorschlag:** Er kommt jetzt auch, wenn du letztes Mal alle Sätze mit demselben Gewicht und denselben Wiederholungen geschafft hast – ohne Ziel im Plan. Darunter steht immer, warum, z. B. „Letztes Mal 3 × 10 mit 60 kg geschafft“.

### Behoben
- Die normale App fragte nicht nach der Berechtigung „Geräte in der Nähe“ für den Pulsmesser. GymLog fragt jetzt selbst; wurde sie dauerhaft abgelehnt, führt ein Knopf zu den App-Einstellungen.
- Bei offener Tastatur schrumpfte die Seite doppelt – über der Tastatur lag ein leerer Streifen in Tastaturhöhe, und man konnte nur noch in einem schmalen Bereich scrollen. Jetzt reicht die Seite bis an die Tastatur.

<details>
<summary>Commits seit v1.6.2 (für Entwickler)</summary>

#### Features
- exercise records, clearer progression, vibration strength, own BLE permission request (1.6.3) (`3834c5c`)
- more body values and a training view for device mounts (1.7.0) (`bf061cd`)

#### Fehlerbehebungen
- no autofill panel over the body value fields, "Zur APK" (1.7.1) (`7436648`)
- keyboard height taken off the pages only once (1.7.1) (`5291355`)
- drop the hint text under "Weitere Werte" (1.7.1) (`b979d75`)

#### Tests
- more headroom for the timing tests on a slow host (`0e2a64f`)

</details>

## [1.6.2] – 2026-11-12

Enthält die nie einzeln veröffentlichten Versionen 1.5.0, 1.5.1, 1.6.0 und 1.6.1.

### Neu
- **Puls während des Trainings:** GymLog verbindet sich per Bluetooth mit einem Pulsmesser – einer Garmin-Uhr mit „Herzfrequenz übertragen“ (z. B. Forerunner 255, epix Pro) oder einem Brustgurt – und zeigt den Puls groß in der aktiven Übung an, in den Farben der Pulszonen.
- **Puls-Profil im Tab Körper:** Laktatschwellen-Puls (LSHF) eintragen – das i am Feld zeigt, wo er in Garmin Connect steht. Daraus die Pulszonen 1–5 genau wie bei Garmin mit „%LSHF“; Geburtsjahr und Geschlecht sind freiwillig und nur für die Kalorien nötig.
- **Aufwärmen/Cardio:** Zeitübungen bekommen auf Wunsch ein Pulsziel – eine Zone oder einen Mindestpuls für X Minuten. Der Timer zählt nur die Zeit im Ziel und meldet, wenn es erreicht ist.
- **Pause nach Puls:** Je Übung einstellbar – die Pause endet, sobald dein Puls unter einen Wert gefallen ist („Pause endet wenn Puls unter“), oder nach der Pausenzeit.
- **Warnung bei hohem Puls:** Die Anzeige wird rot und das Handy vibriert, höchstens alle 2 Minuten.
- **Puls je Satz:** Jede Satzzeile zeigt den Spitzenpuls des Satzes; dazu Durchschnitt und Maximum je Übung.
- **Nach dem Training:** Pulskurve, Pulsverteilung als Boxplot (Median, Quartile, Min/Max, Ausreißer) im Vergleich zu deinen bisherigen Trainings desselben Plans, Zeit in den Pulszonen, Erholungspuls, Kalorien und Spitzenpuls je Übung.
- **Statistik:** Trainingspuls, Puls je Übung, Erholungspuls, Wochenbelastung und Kalorien je Woche.
- Neuer Bereich **Einstellungen → Pulsmesser** zum Suchen, Testen und Entfernen.
- **Updates in der App laden:** „APK herunterladen“ zeigt den Fortschritt und legt die Datei in „Download/GymLog“; die vorige APK wird dabei gelöscht. Danach öffnet die Benachrichtigung „Update geladen“ oder der Knopf „Ordner GymLog öffnen“ den Ordner in der App „Dateien“ – dort die Datei antippen und installieren. Beim ersten Mal muss die Dateien-App das Installieren einmal erlauben.
- Die Buchungsseite lässt sich in den Einstellungen mit einem Knopf direkt im Browser öffnen.

### Geändert
- **Backup mit einem Tipp:** „Backup erstellen“ speichert ohne Ordnerwahl nach „Download/GymLog“ und sagt, wo die Datei liegt. Teilen oder ein anderer Ort gehen über „Backup teilen oder anderswo speichern“.
- Körper: Die Gewichtseinträge stehen jetzt auf einer eigenen Seite („N Einträge“).
- Alle Erklärungen hinter dem i sind kürzer.
- Bei Auswahlknöpfen (z. B. Geschlecht, Zeitraum, Design) ist die gewählte Option jetzt deutlich blau hervorgehoben.
- Die Statistik öffnet jetzt auf „Gesamt“; die Reihenfolge ist Gesamt, Übung, Rekorde.
- Gespeichert werden nur Zusammenfassungen des Pulses, nicht jeder einzelne Wert – das hält Daten und Backup klein.

### Behoben
- Nach „Training beenden“ vibrierte später noch der Pausen-Alarm; Pause und Benachrichtigung enden jetzt mit dem Training.

### Hinweis
- Für den Pulsmesser fragt Android einmal nach der Berechtigung „Geräte in der Nähe“. Den Standort braucht GymLog nicht. Pulsmesser funktionieren ab Android 12.

<details>
<summary>Commits seit v1.4.0 (für Entwickler)</summary>

#### Features
- live heart rate from a Bluetooth monitor (1.5.0) (`13e6cf7`)
- heart rate per set, summaries only, violin plot (1.5.1) (`f34c75b`)
- heart rate ranges, warm-up targets, pause by heart rate (1.6.0) (`40763f3`)
- lactate threshold zones, in-app APK download, bug fixes (1.6.1) (`781785e`)
- heart rate box plot, blue segment selection, APK install via folder (1.6.2) (`26f3e6c`)

#### Fehlerbehebungen
- open the APK folder in Files by Google, longer box plot info (1.6.2) (`48893f4`)
- open the APK folder in "Dateien" only (1.6.2) (`35576e4`)
- version in the update APK file name (1.6.2) (`76920c5`)
- download the update via the GitHub asset and check its version (1.6.2) (`b26c838`)

#### Dokumentation
- 1.6.2 phone test list confirmed (`0abb01a`)

#### Wartung
- test dev update (`f9e5591`)
- test dev update (`cd89a25`)
- test dev update (`8d9278c`)
- test dev update (`ffc3533`)
- test dev update (`94bd13c`)
- test dev update (`b4197ad`)

</details>

## [1.4.0] – 2026-11-11

### Neu
- **Plan aus FitNotes importieren:** Unter Einstellungen → Pläne ein in FitNotes geteiltes Training (Textdatei) auswählen. GymLog erkennt Übungen, Sätze, Wiederholungen, Gewichte und Zeiten und legt daraus einen Plan an.
- In einer Vorschau lässt sich für jede Übung wählen, ob sie neu angelegt oder einer vorhandenen GymLog-Übung zugeordnet wird; bekannte Übungen wie Bankdrücken werden automatisch erkannt.
- Gruppen mit „Rotate“ im Namen werden ein Wechsel, Gruppen mit „Set“ ein Superset.
- Auf Wunsch kommt das Training selbst in den Verlauf – dann stehen die Gewichte beim nächsten Training schon vorbefüllt.

<details>
<summary>Commits seit v1.3.1 (für Entwickler)</summary>

#### Features
- import a plan from a FitNotes workout (1.4.0) (`f1bb408`)

</details>

## [1.3.1] – 2026-11-10

Enthält die nie einzeln veröffentlichte Version 1.3.0.

### Neu
- **Countdown für Zeitübungen:** Der Pfeil neben „Start“ schaltet zwischen Hochzählen und Countdown um. Der Countdown startet bei der eingestellten Dauer (wie bisher vom letzten Mal übernommen), vibriert bei 0 und übernimmt die Zeit. GymLog merkt sich die Einstellung pro Übung.
- **Timer auf dem Sperrbildschirm:** Pausen-Countdown und Zeitübungen stehen auf dem Sperrbildschirm, am Ende erscheint „Pause vorbei“ bzw. „Zeit um“. Der Schalter heißt „Timer auf dem Sperrbildschirm“.
- **Verlauf mit Steigerung:** Jedes Training zeigt wie die Zusammenfassung „+3 %“ gegenüber dem letzten Training desselben Plans.

### Geändert
- **Vibration nur noch für Timer:** Am Ende der Pause und des Countdowns vibriert es deutlich spürbar (3 × kurz bei voller Stärke); „Satz speichern“ und Rekorde vibrieren nicht mehr.
- **Statistik: Trainingsvolumen statt Wochenvolumen:** ein Balken pro Training, nebeneinander.
- **Kein Update-Bildschirm von selbst:** Ein neues Update meldet sich per Benachrichtigung und mit dem blauen Punkt am Zahnrad; wann es installiert wird, entscheidest du.
- Tippt man eine Übung an, scrollt die Liste, bis ihr Anfang oben sichtbar ist.
- „Start“ bei einer Zeitübung beendet eine noch laufende Pause.

### Behoben
- **Benachrichtigungen kommen an:** Erinnerungen am Abend vorher und vor dem Training, der Update-Hinweis und die Timer auf dem Sperrbildschirm erschienen in der veröffentlichten App nicht, weil beim Bauen das Benachrichtigungs-Symbol verloren ging.

<details>
<summary>Commits seit v1.2.2 (für Entwickler)</summary>

#### Features
- countdown for timed sets, stronger vibration, lock screen timers (1.3.0) (`df2c377`)

#### Fehlerbehebungen
- notification icon in release builds, vibration only for timers (1.3.1) (`5b68ee4`)
- icon check failed under pipefail (SIGPIPE from grep -q) (`c184720`)

#### Dokumentation
- merge the unreleased 1.3.0 into the 1.3.1 changelog (`203c8a7`)

</details>

## [1.2.2] – 2026-11-09

### Neu
- **Update-Hinweis beim Öffnen:** GymLog sucht jetzt bei jedem Öffnen nach einer neuen Version statt einmal am Tag. Ist eine da, zeigt es sie einmal mit ihren Neuerungen an und meldet sie per Benachrichtigung; während eines Trainings öffnet sich nichts von selbst.
- **Blauer Punkt** am Zahnrad und bei „Über“, solange ein Update bereitsteht.
- **Update-Seite:** „APK herunterladen“ lädt die neue Version im Browser – danach die Datei antippen und installieren, alle Trainings bleiben erhalten. „Auf GitHub ansehen“ öffnet die Release-Seite.
- **Neuerungen zum Aufklappen** unter Einstellungen → Über.

<details>
<summary>Commits seit v1.2.1 (für Entwickler)</summary>

#### Features
- DEV app and in-app updates via GitHub (1.2.2) (`230e54e`)
- publish releases with text and APK automatically (`e3c6a91`)

#### Fehlerbehebungen
- no self-install of updates, find updates on every opening (1.2.2) (`44b98e0`)

#### Wartung
- test dev update (`cf8d2ab`)
- test dev update (`17e65a4`)

</details>

## [1.2.1] – 2026-11-09

### Neu
- **Trainingstage:** Für jeden Plan Wochentage mit Uhrzeit festlegen – direkt nach dem Anlegen oder später auf der Plan-Seite.
- **Aktive Pläne:** Pläne lassen sich auf inaktiv stellen; sie bleiben sichtbar, sind aber ausgegraut und erinnern nicht.
- **Erinnerung am Abend vorher** (Standard 20 Uhr) mit Knopf „Slot buchen“, der die Buchungsseite des Studios öffnet. Die Adresse steht in den Einstellungen.
- **Erinnerung vor dem Training** (Standard 1 Stunde) mit einem von über 30 Motivationssprüchen – mal frech, mal nerdig.
- **Pause auf dem Sperrbildschirm:** Countdown als Benachrichtigung, wenn GymLog im Hintergrund ist.
- **Training noch offen:** Hinweis, wenn 3 Stunden nach dem letzten Satz noch ein Training läuft.
- **Backup-Erinnerung** und **„Serie in Gefahr“** (Samstag 18 Uhr, wenn diese Woche noch kein Training war) als Benachrichtigung.
- **Update-Hinweis:** Einmal am Tag schaut GymLog nach, ob es auf GitHub eine neue Version gibt, und meldet sie; der Link öffnet die Download-Seite. Das ist der einzige Internetzugriff der App und lässt sich abschalten.
- Bereich **Einstellungen → Benachrichtigungen**: alles einzeln ein- und ausschaltbar, Uhrzeit und Vorlauf einstellbar.

### Hinweis
- Beim ersten Start fragt Android einmal, ob GymLog Benachrichtigungen senden darf.

### Geändert gegenüber der Vorabversion 1.2.0
- **Einstellungen neu geordnet:** eine Startseite mit Übungen, Pläne, Training, Benachrichtigungen, Automatische Buchung, Darstellung, Daten und Über – jeder Bereich auf einer eigenen Seite mit klar getrennten Abschnitten.
- **Plan-Seite:** Tippen auf einen Plan (oder langes Drücken auf seinen Chip im Training-Tab) öffnet alles an einem Ort: Name, „Aktiv“, Trainingstage, Duplizieren, Löschen.
- **„Frei“ entfällt:** Jedes Training startet aus einem Plan. Frühere freie Trainings bleiben im Verlauf.
- **„Nach Updates suchen“** unter Einstellungen → Über: sucht auf Antippen sofort und führt zur Release-Seite mit den Neuerungen.
- Die Buchungsseite steht jetzt unter „Automatische Buchung“.

<details>
<summary>Commits seit v1.1.0 (für Entwickler)</summary>

#### Features
- training days and notifications (1.2.0) (`e353422`)
- settings pages, plan page and no "Frei" (1.2.1) (`3306d13`)

</details>

## [1.1.0] – 2026-11-07

### Neu
- **Standard-Steigerung** in den Einstellungen unter Training, wahlweise in kg oder lbs (voreingestellt 15 lbs).
- **Geräte mit lbs-Scheiben:** + und − springen zur nächsten Scheibe, angezeigt und gespeichert wird der aufgedruckte kg-Wert (z. B. 45, 52, 59, 66 kg).
- **Gewichtsschritte je Übung:** „Standard“ (wie in den Einstellungen), „Eigene“ in kg oder lbs, oder „Stufen“ für Geräte mit nummerierten Stufen.
- **Stufen mit kg pro Stufe** zeigen z. B. „Stufe 10 (45 kg)“ und rechnen in kg; Stufen ohne kg-Angabe zeigen nur die Stufe.
- Der Steigerungsvorschlag nimmt die nächste Scheibe bzw. Stufe.

### Geändert
- Standardübungen an Geräten und Kabeln nutzen jetzt die Standard-Steigerung; Bizepscurls und Trizepsdrücken am Kabel nutzen Stufen à 4,5 kg. Bisherige Sätze bleiben unverändert.
- Stufen ohne kg-Angabe zählen nicht zum Wochenvolumen; der CSV-Export kennzeichnet sie in der neuen Spalte „weight_unit“.

<details>
<summary>Commits seit v1.0.1 (für Entwickler)</summary>

#### Features
- weight steps with lbs plates and levels (1.1.0) (`29fd218`)

#### Fehlerbehebungen
- show the kg/lbs switch right below the default step value (`34934d3`)

</details>

## [1.0.1] – 2026-11-07

Erste veröffentlichte Version: Krafttraining im Studio planen und mitschreiben, komplett offline und ohne Konto.

### Neu
- **Trainingspläne** mit Übungen, Ziel-Sätzen, Wiederholungen bzw. Dauer und eigener Pause; Reihenfolge per Ziehen.
- **94 Standardübungen** in acht Kategorien (Geräte, Kabel, Lang- und Kurzhantel, Eigengewicht, Zeitübungen wie Plank, Ausdauergeräte); eigene Übungen lassen sich jederzeit anlegen, bearbeiten und archivieren.
- **Training im Studio:** große Eingabefelder, Werte vom letzten Mal vorausgefüllt, Vorschlag zur Steigerung, jeder Satz wird sofort gespeichert. Display bleibt an, Stoppuhr für Zeitübungen.
- **Pausentimer** mit Vibration am Ende – auch wenn GymLog im Hintergrund ist oder das Display gesperrt ist.
- **Supersets** (abwechselnd, Pause erst nach der Runde) und **Rotationen** (Übungen wechseln sich von Training zu Training ab).
- **Rekorde** werden beim Speichern erkannt und hervorgehoben.
- **Verlauf** aller Trainings mit Details; Zeiten, Sätze und Notizen nachträglich änderbar, gelöschte Trainings lassen sich mit „Rückgängig“ zurückholen.
- **Statistik:** Kraftindex, deine Serie (Wochen in Folge mit Training) inklusive längster Serie, Körpergewicht, Wochenvolumen, Trainingskalender, Verlauf je Übung (geschätztes 1RM, Volumen, Bestwerte), Rekordliste – mit kurzen Erklärungen.
- **Körpergewicht** mit Verlauf und 7-Tage-Durchschnitt.
- **Daten:** Backup erstellen und wiederherstellen (auch auf einem neuen Handy), CSV-Export für Excel; an fällige Backups erinnern die Einstellungen.
- Hell- und Dunkelmodus, große Systemschrift wird unterstützt.

### Geändert nach dem Test der Vorabversion 1.0.0
- Keine Bestätigungsmeldungen mehr wie „Satz gespeichert“ oder „Training verworfen“; nur noch beim Löschen gibt es einen Hinweis mit „Rückgängig“, und er verschwindet nach 5 Sekunden von selbst.
- Supersets und Rotationen lassen sich im Plan zuverlässig zwischen zwei Übungen schieben: Beim Anfassen schrumpfen sie auf eine Zeile.
- Pause im Superset: kürzere Texte („Pause wie bei letzter Übung“, Menüpunkt „Pause einstellen“), der Dialog ändert seine Größe nicht mehr.
- Rotation: kompakter Dialog „Übung wechseln nach“.
- Statistik: Serie direkt nach dem Kraftindex, Körpergewicht ohne Schalter immer sichtbar.
- Backup-Erinnerung standardmäßig nach 30 Tagen und nur noch in den Einstellungen unter „Daten“, nicht mehr nach jedem Training.

### Behoben
- Nach „Beenden“ lief die letzte Pause weiter und vibrierte auf der Zusammenfassung.
- Beim Anlegen eines Plans erschien hinter der Tastatur ein gelb-schwarzer Streifen.

<details>
<summary>Alle Commits (für Entwickler)</summary>

#### Features
- scaffold app shell, theme and build configuration (M0) (`7368551`)
- add database, repositories and demo data (M1) (`2b7539f`)
- add exercise and plan management and the training tab (M2) (`f07ac4b`)
- add the session screen, finish flow and summary (M3) (`4cd9ee5`)
- add rest timer, keep-awake, suggestions, records and notes (M4) (`4daa96a`)
- add the history tab with session details (M5) (`bd760d4`)
- add the body weight tab (M6) (`d7e6a6f`)
- add the statistics tab (M7) (`76cecf0`)
- add export, backup, import and the remaining settings (M8) (`2f03b8a`)
- add supersets, rotations and explanations (M9) (`cd09292`)
- polish for version 1.0.0 (M10) (`31eb847`)
- ship a built-in exercise library with version 1.0.0 (`01d38fb`)

#### Fehlerbehebungen
- phone test findings as version 1.0.1 (`e3e2e10`)
- phone connect scripts refuse to run outside the container (`a9f56dc`)
- explain failed wireless pairing in phone-connect-wifi.sh (`4f70139`)
- keep only the target platform ABIs in the shared release APK (`f58ed8b`)

#### Dokumentation
- rename IMPROVEMENTS.md to ROADMAP.md (`fe96780`)
- rewrite README as a short guide, rename scripts (`8e67181`)

#### Build
- publish versions as GitHub releases with a changelog (`0600152`)
- run releases from the host, keep GitHub access out of the container (`05652f9`)
- release with the SSH key only, create the release in the browser (`79dbec4`)

#### Wartung
- add USB debugging setup for the dev container (`16a9cb8`)

#### Sonstiges
- Initial files (`f924622`)

</details>
