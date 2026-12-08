# Roboter-Tab und neuer Name „body.fit()“ – Konzept für Version 2.0.0

Stand: 05.12.2026 · STATUS: FINISHED (umgesetzt in 7 Etappen, siehe §11; Abweichungen und eingestellte Zahlen
stehen in den jeweiligen Abschnitten und unter „Annahmen“ in `docs/PROGRESS.md`)

Diese Datei ist die verbindliche Spezifikation für Version 2.0.0. Wo sie von `docs/SPEC.md` abweicht, gilt für 2.0 diese
Datei. Alle Zahlen sind Startwerte; der Balancing-Simulator (§4.5) darf sie bei der Umsetzung anpassen. Jede Änderung wird
hier und unter „Annahmen“ in `docs/PROGRESS.md` nachgetragen.

## 0. Idee in Kürze

Der zweite Tab („Verlauf“) wird zum **Roboter-Tab**. Ein kleiner Pixel-Art-Roboter trainiert mit:

- Seine Körperregionen wachsen mit dem, was in den letzten 7 Tagen trainiert wurde (Beintraining → kräftigere Beine).
- Die Wochen-Serie hält ihn am Leben. Reißt sie, läuft er auf Notstrom, rostet und wird schwächer, bis wieder trainiert wird.
- Übungs-Rekorde geben Skillpunkte, mit denen man Module freischaltet.
- Mit einem selbst festgelegten Kampfprogramm aus 5 Aktionen kämpft er asynchron gegen eingebaute Übungsgegner und gegen
  die Roboter anderer Nutzer (Handys per NFC aneinanderhalten, QR-Code oder Text-Code).

Gleichzeitig heißt die App künftig **body.fit()** und bekommt ein Roboter-Icon (das frühere Roadmap-Thema „Personality“).

**Leitlinien**

- Der Rest der App bleibt unverändert. Der Roboter liest nur vorhandene Trainingsdaten; Training, Pläne, Statistik
  (bis auf den neuen Reiter „Verlauf“) und Körper werden nicht angefasst.
- Das Wort „Tamagotchi“ kommt weder in der UI noch im Code vor.
- Fair statt grindig: Wer seit Monaten trainiert, hat mehr Auswahl und eine schönere Lackierung, aber nicht automatisch
  mehr Kampfkraft (§2.5).
- Motivierend statt bestrafend: Nichts geht dauerhaft verloren, eine Pause wird mit zwei Trainings wieder aufgeholt.
- Datensicherheit: Spielstand in der Datenbank und im Backup. Beim Austausch verlassen keine Trainingsdaten das Handy.

## Entscheidungen des Menschen (05.12.2026)

| Thema | Entscheidung |
|---|---|
| Serie reißt | **Notstrom:** rostig, schläft, schwächer im Kampf. 2 Trainings laden wieder auf, nichts geht dauerhaft verloren. Seit dem zweiten Handytest: **Akku mit vier Vierteln** als Streak-Schutz (§2.3). |
| Zeitraum der Regionsanteile | **Letzte Woche:** gleitend die letzten 7 Tage – dynamisch, man sieht den Effekt des Trainings sofort. |
| Balance Spezialist/Allrounder | **Nur Überhitzung:** dieselbe Aktion direkt hintereinander −1. Seit dem zweiten Handytest je Aktionsart (§3.3). |
| Skillpunkte | **1 je Übungs-Rekord**, aber nur, wenn die Übung schon in mindestens 3 früheren Trainings vorkam (neue Übungen geben keinen Sofortpunkt). |
| Skillpunkte ausgeben | **Nur Module:** passiv in 2 Steckplätzen, aktiv in den Aktionsslots. |
| Zusatzwerte | Präzision (Serie), Initiative (Cardio-Minuten; bis zum ersten Handytest „Tempo“ aus der Trainingsdichte), Ausdauer (Häufigkeit), Glück (kritischer Treffer). |
| Grafikstufen | **Serie + Drittel** (§6), seit dem zweiten Handytest begrenzt durch den Akku |
| Austausch | **NFC + QR**, dazu immer ein Text-Code. |
| Name | **body.fit()** (Klammern sind erlaubt, §9). |
| Extras in 2.0 | Übungsgegner, Kampf-Tagebuch, Lackierungen (die Sprechblasen hat der Mensch nach dem ersten Handytest gestrichen) |
| Kampf | 10 Leben, Grundschaden 1–4 |
| Roadmap | Eine Version 2.0.0, umgesetzt in 7 Etappen, jede mit DEV-App, Commit und Stopp. |

## 1. Navigation

### 1.1 Tab 2 „Roboter“

- Branch 1 im `StatefulShellRoute` (`lib/core/router.dart`) wird `/robot` mit `RobotPage` (statt `/history`).
- Symbol in der Navigationsleiste: kleiner Pixel-Roboterkopf aus demselben Sprite wie das App-Icon, als eigenes Widget,
  gefüllt bzw. umrandet für ausgewählt/nicht ausgewählt (`lib/widgets/home_shell.dart`).
- Text: `S.tabRobot = 'Roboter'`.

### 1.2 Verlauf wandert in die Statistik

- `lib/features/stats/stats_page.dart`: `TabController(length: 4)`, Reiter **Gesamt | Übung | Rekorde | Verlauf**.
  „Gesamt“ bleibt die Startseite.
- Der Zeitraum-Wähler (4 W / 3 M / 1 J / Alles) wird auf „Verlauf“ ausgeblendet, weil die Liste nicht nach Zeitraum
  filtert.
- Vier Reiter auf ca. 393 dp: Bei 150 % Schrift wird es eng. `labelPadding` verkleinern und mit `text_scale_test`
  absichern.
- `_HistoryList` aus `lib/features/history/history_page.dart` wird zum wiederverwendbaren Widget.
- Die Detailseite einer Session zieht von `/history/:id` nach **`/stats/session/:id`**. Sie liegt weiter in der Shell, die
  Navigationsleiste bleibt sichtbar; „Zurück“ führt in die Statistik mit dem gewählten Reiter.
- Es gibt keine Deep Links oder Benachrichtigungen auf `/history`. `historyProvider` bleibt (Backup-Hinweis und
  Erinnerungen nutzen ihn).
- Leere Statistik (noch kein Training) zeigt wie bisher den Leerzustand für die ganze Seite.

### 1.3 Betroffene Tests

`test/app_test.dart`, `test/features/history/history_test.dart`, `test/features/empty_states_test.dart`,
`test/features/text_scale_test.dart`, `test/features/heart_rate_ui_test.dart`, `test/features/heart_rate_v16_test.dart`,
`test/features/settings/data_settings_test.dart`, `test/features/stats/stats_page_test.dart`.

## 2. Spielwerte (reines Dart in `lib/domain/robot/`)

### 2.1 Körperregionen und Anteile

Die 6 Regionen sind die vorhandenen Übungskategorien (`ExerciseCategory` in `lib/domain/models/enums.dart`). Es gibt
kein neues Feld und keine Migration dafür.

| Region | Kategorie | Attacke (§3.1) |
|---|---|---|
| Brust | `chest` | Hydraulikpresse |
| Rücken | `back` | Seilwinde |
| Beine | `legs` | Tornado-Kick |
| Schultern | `shoulders` | Schulterkanone |
| Arme | `arms` | Raketenfaust |
| Rumpf | `core` | Sixpack-Akku |

- **Ganzkörper** (`fullBody`) zählt je Satz 1/6 für jede Region.
- **Cardio** (`cardio`, seit 2.0.0 eigene Kategorie) und **Sonstige** (`other`) zählen zu keiner Region, aber zur
  Ausdauer (§2.2); Cardio-Minuten geben die Initiative.
- **Ohne Kategorie** zählt nicht. Ein Hinweis im Tab („3 Übungen ohne Kategorie – im Roboter zählen sie nicht“) führt zur
  Übungsliste in den Einstellungen.
- Gezählt werden **Arbeitssätze** (ohne Aufwärmsätze, vgl. `workingSets` in `lib/domain/metrics.dart`) abgeschlossener
  Trainings, **nicht Kilogramm**, damit schwere Beinübungen nicht automatisch gewinnen.
- **Fenster:** die letzten 7 Kalendertage bis heute, gleitend (heute und die 6 Tage davor, lokale Tage).
  - Ist das Fenster leer, gelten die 7 Tage bis zum letzten Training (eingefroren). Der Akku zeigt dann ohnehin
    „Niedrig“ oder „Notstrom“.
  - *Annahme:* gleitend statt Kalenderwoche, damit der Roboter nicht jeden Montag leer ist.
- **Anteil** je Region = Sätze der Region / alle Sätze mit Region, in Prozent. Neben der Grafik steht z. B. „Beine 32 %“.
- **Seit 2.1.0: Stärke 0–3 nach Rang** (`rankStrengths`): Die Regionen werden nach Anteil sortiert; die zwei größten
  bekommen 3, die zwei mittleren 2, die zwei kleinsten 1. Eine Region mit 0 % (wie angezeigt) bekommt 0 – ihre
  Attacke macht keinen Schaden bzw. heilt nicht, gezeichnet wird sie dünn. Gleiche Anteile entscheidet die
  Körperreihenfolge (Brust, Rücken, Beine, Schultern, Arme, Rumpf). Ganz ohne gezählte Sätze ist jede Region 1. So ist
  ein Roboter aus drei trainierten Regionen oben so stark wie einer aus sechs; die drei untrainierten fehlen ihm aber
  (Ausgleich über Hotswaps). Der Akku begrenzt weiter nach oben.
- **Bis 2.0.0: Stärke 1–3** je Region (seit dem vierten Handytest, vorher 1–4) – zugleich die Stufe der Pixel-Grafik:

  | Anteil | unter 10 % | 10–29 % | ab 30 % |
  |---|---|---|---|
  | Stärke = Stufe | 1 | 2 | 3 |

  (E5: 5/15/30 % für Stärke 1–4; davor 10/25/40 %.)
  Gleichmäßiges Training (16,7 % je Region) ergibt überall 2. Seit dem fünften Handytest macht jede Attacke Stufe + 1
  Schaden (Stufe 1 → 2 … Stufe 3 → 4; Tornado-Kick +1 mehr, Seilwinde −1), Heilung bleibt bei der Stufe. Eine nicht trainierte Region hat Stärke 1, ihre Attacke
  bleibt also einsetzbar, nur schwach. Die Stärke ist der Grundschaden bzw. die Heilung der Attacke dieser Region.

### 2.2 Zusatzwerte

| Wert | Quelle | Formel (Startwert) | Spielwirkung |
|---|---|---|---|
| **Präzision** | aktuelle Serie in Wochen (`currentStreak`, `lib/domain/statistics.dart`) | 75 % + 1 % je Woche, max. 90 % (nach 15 Wochen) | Grund-Trefferchance |
| **Initiative** | Cardio-Minuten der letzten 7 Tage: Dauer der Arbeitssätze von Übungen der Kategorie „Cardio“ | Startchance 50 % + 1 % je volle 3 Minuten, max. 70 % ab 60 Minuten | Wer anfängt: 50 % + eigener − gegnerischer Bonus (30–70 %) |
| **Ausdauer** | Anzahl Trainings der letzten 7 Tage (reine Cardio-Trainings zählen mit) | 5 Leben + 1 je Training, max. +3 | Leben 5–8 (10 mit Zusatzakku) |
| **Glück** | Rekorde der letzten 7 Tage (nach der 3-Trainings-Regel, §2.4) | 5 % + 10 % je Rekord, max. 45 % | Kritischer Treffer = doppelter Schaden |

- Werte nach dem ersten Handytest (Wunsch des Menschen): Präzision 75–90 %, Leben bis 13 (drei Trainings in 7 Tagen),
  Glück +20 % je Rekord. Nach dem dritten: Leben 5–8 (damit Kämpfe öfter durch K.O. enden), Glück +10 % je Rekord, die
  Initiative wird als Startchance ab 50 % angezeigt. „Tempo“ (Sätze pro Minute) fiel weg; an seine Stelle kam die Initiative aus Cardio-Minuten
  (vom Menschen gewählt), die Obergrenze für Glück (45 %) ebenso.
- Jeder Wert hat ein eigenes Symbol (Herz, Akku, Fadenkreuz, Kleeblatt, Blitz; dazu Schaden und Heilung), das überall
  gleich verwendet wird: Werte oben im Tab, Erklärungen, Kampfprogramm, Kampftext.

### 2.3 Akku (Zustand des Roboters)

Seit dem zweiten Handytest (Wunsch des Menschen) hat der Akku **vier Viertel** und wirkt wie ein Streak-Schutz:

- **Laden:** Jede Woche (Mo–So) mit mindestens einem Training lädt ein Viertel, voll nach vier Wochen. Die laufende Woche
  zählt, sobald sie ein Training hat.
- **Entladen:** Jede ganze Woche ohne Training kostet ein Viertel. Der Roboter „läuft auf Akku“ und kämpft weiter, nur
  schwächer: seit 2.1.0 ist das erste fehlende Viertel frei, danach **je fehlendem Viertel −10 % Präzision und −1
  Leben** (`freeQuarters`; bis 2.0.0 ab dem ersten Viertel −15 %; Präzision nie unter 30 %).
- **Seit 2.1.0 (Fehler behoben):** Leben, Glück und Cardio-Minuten zählen nur die echten letzten 7 Tage, nicht das
  eingefrorene Fenster; das Aussehen (Anteile) kommt weiter aus dem eingefrorenen Fenster.
- **Leer:** eingerostet (rostig, schläft, Zzz), alle vier Viertel fehlen.
- **Serie:** Der Akku betrifft nur den Roboter. Die Serie der App (Statistik) und damit die Präzision (+1 % je Woche)
  bleiben unverändert – eine Woche ohne Training beendet sie wie bisher (dritter Handytest). Der Akku sorgt nur dafür, dass
  die höchste Stärke schrittweise fällt (3, 2, 1) statt sofort auf 1.
- **Obergrenze:** Der Akku begrenzt die Stärke jedes Körperbereichs (¼ → höchstens 1, ½ → 2, ¾ → 3, voll → 4) und das
  Aussehen (bis ¼ Stufe 1, ½ Stufe 2, ab ¾ Stufe 3). Ein neuer Roboter startet also schwach und wächst Woche für Woche.

| Zustand | Bedingung | Darstellung |
|---|---|---|
| **Neu** | noch nie trainiert | Grundroboter, 0/4 |
| **Lädt** | in dieser Woche trainiert | fröhliches Gesicht |
| **Wartet** | diese Woche noch kein Training, Montag–Freitag | neutrales Gesicht |
| **In Gefahr** | Samstag/Sonntag ohne Training in dieser Woche | müdes Gesicht |
| **Auf Akku** | die letzte ganze Woche ohne Training | halb rostig, müde; Abzüge je fehlendem Viertel |
| **Leer** | Akku leer | rostig, dunkle Augen, schläft (Zzz) |

- Farbe der Zellen am Bauch und der Akku-Leiste: grün ab ¾, gelb bei ½, rot darunter, dunkel wenn leer.
- Kämpfen ist immer erlaubt. Nichts wird gelöscht, keine Module gehen verloren.
- Bis zum zweiten Handytest galt: Notstrom bei gerissener Serie (−15 % Präzision, −3 Leben), Aussehen nach Serienwochen.

### 2.4 Skillpunkte

- **Verdient:** Jeder Übungs-Rekord gibt 1 Punkt.
  - Übungs-Rekord ist die seit 1.6.3 live erkannte Bestleistung einer Übung in einem Training: Volumen bei
    Gewichtsübungen, Wiederholungen bei Eigengewicht, Dauer bei Zeitübungen (`exerciseRecordSessions` in
    `lib/domain/records.dart`).
  - **Bedingung:** Die Übung kam vorher in mindestens 3 abgeschlossenen Trainings vor. Wer neue Übungen hinzufügt,
    bekommt also keinen Sofortpunkt.
  - Gezählt werden Rekorde ab dem Tag, an dem der Roboter gebaut wurde (Migration auf Schema 12 bzw. erster Start einer
    Neuinstallation). Dazu kommen **4 Startpunkte** (E5, vorher 2): genug für zwei passive Module, damit auch ein neuer Roboter beide
    Steckplätze füllen kann – mehr Punkte bedeuten danach nur mehr Auswahl.
  - *Annahme:* Ohne das Startdatum würde alte Historie (z. B. ein FitNotes-Import über Jahre) sofort alles freischalten.
    Für die 3-Trainings-Regel zählt aber die ganze Historie: Langjährige Übungen qualifizieren sofort.
- **Berechnung:** Die Punkte werden aus der Historie berechnet, ohne gespeicherten Zähler. Gespeichert wird nur, welche
  Module freigeschaltet sind.
- **Verfügbar** = verdient + 2 − Kosten der freigeschalteten Module, nie negativ. Fällt der verdiente Stand nachträglich
  (Training gelöscht, Satz geändert), bleibt alles freigeschaltet; es sind dann eben 0 Punkte verfügbar.

### 2.5 Fairness – warum Veteranen nicht automatisch gewinnen

1. Regionen und Stärken hängen nur von der **Verteilung der letzten 7 Tage** ab, nicht von der Menge über Monate.
2. Präzision, Leben, Glück und Initiative sind **gedeckelt**: Das Maximum erreicht jeder nach 15 Wochen Serie, mit
   3 Trainings bzw. 2 Rekorden in 7 Tagen und mit 60 Minuten Cardio pro Woche.
3. Skillpunkte schalten nur **Auswahl** frei: Eingesetzt werden höchstens 2 passive Module und 5 Aktionen. Mehr Punkte
   bedeuten mehr Optionen, nicht mehr Kraft.
4. Anfänger knacken häufiger Rekorde und holen bei den Punkten schnell auf.
5. Lackierungen (§6.5) belohnen viele Trainings – rein optisch.
6. Zufall (Trefferchance, kritische Treffer) lässt auch Schwächere gewinnen. Ziel aus dem Simulator: Neuling gegen
   Veteran gewinnt mindestens 30 %.

## 3. Aktionen

### 3.1 Eine Attacke je Region

Grundschaden = Stärke der Region (1–4). Jede Attacke gehört zu genau einer Region und hat eine kleine eigene Wirkung, damit
die Wahl spannend bleibt.

| Region | Attacke | Wirkung | Idee |
|---|---|---|---|
| Beine | **Tornado-Kick** | Schaden Stärke + 1, Trefferchance −15 % | riskant, stark |
| Arme | **Raketenfaust** | Schaden Stärke, Trefferchance +10 % | zuverlässig |
| Brust | **Hydraulikpresse** | Schaden Stärke; bei Treffer: nächste gegnerische Aktion −15 % Trefferchance | Bankdrücken – schiebt den Gegner weg |
| Rücken | **Seilwinde** | Schaden Stärke − 1 (min. 1); deine nächste Attacke +1 Schaden | Rudern/Ziehen – zieht den Gegner heran, Kombo |
| Schultern | **Schulterkanone** | Schaden Stärke, ignoriert Panzerplatten und Energieschild | Fernkampf |
| Rumpf | **Sixpack-Akku** | heilt Stärke Leben, trifft immer | sechs Batteriezellen am Bauch |

### 3.2 Module (mit Skillpunkten freischalten)

Freischalten kostet Punkte und gilt dauerhaft. Stecken und Umstecken ist kostenlos.

**Seit 2.1.1** (Entscheidungen des Menschen, 08.12.2026):

- **Akku:** Abzüge immer nach Ladung, auch beim Aufladen (bis 2.1.0 nur „auf Akku“): ¾ und voll keine, ½ −1 Leben und
  −10 % Präzision, ¼ −2 / −20 %, leer −3 / −30 %. Ein Roboter ohne jedes Training (`Battery.fresh`) ohne Abzug. Die
  Blätter zu Leben und Präzision nennen die Regel, die Akku-Tabelle heißt „Je Ladung“, ohne „eingerostet“.
- **Initiative:** Startchance = eigene Initiative ÷ Summe beider (Initiative = 50 % + Cardio + Turbolüfter wie am
  Roboter-Tab), keine Begrenzung auf 30–70 %; Regelversion 12.
- **Module:** Zielsensor +15 % (Präzision insgesamt höchstens 95 %); Überladung ×2, −2 Leben (nie das letzte), −10 %
  Trefferchance, 3 Punkte; Energieschild unverändert, aber 3 Punkte; Präzise senkt bis auf 0. Texte: Panzerplatten
  „−1 je gegnerischem Treffer / Gegner macht mindestens 1“, Durchschlag „einmalig“, Korrosion „bis Kampfende“,
  Turbolüfter „+20 % Initiative“.
- **Shop und Auswahl:** nach Preis sortiert (günstigste oben, in den Auswahllisten innerhalb von Hier/Frei/belegt).
  Reiter ohne grauen Kasten: eine Linie unter beiden, der offene Reiter mit Rahmen und blauer Kante oben; gekaufte
  Module in der Farbe ihrer Art (Upgrades orange, Kampfmodule grün) mit Rahmen, nicht gekaufte weiß mit feinem Rahmen.
  Upgrade-Steckplatz ohne Shop-Knopf, dafür „Weitere im Shop unter „Upgrades““; Kampfmodule verweisen auf
  „Kampfmodule“.

**Seit dem 14. Handytest (2.1.0) nur noch zwei Arten** (Entscheidung des Menschen, 07.12.2026), im Shop „Upgrades“
als zwei Reiter:

- **Upgrades** (früher „passive Module“; überall in Texten und Code-Kommentaren „Upgrade“): Panzerplatten, Zusatzakku,
  Zielsensor, Turbolüfter, Notreserve, Störsender und neu die **Reparaturdrohne** (2 Punkte): einmal je Kampf, sobald
  der Roboter unter 50 % seiner Leben fällt (und noch steht), heilt sie 3 – direkt nach dem Treffer bzw. nach den
  Kosten der Überladung. Dazu die **Speichererweiterung** (früher „Modulerweiterung“, Code `module_rack`): +1
  Upgrade-Steckplatz je Kauf, zweimal (bis 4). Upgrades in den Steckplätzen am Roboter-Tab im Orange der Supersets;
  der Rahmen des Kampfprogramms umschließt die Steckplätze mit.
- **Kampfmodule** (in einer Attacke, §3.2a): frei Risiko, Durchschlag, Präzise, Rekuperation; im Shop Energieschild
  (2), Überladung (2), Zielerfassung (1) – zum selben Preis wie vorher als aktive Module –, Korrosion (2),
  Funkenflug (1). **Entfernt:** Ranziehen, Wegdrücken, Glückstreffer und der **Hotswap** (siehe §3.4).
- Gekaufte Hotswaps (Code `memory_expansion`, auch die Speichererweiterung aus 2.0.0) und Glückstreffer werden beim
  Lesen verworfen (`RobotModule.removedCodes`), ihre Skillpunkte sind damit wieder frei. Gespeicherte Kampfmodule
  Ranziehen/Wegdrücken fallen weg (`AttackMod.removedCodes`), frühere Module im Programm werden zu leeren Plätzen, die
  die fehlenden Attacken füllen (`RobotAction.removedCodes`). Kein neues Schema.
- Robotercode **`BF9-`** (Format 9, Regelversion 11): genau die sechs Attacken, bis zu sieben Upgrade-Bits; `BF8-`
  gilt als ältere Version.

Bis zum 14. Handytest:

Seit dem siebten Handytest drei Arten, in „Upgrades“ unter eigenen Überschriften: **passive Module** (Steckplätze),
**aktive Module** (Aktionen im Kampfprogramm) und **Erweiterungen** (Modulerweiterung, Speichererweiterung: bis zu
zweimal kaufbar, wirken sofort). Robotercode Format 6 (`BF6-`): 5–7 Aktionen.

**Passiv – 2 Steckplätze (bis 4 mit der Modulerweiterung):**

| Modul | Kosten | Wirkung |
|---|---|---|
| Panzerplatten | 2 | −1 Schaden je gegnerischem Treffer (min. 1) |
| Zusatzakku | 2 | +2 Leben |
| Zielsensor | 2 | +10 % Präzision (bis zum vierten Handytest +5 %) |
| Turbolüfter | 1 | +20 % Chance anzufangen (vorher +10 %) |
| Notreserve | 3 | überlebt einmal einen tödlichen Treffer mit 1 Leben |
| Speichererweiterung | 3 | seit dem siebten Handytest eine Erweiterung: je Kauf +1 Aktion, zweimal kaufbar (bis 7), belegt keinen Steckplatz |
| Störsender | 2 | seit dem vierten Handytest passiv: gegnerische Attacken dauerhaft −15 % Trefferchance (vorher aktiv, einmal −30 %) |
| Modulerweiterung | 3 | seit dem fünften Handytest: je Kauf +1 Steckplatz, zweimal kaufbar (bis 4), belegt selbst keinen; vier Plätze stehen klein in einer Reihe |

Die Speichererweiterung ist der Weg zu längeren Programmen: Man tauscht passive Stärke gegen eine Aktion mehr, deshalb
bleibt es fair.

**Aktiv – belegt einen Aktionsslot:**

| Modul | Kosten | Wirkung |
|---|---|---|
| Energieschild | 2 | blockt den nächsten gegnerischen Treffer ganz |
| Reparaturdrohne | 2 | +3 Leben (nicht über das Maximum) |
| Überladung | 2 | nächste eigene Attacke doppelter Schaden, kostet sofort 1 Leben |
| Zielerfassung | 1 | nächste eigene Attacke trifft sicher |

### 3.2a Kampfmodule (2.1.0, zwölfter Handytest)

- **Alle sechs Attacken gleich:** Schaden = Stärke (seit dem 13. Handytest, vorher Stärke + 1; `attackBonus` = 0),
  Reparaturdrohne heilt 2 (vorher 3); Trefferchance = Präzision,
  ohne Zu- oder Abschläge. Der Sixpack-Akku heilt nicht mehr und heißt „Sixpack-Schock“. Die Namen der Attacken
  bleiben, ihre Besonderheiten sind jetzt Module.
- **Kampfmodul-Steckplatz:** Jede Attacke im Programm hat einen Steckplatz; jedes Modul darf nur einmal stecken
  (`normalizeMods`). Gespeichert je Körperbereich in der Spalte `attack_mods` (Schema 16), im Backup als
  `attackMods` (Format 16), im Robotercode als 4 Bit je Bereich (`BF8`).

  | Modul | Wirkung | woher |
  |---|---|---|
  | Risiko | +1 Schaden, −20 % Trefferchance | frei (vorher Tornado-Kick) |
  | Präzise | +20 % Trefferchance, −1 Schaden (nie unter 1) | frei (seit dem 13. Handytest; vorher +10 %) |
  | Ranziehen | nächste eigene Attacke +1 | frei (vorher Seilwinde) |
  | Wegdrücken | nächste gegnerische Aktion −15 % | frei (vorher Hydraulikpresse) |
  | Durchschlag | ignoriert Panzerplatten und Energieschild | frei (vorher Schulterkanone) |
  | Rekuperation | kein Schaden, heilt den halben Wert (aufgerundet), gelingt immer | frei (vorher Sixpack-Akku; bis zum 13. Handytest den ganzen Wert) |
  | Korrosion | Treffer: Panzerung des Gegners −1 für den Rest des Kampfes | Shop, 2 Punkte |
  | Funkenflug | Fehlschuss macht trotzdem 1 (+ Hitze) | Shop, 1 Punkt |
  | Glückstreffer | +20 % Chance auf kritischen Treffer | Shop, 2 Punkte (entfernt im 14. Handytest) |

  **Seit dem 14. Handytest:** Ranziehen, Wegdrücken und Glückstreffer entfallen. Neu als Kampfmodule (Shop, gleicher
  Preis wie vorher als aktive Module):

  | Modul | Wirkung | Preis |
  |---|---|---|
  | Energieschild | nach der Attacke (Treffer oder nicht) blockt ein Schild den nächsten gegnerischen Treffer ganz; Durchschlag geht durch | 2 |
  | Überladung | doppelter Schaden (Kachel zeigt ×2), kostet bei jedem Einsatz 1 Leben (nie das letzte); ein kritischer Treffer legt den einfachen Wert obendrauf | 2 |
  | Zielerfassung | die Attacke trifft immer (Würfel werden trotzdem geworfen) | 1 |

  Ein Modul auf einer Attacke mit Stärke 0 bringt nur, was nicht vom Schaden abhängt (Schild, Funkenflug).

- **Hotswap (entfällt seit dem 14. Handytest):** kleiner oranger Knopf an jeder Attacke; ein aktives Modul ersetzt die Attacke samt Steckplatz, ein
  dort steckendes Kampfmodul wird wieder frei (Entscheidung des Menschen). Die Attacken selbst lassen sich nur
  verschieben. Farben (13. Handytest, aus dem Training): Hotswaps und passive Module im Orange der Supersets,
  Kampfmodule im Grün der Rotationen (`ModuleColors.hotswap`/`combat`). In den Kurzansichten (Roboter-Tab, Vorschau,
  Teilen-Karte, Widget, Kampf) steht der Endwert auf der Kachel, das Modul als kleines grünes Abzeichen oben rechts in
  der Kachel. Neben jedem Körperbereich am Roboter das Symbol seiner Attacke (außen); alle sechs Beschriftungen
  schrumpfen gleich, der Roboter wird nötigenfalls eine Pixelstufe kleiner.
- **Shop:** neue Gruppe „Kampfmodule“ (die sechs freien als „Standard“, drei zu kaufen); gekaufte stehen in
  `unlockedModules` (`RobotModule.corrosion`, `sparks`, `luckyStrike`).
- **Weitere Ideen für den Shop (nicht umgesetzt):** Gnadenstoß (+2 unter 30 % Leben des Gegners), Doppelschlag (zwei
  Treffer à 1), Störimpuls (Gegner setzt mit 30 % aus), Konter (+2, wenn der Gegner zuletzt verfehlt hat),
  Aufladen (dieser Zug macht nichts, der nächste ×2), Schildbrecher (zerstört das Schild und trifft trotzdem).

### 3.3 Überhitzung (entfällt seit 2.1.0)

Seit 2.1.0 kommt jede Region genau einmal im Programm vor; das verhindert das Aneinanderreihen schon, deshalb gibt es
keine Überhitzung mehr. Bis 2.0.0 galt:

Seit dem zweiten Handytest (Wunsch des Menschen) **je Aktionsart**, damit niemand nur Schadensattacken aneinanderreiht:

- Schadensattacken direkt hintereinander verlieren je vorheriger Attacke in der Reihe 1 Schaden, egal welche Attacke.
  Beispiel (Beine 4, Arme 3, Brust 2): Tornado, Raketenfaust, Presse = 5, 2, 0.
- Heilungen (Sixpack-Akku, Reparaturdrohne) direkt hintereinander ebenso.
- Eine andere Aktionsart dazwischen (Heilung zwischen Attacken, Modul ohne Zahl, Abwarten) setzt zurück.
- Werte fallen bis auf 0: Eine Attacke mit 0 richtet nichts an (auch nicht durch Panzerplatten auf 1 angehoben), eine
  Heilung mit 0 heilt nichts. Der Kampftext sagt dann „Überhitzt – kein Schaden.“
- Der Editor zeigt die tatsächlichen Werte sofort an, z. B. „überhitzt −1“.
- Bis zum zweiten Handytest: nur dieselbe Aktion hintereinander, mindestens 1.

### 3.4 Kampfprogramm

**Seit dem 14. Handytest:** Kein Hotswap mehr. Das Programm hat immer genau die **6 Attacken**, nur die Reihenfolge
ist wählbar; jede hat einen Kampfmodul-Steckplatz im hinteren Drittel ihrer Zeile (Symbol über dem Namen), daneben
der Ziehgriff. Die Seite hat keinen Text mehr über den Attacken (die Erklärung steht hinter dem i) und passt ohne
Scrollen auf einen Bildschirm; alle sechs Zeilen sind gleich hoch (Name, darunter Schaden und Präzision je in einer
eigenen Zeile). Die Modul-Auswahl zeigt nur freigeschaltete Module, alle Karten gleich hoch, den Zustand als kleines
Schild rechts: das gesteckte zuerst (grün, „Hier“), dann die freien („Frei“), dann die anderswo steckenden grau,
blass und gesperrt („🔒 Platz 3“).
Alle Kurzansichten (Tab, Vorschau, Teilen-Karte, Widgets, Kampf, Herausforderer) zeigen die sechs Attacken in einer
Zeile, die nie umbricht (notfalls kleiner), die Upgrades in einer eigenen Zeile darunter.

**2.1.0 bis zum 14. Handytest** (Entscheidung des Menschen, Variante „6 Plätze + Tausch“):

- Immer **6 Plätze**, jede Region-Attacke genau einmal; der Nutzer wählt nur die Reihenfolge (Ziehen oder Antippen:
  eine Aktion, die schon im Programm steht, tauscht den Platz).
- **Hotswap:** Ein freigeschaltetes aktives Modul ersetzt eine Attacke. Jeder hat 1 Hotswap, das Upgrade „Hotswap“
  (3 Punkte, gespeicherter Code `memory_expansion` – frühere Speichererweiterungen werden zu Hotswaps) gibt bis zu
  zweimal einen weiteren (max. 3). Getauschte Module sind überall in der Farbe der Module hervorgehoben.
- Kein „Abwarten“ mehr. Ältere Programme (5–7 Aktionen mit Wiederholungen) werden beim Laden gültig gemacht
  (`normalizeProgram`: Reihenfolge bleibt, Doppelte und überzählige Module fallen weg, fehlende Attacken kommen hinten
  dazu). Standard: die stärksten Attacken zuerst, der Sixpack-Akku an dritter Stelle.

**Bis 2.0.0:**

- 5 Slots (6 mit Speichererweiterung), in fester Reihenfolge.
- Jede Region-Attacke ist immer verfügbar; freigeschaltete aktive Module kommen dazu.
- Ein leerer Slot ist erlaubt und bedeutet „Abwarten“ (nichts passiert). Standardprogramm eines neuen Roboters: die zwei
  stärksten Attacken, der Sixpack-Akku zum Abkühlen, dann beide noch einmal.
- Das Programm wird mit dem Robotercode weitergegeben. Im Kampf ist es fest vorgegeben, man schaut nur zu.

## 4. Kampf

### 4.1 Ablauf

1. **Startspieler:** ausgelost mit 50 %, verschoben um den Unterschied der Initiative (Cardio, Turbolüfter +10 %),
   begrenzt auf 30–70 %.
2. **Abwechselnd:** A1, B1, A2, B2, … Seit 2.1.0 **bis zum K.O.**: Ist ein Programm durch, beginnt es von vorn. Ab
   Runde 13 wird die Arena heiß (+1 Schaden je Runde auf jeden Treffer, `heatFromRound`), nach 30 Runden je Roboter
   ist Schluss und der Anteil der Leben entscheidet (`maxBattleRounds`). Bis 2.0.0: bis jeder seine 5 (bzw. 6)
   Aktionen ausgeführt hatte.
3. **Jede Aktion:**
   1. Trefferwurf: Präzision ± Modifikatoren (Attacke, Zielsensor, Presse, Störsender, Notstrom), begrenzt auf 30–95 %.
      Sixpack-Akku und Zielerfassung-Folgeangriff treffen immer.
   2. Wurf auf kritischen Treffer (Glück): doppelter Schaden.
   3. Schaden = Grundschaden ± Boni − Panzerung, mindestens 1.
   4. Energieschild, Notreserve und Überhitzung werden angewendet.
4. **Ende:**
   - Fällt ein Roboter auf 0 Leben, ist er K.O. und der Kampf endet sofort.
   - Sonst gewinnt, wer mehr Leben in Prozent seines Maximums übrig hat; bei Gleichstand unentschieden.
5. **Ergebnis:** eine Liste von Kampfereignissen (wer, welche Aktion, Treffer/Daneben/Kritisch, Schaden oder Heilung,
   Leben danach, Text). Die Oberfläche spielt sie nacheinander ab.

Die Kampfregeln sind eine reine Funktion `simulateBattle(RobotSnapshot a, RobotSnapshot b, int seed) → BattleResult`.

Festgelegt bei der Umsetzung (E5):

- Kritischer Treffer und Überladung addieren je +100 % (zusammen dreifacher Schaden), statt sich zu vervielfachen.
- Überladung kostet 1 Leben, aber nie das letzte.
- Presse und Störsender schwächen genau die nächste Aktion des Gegners, egal welche.
- Bei jeder Attacke werden immer beide Würfel geworfen (Treffer, kritisch), damit die Zahlenfolge nicht vom Ausgang
  abhängt.
- Robot 0 ist der Roboter mit dem kleineren Robotercode; so spielen beide Handys denselben Kampf.

### 4.2 Zufall, der auf beiden Handys gleich ist

- **Eigener Zufallsgenerator** (z. B. SplitMix32), mit festen Referenzwerten im Test. `dart:math Random` könnte sich
  zwischen SDK-Versionen ändern, dann zeigten zwei Handys verschiedene Kämpfe.
- **Startwert gegen andere Handys:** FNV-1a-Hash aus beiden Robotercodes (sortiert, damit beide Handys dieselbe
  Reihenfolge haben) und dem Tagesdatum.
  - Beide Handys zeigen exakt denselben Kampf.
  - Dieselben Roboter am selben Tag ergeben dasselbe Ergebnis. Man kann also nicht so lange neu würfeln, bis man gewinnt,
    sondern muss das Programm ändern oder trainieren.
- **Übungsgegner:** Der Startwert enthält zusätzlich die Nummer des Versuchs; „Nochmal“ würfelt neu.
- Der Robotercode enthält die **Version der Kampfregeln**. Bei Unterschied rechnet jedes Handy mit seinen eigenen Regeln
  und zeigt den Hinweis „Unterschiedliche App-Versionen – das Ergebnis kann abweichen“.

### 4.3 Übungsgegner

Fünf eingebaute Gegner mit festen Werten und Programmen, nacheinander freigeschaltet (der nächste nach einem Sieg gegen
den vorherigen). Sie sind zugleich die Referenz fürs Balancing und machen das Testen ohne zweites Handy möglich.

| # | Name | Profil |
|---|---|---|
| 1 | **Rostlaube** | alles Stärke 1, 68 % Präzision, 5 Leben, etwas rostig |
| 2 | **Kurbelwelle** | Arme 4, Brust 3, Rest 2, viel Raketenfaust, 75 %, 6 Leben, 10 min Cardio |
| 3 | **Kniebeuge-K9** | Bein-Spezialist (Beine 4, Rücken 3), Tornado-Kick im Wechsel mit Seilwinde, 78 %, 7 Leben, Glück 25 % |
| 4 | **Panzerkiste** | Allrounder 3 (Brust 4), Panzerplatten, Reparaturdrohne, 80 %, 8 Leben |
| 5 | **Stahlkoloss** | Veteran (Brust, Beine, Arme 4): 90 % Präzision, 9 Leben, Glück 25 %, 40 min Cardio, Panzerplatten, Zielsensor, Überladung |

Alle Programme kühlen seit dem zweiten Handytest mit einer Heilung zwischen den Attacken. Gewinnquoten aus dem
Simulator (Leben 5–8): Neuling nach 4 Wochen 100 / 90 / 72 / 29 / 23 %, Allrounder 100 / 92 / 77 / 40 / 22 %, Neuling
in der ersten Woche (alle Stärken 1) 86 / 9 / 9 / 0 / 2 % (E5: Neuling 98 / 73 / 59 / 30 / 27 %).
(„Panzerschrank“ hieß nach E5 „Panzerkiste“, weil Namen höchstens 12 Zeichen haben.)

Siege werden im Tagebuch abgehakt („3 von 5 Übungsgegnern besiegt“).

### 4.3a Herausforderer (seit dem fünften Handytest)

- **Nach jedem beendeten Training** entsteht ein Herausforderer (auch beim Beenden eines vergessenen Trainings), dazu eine
  Benachrichtigung „Ein Herausforderer wartet“ (Kanal Erinnerungen; Antippen öffnet „Kämpfen“).
- **Gleich stark, anders verteilt:** dieselbe Summe der Körperbereichsstufen wie der eigene Roboter nach dem Training, auf
  die sechs Bereiche zufällig, als Spezialist (Bereiche zuerst voll) oder als Allrounder verteilt; dieselben Skillpunkte,
  aber zufällig andere Module (auch Modulerweiterungen); Leben und Präzision wie beim Nutzer ohne dessen Module plus die
  eigenen; Glück, Cardio und Akku wie beim Nutzer. Das Programm nimmt die drei schadensstärksten Attacken im Wechsel mit
  Sixpack-Akku oder aktiven Modulen (Attacke, Attacke, Kühlen …).
- **Keine Simulation** (seit dem sechsten Handytest): Der Herausforderer wird einmal zufällig erzeugt (Startwert aus der
  Trainingsnummer). Man sieht sein Programm und seine Module vorher und soll das eigene Programm auf ihn einstellen, statt
  auf 50 : 50 zu hoffen. (Die Simulation von 8 × 60 Kämpfen kostete etwa 0,7 ms im Container, war also nicht teuer,
  passte aber nicht zur Idee.)
- **Gespeichert** als Robotercode in der Roboterzeile (Schema 15: `challenge_code`, `challenge_session_id`,
  `challenge_beaten`); Kämpfe gegen ihn im Tagebuch als „Herausforderung“ (Spalte `challenge`, weil die CHECK-Liste von
  `kind` sich ohne Neuanlegen nicht ändern lässt). **Nur ein Kampf:** danach ist er entschieden (Sieg, Niederlage oder
  unentschieden) und ausgegraut; der nächste kommt mit dem nächsten Training.
- **Bilanz:** Siege, Niederlagen und Unentschieden zählen nur gegen Herausforderer und Freunde (NFC, QR, Code); Übungskämpfe
  sind beliebig oft möglich und zählen nicht. Die Bilanz steht oben auf „Kämpfen“, daneben der Knopf zum **Kampflog**
  (vorher „Kampf-Tagebuch“). Das Kampflog zeigt nur die Kämpfe, die zählen; je Kampf „Replay ansehen“ (derselbe Kampf
  noch einmal) und „Nochmal üben“ (gegen denselben Roboter mit dem aktuellen eigenen Programm und neuen Würfeln; wird als
  Übung gespeichert, zählt nicht und erscheint nicht im Log).
- **Anzeige:** Abzeichen „1“ an „Kämpfen“, solange er offen ist; oben auf der Seite „Kämpfen“ als Karte (Roboter, Name,
  „Offen“/„Besiegt“, Programm und Module als Symbole, Knopf „Kämpfen“).

### 4.3b Seite „Kämpfen“

**Seit 2.1.0** auf einem Bildschirm ohne Scrollen: oben die Bilanz in einer eigenen Box mit dem Knopf zum Kampflog,
darunter die Herausforderung, dann „Weitere Kämpfe“ mit zwei Knöpfen: „Gegen Freunde“ (eigene Seite, §5.4) und
„Übungsgegner“ (Blatt von unten mit den fünf Gegnern).

Bis 2.0.0:

Seit dem fünften Handytest eine eigene Seite statt des hochgeschobenen Blatts: oben die Bilanz, dann die Herausforderung
(mit „Programm“ zum Vorbereiten und „Kämpfen“), „Gegen Freunde“ (NFC, QR-Code) und „Übungsgegner“ mit der Liste der fünf
Gegner – alle drei Abschnitte mit derselben grauen Überschrift (siebter Handytest).

### 4.3c Münzwurf, NFC-Ablauf, Kampflog (2.1.0, zwölfter Handytest)

**Seit dem 15. Handytest (Entscheidung des Menschen: einfach halten):** Nach dem Münzwurf passt niemand mehr sein
Programm an – auch nicht, wer nicht anfängt; es gibt nur „Kämpfen“. Die Initiative entscheidet weiter per Zufall:
Startchance = 50 % + eigener Bonus − Bonus des Gegners (30–70 %, `startChance`). Die Animation zeigt oben die Chancen
beider Roboter, unter dem Balken beide Initiative-Werte (50 % + Bonus, wie am Roboter-Tab), damit klar ist, dass der
Unterschied zählt. Der Zeiger läuft vom linken Rand zweimal über die ganze Breite hin und zurück, wird langsamer und
bleibt auf dem Ergebnis stehen; er bleibt immer ganz im Balken. **NFC:** eine Berührung tauscht beide Codes, NFC endet
sofort, beide Handys zeigen Gegnerkarte und denselben Münzwurf, dann „Kämpfen“ – kein Countdown, keine zweite
Berührung, keine Marke `~ok`. **Kampflog:** Filter Herausforderung, Freunde (NFC, QR-Code, Code) und Übung ohne Haken
(die Farbe zeigt die Wahl); jeder Eintrag kompakt und gleich hoch: Ergebnis-Symbol, Gegner und Datum links, rechts
Ergebnis und darunter das Schild der Art in fester Breite; darunter „Replay“ und „Üben“. Ein offener Herausforderer
zeigt sich als bernsteinfarbene „1“ hinter dem Wort „Kämpfen“ (wie die Punkte bei „Upgrades“).

Bis zum 15. Handytest:

- **Münzwurf** vor Übungs-, Herausforderer- und NFC-Kämpfen (`coinFlip`): Startchance nach Initiative wie bisher
  (`startChance`), gewürfelt aus beiden Codes (vor jeder Anpassung), Tag und Versuch – auf beiden Handys gleich.
  Animation (`InitiativeFlip`): ein Balken geteilt nach den Startchancen, ein Zeiger schwingt und bleibt auf der Seite
  des Startenden stehen. Wer **nicht** anfängt, darf sein Programm anpassen („Programm anpassen“); wer anfängt, kämpft
  sofort. Der Knopf „Programm“ an der Herausforderung entfällt.
- **Kampf** mit festem Startspieler (`simulateBattle(first:)`); der Startspieler steckt im untersten Bit des
  gespeicherten Seeds (`seedWithStarter`/`starterOfSeed`), damit Wiederholungen ihn kennen – ohne neue Spalte.
  Regelversion 9 (`hasCoinFlip`).
- **QR-Code/Code** wie bisher (Entscheidung des Menschen): Vorschau, Programm anpassen, Kampf; den Start würfelt der
  Kampf nach Initiative; zählt für die Bilanz.
- **NFC:** 1. Berührung tauscht die Roboter; beide Handys zeigen Gegner und denselben Münzwurf. Der Startende ist
  festgelegt, der andere hat 1 Minute (`nfcAdjustTime`, „Fertig“ beendet früher). Ist ein Handy bereit, sendet es
  seinen festen Code mit der Marke `~ok` (`nfcReadyMark`); die 2. Berührung startet den Kampf nur, wenn beide Codes die
  Marke tragen – so entscheiden beide Handys immer gleich. Der Code des Startenden muss gleich geblieben sein. Kampf
  mit beiden festen Codes, Art „NFC“, zählt.
- **Kampflog:** alle Kämpfe, auch Übung, mit Schild der Art (Herausforderung, NFC, QR-Code – Code zählt dazu –,
  Übung); Filter einzeln ein/aus, Übung anfangs aus;
  „Nochmal kämpfen“ (Übung, durch den Münzwurf) bei jedem Kampf. Die Bilanz zählt alles außer Übung.

### 4.4 Kampfbildschirm

Eigene Seite außerhalb der Shell, Aufbau wie bei klassischen Handheld-Rollenspielen:

- Gegner **oben rechts** mit Name, Lebensbalken (grün → gelb → rot) und „7/10“.
- Eigener Roboter **unten links**, ebenso mit Balken.
- **Textkasten unten:** „Rostlaube setzt Tornado-Kick ein … Daneben!“ / „Robo setzt Raketenfaust ein. Treffer!
  Rostlaube −3 ❤“. Jede Wirkung in einer eigenen Zeile mit dem Symbol ihres Werts, z. B. „Rostlaube wird herangezogen.
  Nächste Attacke von Robo +1 ✸“.
- Beide Roboter bewegen sich wie im Tab in zwei Bildern (Antenne blinkt, ein Pixel Wippen).
- In den Lebenskästen steht eine kleine Übersicht aus Symbolen: das Kampfprogramm (die gerade gespielte Aktion farbig) und
  darunter die passiven Module (fünfter Handytest).
- Antippen zeigt das nächste Ereignis; Schalter „Automatisch“ und Knopf „Überspringen“.
- Kleine Effekte: Aufblitzen und Wackeln bei Treffer, „Daneben“-Schriftzug, Umfallen bei K.O. Die Roboter laufen nicht
  herein (keine Einlauf-Animation in 2.0).
- Ende: „Sieg!“, „Niederlage“ oder „Unentschieden“ mit kurzer Bilanz. Der Kampf wird automatisch ins Tagebuch gespeichert;
  bei Übungsgegnern gibt es „Nochmal“.
- In 2.0 sind beide Roboter von vorn zu sehen. Eine Rückansicht des eigenen Roboters kommt später.

### 4.5 Balancing-Simulator (als Test)

`test/domain/robot/balance_test.dart` lässt Archetypen gegeneinander antreten:

| Archetyp | Serie | Trainings/Woche | Verteilung | Module |
|---|---|---|---|---|
| Neuling (1. Woche) | 1, Akku ¼ | 3 (15 min Cardio) | gleichmäßig, durch den Akku alles 1 | Panzerplatten, Zusatzakku (4 Startpunkte) |
| Neuling (4 Wochen) | 4, Akku voll | 3 (15 min Cardio, 1 Rekord) | gleichmäßig | Panzerplatten, Zusatzakku |
| Veteran | 12 | 4 (30 min Cardio, 1 Rekord) | gleichmäßig | Panzerplatten, Zusatzakku |
| Spezialist | 8 | 3 | Beine 60 %, Rücken 15 % | Panzerplatten, Zielsensor |
| Allrounder | 8 | 3 | gleichmäßig | Panzerplatten, Zielsensor |
| Auf Akku ¾ | 12, eine Woche ohne Training | 0 | eingefroren | wie Veteran |
| Eingerostet | 0, Akku leer | 0 | eingefroren | wie Veteran |

Jedes Paar spielt mit sinnvollen Programmen und festen Startwerten 2.000 Kämpfe. Geprüft wird:

- Neuling mit vollem Akku gegen Veteran gewinnt ≥ 30 %; in der ersten Woche schlägt er wenigstens die Rostlaube (> 70 %).
- Spezialist gegen Allrounder 35–65 %.
- Kein Programm gewinnt gegen alle anderen über 70 % (keine dominante Strategie).
- Seit 2.1.0 enden mindestens 95 % der Kämpfe durch K.O. (bis 2.0.0 20–80 %, bis zum zweiten Handytest 40–80 %).
- Seit 2.1.0: Spezialist mit drei Regionen und einem gekauften Hotswap gegen Allrounder 35–65 %; ohne gekauften
  Hotswap klar unterlegen (< 35 %), weil drei Attacken nichts anrichten.
- Auf Akku verliert man deutlich (Veteran > 70 %), eingerostet fast immer (> 95 %).
- Die Übungsgegner werden nacheinander schwerer (für den Neuling mit vollem Akku und den Allrounder).

Stand 2.1.0: Neuling (4 Wochen) gegen Veteran 37,5 %, Spezialist (1 Hotswap gekauft) gegen Allrounder 46,7 %, ohne
25,5 %; Veteran gegen „Auf Akku ¾“ 89,8 %, gegen eingerostet 100 %; Übungsgegner für den Neuling mit vollem Akku 99,9 –
88,4 – 73,3 – 53,0 – 36,5 %; K.O. in praktisch allen Kämpfen.

Stand E5: Neuling gegen Veteran 30 %, Spezialist gegen Allrounder 50 %, Veteran gegen Notstrom 86 %.

Stand nach dem ersten Handytest (Präzision bis 90 %, Leben bis 13, Glück +20 % je Rekord bis 45 %, Initiative aus Cardio):
Neuling gegen Veteran 22,6 %, Spezialist gegen Allrounder 48,2 %, Veteran gegen Notstrom 93,3 %, Neuling gegen Allrounder
28,3 %. Die größeren Spannen der Werte machen Erfahrung wertvoller; ein Neuling mit nur einem Training pro Woche käme auf
etwa 15 %. Mit Glück +10 % je Rekord wären es 29 % – Entscheidung beim Menschen. Der Bericht mit allen Quoten:
`flutter test tool/robot/balance_report_test.dart`.

Stand nach dem zweiten Handytest (Akku mit vier Vierteln, Überhitzung je Aktionsart): Neuling in der ersten Woche gegen
Veteran 1,9 %, nach vier Wochen 43,0 %; Spezialist gegen Allrounder 48,1 %; Veteran gegen „Auf Akku ¾“ 85,5 %, gegen
„Eingerostet“ 99,6 %. Weil zwischen den Attacken geheilt wird, enden nur noch etwa 2–26 % der Kämpfe durch K.O.; die
meisten entscheiden die übrigen Leben.

Stand nach dem dritten Handytest (Leben 5–8, Glück +10 % je Rekord, Serie ohne Akku-Überbrückung): Neuling nach vier
Wochen gegen Veteran 42,7 %, Spezialist gegen Allrounder 50,7 %, Veteran gegen „Auf Akku ¾“ 84,5 %; K.O. jetzt in 9–65 %
der Kämpfe (Schnitt der drei Prüfpaare etwa ein Drittel). Das Standardprogramm wählt die Attacken nach ihrem Schaden
(Tornado-Kick +1, Seilwinde −1), nicht nach der Stärke.

Stand nach dem vierten Handytest (Stärke 1–3, Zielsensor +10 %, Turbolüfter +20 %, Störsender passiv): Neuling nach vier
Wochen gegen Veteran 43,0 %, Spezialist gegen Allrounder 46,6 %, Veteran gegen „Auf Akku ¾“ 85,6 %. Weil der Schaden
höchstens 3 ist (gleichmäßig trainiert 2), enden wieder nur etwa 1–28 % der Kämpfe durch K.O.; Übungsgegner leiten Stärke
und Aussehen aus ihren Anteilen ab.

Werden Regeln oder Zahlen geändert, schlägt der Test an, sobald die Balance kippt.

## 5. Austausch zwischen Handys

### 5.1 Robotercode

| Feld | Inhalt |
|---|---|
| Kennung | „BF“ |
| Formatversion | 5 (seit dem vierten Handytest: Stärke 1–3, passiver Störsender, bis zu 4 passive Module; Codes `BF1-…` bis `BF4-…` werden mit „ältere Testversion“ abgelehnt). Der Schaden +1 steckt in der Regelversion 5, nicht im Code. |
| Regelversion | Version der Kampfregeln (§4.2) |
| Name | ≤ 20 Zeichen, UTF-8 (bis zum dritten Handytest 12) |
| Lackierung | Nummer (§6.5) |
| Regionen | 6 Stärken, 6 Anteile (%), 6 Grafikstufen |
| Werte | Leben, Präzision, Cardio-Minuten (0–60), Glück, Akku-Zustand und Viertel (0–4) |
| Module | passive Steckplätze |
| Programm | Aktionen (≤ 6) |
| Prüfsumme | CRC16 |

- Seit 2.1.0 **`BF7-…`** (Format 7, Regelversion 7): Stärken 0–3, genau 6 Aktionen, jede Region höchstens einmal,
  höchstens 3 Module; `BF1`–`BF6` gelten als „ältere Version“. Etwa 40 Byte, als base64url-Text (früher **`BF5-…`**, ca. 60 Zeichen). Der QR-Code enthält genau diesen Text.
- **Keine Trainingsdaten:** keine Übungen, Gewichte, Daten oder Zeiten – nur die fertigen Roboterwerte.
- **Prüfung beim Empfang:**
  - CRC und bekannte Formatversion; ist der Code neuer als die App: „Bitte App aktualisieren“.
  - Alle Werte im erlaubten Bereich (Stärke 1–3, Leben 1–10, Präzision 30–95 %, Glück 5–45 %, Cardio 0–60 min,
    höchstens 2 passive Module, 6 Aktionen nur
    mit Speichererweiterung, nur bekannte Kennungen), sonst „Ungültiger Robotercode“.
  - Ohne Server lässt sich ein Code von Hand bauen. Die Bereichsprüfung begrenzt das auf legale Werte; es ist ein Spiel
    unter Freunden.
- **Text-Code:** „Code kopieren“ bzw. teilen per `share_plus` (schon vorhanden) und „Code einfügen“. Ohne Berechtigung,
  funktioniert auch aus der Ferne (Messenger).

### 5.2 QR

- **Anzeigen:** reines Dart-Paket `qr`, gemalt per CustomPainter (keine Berechtigung). Neue Abhängigkeit wird in
  `docs/PROGRESS.md` begründet.
- **Scannen:** Google Code Scanner (`com.google.android.gms:play-services-code-scanner`) über einen MethodChannel in
  `MainActivity`.
  - Braucht **keine Kamera-Berechtigung**: Die Play-Dienste zeigen die Kamera selbst an und geben nur den gelesenen Text
    zurück.
  - Die Play-Dienste laden das Scanner-Modul beim ersten Mal selbst nach. Das ist kein Download der App, berührt aber die
    Regel „keine Laufzeit-Downloads“ → **Freigabe des Menschen vor Etappe 6**.
  - Das zusammengeführte Manifest wird im Build geprüft, damit keine Kamera-Berechtigung hereinrutscht.
- Ein QR-Scan ist einseitig: Der Kampf läuft auf dem scannenden Handy. Scannen beide gegenseitig, sehen beide denselben
  Kampf (gleicher Startwert, §4.2).

### 5.3 NFC (Kartenemulation + Lesemodus, selbst in Kotlin)

Android Beam gibt es nicht mehr (ab Android 10 abgeschaltet). Zwei Handys tauschen heute Daten per NFC, indem eines eine
Karte nachahmt (Host Card Emulation) und das andere sie liest.

- **Handy „bereit“:** `HostApduService` mit eigener AID im privaten Bereich (`F0…`), Kategorie „other“ (nicht
  „payment“). Er antwortet nur, solange der NFC-Bildschirm im Modus „bereit“ offen ist; sonst kommt „nicht gefunden“. Ein
  Kassenterminal bekommt also nie etwas.
- **Handy „liest“:** `NfcAdapter.enableReaderMode` (NFC-A, ohne NDEF-Prüfung) mit `IsoDep`.
  - Protokoll: SELECT AID → OK; eigener Robotercode in einem Befehl → als Antwort kommt der Code des anderen.
  - Ein Antippen tauscht beide Roboter in beide Richtungen; beide Handys starten denselben Kampf.
- **Berechtigung:** `android.permission.NFC` (normal, ohne Nachfrage beim Nutzer) plus `uses-feature`
  `android.hardware.nfc` und `android.hardware.nfc.hce` mit `required="false"`. Der Dienst ist mit
  `android.permission.BIND_NFC_SERVICE` geschützt (Pflicht für HCE-Dienste, keine Nutzer-Berechtigung).
- Prüfung `FEATURE_NFC_HOST_CARD_EMULATION` zur Laufzeit. Ohne NFC wird die Option ausgeblendet und auf QR verwiesen; bei
  ausgeschaltetem NFC gibt es einen Knopf zu den NFC-Einstellungen.
- **Bedienung:** Das eigene Handy ist beim Öffnen sofort „bereit“; „Ich scanne“ wechselt in den Lesemodus. Die endgültige
  Rollenverteilung klärt ein Spike an zwei Handys zu Beginn von Etappe 6.
- **Umgesetzt (E6):** Die Karte antwortet nur bei offener NFC-Seite und App im Vordergrund; `requireDeviceUnlock` ist
  an. Der Google-Code-Scanner bringt `ACCESS_NETWORK_STATE` mit, das Recht wird per `tools:node="remove"` entfernt.
  Freigabe des Menschen für NFC und den Code-Scanner am 05.12.2026.
- **Vor Etappe 6:**
  - CLAUDE.md Regel 6 erweitern (NFC, Code-Scanner) – nur mit ausdrücklicher Freigabe des Menschen.
  - Architekturtest der Berechtigungen (`test/architecture_test.dart`) anpassen.
  - Zum Testen wird **ein zweites Android-Handy** mit der DEV-App gebraucht.

### 5.3a Teilen als Bild (vor dem Release, achter und neunter Handytest)

- **Teilen** auf der QR-Code-Seite: Die App zeichnet eine kleine Roboter-Karte im Querformat
  (`lib/features/robot/robot_card.dart`, 340 × 204, als PNG dreifach): Name, Roboter, rechts daneben die Werte nur als
  Symbol mit Zahl (Leben, Präzision, Glück, Initiative, Akku, Serie), darunter Kampfprogramm und Module nur als
  Symbole – wie die Box des Gegners im Kampf –, ganz unten rechts „Code einfügen: Kämpfen → QR-Code“.
- Der Text der Nachricht ist **nur der Code**, damit er sich ganz normal kopieren lässt. Klappt das Bild nicht, wird
  nur der Code geteilt. Das Code-Feld findet den Code auch, wenn etwas Text mitkopiert wurde (`findRobotCode`).
- **Nicht umgesetzt (Entscheidung des Menschen):** Teilen an die App (eine Bild-Nachricht ist kein Text, Android bietet
  das Ziel nicht an) und ein Link über GitHub Pages (Umweg über den Browser, Vorschau für alle gleich).

### 5.3b Startbildschirm-Widgets (vor dem Release)

| Größe | Inhalt |
|---|---|
| klein 2×1 | großes Gesicht, Akku, Serie; darunter über die ganze Breite das nächste Training („Do, 18:30“) |
| mittel 2×2 | Name, großer Roboter, Leben, Akku, Serie, Präzision; schmal (unter 170 dp): Roboter in der Mitte, Werte in zwei Reihen darunter, sonst daneben; unten das nächste Training |
| groß 4×2 | großer Roboter; Name, alle Werte wie auf der Teilen-Karte, Kampfprogramm und Module als Symbole, darunter die Bilanz; unten das nächste Training mit Plan |

Ein wartender Herausforderer zeigt sich als Schwerter-Punkt oben rechts, im kleinen Widget am Ende der Termin-Zeile. Die Roboter werden in den
Widgets nicht auf ganze Gerätepixel gerundet, sondern füllen den Platz genau aus.

- Die App zeichnet die Bilder selbst (`HomeWidgetView`, offscreen über `renderToPng`), hell und dunkel, beim Start
  und beim Wechsel in den Hintergrund, nur wenn ein Widget auf dem Startbildschirm liegt. Sie zeichnet jede Art in der
  Größe, die der Launcher für das erste Widget dieser Art meldet, damit das Bild die Kacheln ausfüllt; das Layout passt
  sich an (wie viele Werte passen, Name wird nie abgeschnitten, sondern bei Bedarf kleiner). Kotlin (`RobotWidgets.kt`)
  speichert sie unter `files/widgets/` und zeigt sie an; `layout-night` wählt das dunkle Bild.
- Antippen öffnet den Roboter-Tab. Keine Berechtigung, keine Abhängigkeit, keine Arbeit im Hintergrund – die Widgets
  ändern sich also nur, wenn die App lief.

### 5.4 Einstieg „Kämpfen“

**Seit dem 14. Handytest wieder zwei Seiten:** „Kämpfen“ hat unter „Weitere Kämpfe“ die Einträge **QR-Code**, **NFC**
und Übungsgegner. Die QR-Seite zeigt oben groß den eigenen QR-Code (wie in 2.0.0), darunter den Code klein, eine Reihe
Scannen / Teilen / Kopieren und das Feld „Code eingeben“ mit „Kämpfen“; im Feld fügt bei leerem Feld ein Knopf ein,
mit Text leert ein runder Pfeil (`Icons.replay`) es auf einmal. Die NFC-Seite zeigt oben das NFC-Symbol (wer auch
immer scannt) und nach der ersten Berührung wie alle anderen die Gegnerkarte mit „Programm anpassen“. Die Bilanz bricht
nur nach „·“ um (Zahl und Wort mit geschütztem Leerzeichen). **Gegnerkarte** (`OpponentCard`, für QR, Code, NFC,
Übung und Herausforderer): Roboter links groß (40 % der Breite), rechts der Name, die Werte in zwei Reihen wie eine
Tabelle ohne Linien (Leben, Präzision, Glück / Initiative, Akku) und darunter die Upgrades; darunter das Programm. Das
eigene Programm darunter ist gleich breit eingerückt, „Programm anpassen“ und der Hauptknopf sind gleich hoch.

**2.1.0 bis zum 14. Handytest „Gegen Freunde“ auf einer Seite ohne Scrollen:** links der eigene QR-Code, rechts Scannen, NFC (eigene
Seite wie bisher), Teilen (Bild + Code) und Kopieren; darunter der Code klein, dann das Feld „Code eingeben“ mit
Einfügen bzw. Löschen und daneben „Kämpfen“. Keine Anleitungstexte. Jeder Code (Scan, NFC, Feld) öffnet zuerst die
**Vorschau des Gegners** (`OpponentPage`): Sprite, Werte, passive Module, Programm mit Schaden/Heilung, darunter das
eigene Programm, Knöpfe „Programm anpassen“ und „Kämpfen“. Der Kampf nimmt das eigene Programm, wie es beim Tippen auf
„Kämpfen“ ist. *Folge:* Passt bei NFC nur ein Handy sein Programm an, sehen die beiden Handys verschiedene Kämpfe (der
andere kennt den alten Code).

Bis 2.0.0:

Der große Knopf „Kämpfen“ im Roboter-Tab öffnet eine Auswahl:

- **Handys aneinander (NFC)**
- **QR-Code zeigen** / **QR-Code scannen**
- **Code teilen** / **Code einfügen**
- **Übungskampf** (Liste der 5 Gegner mit Status)

## 6. Grafik (Pixel-Art)

### 6.1 Technik

- Sprite **72 × 96 Pixel** (am 05.12.2026 auf Wunsch des Menschen die detaillierte statt der ersten Version mit 48 × 64),
  je Sprite-Pixel eine ganze Zahl Bildschirm-Pixel (etwa 7 bei 2,75-facher Dichte), scharfe Pixel per CustomPainter.
  Licht von oben links mit Glanzpunkt, Schatten unten rechts; Details wie Schrauben, Kabel, Kolben, Finger, Gitter,
  Warnstreifen und Leuchten. Im Notstrom sind alle Leuchten aus.
- Die Sprites liegen als **Pixelraster in Dart** (ein Buchstabe = eine Farbrolle) unter
  `lib/features/robot/sprites/`. Das macht sie testbar und erlaubt Farbtausch für Lackierungen, Rost und Notstrom.
  Umgesetzt (E3): Teile aus einfachen Formen mit automatischem 1-Pixel-Umriss und Schattierung, Details als kleine
  Text-Stempel; `composeRobot` liefert das fertige Raster.
- Farben aus der App-Palette (`lib/core/theme/palette.dart`: Eisen, Stahl, Plattenblau, …). Keine Verläufe, keine Schatten
  (SPEC §9); Pixel-Schattierung nur über Palettenfarben.
- **Kontaktbogen:** Das Werkzeug `tool/robot/render_sheet_test.dart` (wie der Icon-Generator außerhalb von `test/`)
  rendert alle Teile, Stufen und Beispielroboter als PNG. Claude prüft die Bilder selbst und zeigt sie dem Menschen.
- Ehrlicher Hinweis: Die Pixel-Art entsteht als Code – sauber und charmant, aber einfach. Teile lassen sich später durch
  eigene Zeichnungen im gleichen Rasterformat ersetzen.

### 6.2 Teile mit je 3 Stufen (dünn / stabil / massiv)

| Teil | Stufe 1 | Stufe 2 | Stufe 3 |
|---|---|---|---|
| **Beine** | dünne Stangen mit Kugelgelenken | Kolben am Oberschenkel | Hydraulikbeine, große Kniemotoren, breite Füße |
| **Arme** | dünne Stangen | Motorgehäuse am Unterarm | riesige Servo-Unterarme mit Nieten |
| **Schultern** | Kugelgelenke | Schulterkappen | gepanzerte Pads mit Lüftungsschlitzen |
| **Brust** | flache Platte | breite Platte | Panzer mit leuchtendem Reaktor |
| **Rumpf** | sichtbare Wirbelsäule mit Kabeln | segmentierter Bauch | Sixpack: oben zwei kleinere, darunter vier große leuchtende Batteriezellen, zeigen den Akku |
| **Rücken** | nichts | kleiner Rucksack, seitlich sichtbar | großer Generator mit zwei Auspuffrohren über den Schultern |

Der **Kopf** ist fest: Bildschirm-Gesicht mit Ausdrücken (fröhlich, neutral, müde, schlafend, beschädigt) und eine Antenne
mit Licht.

### 6.3 Zusammensetzen

- **Feste Anker:** Gelenke für Schultern, Hüfte und Hals liegen an festen Koordinaten. Stufen wachsen nur nach außen, damit
  alle 3⁶ = 729 Kombinationen ohne Lücken passen (per Test geprüft).
- Zeichenreihenfolge von hinten nach vorn: Rücken, Beine, Rumpf, Brust, Arme, Schultern, Kopf.
- Arme und Beine sind gespiegelt (ein Raster je Stufe).

### 6.4 Stufenregel „Akku + Drittel“ (bis zum zweiten Handytest „Serie + Drittel“)

1. Regionen nach Anteil (§2.1) sortieren: Platz 1–2 bekommt Stufe 3, Platz 3–4 Stufe 2, Platz 5–6 Stufe 1.
   - Gleiche Anteile bekommen die gleiche, höhere Stufe.
   - Eine Region mit 0 % hat immer Stufe 1.
2. **Obergrenze durch den Akku (§2.3):** bis ¼ höchstens Stufe 1, ½ höchstens Stufe 2, ab ¾ Stufe 3 (vorher nach
   Serienwochen: unter 2 → 1, 2–5 → 2, ab 6 → 3).

Folge: Ein neuer Roboter startet überall dünn und wächst mit dem Akku; läuft er leer, schrumpft er wieder.

### 6.5 Lackierungen

| Lackierung | freigeschaltet ab |
|---|---|
| Stahl | Start |
| Blau | 10 Trainings insgesamt |
| Rot | 25 Trainings |
| Gold | 50 Trainings |
| Carbon | 100 Trainings |

Nur Optik, kein Kampfvorteil. Gezählt werden alle abgeschlossenen Trainings der Historie. Gegner sehen die Lackierung über
den Robotercode.

### 6.6 Animationen in 2.0

- Leerlauf mit 2 Bildern: Antenne blinkt, 1 Pixel Wippen.
- Notstrom: Zzz-Blasen, Rost-Pixel, dunkle Augen.
- Kampf: Aufblitzen und Wackeln bei Treffer, Umfallen bei K.O.

## 6.7 Info-Blätter (2.1.0, zwölfter Handytest)

Alle Blätter gleich aufgebaut (`showValueSheet`): ein Satz, was der Wert ist; der Wert groß; darunter die Herleitung
Zeile für Zeile („5 Grundwert“, „+1  1 Training (7 Tage)“, „−1  Akku“ mit Symbol); nach einem Strich die Regeln,
jede in einer eigenen Zeile mit Symbol. Akku: Tabelle aller Ladungen (4/4 … 0/4 eingerostet) mit höchster Stufe und
Abzügen, die aktuelle markiert, dazu „+¼ je Woche mit Training“, „−¼ je Woche ohne“. Körperbereich: Anteil, Platz und
Stufe, Akku-Grenze, „Stufe + 1 = Schaden“, Kampfmodul, Rangregel, Zeitraum. Kein „→“ in Texten (fehlt in Barlow).

## 7. Aufbau des Roboter-Tabs

Seit dem ersten Handytest (Wunsch des Menschen) **ein Bildschirm ohne Scrollen** (nur bei sehr großer Schrift scrollt er):

1. **Kopfzeile:** Name des Roboters, Schraubenschlüssel („Roboter anpassen“: Name und Lackierung) und das Zahnrad.
2. **Werte oben:** links die Lebensleiste (ein Kästchen je Leben, Platz bis zum Maximum 13 bzw. 15 mit Zusatzakku, dahinter
   „11/13“) und darunter der liegende Akku mit Kurztext („Voll“); rechts Präzision (Fadenkreuz), Glück (Kleeblatt) und
   Initiative (Blitz). Antippen öffnet die Erklärung, immer gleich aufgebaut: ein Satz, was der Wert ist; der Wert fett mit
   „(Basis 75 % + 1 % für 1 Woche Serie)“; darunter die Regel („+1 % je Woche deiner Trainingsserie (max. 90 %)“).
3. **Bühne:** Roboter in der Mitte (füllt den freien Platz, ganze Gerätepixel je Spritepixel), links und rechts die
   Beschriftungen mit Linien wie beim Vault Boy. Antippen einer Region: Attacke mit Schaden bzw. Heilung fett, darunter die
   Wirkungen mit Symbol („−15 % Trefferchance“), dann wie der Wert entsteht (Grundwert aus dem Anteil, Bonus der Attacke,
   Schwellen), Aussehen-Stufe, Zeitraum und der Hinweis auf Übungen ohne Kategorie.
4. **Kampfprogramm** als kleine Kacheln nebeneinander (Symbol, Wert mit Schaden- bzw. Heilungssymbol). Antippen öffnet die
   eigene Seite „Kampfprogramm“ (sortieren per Ziehen, Aktion wählen, „Standard“).
5. **Zwei Modul-Steckplätze** in einer Reihe: leer mit „+ Modul einsetzen“, belegt mit Symbol und Name. Antippen wählt eines
   der freigeschalteten passiven Module oder leert den Platz; ohne freigeschaltete Module führt es zu den Upgrades.
6. **Zwei Knöpfe:** „Kämpfen“ (Auswahl: NFC, QR-Code, Übungsgegner, Kampf-Tagebuch) und „Upgrades“ mit der Zahl freier
   Skillpunkte. „Upgrades“ ist die Liste aller Module mit Kosten und „Freigeschaltet“; eingesetzt wird über die Steckplätze.

### 7.2 Kampf-Tagebuch

Eigene Seite: Liste der Kämpfe (Datum, Gegner, Art, Sieg/Niederlage/Unentschieden). Antippen spielt den Kampf erneut ab
(aus den gespeicherten Codes und dem Startwert). Oben: „3 von 5 Übungsgegnern besiegt“ und die Bilanz.

## 8. Daten

Schema 12, eine additive Migration in Etappe 4 (Regel 4: `schemaVersion` + 1, Schema-Dump, Migrationstest).

**`robot`** (genau eine Zeile)

| Spalte | Inhalt |
|---|---|
| `name` | Name des Roboters (höchstens 12 Zeichen; längere Namen gekürzt) |
| `long_name` | seit Schema 13: der ganze Name, wenn er länger als 12 Zeichen ist (bis 20). Die Prüfung „12“ auf `name` lässt sich in SQLite nur durch Neuanlegen der Tabelle ändern, das verbietet Regel 4 |
| `created_at` | gebaut am (UTC), Startdatum der Skillpunkte |
| `paint` | Code der Lackierung |
| `program` | Aktionen als Codes, ≤ 6 |
| `passive_slots` | gesteckte passive Module |
| `unlocked_modules` | freigeschaltete Module |

**`robot_battles`**

| Spalte | Inhalt |
|---|---|
| `fought_at` | Zeitpunkt (UTC) |
| `kind` | Übung / NFC / QR / Code |
| `opponent_name` | Name des Gegners |
| `opponent_code`, `own_code` | beide Robotercodes zum Zeitpunkt des Kampfs |
| `seed` | Startwert |
| `result` | Sieg / Niederlage / Unentschieden |
| `rules_version` | Version der Kampfregeln |

- Alles andere (Anteile, Stärken, Werte, Akku, verdiente Punkte, Stufen, Lackierungs-Freischaltung) wird aus der Historie
  berechnet und nicht gespeichert.
- Die Standardzeile `robot` wird bei der Migration bzw. beim Anlegen der Datenbank erzeugt.
- **Backup-Format 12** mit beiden Tabellen (`lib/domain/serialization/backup.dart`, `lib/domain/models/dataset.dart`,
  `maintenance_repository.dart`). Alte Backups ergeben beim Einspielen den Standard-Roboter. Die CSV-Ausgabe bleibt
  unverändert.

## 9. Neuer Name „body.fit()“ und Icon

### 9.1 Name

- **Klammern sind erlaubt.** In Android-String-Ressourcen haben `(`, `)` und `.` keine Sonderbedeutung; maskiert werden
  müssten nur `@` bzw. `?` am Anfang sowie `'` `"` `\` `<` `&`. Auch MaterialApp-Titel und „Zuletzt verwendet“ zeigen den
  Namen unverändert.
- 10 Zeichen passen unter das Icon.
- DEV-App: zuerst **„body.fit(dev)“**, nach dem ersten Handytest auf Wunsch des Menschen **„body.dev()“**.
- **Wird geändert:**
  - die vier `resValue("string", "app_name", …)` in `android/app/build.gradle.kts` – nur die Texte; Signatur,
    `applicationId` und Suffix bleiben unberührt (Regel 1)
  - `S.appName` und alle sichtbaren „GymLog“-Texte in `lib/core/l10n/strings_de.dart` (ca. 25 Stellen: Update, Backup,
    Feedback, „Version, Updates und Feedback“)
  - `docs/SPEC.md`
- **Bleibt bewusst:**
  - `de.gymlog.app` und `.dev` (Regel 1), der Dart-Paketname `gymlog`, die Datenbankdatei `gymlog`
  - das Backup-Kennzeichen `gymlog-backup` (alte Backups müssen weiter funktionieren)
  - die APK-Namen `gymlog-<version>.apk` (an die Kotlin-Prüfung und die Release-Skripte gekoppelt), der User-Agent der
    Update-Abfrage, die MethodChannel-Namen
  - der Ordner `Download/GymLog`, weil dort die alten Backups und APKs liegen. Umbenennen ist später mit Rückfallsuche im
    alten Ordner möglich.
- **Macht der Mensch selbst:**
  - README (gehört dem Menschen)
  - Release-Titel in `scripts/release.sh` und `scripts/release-dev.sh` (Claude schlägt die Änderung vor; ausführen darf
    Claude die Skripte ohnehin nicht)
  - den Titel des Google-Formulars „GymLog Feedback“
- **Weitere Namensideen** aus dem Brainstorming: gains++, RepBot, Spotbot, body.train(), muscles.train(), sudo lift,
  lift.exe, MuckiBot, Botbell, IronByte, rep.run().

### 9.2 Icon

- Motiv (Entscheidung des Menschen vor E7): **der Roboter stemmt eine schwere Langhantel** über dem Kopf, Arme und
  Schultern in Stufe 2, Oberkörper bis zum Bauch (`composeLifter` in `robot_sprite.dart`), gezeichnet vom vorhandenen
  Generator `tool/icons/generate_launcher_icons_test.dart`.
- Icon-Zuschnitt: Hantel bis Bauch, über der Hüfte abgeschnitten; das Gesicht genau in der Kreismitte, darum so groß
  wie möglich mit kleinem Abstand zum Rand, ohne Umrandung (DEV etwas kleiner, „DEV“ darunter).
- Tab-Symbol: das echte Pixel-Gesicht des Roboters (Kopf mit Antenne und Ohren), ausgewählt farbig, sonst grau.
- Release: Roboter auf Plattenblau. DEV: Roboter auf Gelb mit „DEV“.
- Dazu: Monochrom-Icon (Android 13, themenbasierte Icons), Benachrichtigungssymbol (weiße Silhouette des Kopfes) und das
  Tab-Symbol.
- **Später, nicht in 2.0:** ein Icon, das sich mit Serie bzw. Akku ändert (Activity-Alias). Launcher entfernen dabei
  Verknüpfungen auf dem Startbildschirm, und die App kann neu starten.

## 10. Dateien

- **Domain** `lib/domain/robot/` (ohne Flutter-Imports, Architekturtest):
  - `regions.dart` (Zuordnung, Fenster, Anteile, Stärken), `stats.dart` (Zusatzwerte, Akku), `stages.dart`,
    `skill_points.dart`
  - `actions.dart` (Attacken, Module, Kosten, Überhitzung), `battle.dart`, `prng.dart`, `robot_code.dart`,
    `practice_bots.dart`, `speech.dart`
  - Wiederverwendet: `currentStreak`, `exerciseRecordSessions`, `setsPerCategory`, `workingSets`, `StatsData`,
    `mondayOf`, das Muster von `motivationLines`.
- **Daten:**
  - `lib/data/db/tables.dart` + Migration 11 → 12, `lib/data/repositories/robot_repository.dart`, Provider in
    `lib/data/providers.dart`
  - Backup: `lib/domain/serialization/backup.dart`, `lib/domain/models/dataset.dart`,
    `lib/data/repositories/maintenance_repository.dart`
  - Austausch: `lib/data/robot/nfc_exchange.dart`, `lib/data/robot/code_scanner.dart` (MethodChannels
    `de.gymlog.app/nfc` und `de.gymlog.app/scanner`)
- **UI** `lib/features/robot/`:
  - `robot_page.dart`, `robot_stage.dart`, `sprite_painter.dart`, `sprites/`
  - `program_editor.dart`, `modules_section.dart`, `battle_page.dart`, `exchange_page.dart`, `battle_log_page.dart`
- **Android:** `RobotHceService.kt`, `res/xml/apduservice.xml`, Lesemodus und Code-Scanner in `MainActivity`,
  Manifest-Einträge (erst nach Freigabe).
- **Texte:** `S.robot…` in `lib/core/l10n/strings_de.dart`.

## 11. Etappen

Jede Etappe wie ein Meilenstein: Plan in `docs/PROGRESS.md`, Tests, `./scripts/check.sh` grün, Debug-Build, DEV-APK,
Commit, Stopp mit Testliste fürs Handy. Die echte App bekommt 2.0.0 erst nach Etappe 7.

| # | Inhalt |
|---|---|
| E1 | **Navigation:** Verlauf als 4. Reiter in die Statistik, Detailseite nach `/stats/session/:id`, Tab „Roboter“ als Platzhalter mit Symbol. pubspec `2.0.0+31`, CHANGELOG-Abschnitt `## [2.0.0] – unveröffentlicht` beginnt. |
| E2 | **Spielwerte** (Domain): Regionen, Anteile, Stärken, Zusatzwerte, Akku, Skillpunkte, Katalog, Stufen. Der Tab zeigt die Werte vorläufig als Liste. |
| E3 | **Pixel-Roboter:** Sprites, Maler, Bühne mit Linien und Beschriftungen, Akku/Rost/Zzz, Sprechblasen, Lackierungs-Paletten, Kontaktbogen. |
| E4 | **Kampfprogramm und Module:** Schema 12 (beide Tabellen in einer Migration), Backup-Format 12, Editor, Module freischalten und stecken, Name, Lackierung wählen. |
| E5 | **Kampf:** Regeln, Zufallsgenerator, Übungsgegner, Kampfbildschirm, Tagebuch, Balancing-Simulator. |
| E6 | **Austausch:** Text-Code, QR (anzeigen/scannen), NFC. Zuerst ein Spike an zwei Handys. **Vorher Freigabe des Menschen für Regel 6.** |
| E7 | **Name und Icon:** body.fit(), Icons, Texte, SPEC, Release-Vorbereitung (CHANGELOG fertig, ROADMAP FINISHED). |

## 12. Tests

- **Domain:**
  - Kategorien-Zuordnung (Ganzkörper, Cardio, Sonstige, ohne Kategorie), gleitendes Fenster mit Einfrieren, Stärke-Schwellen
  - Stufen (Ränge, Gleichstand, 0 %, Serien-Deckel), Akku inklusive Notstrom und Erholung nach 2 Trainings, Samstagsregel
  - Präzision, Initiative (Cardio-Minuten), Ausdauer, Glück
  - Skillpunkte: 3-Trainings-Regel, Aufwärmsätze, Startdatum, Startpunkte, ausgegeben > verdient
  - Überhitzung, Standardprogramm
  - Kampfregeln je Effekt, K.O., Unentschieden, 6. Slot, leerer Slot
  - Zufallsgenerator mit festen Referenzwerten, Startwert unabhängig von der Reihenfolge der Codes
  - Robotercode: Hin und zurück, CRC-Fehler, Bereichsprüfung, neuere Version
  - Übungsgegner haben gültige Codes
- **Simulator:** Gewinnquoten-Bänder (§4.5).
- **Daten:** Migration 11 → 12, Backup mit Roboter hin und zurück, Backup-Format 11 → Standard-Roboter.
- **Widgets:**
  - Navigation (Tab „Roboter“), Verlauf als Reiter der Statistik, Detailseite aus der Statistik
  - Roboter-Tab: Beschriftungen, Slots bearbeiten, Module freischalten und stecken, Auswahl „Kämpfen“
  - Kampf abspielen (Antippen, Automatisch, Überspringen), Tagebuch, erneut abspielen
  - Schriftgröße 150 %
- **Sprites:** Raster haben die richtige Größe, Arme und Beine sind symmetrisch, alle 729 Kombinationen rendern ohne Fehler.
- **Am Handy:** Optik und Animationen, NFC und QR mit zwei Handys, Icon und Name im Launcher.

## 13. Ideen für später (nicht in 2.0)

- Vorschau „Was bringt mein nächstes Training?“, z. B. „Beine 32 % → 40 %, Stärke 3 → 4“.
- Wochenboss: ein Übungsgegner, der jede Woche anders ist.
- Rivalenliste mit Bilanz je Gegner.
- Rückansicht des eigenen Roboters, Angriffsanimationen, Vibration bei Treffern.
- Icon, das sich mit Serie bzw. Akku ändert.
- Kleine Reaktion des Roboters in der Trainingszusammenfassung („+1 Skillpunkt“). In 2.0 bewusst nicht, weil der Rest der
  App unverändert bleiben soll.
- Module verbessern (Stufe 2), mehr Attacken je Region, Abzeichen.
- QR-Code aus einem Bild oder Screenshot lesen.
- Benachrichtigung „Akku fast leer“ im Roboter-Ton (heute gibt es schon „Deine Serie ist in Gefahr“).

### 13.1 Kategorie „Cardio“ (umgesetzt in 2.0.0 nach dem dritten Handytest)

- Neue Kategorie `cardio` („Cardio“) überall: Übungsformular, Filter der Übungsliste, Auswahl im Training, Statistik
  „Sätze je Kategorie“, Bibliothek (Laufband, Crosstrainer, Fahrradergometer, Rudergerät, Stepper, Seilspringen),
  FitNotes-Import (erkennt Treadmill, Rowing Machine, Bike, Laufband …), Demo-Daten (Laufband zum Aufwärmen), Backup-Format
  14, SPEC.
- **Datenbank (Schema 14):** Die Spalte `category` hat eine CHECK-Liste ohne `cardio`; ändern ließe sie sich nur durch
  Neuanlegen der Übungstabelle, das verbietet Regel 4. Deshalb liegt die Kategorie jetzt in der neuen Spalte
  `category_v2` (alle Werte kopiert), die alte Spalte bleibt ungenutzt stehen. Die sechs Bibliotheksgeräte werden dabei
  Cardio, wenn sie noch „Sonstige“ waren; eigene Übungen behalten ihre Kategorie.
- **Roboter:** Nur noch „Cardio“ zählt für die Initiative (Entscheidung des Menschen), „Sonstige“ nicht mehr.
