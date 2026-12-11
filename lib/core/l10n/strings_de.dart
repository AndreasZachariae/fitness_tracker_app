import '../../domain/body_weight.dart';
import '../../domain/feedback.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/robot_state.dart';
import '../../domain/records.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/paint_jobs.dart';
import '../../domain/robot/robot_code.dart';
import '../../domain/robot/stat_symbol.dart';
import '../../domain/robot/stats.dart';
import '../../domain/statistics.dart';
import '../robot_exchange.dart' show ScanProblem;

/// All user-facing German texts of the app.
///
/// UI code never contains string literals for visible texts; it references
/// these constants instead.
abstract final class S {
  /// 2.0.0: the app is called body.fit() (technical names stay gymlog, so
  /// no data, backup or file is lost).
  static const appName = 'body.fit()';
  static const appNameDev = 'body.dev()';

  // Tabs
  static const tabTraining = 'Training';
  static const tabRobot = 'Roboter';
  static const tabStats = 'Statistik';
  static const tabBody = 'Körper';

  // Robot tab (2.0.0, docs/ROBOTER.md)
  static const robotZzz = 'Zzz';
  static String robotRegionLabel(String region, int percent) =>
      '$region $percent %';
  static String robotRegionSheetTitle(String region, String attack) =>
      '$region · $attack';

  static String robotStrength(int n) => 'Stärke $n';
  static String robotStrengthCap(int n) => 'der Akku erlaubt höchstens $n';
  static String robotBatteryState(Battery b) => switch (b) {
    Battery.fresh => 'Neu – lädt mit dem ersten Training',
    Battery.charged => 'Lädt – diese Woche trainiert',
    Battery.waiting => 'Diese Woche noch kein Training',
    Battery.atRisk => 'In Gefahr – ohne Training bis Sonntag geht ein Viertel',
    Battery.draining => 'Läuft auf Akku – eine Woche ohne Training',
    Battery.rusted => 'Leer – dein Roboter ist eingerostet',
  };
  static const robotSkillPointsInfo =
      '1 Punkt je Übungs-Rekord, wenn die Übung schon mindestens dreimal '
      'trainiert wurde.';
  static const robotSkillPoints = 'Skillpunkte';
  static String robotSkillEarned(int start, int n, String builtOn) =>
      '$start zum Start + $n durch ${n == 1 ? 'Rekord' : 'Rekorde'} '
      '(seit $builtOn)';
  static String robotUncategorized(int n) => n == 1
      ? '1 trainierte Übung hat keine Kategorie und zählt für den Roboter '
            'nicht.'
      : '$n trainierte Übungen haben keine Kategorie und zählen für den '
            'Roboter nicht.';
  static const robotToExercises = 'Übungen öffnen';

  // Robot: name, program, modules, paint (2.0.0, stage 4)
  static const robotNameInvalid = 'Bitte 1 bis 12 Zeichen eingeben.';
  static const robotProgram = 'Kampfprogramm';
  static const robotProgramInfo =
      'Jeder Körperbereich kommt genau einmal dran, du wählst die '
      'Reihenfolge. Das Programm läuft immer wieder, bis ein Roboter K.O. '
      'ist. In jede Attacke passt ein Kampfmodul, jedes gibt es nur einmal.';
  static const robotProgramDefault =
      'Standard: deine stärksten Attacken zuerst. Antippen zum Ändern, '
      'ziehen zum Umsortieren.';
  static const robotProgramReset = 'Standard';
  static const robotWait = 'Abwarten';
  static String robotPickSwap(int place) => 'Tauscht mit Platz $place';
  static String robotChooseAction(int n) => 'Aktion $n wählen';
  static String robotHealing(int n) => 'Heilung $n';
  static String robotDamage(int n) => 'Schaden $n';
  static const robotAlwaysHits = 'gelingt immer';
  static String robotPointsFree(int n) =>
      n == 1 ? '1 Skillpunkt frei' : '$n Skillpunkte frei';
  // Fourteenth phone test: passive modules are "Upgrades", the shop has
  // two tabs.
  static const upgradesTab = 'Upgrades';
  static const upgradesExplain =
      'Wirken immer, solange sie in einem Steckplatz am Roboter stecken.';
  static const upgradesCombat = 'Kampfmodule';
  static const upgradesCombatExplain =
      'Stecken in einer Attacke des Kampfprogramms, jedes nur einmal.';
  static const upgradesStandard = 'Standard';
  static const robotModSlotEmpty = 'Modul';
  static String robotChooseMod(String attack) => 'Kampfmodul für $attack';
  static String robotModUsedAt(int place) => 'Platz $place';
  static const robotModHere = 'Hier';
  static const robotModFree = 'Frei';
  static const robotModRemove = 'Modul herausnehmen';
  static const robotModMore = 'Weitere im Shop unter „Kampfmodule“.';
  static const robotUpgradeMore = 'Weitere im Shop unter „Upgrades“.';
  static String robotModuleBought(String name, int n, int max) =>
      '$name ($n/$max)';
  static String robotUnlock(int cost) => 'Freischalten · $cost';
  static String robotUnlockTitle(String module) => '$module freischalten?';
  static String robotUnlockBody(int cost) => cost == 1
      ? 'Das kostet 1 Skillpunkt und bleibt dauerhaft freigeschaltet.'
      : 'Das kostet $cost Skillpunkte und bleibt dauerhaft freigeschaltet.';
  static const robotUnlockConfirm = 'Freischalten';
  static const robotPaint = 'Lackierung';
  static String robotPaintFrom(int trainings) => 'ab $trainings Trainings';

  // Battles (2.0.0, stage 5)
  static const robotFight = 'Kämpfen';
  static const robotBattleLog = 'Kampflog';
  // One word each (fifteenth phone test: two lines looked odd).
  static const logReplay = 'Replay';
  static const logRematch = 'Üben';
  static const logFilterEmpty = 'Keine Kämpfe für diese Filter.';
  static const robotPractice = 'Übungsgegner';
  static String robotPracticeLocked(String previous) =>
      'Besiege zuerst $previous.';
  static const robotDefeated = 'besiegt';
  static String robotPracticeProfile(int i) => const [
    'Alt und rostig – zum Aufwärmen.',
    'Starke Arme, die Raketenfaust zuerst.',
    'Bein-Spezialist mit Tornado-Kicks.',
    'Gepanzert, repariert sich selbst.',
    'Der Veteran: trifft fast immer.',
  ][i];
  static String robotChallenge(String opponent) =>
      '$opponent fordert dich heraus!';
  static String robotStarts(String name) => '$name fängt an.';
  static String robotUses(String name, String action) =>
      '$name setzt $action ein.';
  static String robotUsesWith(String robot, String action, String mod) =>
      '$robot setzt $action ein ($mod).';
  static String robotWaits(String name) => '$name wartet ab.';
  static const robotMissed = 'Daneben!';
  static const robotBlocked = 'Vom Energieschild geblockt!';
  static String robotKnockout(String target) => '$target ist K.O.!';
  static const robotWin = 'Sieg!';
  static const robotLoss = 'Niederlage';
  static const robotDraw = 'Unentschieden';
  static String robotRemaining(String name, int hp, int max) =>
      '$name hat noch $hp/$max';
  static const robotAuto = 'Automatisch';
  static const robotSkip = 'Überspringen';
  static const robotTapToContinue = 'Antippen für weiter';
  static const robotAgain = 'Nochmal';
  static const robotDone = 'Fertig';
  static const robotReplay = 'Wiederholung';
  static const robotLogEmpty =
      'Noch keine Kämpfe. Nach deinem nächsten Training wartet ein '
      'Herausforderer – oder fordere einen Übungsgegner oder ein '
      'Freundeshandy heraus.';
  static String robotPracticeProgress(int defeated, int total) =>
      '$defeated von $total Übungsgegnern besiegt';

  /// Number and word stay together, a line breaks only after "·"
  /// (fourteenth phone test: "0" alone at the end of a line).
  static String robotRecord(int wins, int losses, int draws) =>
      '$wins\u00A0${wins == 1 ? 'Sieg' : 'Siege'}\u00A0· '
      '$losses\u00A0${losses == 1 ? 'Niederlage' : 'Niederlagen'}\u00A0· '
      '$draws\u00A0Unentschieden';
  static String robotBattleKind(BattleKind k) => switch (k) {
    BattleKind.practice => 'Übung',
    // Friends by NFC, QR code or typed code are one kind for the user
    // (fifteenth phone test).
    BattleKind.nfc || BattleKind.qr || BattleKind.textCode => 'Freunde',
    BattleKind.challenge => 'Herausforderung',
  };
  static String robotOutcome(BattleOutcome o) => switch (o) {
    BattleOutcome.win => robotWin,
    BattleOutcome.loss => robotLoss,
    BattleOutcome.draw => robotDraw,
  };
  static const robotCannotReplay =
      'Dieser Kampf lässt sich mit dieser Version nicht abspielen.';
  static const robotOtherRules =
      'Unterschiedliche App-Versionen – das Ergebnis kann auf dem anderen '
      'Handy abweichen.';

  // Battles with another phone (2.0.0, stage 6)
  // Fourteenth phone test: QR code and NFC are two pages again.
  static const robotQr = 'QR-Code';
  static const robotQrHint = 'Zeigen, scannen oder Code eingeben';
  static const robotNfcEntry = 'NFC';
  static const robotNfcHint = 'Handys Rücken an Rücken halten';
  static const robotMoreBattles = 'Weitere Kämpfe';
  static const robotShowCode = 'QR-Code zeigen';
  static String robotCodeError(RobotCodeError e) => switch (e) {
    RobotCodeError.format => 'Das ist kein Robotercode.',
    RobotCodeError.checksum =>
      'Der Code ist unvollständig oder beschädigt. Bitte neu kopieren.',
    RobotCodeError.newer =>
      'Dieser Roboter kommt aus einer neueren App-Version. Bitte '
          'aktualisiere die App.',
    RobotCodeError.older =>
      'Dieser Code stammt aus einer älteren App-Version. Bitte auf dem '
          'anderen Handy die App aktualisieren.',
    RobotCodeError.invalid => 'Ungültiger Robotercode.',
  };
  static const robotNfcTitle = 'Roboter per NFC';
  static const robotNfcReady =
      'Bereit. Halte dein Handy Rücken an Rücken an das andere. Dort tippt '
      'jemand auf „Ich scanne“.';
  static const robotNfcScanning =
      'Suche … Halte dein Handy Rücken an Rücken an das andere, das bereit '
      'ist.';
  static const robotNfcScan = 'Ich scanne';
  static const robotNfcBackToReady = 'Wieder bereit sein';
  static const robotNfcOff =
      'NFC ist ausgeschaltet. Schalte es in den Einstellungen ein und komm '
      'zurück.';
  static const robotNfcTurnOn = 'NFC einschalten';
  static const robotNfcUnsupported =
      'Dieses Handy kann Roboter nicht per NFC austauschen. Nutze den '
      'QR-Code.';
  static const robotCopy = 'Kopieren';
  static const robotScanShort = 'Scannen';

  /// The QR scanner of the Google Play services did not open (2.2.1).
  static String robotScanProblem(
    ScanProblem problem,
    int? code,
  ) => switch (problem) {
    ScanProblem.loading =>
      'Google lädt den Scanner gerade (Internet nötig). Tippe gleich '
          'noch einmal auf „Scannen“.',
    ScanProblem.camera =>
      'Die Google Play-Dienste dürfen die Kamera nicht nutzen. Erlaube '
          'es unter Einstellungen > Apps > Google Play-Dienste > '
          'Berechtigungen > Kamera.',
    ScanProblem.playServicesOld =>
      'Die Google Play-Dienste sind zu alt für den Scanner. Bitte im '
          'Play Store aktualisieren.',
    ScanProblem.unavailable =>
      'Der Scanner geht gerade nicht${code == null ? '' : ' (Fehler $code)'}. '
          'Kopiere den Code stattdessen und füge ihn ein.',
  };
  static const robotClearCode = 'Code löschen';
  static const robotOpponent = 'Gegner';
  static const robotYourProgram = 'Dein Kampfprogramm';
  static const robotAdjustProgram = 'Programm anpassen';
  static const robotYou = 'Du';
  static const duelYouStart = 'Du fängst an!';
  static String duelOtherStarts(String name) => '$name fängt an.';
  static const robotCopied = 'Code kopiert.';
  static const robotShare = 'Teilen';

  // Sharing the robot as a picture and receiving shared codes (2.0.0).
  static const robotCardChallenge = 'fordert dich heraus';
  static const robotCardPaste = 'Code einfügen: Kämpfen';
  static const robotCardPasteWhere = 'QR-Code';
  static const robotShareFailed = 'Teilen hat nicht geklappt.';

  // Home screen widgets (2.0.0).
  static const widgetNextTraining = 'Nächstes Training';
  static const widgetNoTraining = 'Kein Training geplant';
  static const widgetNoTrainingShort = 'Keins geplant';
  static String widgetSkillPoints(int n) =>
      n == 1 ? '1 Skillpunkt frei' : '$n Skillpunkte frei';
  static String widgetRecord(int wins, int losses, int draws) =>
      '$wins S · $losses N · $draws U';

  static String robotPaintName(PaintJob p) => switch (p) {
    PaintJob.steel => 'Stahl',
    PaintJob.blue => 'Blau',
    PaintJob.red => 'Rot',
    PaintJob.gold => 'Gold',
    PaintJob.carbon => 'Carbon',
  };

  static String robotModule(RobotModule m) => switch (m) {
    RobotModule.armorPlates => 'Panzerplatten',
    RobotModule.extraBattery => 'Zusatzakku',
    RobotModule.targetSensor => 'Zielsensor',
    RobotModule.turboFan => 'Turbolüfter',
    RobotModule.emergencyReserve => 'Notreserve',
    RobotModule.jammer => 'Störsender',
    RobotModule.repairDrone => 'Reparaturdrohne',
    RobotModule.moduleRack => 'Speichererweiterung',
    RobotModule.energyShield ||
    RobotModule.overcharge ||
    RobotModule.targetLock ||
    RobotModule.corrosion ||
    RobotModule.sparks => attackMod(AttackMod.of(m)),
  };

  /// Combat modules (twelfth phone test).
  static String attackMod(AttackMod m) => switch (m) {
    AttackMod.risk => 'Risiko',
    AttackMod.pierce => 'Durchschlag',
    AttackMod.precise => 'Präzise',
    AttackMod.recuperation => 'Rekuperation',
    AttackMod.energyShield => 'Energieschild',
    AttackMod.overcharge => 'Überladung',
    AttackMod.targetLock => 'Zielerfassung',
    AttackMod.corrosion => 'Korrosion',
    AttackMod.sparks => 'Funkenflug',
  };

  /// What a combat module does, short, one line per effect.
  static List<EffectLine> attackModEffects(AttackMod m) => switch (m) {
    AttackMod.risk => const [
      (symbol: StatSymbol.damage, text: '+1'),
      (symbol: StatSymbol.precision, text: '−20 %'),
    ],
    AttackMod.pierce => const [
      (symbol: null, text: 'Einmalig durch Panzerung und Schild'),
    ],
    AttackMod.precise => const [
      (symbol: StatSymbol.precision, text: '+20 %'),
      (symbol: StatSymbol.damage, text: '−1'),
    ],
    AttackMod.recuperation => const [
      (symbol: StatSymbol.heal, text: 'Halber Schaden als Heilung'),
      (symbol: StatSymbol.precision, text: 'gelingt immer'),
    ],
    AttackMod.energyShield => const [
      (symbol: null, text: 'Schild: blockt nächsten Treffer'),
    ],
    AttackMod.overcharge => const [
      (symbol: StatSymbol.damage, text: '×2'),
      (symbol: StatSymbol.hitPoints, text: '−2 Leben'),
      (symbol: StatSymbol.precision, text: '−10 %'),
    ],
    AttackMod.targetLock => const [
      (symbol: StatSymbol.precision, text: 'trifft immer'),
    ],
    AttackMod.corrosion => const [
      (symbol: null, text: 'Treffer: Gegner-Panzerung −1 bis Kampfende'),
    ],
    AttackMod.sparks => const [
      (symbol: StatSymbol.damage, text: 'Daneben: trotzdem 1'),
    ],
  };

  // Battle values with symbols (2.0.0, after the phone tests)
  // Info sheets, short and with symbols (2.1.0, twelfth phone test).
  static const infoHitPoints = 'So viel steckt dein Roboter ein.';
  static const infoPrecision = 'Trefferchance deiner Attacken.';
  static const infoLuck = 'Chance auf doppelten Schaden.';
  static const infoInitiative = 'Je höher, desto eher fängst du im Kampf an.';
  static const infoStreak = 'Wochen in Folge mit Training.';
  static const infoBattery =
      'Begrenzt Stärke, Leben und Präzision. Leer rostet er ein.';
  static const infoDamage = 'Schaden bei einem Treffer.';
  static String infoBase(String value) => '$value Grundwert';
  static String infoPart(String value, String what) => '$value  $what';
  static String infoTrainings(int n) =>
      n == 1 ? '1 Training (7 Tage)' : '$n Trainings (7 Tage)';
  static String infoRecords(int n) =>
      n == 1 ? '1 Rekord (7 Tage)' : '$n Rekorde (7 Tage)';
  static String infoCardio(int minutes) => '$minutes min Cardio (7 Tage)';
  static String infoStreakWeeks(int n) =>
      n == 1 ? '1 Woche Serie' : '$n Wochen Serie';
  static const infoBatteryPenalty = 'Akku';
  static const infoHitPointsRule = '+1 je Training der letzten 7 Tage, max. +3';
  static const infoPrecisionRule = '+1 % je Woche Serie, max. 90 %';
  static const infoLuckRule = '+10 % je Rekord der letzten 7 Tage, max. 45 %';
  static const infoLuckRecord =
      'Ein Rekord zählt, wenn die Übung schon 3× trainiert wurde.';
  static const infoInitiativeRule = '+1 % je 3 min Cardio, max. +20 %';
  static const infoInitiativeBattle =
      'Startchance: deine Initiative geteilt durch die Summe beider';
  static const infoStreakRule = 'Eine Woche ohne Training beendet die Serie.';
  static const infoBatteryCharge = '+¼ je Woche mit Training';
  static const infoBatteryDrain = '−¼ je Woche ohne Training';
  static const infoBatteryTable = 'Je Ladung:';
  static const infoBatteryHitPoints = '−1 je fehlendem Akku-Viertel ab ½';
  static const infoBatteryPrecision = '−10 % je fehlendem Akku-Viertel ab ½';
  static String infoBatteryLevel(int level) => '$level/4';
  static String infoStageMax(int stage) => 'Stufe max. $stage';
  static const infoNoPenalty = 'keine Abzüge';
  static String infoRegionShare(String region, int percent) =>
      '$region: $percent % deiner Sätze (7 Tage)';
  static String infoRegionRank(int rank, int stage) =>
      'Platz $rank von 6: Stufe $stage';
  static const infoRegionNone = 'Keine Sätze: Stufe 0';
  static String infoRegionCap(int level, int cap) =>
      'Akku $level/4: höchstens Stufe $cap';
  static String infoRegionDamage(int stage, int damage) =>
      stage == 0 ? 'Stufe 0: kein Schaden' : 'Stufe $stage = Schaden $damage';
  static const infoRegionRanks = 'Platz 1–2: Stufe 3 · 3–4: 2 · 5–6: 1';
  static String infoRegionMod(String mod) => 'Kampfmodul: $mod';
  static String infoWindow(String from, String to) => 'Zeitraum: $from – $to';
  static String infoWindowFrozen(String from, String to) =>
      'Zeitraum: $from – $to (letztes Training)';

  static const statHitPoints = 'Leben';
  static const statBattery = 'Akku';
  static const statPrecision = 'Präzision';
  static const statLuck = 'Glück';
  static const statInitiative = 'Initiative';
  static String batteryQuarters(int level) => '$level/4';
  static const statStreakName = 'Serie';
  static String statStreakShort(int n) => '$n Wo.';
  static String statStreakWeeks(int n) => n == 1 ? '1 Woche' : '$n Wochen';
  static String statStreakPrecision(String percent) => '+$percent Präzision';

  /// "Armübungen" – the exercises of a body area in a sentence.

  static List<EffectLine> robotModuleEffects(RobotModule m) => switch (m) {
    RobotModule.armorPlates => const [
      (symbol: StatSymbol.damage, text: '−1 je gegnerischem Treffer'),
      (symbol: StatSymbol.damage, text: 'Gegner macht mindestens 1'),
    ],
    RobotModule.extraBattery => const [
      (symbol: StatSymbol.hitPoints, text: '+2 Leben'),
    ],
    RobotModule.targetSensor => const [
      (symbol: StatSymbol.precision, text: '+15 % Trefferchance'),
    ],
    RobotModule.turboFan => const [
      (symbol: StatSymbol.initiative, text: '+20 % Initiative'),
    ],
    RobotModule.emergencyReserve => const [
      (
        symbol: StatSymbol.hitPoints,
        text: 'Überlebt einmal einen tödlichen Treffer mit 1 Leben',
      ),
    ],
    RobotModule.repairDrone => const [
      (symbol: StatSymbol.heal, text: 'Unter 50 % Leben: einmal +3'),
    ],
    RobotModule.jammer => const [
      (
        symbol: StatSymbol.precision,
        text: 'Gegner treffen dauerhaft 15 % schlechter',
      ),
    ],
    RobotModule.moduleRack => const [
      (
        symbol: null,
        text: '+1 Upgrade-Steckplatz je Kauf, zweimal kaufbar (bis 4)',
      ),
    ],
    RobotModule.energyShield ||
    RobotModule.overcharge ||
    RobotModule.targetLock ||
    RobotModule.corrosion ||
    RobotModule.sparks => attackModEffects(AttackMod.of(m)),
  };

  // Robot tab layout (2.0.0, after the phone tests)
  static const robotUpgrades = 'Upgrades';
  static const robotCustomize = 'Roboter anpassen';
  static const robotName = 'Name';
  static const robotSave = 'Speichern';
  static const robotOwned = 'Freigeschaltet';
  static const robotSlotEmpty = 'Upgrade einsetzen';
  static const robotSlotEmptyShort = 'Einsetzen';
  static const robotSlotTitle = 'Upgrade für den Steckplatz';
  static const robotSlotClear = 'Steckplatz leeren';
  static const robotNoPassive =
      'Noch keine Upgrades. Schalte sie unter „Upgrades“ frei.';
  static const robotEnterCode = 'Code eingeben';
  static const robotEnterCodeHint = 'Code einfügen';
  static const robotNameSaved = 'Name gespeichert.';
  static const robotLogNone = 'Noch keine Kämpfe';
  static const robotPaste = 'Einfügen';
  static const robotHitShort = 'Treffer!';

  // Challengers (2.0.0, fifth phone test)
  static const challengeHeading = 'Herausforderung';
  static const challengeNone =
      'Nach deinem nächsten Training fordert dich ein Roboter heraus – mit '
      'genauso vielen Stufen und Skillpunkten wie deiner.';
  static const challengeOpen = 'Offen';
  static const challengeOpenHint =
      'Gleiche Stufen und Skillpunkte, anders verteilt. Nur ein Kampf – '
      'die Initiative entscheidet, wer anfängt.';
  static const challengeDoneHint =
      'Entschieden. Der nächste Herausforderer kommt nach deinem nächsten '
      'Training.';
  static const recordNone = 'Noch keine Bilanz';
  static const robotRecordLabel = 'Bilanz';
  static const practiceNoRecord =
      'So oft du willst – zählt nicht für die Bilanz.';
  static const challengeNotificationTitle = 'Ein Herausforderer wartet';
  static String challengeNotificationBody(String name) =>
      '$name fordert deinen Roboter heraus – nur ein Kampf. Schau dir sein '
      'Programm an und bereite dich vor.';
  static const robotNoDamage = 'Untrainiert – kein Schaden.';
  static const robotNoHealing = 'Untrainiert – keine Heilung.';
  static String robotArenaHeat(int n) => 'Die Arena glüht: +$n Schaden';
  static const robotCriticalShort = 'Kritischer Treffer!';
  static String robotLosesHp(int n) => '−$n';
  static String robotGainsHp(int n) => '+$n';
  static const robotShieldText = 'Energieschild: blockt den nächsten Treffer.';
  static String robotOverchargeText(int n) => 'Überladung: −$n Leben';
  static String robotRepairedText(String name, int n) =>
      'Reparaturdrohne: $name +$n';
  static String robotCorrodedText(String target) =>
      'Korrosion: Panzerung von $target −1.';
  static String robotSavedText(String target) =>
      'Notreserve! $target hält mit 1';
  static const robotSavedEnd = 'durch.';

  static String robotAction(RobotAction a) => switch (a) {
    RobotAction.tornadoKick => 'Tornado-Kick',
    RobotAction.rocketFist => 'Raketenfaust',
    RobotAction.hydraulicPress => 'Hydraulikpresse',
    RobotAction.winch => 'Seilwinde',
    RobotAction.shoulderCannon => 'Schulterkanone',
    RobotAction.sixpackBattery => 'Sixpack-Schock',
  };

  // Settings
  static const settings = 'Einstellungen';
  static const openSettings = 'Einstellungen öffnen';

  // Placeholders until the tabs are implemented
  static const historyEmpty =
      'Noch keine Trainings. Starte dein erstes im Tab Training.';
  static const settingsExercises = 'Übungen';
  static const settingsExercisesSubtitle = 'Bibliothek, Archiv';
  static const settingsPlans = 'Pläne';
  static const settingsPlansSubtitle = 'Trainingstage, aktiv, Reihenfolge';

  // Settings – dev build only
  static const devSection = 'Entwicklung (nur body.dev())';
  static const devDemoData = 'Demo-Daten erzeugen';
  static const devDemoDataSubtitle =
      'Ersetzt alle Daten durch 16 Wochen Beispieltraining.';
  static const devDemoDataConfirmTitle = 'Demo-Daten erzeugen?';
  static const devDemoDataConfirmBody =
      'Alle Daten in body.dev() werden durch Beispieldaten ersetzt.';
  static const devDemoDataConfirm = 'Erzeugen';
  static String devDemoDataDone(String sessions, String sets, String weights) =>
      'Demo-Daten erzeugt: $sessions Trainings, $sets Sätze, '
      '$weights Körpergewicht-Einträge.';
  static const devDemoDataFailed =
      'Demo-Daten konnten nicht erzeugt werden. Deine bisherigen Daten sind '
      'unverändert.';
  static const devDeleteAll = 'Alle Daten löschen';
  static const devDeleteAllSubtitle =
      'Löscht Trainings, Pläne, Übungen und Körpergewicht.';
  static const devDeleteAllConfirmTitle = 'Alle Daten löschen?';
  static const devDeleteAllConfirmBody =
      'Alle Trainings, Pläne, Übungen und Körpergewicht-Einträge in '
      'body.dev() werden gelöscht. Das lässt sich nicht rückgängig machen.';
  static const devDeleteAllConfirm = 'Löschen';
  static const devDeleteAllDone = 'Alle Daten gelöscht.';
  static const devDeleteAllFailed =
      'Löschen fehlgeschlagen. Deine Daten sind unverändert.';

  // Common actions
  static const cancel = 'Abbrechen';
  static const save = 'Speichern';
  static const create = 'Anlegen';
  static const undo = 'Rückgängig';
  static const duplicate = 'Duplizieren';
  static const delete = 'Löschen';
  static const archive = 'Archivieren';
  static const restore = 'Wiederherstellen';
  static const search = 'Suchen';
  static const decrease = 'Weniger';
  static const increase = 'Mehr';
  static const dragToReorder = 'Ziehen zum Verschieben';
  static const moreActions = 'Weitere Aktionen';

  // Exercise types and categories
  static String exerciseType(ExerciseType type) => switch (type) {
    ExerciseType.weightReps => 'Gewicht × Wdh',
    ExerciseType.bodyweight => 'Körpergewicht',
    ExerciseType.timed => 'Zeit',
  };

  static String category(ExerciseCategory? category) => switch (category) {
    ExerciseCategory.chest => 'Brust',
    ExerciseCategory.back => 'Rücken',
    ExerciseCategory.legs => 'Beine',
    ExerciseCategory.shoulders => 'Schultern',
    ExerciseCategory.arms => 'Arme',
    ExerciseCategory.core => 'Rumpf',
    ExerciseCategory.fullBody => 'Ganzkörper',
    ExerciseCategory.cardio => 'Cardio',
    ExerciseCategory.other => 'Sonstiges',
    null => 'Ohne Kategorie',
  };

  // Formats
  static String sets(int n) => n == 1 ? '1 Satz' : '$n Sätze';
  static const repsUnit = 'Wdh';
  static const secondsUnit = 's';
  static const minutesUnit = 'min';
  static String lastTime(String summary) => 'Zuletzt: $summary';

  // Exercises (settings)
  static const exercisesTitle = 'Übungen';
  static const exercisesEmpty =
      'Noch keine Übungen. Lege deine erste an oder füge oben die '
      'Standardübungen hinzu.';
  static const addLibrary = 'Standardübungen hinzufügen';
  static String addLibraryBody(int n) =>
      '${n == 1 ? '1 Übung' : '$n Übungen'} aus der mitgelieferten Bibliothek '
      'fehlen noch. Deine eigenen Übungen bleiben unverändert.';
  static const addLibraryConfirm = 'Hinzufügen';
  static const libraryComplete =
      'Alle Standardübungen sind schon vorhanden (auch archivierte zählen).';
  static const exercisesNoMatch = 'Keine Übung passt zur Suche.';
  static const allCategories = 'Alle';
  static const newExercise = 'Neue Übung';
  static const archiveTitle = 'Archiv';
  static const archiveEmpty = 'Keine archivierten Übungen.';
  static const openArchive = 'Archiv öffnen';
  static String deleteExerciseTitle(String name) => '„$name“ löschen?';
  static String archiveExerciseTitle(String name) => '„$name“ archivieren?';
  static const deleteExerciseBody = 'Die Übung wurde noch nie trainiert.';
  static const archiveExerciseBody =
      'Die Übung kommt in deinen Trainings vor. Sie wird archiviert, der '
      'Verlauf bleibt erhalten. Im Archiv kannst du sie wiederherstellen.';
  static String removedFromPlans(int n) => n == 0
      ? ''
      : n == 1
      ? ' Sie wird aus 1 Plan entfernt.'
      : ' Sie wird aus $n Plänen entfernt.';

  // Exercise form
  static const editExercise = 'Übung bearbeiten';
  static const fieldName = 'Name';
  static const fieldType = 'Typ';
  static const fieldCategory = 'Kategorie';
  static const fieldTargetSets = 'Ziel-Sätze';
  static const fieldTargetReps = 'Ziel-Wdh';
  static const fieldTargetDuration = 'Ziel-Dauer';
  static const level = 'Stufe';
  static const enterLevel = 'Stufe eingeben';
  static const plusOneLevel = '+1 Stufe';
  static const levelReps = 'Stufen × Wdh';
  static const fieldRest = 'Pause in Sekunden';
  static String fieldRestHint(int defaultSec) => 'Standard: $defaultSec s';
  static const fieldNotes = 'Notiz';
  static const fieldNotesHint = 'z. B. Sitzhöhe 4, Griff eng';
  static const fieldStrengthIndex = 'Im Kraftindex berücksichtigen';
  static const optional = 'optional';
  static const noTarget = 'ohne Ziel';
  static const typeLocked =
      'Der Typ lässt sich nicht mehr ändern, weil es schon Trainings mit '
      'dieser Übung gibt.';
  static const stepChangeNeedsLevelKg =
      'Die Sätze dieser Übung sind als Stufen ohne kg gespeichert. Gib „kg pro '
      'Stufe“ an, dann rechnet die App sie in kg um.';
  static const errorNameRequired = 'Gib einen Namen ein.';
  static const errorNameTooLong = 'Höchstens 60 Zeichen.';
  static const errorExerciseNameTaken =
      'Es gibt schon eine Übung mit diesem Namen (auch im Archiv).';
  static const errorPlanNameTaken =
      'Es gibt schon einen Plan mit diesem Namen.';

  // Heart rate (1.5.0)
  static const sectionHeartRate = 'Pulsmesser';
  static const settingsHeartRateNone =
      'Garmin-Uhr oder Brustgurt per Bluetooth';
  static const heartRateIntro =
      'Die App liest den Puls von einem Bluetooth-Pulsmesser: einem Brustgurt '
      'oder einer Uhr, die ihre Herzfrequenz überträgt. Während eines '
      'Trainings verbindet es sich automatisch, zeigt den Puls oben an und '
      'speichert ihn alle 5 Sekunden.';
  static const heartRateGarminHint =
      'Garmin: Auf der Uhr in den Einstellungen unter „Sensoren & Zubehör“, '
      '„Herzfrequenz am Handgelenk“ die Option „Herzfrequenz übertragen“ '
      'einschalten (je nach Modell etwas anders benannt). Mit „Bei Aktivität '
      'übertragen“ '
      'sendet die Uhr automatisch, sobald du auf ihr ein Krafttraining '
      'startest.';
  static const heartRateWristHint =
      'Tipp: Am Handgelenk misst eine Uhr beim Krafttraining oft ungenau, ein '
      'Brustgurt ist zuverlässiger. Übertragen kostet Akku der Uhr.';
  static const heartRateSearch = 'Pulsmesser suchen';
  static const heartRateHowTo = 'So überträgt die Uhr ihren Puls';
  static const heartRateStopSearch = 'Suche beenden';
  static const heartRateSearching =
      'Suche … Die Uhr muss gerade ihre Herzfrequenz übertragen.';
  static const heartRateChooseHint = 'Zum Speichern antippen.';
  static String heartRateSaved(String name) => 'Gespeichert: $name';
  static const heartRateDevice = 'Gespeicherter Pulsmesser';
  static const heartRateRemove = 'Entfernen';
  static const heartRateTest = 'Testen';
  static const heartRateStopTest = 'Test beenden';
  static String heartRateNow(int bpm) => 'Aktuell: $bpm $unitBpm';
  static const heartRateConnecting = 'Verbinde …';
  static const heartRateRrYes =
      'RR-Intervalle: ja (Abstände der Herzschläge werden mitgesendet)';
  static const heartRateRrNo = 'RR-Intervalle: nein';
  static const heartRateLost =
      'Nicht erreichbar – überträgt die Uhr gerade? Die App versucht es weiter.';
  static const heartRateDuringTraining =
      'Während eines Trainings zeigt die Kopfzeile den Puls.';
  static const heartRateUnsupported =
      'Pulsmesser gehen erst ab Android 12 (vorher bräuchte Bluetooth die '
      'Standort-Berechtigung).';
  static const heartRateBluetoothOff =
      'Bluetooth ist aus. Schalte es ein und versuch es noch einmal.';
  static const heartRatePermission =
      'Die App braucht die Berechtigung „Geräte in der Nähe“, um den '
      'Pulsmesser zu finden. Den Standort braucht es nicht.';
  static const heartRatePermissionBlocked =
      '„Geräte in der Nähe“ ist abgelehnt. In den App-Einstellungen unter '
      'Berechtigungen erlauben.';
  static const unitBpm = 'bpm';
  static const heartRate = 'Puls';
  static String heartRateSummary(int average, int max) =>
      'Ø $average · max. $max $unitBpm';
  static const heartRateAverage = 'Ø Puls';
  static const heartRateMax = 'Max. Puls';
  static const heartRateInfo =
      'Verlauf des Pulses seit Beginn des Trainings als Durchschnitt je '
      'Minute.';
  static const heartRateThisTraining = 'Dieses Training';
  static const heartRateEarlier = 'Ø bisher';
  static const heartRateDistribution = 'Pulsverteilung';
  static const heartRateDistributionInfo =
      'Wie dein Puls über das Training verteilt war, als Boxplot:\n\n'
      '• Kasten: die mittlere Hälfte der Zeit, vom 1. Quartil (ein Viertel '
      'der Zeit lag darunter) bis zum 3. Quartil (ein Viertel darüber).\n'
      '• Strich im Kasten: Median – die Hälfte der Zeit lag darunter, die '
      'Hälfte darüber.\n'
      '• Linien (Whisker): bis zum niedrigsten und höchsten Puls, höchstens '
      '1,5 Kastenlängen weit.\n'
      '• Punkte: Ausreißer, die weiter entfernt liegen, z. B. kurze Spitzen.\n'
      '• min./max.: niedrigster und höchster Puls (max. dieses Trainings in '
      'Rot).\n\n'
      'Rechts „Ø bisher“: deine früheren Trainings dieses Plans zum '
      'Vergleich. Liegt der Kasten höher, war das Training intensiver.';
  static String heartRateBoxMax(int bpm) => 'max. $bpm';
  static String heartRateBoxMin(int bpm) => 'min. $bpm';
  static const heartRatePerExercise = 'Spitzenpuls je Übung';
  static const heartRateZones = 'Zeit in Pulszonen';
  static const heartRateBelowZones = 'Unter Zone 1';
  static const heartRateZonesInfo =
      'Zeit je Pulszone, berechnet aus deiner LSHF im Puls-Profil.';
  static const heartRateRecovery = 'Erholungspuls';
  static String heartRateRecoveryValue(int bpm) => '−$bpm $unitBpm';
  static const heartRateRecoveryInfo =
      'Spitzenpuls nach harten Sätzen (ab Zone 3) minus Puls 60 s später, '
      'gemittelt. Höher = schnellere Erholung.';
  static String weekOf(String date) => 'Woche ab $date';
  static const weeklyLoad = 'Wochenbelastung';
  static const weeklyLoadUnit = 'TRIMP';
  static const weeklyLoadInfo =
      'Edwards-TRIMP: Minuten in Zone 1 × 1 + Zone 2 × 2 + … + Zone 5 × 5, '
      'je Woche. Ideal: gleichmäßig, langsam steigend.';
  static const weeklyCalories = 'Kalorien je Woche';
  static const caloriesWeekInfo =
      'Summe der geschätzten Kalorien aller Trainings mit Puls.';
  static const calories = 'Kalorien';
  static String caloriesValue(int kcal) => 'ca. $kcal kcal';
  static const caloriesNeedProfile =
      'Braucht Geburtsjahr und Geschlecht im Puls-Profil';
  static const caloriesInfo =
      'Schätzung nach Keytel (2005) aus Ø Puls, Dauer, Körpergewicht, Alter '
      'und Geschlecht. Beim Krafttraining nur grob (±20–30 %).';
  static const heartRateLegendAverage = 'Ø';
  static const heartRateLegendMax = 'Max.';
  static const heartRateLegendPeak = 'Spitze';
  static const heartRateTrainingTrend = 'Trainingspuls';
  static const heartRateTrainingTrendInfo =
      'Ø (durchgezogen) und Maximum (gestrichelt) des Pulses je Training.';
  static const heartRateExerciseTrend = 'Puls bei dieser Übung';
  static const heartRateExerciseTrendInfo =
      'Ø (durchgezogen) und Spitze (gestrichelt) des Pulses in den Sätzen '
      'dieser Übung, je Training.';
  static String heartRateSetPeak(int bpm) => 'Spitzenpuls $bpm $unitBpm';
  static String heartRateLiveLabel(String status) => 'Puls: $status';
  static const heartRateStatusConnecting = 'verbinde';
  static const heartRateStatusLost = 'Verbindung verloren';
  static const heartRateStatusUnavailable =
      'Bluetooth aus oder keine Berechtigung';

  // Heart rate profile and zones (1.6.0, zones after the threshold 1.6.1)
  static const hrProfile = 'Puls-Profil';
  static const hrProfileEmpty =
      'Trage deinen Laktatschwellen-Puls (LSHF) ein, dann zeigt die App deine '
      'Pulszonen und rechnet Belastung und Kalorien.';
  static const hrProfileEdit = 'Bearbeiten';
  static const hrProfileSet = 'Eintragen';
  static const hrThreshold = 'Laktatschwellen-Puls (LSHF)';
  static const hrThresholdShort = 'LSHF';
  static const hrThresholdInfo =
      'Garmin Connect: Mehr › Garmin-Geräte › deine Uhr › Benutzerprofil › '
      'Herzfrequenz- und Leistungsbereiche › Herzfrequenz › „LSHF“.\n\n'
      'Zonen in % der LSHF: 1 = 57–66, 2 = 67–78, 3 = 79–89, 4 = 90–100, '
      '5 = 101–113.\n\n'
      'Gleiche Zonen auf der Uhr: dort unter „Bereiche“ bei „Basiert auf“ '
      '„%LSHF“ wählen.';
  static const hrBirthYear = 'Geburtsjahr';
  static const hrSex = 'Geschlecht';
  static String hrSexLabel(Sex? sex) => switch (sex) {
    Sex.male => 'männlich',
    Sex.female => 'weiblich',
    null => '–',
  };
  static const hrWarn = 'Warnung ab';
  static String hrWarnAbove(int bpm) => 'ab $bpm $unitBpm';
  static const hrWarnOff = 'aus';
  static String hrWarnInfo(int percent) =>
      'Vorschlag: $percent % der LSHF (Mitte Zone 5). Leer = keine Warnung.';
  static const hrPause = 'Pause endet wenn Puls unter';
  static const hrPauseInfo =
      'Vorschlag: Ende Zone 1 (66 % der LSHF). Gilt für Übungen mit „Pause '
      'nach Puls“.';
  static const hrProfileCaloriesHint =
      'Geburtsjahr und Geschlecht nur für die Kalorien (optional).';
  static String hrZone(int n) => 'Zone $n';
  static String hrZoneBpm(int from, int to) => '$from–$to $unitBpm';
  static String hrAge(int age) => '$age Jahre';
  static const errorHrThreshold = 'Ein Wert zwischen 80 und 230.';
  static const errorBirthYear = 'Ein Jahr wie 1990.';
  static const errorBpm = 'Ein Puls zwischen 40 und 250.';
  static String hrTargetAtLeast(int bpm) => 'mind. $bpm $unitBpm';
  static String cardioGoal(String target, int minutes) =>
      'Ziel: $target für $minutes min';
  static const cardioInTarget = 'Im Ziel – die Zeit läuft.';
  static String cardioTargetTime(String time) => 'im Ziel $time';
  static const cardioOutsideTarget = 'Außerhalb des Ziels – die Zeit steht.';
  static const cardioReached = 'Ziel erreicht! Jetzt „Satz speichern“.';
  static const fieldRestByHr = 'Pause nach Puls';
  static String fieldRestByHrHint(int bpm) =>
      'Endet, sobald der Puls unter $bpm bpm fällt (frühestens nach 30 s), '
      'spätestens nach der Pausenzeit.';
  static const fieldRestByHrNoProfile =
      'Braucht die LSHF im Puls-Profil (Tab Körper); bis dahin zählt nur die '
      'Pausenzeit.';
  static const fieldHrTarget = 'Pulsziel (Aufwärmen/Cardio)';
  static const hrTargetNone = 'Keins';
  static const hrTargetZoneKind = 'Zone';
  static const hrTargetBpmLabel = 'Mindestens';
  static const hrTargetMinutesLabel = 'Für';
  static const unitMinutes = 'min';
  static const hrTargetZoneHint = 'Es zählt nur die Zeit in dieser Zone.';
  static const hrTargetBpmHint =
      'Es zählt nur die Zeit mit mindestens diesem Puls.';
  static const hrTargetNeedsProfile =
      'Für Zonen die LSHF im Puls-Profil (Tab Körper) eintragen.';
  static const errorHrTarget =
      'Minuten zwischen 1 und 180 und ein Puls zwischen 40 und 250.';

  // FitNotes import (1.4.0)
  static const importFitNotes = 'Plan aus FitNotes importieren';
  static const importFitNotesTitle = 'Import aus FitNotes';
  static const importNotFitNotes =
      'Das ist kein FitNotes-Training. In FitNotes ein Training öffnen, '
      'teilen und als Textdatei speichern.';
  static const importSeveralWorkouts =
      'Die Datei enthält mehrere Trainings. Bitte ein einzelnes Training aus '
      'FitNotes teilen.';
  static const importPlanName = 'Name des Plans';
  static String importSummary(int exercises, int sets) =>
      '$exercises Übungen, $sets Sätze';
  static String importTrainingFrom(String date) =>
      'Als Training vom $date in den Verlauf übernehmen';
  static const importTrainingToday =
      'Als Training von heute in den Verlauf übernehmen';
  static const importTrainingHint =
      'Dann stehen die Gewichte beim nächsten Training unter „Letztes Mal“ und '
      'zählen in Statistik und Rekorden.';
  static const importTrainingBlocked =
      'Nicht möglich, solange ein Training läuft.';
  static const importExercisesSection = 'Übungen zuordnen';
  static const importExercisesHint =
      'Antippen, um statt einer neuen Übung eine vorhandene zu nehmen.';
  static String importNewExercise(String name) => 'Neue Übung: $name';
  static String importExisting(String name) => 'Vorhandene Übung: $name';
  static const importChooseTitle = 'Übung in body.fit()';
  static String importCreateNew(String name) => '„$name“ neu anlegen';
  static const importNoMatches = 'Keine passende vorhandene Übung.';
  static String importRotation(String group) => 'Wechsel: $group';
  static String importSuperset(String group) => 'Superset: $group';
  static String importSkippedSets(int n) => n == 1
      ? '1 Satz mit 0 Wiederholungen weggelassen.'
      : '$n Sätze mit 0 Wiederholungen weggelassen.';
  static String importUnreadLines(int n, String first) => n == 1
      ? '1 Zeile nicht erkannt: $first'
      : '$n Zeilen nicht erkannt, z. B. $first';
  static const importStart = 'Importieren';
  static String importDone(String plan, int newExercises) =>
      'Plan „$plan“ importiert'
      '${newExercises == 0 ? '' : ', ${newExercises == 1 ? '1 neue Übung' : '$newExercises neue Übungen'}'}'
      '. Jetzt die Trainingstage festlegen.';
  static const errorIncrement = 'Gib eine Zahl größer als 0 ein, z. B. 2,5.';
  static const fieldStep = 'Gewichtsschritte';
  static const stepStandard = 'Standard';
  static const stepCustom = 'Eigene';
  static const stepLevels = 'Stufen';
  static String stepStandardHint(String step) =>
      'Wie in den Einstellungen: $step pro Schritt.';
  static const stepLbsHint =
      'Für Geräte mit lbs-Scheiben: + und − springen zur nächsten Scheibe, '
      'angezeigt wird der aufgedruckte kg-Wert.';
  static const fieldStepValue = 'Schritt';
  static const fieldLevelKg = 'kg pro Stufe (optional)';
  static const fieldLevelKgHint = 'z. B. 4,5';
  static const stepLevelsHint =
      'Für Geräte mit nummerierten Stufen. Mit kg pro Stufe zeigt die App '
      '„Stufe 10 (45 kg)“ und rechnet in kg; ohne zählt die Übung nicht zum '
      'Volumen.';
  static const errorStepLbs = 'Gib eine Zahl größer als 0 ein, z. B. 15.';
  static const errorLevelKg =
      'Gib eine Zahl größer als 0 ein oder lass es leer.';
  static const convertToKgTitle = 'Sätze in kg umrechnen?';
  static String convertToKgBody(String kg) =>
      'Die bisherigen Sätze dieser Übung sind als Stufen gespeichert. Sie '
      'werden mit $kg pro Stufe in kg umgerechnet.';
  static const convertToLevelsTitle = 'Sätze in Stufen umrechnen?';
  static String convertToLevelsBody(String kg) =>
      'Die bisherigen Sätze dieser Übung sind in kg gespeichert. Sie werden '
      'mit $kg pro Stufe in Stufen umgerechnet.';
  static const convert = 'Umrechnen';
  static const errorRest = 'Gib eine ganze Zahl von 0 bis 3600 ein.';

  // Plans
  static const plansTitle = 'Pläne';
  static const plansEmpty = 'Noch keine Pläne. Lege deinen ersten an.';
  static const newPlan = 'Neuer Plan';
  static const addPlanChip = 'Plan';
  static const renamePlan = 'Plan umbenennen';
  static const duplicatePlan = 'Plan duplizieren';
  static String copyName(String name) => '$name (Kopie)';
  static String exerciseCount(int n) => n == 1 ? '1 Übung' : '$n Übungen';
  static String deletePlanTitle(String name) => 'Plan „$name“ löschen?';
  static const deletePlanBody =
      'Der Plan und seine Übungsliste werden gelöscht. Deine Trainings im '
      'Verlauf bleiben erhalten.';

  // Training tab (no active session)
  static const freeTrainingTitle = 'Freies Training';
  static const planEmpty = 'Dieser Plan hat noch keine Übungen.';
  static const sessionEmpty =
      'Noch keine Übungen in diesem Training. Füge unten eine hinzu.';
  static const sessionDetailEmpty =
      'Dieses Training enthält keine Übungen mehr.';
  static const addExercise = 'Übung hinzufügen';
  static const startTraining = 'Training starten';
  static String removedFromList(String name) => '„$name“ entfernt.';
  static const remove = 'Entfernen';

  // Plan entry sheet
  static const editInPlan = 'Im Plan bearbeiten';
  static const editInFreeList = 'Im Training bearbeiten';
  static const fieldSets = 'Sätze';
  static const fieldRestShort = 'Pause';
  static String restDefault(String value) => 'Standard ($value)';
  static const resetToDefault = 'Standard verwenden';

  // Exercise picker
  static const pickerTitle = 'Übung hinzufügen';
  static const pickerSearchHint = 'Übung suchen';
  static const recentlyUsed = 'Zuletzt verwendet';
  static const alreadyAdded = 'Bereits enthalten';
  static const createExercise = 'Neue Übung anlegen';
  static const pickerEmpty =
      'Noch keine Übungen in der Bibliothek. Lege eine an oder füge in den '
      'Einstellungen bei „Übungen“ die Standardübungen hinzu.';

  // Active session (SPEC §6.2)
  static const finishTraining = 'Beenden';
  static String setOf(int n, int total) => 'Satz $n von $total';
  static String progress(int n, int total) => '$n/$total';
  static String lastTimeOn(String date, String summary) =>
      'Letztes Mal ($date): $summary';
  static const saveSet = 'Satz speichern';
  static const addOneSet = '+1 Satz';
  static const skip = 'Überspringen';
  static const finishExercise = 'Übung beenden';
  static const reopen = 'Wieder öffnen';
  static const skippedLabel = 'übersprungen';
  static String doneSummary(int sets, String best) =>
      '${S.sets(sets)}, bestes $best';
  static const nextUp = 'Als Nächstes';
  static const weight = 'Gewicht';
  static const addedWeight = 'Zusatzgewicht';
  static const reps = 'Wiederholungen';
  static const duration = 'Dauer';
  static const addWeight = 'Gewicht hinzufügen';
  static const stopwatchStart = 'Start';
  static const stopwatchStop = 'Stopp';
  static const timerCountsUp = 'Zählt hoch – antippen für Countdown';
  static const timerCountsDown = 'Countdown – antippen zum Hochzählen';
  static const enterWeight = 'Gewicht in kg';
  static const enterReps = 'Wiederholungen';
  static const enterDuration = 'Dauer (Sekunden oder m:ss)';
  static const errorNumber = 'Gib eine gültige Zahl ein.';
  static String editSet(int n) => 'Satz $n ändern';
  static const ok = 'OK';
  static String openExercisesTitle(int n) => n == 1
      ? '1 Übung ist nicht abgeschlossen. Training trotzdem beenden?'
      : '$n Übungen sind nicht abgeschlossen. Training trotzdem beenden?';
  static const discardNoSetsTitle = 'Keine Sätze erfasst. Training verwerfen?';
  static const keepTraining = 'Weiter trainieren';
  static const discard = 'Verwerfen';
  static String trainingRunning(String time) => 'Training läuft – $time';
  static const trainingRunningA11y = 'Laufendes Training öffnen';

  // Rest timer (SPEC §6.2.1)
  static const rest = 'Pause';
  static const restMinus = '−15 s';
  static const restPlus = '+15 s';
  static const restSkip = 'Überspringen';
  static const restOver = 'Pause vorbei';

  // Progression suggestion (SPEC §7.2)
  static String suggestion(String delta) => 'Vorschlag: $delta';
  // 1.6.3: the reason under the suggestion.
  static String suggestionBecauseSame(int sets, String amount, String? load) =>
      'Letztes Mal $sets × $amount${load == null ? '' : ' mit $load'} '
      'geschafft';
  static String suggestionBecauseTarget(int sets, String target) =>
      'Letztes Mal alle $sets Sätze mit mind. $target geschafft';
  static const plusOneRep = '+1 Wdh';
  static const dismissSuggestion = 'Vorschlag verwerfen';

  // Records (SPEC §7.7)
  static const record = 'Rekord';
  static const newRecords = 'Neue Rekorde';
  // Exercise record (1.6.3)
  static String exerciseRecordProgress(String best, String missing) =>
      'Rekord $best · noch $missing';
  static String exerciseRecordNew(String total, String previous) =>
      'Neuer Rekord: $total (vorher $previous)';
  static String exerciseRecordSummary(
    String kind,
    String total,
    String previous,
  ) => '$kind: $total (vorher $previous)';
  static String exerciseTotalKind(ExerciseTotalKind kind) => switch (kind) {
    ExerciseTotalKind.volume => 'Volumen',
    ExerciseTotalKind.reps => 'Wdh gesamt',
    ExerciseTotalKind.duration => 'Zeit gesamt',
  };
  static const levelTimesReps = 'Stufe × Wdh';
  static String recordKind(RecordKind kind) => switch (kind) {
    RecordKind.estimatedOneRepMax => 'Geschätztes 1RM',
    RecordKind.weight => 'Höchstes Gewicht',
    RecordKind.reps => 'Meiste Wdh',
    RecordKind.addedWeight => 'Höchstes Zusatzgewicht',
    RecordKind.duration => 'Längste Dauer',
  };

  // Exercise note in the active tile
  static const addNote = 'Notiz hinzufügen';
  static const editNote = 'Notiz zur Übung';

  // Forgotten session
  static String forgottenTitle(String date) =>
      'Das Training vom $date läuft noch.';
  static const forgottenBody =
      '„Beenden“ setzt das Ende auf 5 Minuten nach dem letzten Satz.';
  static const resume = 'Fortsetzen';
  static const discardConfirmTitle = 'Training wirklich verwerfen?';
  static const discardConfirmBody =
      'Das Training und alle seine Sätze werden gelöscht.';

  // Summary (SPEC §6.3)
  static const summaryTitle = 'Training beendet';
  static const statDuration = 'Dauer';
  static const statExercises = 'Übungen';
  static const statSets = 'Sätze';
  static const statVolume = 'Volumen';
  static String compareLast(String percent) => '$percent zum letzten Mal';
  static String adoptIntoPlan(String plan) =>
      'Reihenfolge, Supersets und neue Übungen in Plan „$plan“ übernehmen';
  static const saveAsPlan = 'Als Plan speichern';
  static String savedAsPlan(String name) => 'Als Plan „$name“ gespeichert.';
  static const summaryNotesHint = 'Wie lief das Training?';
  static const finished = 'Fertig';

  // History (SPEC §6.4)
  static String historyEntry(String duration, int sets, String volume) =>
      '$duration · ${S.sets(sets)} · $volume';
  static const recordsInSession = 'Neue Rekorde in diesem Training';
  static const editTimes = 'Zeiten ändern';
  static const start = 'Start';
  static const end = 'Ende';
  static const errorEndBeforeStart = 'Das Ende muss nach dem Start liegen.';
  static const errorEndInFuture = 'Das Ende darf nicht in der Zukunft liegen.';
  static const deleteSession = 'Training löschen';
  static String deleteSessionTitle(String date, String plan) =>
      'Training vom $date („$plan“) löschen?';
  static const deleteSessionBody =
      'Alle Übungen und Sätze dieses Trainings werden gelöscht. Das lässt '
      'sich nicht rückgängig machen.';
  static const sessionDeleted = 'Training gelöscht.';
  static const removeFromSession = 'Aus Training entfernen';
  static String removeFromSessionTitle(String name) =>
      '„$name“ aus diesem Training entfernen?';
  static const removeFromSessionBody =
      'Die Übung und ihre Sätze werden aus diesem Training gelöscht.';
  static const noSetsRecorded = 'Keine Sätze erfasst.';

  // Body weight (SPEC §6.6)
  static const today = 'Heute';
  static const weightKgLabel = 'Gewicht in kg';
  static String overwriteEntry(String date) =>
      'Eintrag vom $date überschreiben?';
  static const overwrite = 'Überschreiben';
  static const errorBodyWeight = 'Gib ein Gewicht zwischen 20 und 400 kg ein.';
  static const bodyEntries = 'Einträge';
  static String bodyEntriesCount(int n) => n == 1 ? '1 Eintrag' : '$n Einträge';
  static const bodyEntriesEmpty = 'Noch keine Einträge.';
  static const bodyCurrent = 'Aktuell (Ø 7 Tage)';
  // More body values (1.7.0)
  static String bodyMetric(BodyMetric m) => switch (m) {
    BodyMetric.weight => 'Gewicht',
    BodyMetric.fat => 'Körperfett',
    BodyMetric.muscle => 'Muskelanteil',
    BodyMetric.water => 'Körperwasser',
    BodyMetric.bone => 'Knochenmasse',
  };
  static String bodyMetricShort(BodyMetric m) => switch (m) {
    BodyMetric.weight => 'Gewicht',
    BodyMetric.fat => 'Fett',
    BodyMetric.muscle => 'Muskeln',
    BodyMetric.water => 'Wasser',
    BodyMetric.bone => 'Knochen',
  };
  static const bodyMoreValues = 'Weitere Werte';
  static const errorBodyPercent = 'Ein Wert zwischen 1 und 99 %.';
  static const errorBoneKg = 'Ein Wert zwischen 0,1 und 20 kg.';
  static const unitPercent = '%';
  static const bodyChange30 = '30 Tage';
  static const bodyMinMax = 'Min / Max';
  static const bodyChartEmpty =
      'Für einen Verlauf brauchst du mindestens zwei Einträge im Zeitraum.';
  static const bodyFirstHint =
      'Trage dein Gewicht ein, um den Verlauf zu sehen.';
  static String entryDeleted(String date) => 'Eintrag vom $date gelöscht.';
  static const editEntry = 'Eintrag ändern';
  static const average7 = 'Ø 7 Tage';
  static const measurement = 'Messung';

  // Periods (SPEC §6.5)
  static const period4w = '4 W';
  static const period3m = '3 M';
  static const period1y = '1 J';
  static const periodAll = 'Alles';

  // Statistics (SPEC §6.5)
  static const statsTabExercise = 'Übung';
  static const statsTabOverall = 'Gesamt';
  static const statsTabRecords = 'Rekorde';

  /// 2.0.0: the history list moved from its own tab into the statistics.
  static const statsTabHistory = 'Verlauf';
  static const statsNoData =
      'Noch keine Daten. Sobald du trainierst, siehst du hier deine Fortschritte.';
  static const statsSeriesEmpty =
      'Für einen Verlauf brauchst du mindestens zwei Trainings mit dieser Übung '
      'im Zeitraum.';
  static const chooseExercise = 'Übung wählen';
  static String metric(ExerciseMetric m) => switch (m) {
    ExerciseMetric.estimatedOneRepMax => 'Geschätztes 1RM',
    ExerciseMetric.maxWeight => 'Maximalgewicht',
    ExerciseMetric.volume => 'Volumen',
    ExerciseMetric.maxReps => 'Max. Wdh',
    ExerciseMetric.totalReps => 'Gesamt-Wdh',
    ExerciseMetric.maxAddedWeight => 'Max. Zusatzgewicht',
    ExerciseMetric.effectiveOneRepMax => 'Effektives 1RM',
    ExerciseMetric.maxDuration => 'Max. Dauer',
    ExerciseMetric.totalDuration => 'Gesamtdauer',
  };
  // Supersets and rotations (M9)
  static String groupKind(PlanGroupKind k) => switch (k) {
    PlanGroupKind.superset => 'Superset',
    PlanGroupKind.rotation => 'Rotation',
  };
  static String createGroup(PlanGroupKind k) => switch (k) {
    PlanGroupKind.superset => 'Superset erstellen',
    PlanGroupKind.rotation => 'Rotation erstellen',
  };
  static String groupCreateHint(PlanGroupKind k) => switch (k) {
    PlanGroupKind.superset =>
      'Wähle mindestens zwei Übungen. Sie werden abwechselnd trainiert, '
          'die Pause läuft erst nach jeder Runde.',
    PlanGroupKind.rotation =>
      'Wähle mindestens zwei Übungen. Pro Training ist nur eine davon dran, '
          'beim nächsten Training dieses Plans die nächste.',
  };
  static String groupInfo(PlanGroupKind k) => switch (k) {
    PlanGroupKind.superset =>
      'Übungen abwechselnd ohne Pause: A 1, B 1, Pause, A 2, B 2, Pause …\n\n'
          'Die Pause gilt je Runde (Standard: Pause der letzten Übung). '
          'Verschieben als Ganzes am Griff oben.',
    PlanGroupKind.rotation =>
      'Je Training kommt nur die Übung, die dran ist. Sie rückt weiter, wenn '
          'sie beim Beenden mindestens einen Satz hatte.',
  };
  static const groupNeedsTwo =
      'Dafür brauchst du mindestens zwei Übungen, die noch in keinem Superset '
      'und keiner Rotation sind.';
  static String groupOptions(PlanGroupKind k) => '${groupKind(k)}-Optionen';
  static String moveGroup(PlanGroupKind k) => '${groupKind(k)} verschieben';
  static String supersetRest(String rest) => 'Pause $rest nach jeder Runde';
  static const supersetRestDefault = 'Pause wie bei letzter Übung';
  static const supersetRestTitle = 'Pause nach jeder Runde';
  static const supersetRestOption = 'Pause einstellen';
  static const supersetRestDialogDefault = 'wie bei letzter Übung';
  static String rotationEvery(int n) =>
      n == 1 ? 'Wechsel nach jedem Training' : 'Wechsel nach $n Trainings';
  static const rotationEveryTitle = 'Übung wechseln nach';
  static const rotationEveryOption = 'Wechsel einstellen';
  static String trainingsUnit(int n) => n == 1 ? 'Training' : 'Trainings';
  static const rotationDue = 'Ist dran';
  static String rotationDueLeft(int n) =>
      n == 1 ? 'Ist dran · noch 1 Training' : 'Ist dran · noch $n Trainings';
  static const rotationLater = 'Später';
  static const rotationMakeDue = 'Als Nächstes trainieren';
  static String removeFromGroup(PlanGroupKind k) => switch (k) {
    PlanGroupKind.superset => 'Aus Superset nehmen',
    PlanGroupKind.rotation => 'Aus Rotation nehmen',
  };
  static const dissolve = 'Auflösen';
  static const whichExercise = 'Welche Übung?';
  static String supersetRound(int round, int rounds) =>
      'Runde $round von $rounds';

  // Explanations behind the info icons (M9)
  static const explain = 'Erklärung';
  static String metricInfo(ExerciseMetric m) => switch (m) {
    ExerciseMetric.estimatedOneRepMax =>
      'Geschätztes Gewicht für genau 1 Wdh (Epley): Gewicht × (1 + Wdh / 30). '
          'Je Training zählt der beste Satz.',
    ExerciseMetric.maxWeight => 'Höchstes Gewicht eines Satzes im Training.',
    ExerciseMetric.volume => 'Summe aus Gewicht × Wdh aller Sätze im Training.',
    ExerciseMetric.maxReps => 'Meiste Wdh in einem Satz.',
    ExerciseMetric.totalReps => 'Alle Wdh im Training zusammen.',
    ExerciseMetric.maxAddedWeight =>
      'Höchstes Zusatzgewicht eines Satzes, negativ = Unterstützung.',
    ExerciseMetric.effectiveOneRepMax =>
      'Geschätztes 1RM mit Körpergewicht (Tab Körper) plus Zusatzgewicht.',
    ExerciseMetric.maxDuration => 'Längster Satz im Training.',
    ExerciseMetric.totalDuration => 'Dauer aller Sätze im Training zusammen.',
  };
  static const strengthIndexInfo =
      'Fortschritt der Übungen im Kraftindex gegenüber ihrem ersten '
      'Training, gemittelt je Woche: 100 % = Start, 110 % = 10 % stärker.';
  static const trainingVolumeInfo =
      'Summe aus Gewicht × Wdh aller Sätze eines Trainings, ein Balken je '
      'Training.';
  static const calendarInfo =
      'Ein Kästchen je Tag der letzten 26 Wochen; je kräftiger, desto mehr '
      'Sätze.';
  static const streakInfo =
      'Wochen (Mo–So) in Folge mit mindestens einem Training.';
  static const recordsInfo =
      'Bestwerte je Übung: 1RM und Gewicht, Wdh und Zusatzgewicht oder Dauer. '
      'Das erste Training setzt nur den Startwert.';
  static const strengthIndexFieldInfo =
      'An: Die Übung zählt zum Kraftindex (Statistik › Gesamt). Der Verlauf '
      'wird dann neu berechnet.';

  static const statBest = 'Bestwert';
  static const statChange = 'Veränderung';
  static const statTrainings = 'Trainings';
  static const lastTrainings = 'Letzte Trainings';
  static const strengthIndex = 'Kraftindex';
  static String strengthIndexSubtitle(int n) =>
      n == 1 ? 'Durchschnitt über 1 Übung' : 'Durchschnitt über $n Übungen';
  static const strengthIndexEmpty =
      'Für den Kraftindex brauchst du Trainings mit Übungen, die im Kraftindex '
      'zählen.';
  static const trainingVolume = 'Trainingsvolumen';
  static const volumeEmpty = 'Noch kein Volumen im Zeitraum.';
  static const calendar = 'Trainingskalender';
  static const calendarSubtitle = 'Letzte 26 Wochen · Sätze pro Tag';
  static String perWeek(String n) => 'Ø $n Trainings pro Woche';
  static const streakTitle = 'Serie';
  static String streakWeeksLabel(int n) =>
      n == 1 ? 'Woche in Folge' : 'Wochen in Folge';
  static const streakNone = 'Keine aktive Serie';
  static const streakStart = 'Trainiere diese Woche, um eine neue zu starten.';
  static const streakKeep = 'Trainiere diese Woche, um sie zu halten.';
  static const streakIsLongest = 'Deine längste Serie bisher';
  static String streakLongest(int n) =>
      'Längste Serie: ${n == 1 ? '1 Woche' : '$n Wochen'} · nicht aktiv';
  static const weekdayInitials = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
  static const trainingDuration = 'Trainingsdauer';
  static const durationEmpty = 'Noch keine Trainings im Zeitraum.';
  static const setsPerCategory = 'Sätze pro Kategorie';
  static const categoryEmpty = 'Noch keine Sätze im Zeitraum.';
  static const bodyWeightChartEmpty =
      'Keine Körpergewicht-Einträge im Zeitraum.';
  static const recordsEmpty = 'Noch keine Rekorde.';
  static String minutes(int n) => '$n min';

  // Settings sections (SPEC §6.7)
  static const sectionTraining = 'Training';
  static const sectionAppearance = 'Darstellung';
  static const sectionTheme = 'Farbschema';
  static const sectionData = 'Daten';
  static const sectionAbout = 'Version, Updates und Feedback';
  static const settingDefaultSets = 'Standard-Satzanzahl';
  static const settingDefaultRest = 'Standard-Pause';
  static const settingDefaultStep = 'Standard-Steigerung';
  static const settingDefaultStepSubtitle =
      'Für Übungen mit Gewichtsschritten „Standard“, z. B. Geräte mit '
      '15-lbs-Scheiben. Angezeigt wird immer kg.';
  static const settingRestTimer = 'Pausentimer';
  static const settingVibration = 'Vibration';
  // Training view (1.7.0)
  static const sectionTrainingLayout = 'Übungsansicht';
  static String trainingLayout(TrainingLayout l) => switch (l) {
    TrainingLayout.standard => 'Standard',
    TrainingLayout.mount => 'Gerätehalterung',
  };
  static String trainingLayoutHint(TrainingLayout l) => switch (l) {
    TrainingLayout.standard =>
      'Pause unten, „Satz speichern“ unter der Eingabe.',
    TrainingLayout.mount =>
      'Optimiert für Trainingsgerätehalterung: Pause oben unter der Zeit, '
          '„Satz speichern“ direkt unter der Übung – der untere Rand darf '
          'verdeckt sein.',
  };
  static String vibrationStrength(int percent) =>
      percent == 0 ? 'aus' : '$percent %';
  static const settingKeepScreenOn = 'Display anlassen';
  static const settingKeepScreenOnSubtitle = 'Während eines Trainings';
  static const settingAutoActivate = 'Nächste Übung automatisch aktivieren';
  static const themeSystem = 'System';
  static const themeLight = 'Hell';
  static const themeDark = 'Dunkel';
  static const exportCsv = 'CSV exportieren';
  static const exportCsvSubtitle =
      'ZIP mit Sätzen, Trainings, Körpergewicht, Übungen';
  static const createBackup = 'Backup erstellen';
  static const restoreBackup = 'Backup wiederherstellen';
  static const restoreBlocked = 'Während eines Trainings nicht möglich.';
  static String lastBackup(String when) => 'Letztes Backup: $when';
  static const noBackupYet = 'Noch kein Backup erstellt';
  static String days(int n) => n == 1 ? '1 Tag' : '$n Tage';
  static const shareAction = 'Teilen';
  static const saveAsAction = 'Speichern unter …';
  static const saveToDownloadsAction = 'In Downloads speichern';
  static const downloadsFolder = 'Download/GymLog';
  static String savedIn(String where) => 'Gespeichert in $where';
  static const backupGoesTo = 'Speichert nach Download/GymLog';
  static const backupAuto =
      'Automatisch alle 14 Tage nach Download/GymLog (die letzten 5 bleiben)';
  static const backupElsewhere = 'Backup teilen oder anderswo speichern';
  static const exportFailed =
      'Export fehlgeschlagen. Deine Daten sind unverändert – bitte versuche es '
      'noch einmal.';
  static const appVersion = 'App-Version';
  static const buildNumber = 'Build-Nummer';
  static const schemaVersion = 'Datenbank-Schemaversion';

  // Web app (2.2.0)
  static const webStorage = 'Speicher im Browser';
  static const webStorageOpfs = 'OPFS';
  static const webStorageIndexedDb = 'IndexedDB';
  static const webStorageNone = 'keiner';
  static const webStoragePersistent = 'bleibt erhalten';
  static const webStorageEvictable = 'kann bei Platzmangel gelöscht werden';
  static const webStorageBlockedTitle = 'Daten gerade nicht erreichbar';
  static const webStorageBlockedText =
      'Der Browser gibt den Speicher deiner Trainings gerade nicht frei. '
      'Es ist nichts gelöscht – lade die App neu.';
  static const reloadApp = 'Neu laden';
  static const webUpdateReady = 'Neue Version bereit';
  static const webAddress = 'Adresse der Web-App';
  static const webAddressCopied =
      'Adresse kopiert – in Safari öffnen und zum Home-Bildschirm hinzufügen.';
  // Web app on the iPhone, stage 3 (2.2.0).
  static const settingsAboutSubtitleWeb =
      'Version, Bug melden, Funktion wünschen';
  static const settingsDataSubtitleWeb = 'Backup, Wiederherstellen, CSV';
  static const settingSound = 'Ton am Pausenende';
  static const settingSoundHint =
      'Nur bei offener App; der Lautlos-Schalter des iPhones stellt ihn stumm.';
  static const backupWeb =
      'Über „Teilen“, z. B. „In Dateien sichern“ oder iCloud. Nach 14 Tagen '
      'erinnert die App.';
  static const backupReadyTitle = 'Backup bereit';
  static const backupReadyBody =
      'Tippe auf „Teilen“ und dann „In Dateien sichern“, am besten in iCloud '
      'Drive. Ohne Backup '
      'liegen deine Daten nur in dieser App.';
  static const csvReadyTitle = 'CSV bereit';
  static String fileReady(String name, String size) => '$name ($size)';
  static const backupDue =
      'Backup fällig: Deine Trainings liegen nur auf diesem iPhone.';
  static const backupDueSave = 'Sichern';
  static const later = 'Später';
  static const feedbackSendWeb = 'Im Browser senden';
  static const feedbackWebHint =
      'Öffnet das Formular in Safari, alles ist ausgefüllt – dort noch auf '
      '„Senden“ tippen.';
  static const feedbackOpened = 'Formular geöffnet – dort auf „Senden“ tippen.';
  static const rotateToPortrait = 'Bitte das iPhone ins Hochformat drehen.';
  static const webStorageMissing =
      'Dieser Browser speichert nichts: Beim Schließen ist alles weg. Öffne '
      'die App in Safari, nicht im privaten Modus.';
  static const licenses = 'Lizenzen';

  // Import (SPEC §8.3)
  static const restoreTitle = 'Backup wiederherstellen?';
  static String restorePreview(int trainings, String period, int weights) =>
      '$trainings Trainings$period, $weights Körpergewicht-Einträge.';
  static String restorePeriod(String from, String to) => ' vom $from bis $to';
  static const restoreWarning =
      'Alle aktuellen Daten werden ersetzt. Vorher wird automatisch eine '
      'Sicherheitskopie deines aktuellen Stands angelegt.';
  static const restoreConfirm = 'Wiederherstellen';
  static const restoreFailed =
      'Wiederherstellen fehlgeschlagen. Deine bisherigen Daten sind unverändert.';
  static const importErrorTitle = 'Datei kann nicht importiert werden';
  static const importNotJson =
      'Die Datei ist kein body.fit()-Backup (kein lesbares JSON). Wähle eine Datei '
      '„gymlog-backup-….json“.';
  static const importWrongFormat =
      'Die Datei ist kein body.fit()-Backup. Wähle eine Datei „gymlog-backup-….json“.';
  static const importNewerVersion =
      'Das Backup stammt von einer neueren App-Version. Aktualisiere die App '
      'und versuche es erneut.';
  static const importInvalid =
      'Das Backup ist beschädigt oder unvollständig. Nichts wurde geändert.';

  // Backup reminder in the summary (SPEC §6.3)

  // Errors
  static const errorInvalidValue =
      'Ein Wert liegt außerhalb des erlaubten Bereichs.';
  static const errorNotFound =
      'Der Eintrag existiert nicht mehr. Die Ansicht wurde aktualisiert.';
  static const errorDuplicateExercise = 'Diese Übung ist schon enthalten.';
  static const errorActiveSession =
      'Es läuft schon ein Training. Beende es zuerst.';
  static const errorSessionNotActive = 'Dieses Training ist schon beendet.';
  static const errorInvalidSet = 'Die Werte des Satzes sind ungültig.';
  static const errorUnexpected =
      'Das hat nicht geklappt. Deine Daten sind unverändert – bitte versuche '
      'es noch einmal.';

  // Units
  static const unitKg = 'kg';
  static const unitLbs = 'lbs';
  static String unit(WeightUnit u) => switch (u) {
    WeightUnit.kg => unitKg,
    WeightUnit.lbs => unitLbs,
  };

  // Notifications (1.2.0)
  static const sectionNotifications = 'Benachrichtigungen';
  static String notifyEveningTitle(String plan, String time) =>
      'Morgen um $time: $plan';
  static const notifyEveningBody = 'Denk dran, einen Slot zu buchen.';
  static const bookSlot = 'Slot buchen';
  static String notifyBeforeTitle(int minutes, String plan) =>
      'In ${_inTime(minutes)}: $plan';
  static String _inTime(int minutes) => minutes % 60 != 0
      ? '$minutes Minuten'
      : minutes == 60
      ? '1 Stunde'
      : '${minutes ~/ 60} Stunden';
  static const notifyOpenSessionTitle = 'Training noch offen';
  static const notifyOpenSessionBody =
      'Seit 3 Stunden kein neuer Satz. Tippe, um es zu beenden oder '
      'weiterzumachen.';
  static const notifyBackupTitle = 'Zeit für ein Backup';
  static const notifyBackupBody =
      'Sichere deine Trainings in den Einstellungen unter „Daten“.';
  static const notifyStreakTitle = 'Deine Serie ist in Gefahr';
  static String notifyStreakBody(int weeks) =>
      '${weeks == 1 ? '1 Woche' : '$weeks Wochen'} in Folge – trainiere bis '
      'Sonntag, damit sie hält.';
  static String notifyUpdateTitle(String version) =>
      'body.fit() $version ist da';
  static const notifyUpdateBody = 'Tippe, um die Neuerungen anzusehen.';
  static const notifyRestTitle = 'Pause';
  static const notifyRestBody = 'Danach geht es mit dem nächsten Satz weiter.';
  static const notifyRestDoneTitle = 'Pause vorbei';
  static const notifyRestDoneBody = 'Weiter mit dem nächsten Satz.';
  static const notifySetTimerBody = 'Satz läuft';
  static const notifySetTimerDoneTitle = 'Zeit um';
  static String notifySetTimerDoneBody(String exercise) =>
      '$exercise – jetzt „Satz speichern“.';

  // Settings → Benachrichtigungen
  static const settingNotifyEvening = 'Abend vorher';
  static String settingNotifyEveningSubtitle(String time) =>
      'Um $time an den Trainingstag erinnern, mit „Slot buchen“';
  static const settingNotifyBefore = 'Vor dem Training';
  static String settingNotifyBeforeSubtitle(int minutes) =>
      '${_inTime(minutes)} vorher, mit Motivationsspruch';
  static const settingBeforeMinutes = 'Wie lange vorher';
  static const settingNotifyRest = 'Timer auf dem Sperrbildschirm';
  static const settingNotifyRestSubtitle =
      'Pause und Zeitübungen, wenn die App im Hintergrund ist, mit Hinweis am '
      'Ende';
  static const settingNotifyOpenSession = 'Training noch offen';
  static const settingNotifyOpenSessionSubtitle =
      '3 Stunden nach dem letzten Satz';
  static const settingNotifyRobot = 'Roboterkampf';
  static const settingNotifyRobotSubtitle =
      'Herausforderer nach dem Training und alles rund um deinen Roboter';
  static const settingNotifyStreak = 'Serie in Gefahr';
  static const settingNotifyStreakSubtitle =
      'Samstag 18 Uhr, wenn diese Woche noch kein Training war';
  static const settingCheckUpdates = 'Automatisch nach Updates suchen';
  static const settingCheckUpdatesSubtitle =
      'Bei jedem Öffnen der App, mit Benachrichtigung';
  static const settingBookingUrl = 'Buchungsseite';
  static const settingBookingUrlHint = 'https://…';
  static const errorBookingUrl =
      'Gib eine Adresse ein, die mit https:// beginnt.';
  static String updateAvailable(String version) =>
      'Neue Version $version verfügbar';
  static const updateOpen = 'Update ansehen';

  // Update page (1.2.2)
  static const updateTitle = 'Update';
  static String updateHeadline(String version) => 'body.fit() $version ist da';
  static String updateInstalled(String version) => 'Installiert: $version';
  static const updateDownload = 'APK herunterladen';
  static const updateOnGitHub = 'Auf GitHub ansehen';
  static const updateDownloadHint =
      'Die App lädt die APK nach Download/GymLog (die vorige wird gelöscht). '
      'Installieren musst du selbst – alle Trainings bleiben erhalten.';
  static const updateDownloading = 'Wird heruntergeladen …';
  static String updateProgress(String received, String total) =>
      '$received von $total MB';
  static String updateDownloaded(String file) =>
      'Gespeichert: Download/GymLog/$file';
  static const updateInstallHint =
      'Zum Installieren im Ordner GymLog die Datei antippen. Beim ersten Mal '
      'fragt Android, ob die Dateien-App Apps installieren darf: einmal '
      'erlauben, danach genügt das Antippen.';
  static const updateOpenFolder = 'Zur APK';
  static const updateDownloadedTitle = 'Update geladen';
  static const updateDownloadedBody =
      'Antippen führt zur APK im Ordner GymLog. Dort die Datei antippen und '
      'installieren.';
  static const updateDownloadFailed = 'Der Download hat nicht geklappt.';
  static String updateDownloadStale(String found) =>
      'GitHub hat noch die vorige Version ($found) geliefert; die Datei ist '
      'wieder gelöscht. In ein paar Minuten erneut versuchen.';
  static const updateStaleTitle = 'Update noch nicht bereit';
  static const updateStaleBody =
      'GitHub hat noch die vorige Version geliefert. In ein paar Minuten in '
      'der App erneut herunterladen.';
  static const updateDownloadInBrowser = 'Im Browser herunterladen';
  static const updateOpenFolderFailed =
      'Keine Dateien-App gefunden. Die APK liegt in Download/GymLog.';
  static const updateNoApk =
      'Die Release hat noch keine APK. Schau auf GitHub nach oder versuch es '
      'später noch einmal.';
  static const updateRetry = 'Erneut versuchen';
  static const releaseNotes = 'Neuerungen';
  static const releaseNotesDev = 'Testliste und Änderungen';
  static const releaseNotesEmpty = 'Keine Beschreibung.';
  static const releaseNotesLatest = 'Neuerungen der neuesten Version';
  static const releaseNotesLatestDev = 'Testliste und Änderungen (DEV)';
  static const releaseNotesHint = 'Antippen zum Aufklappen';
  static const checkForUpdates = 'Nach Updates suchen';
  static const checkForUpdatesHint = 'Antippen, um jetzt nachzusehen';
  static const checkingUpdates = 'Suche …';
  static String upToDate(String version) =>
      'Du hast die neueste Version ($version).';
  static const updateCheckFailed =
      'Keine Verbindung zu GitHub. Versuch es später noch einmal.';

  // Settings start page (1.2.1)
  static const settingsTrainingSubtitle =
      'Sätze, Pause, Steigerung, Pausentimer';
  static const settingsNotificationsSubtitle = 'Erinnerungen, Roboter, Updates';
  static const sectionBooking = 'Automatische Buchung';
  static const settingsBookingSubtitle = 'Buchungsseite';
  static const openInBrowser = 'Im Browser öffnen';
  static const bookingInfo =
      'Die Erinnerung am Vorabend hat den Knopf „Slot buchen“, der diese Seite '
      'öffnet.';
  static const settingsAppearanceSubtitle = 'Farbschema, Trainingsansicht';
  static const settingsDataSubtitle = 'Auto-Backup, Wiederherstellen, CSV';
  static const settingsAboutSubtitle =
      'Nach Updates suchen, Bug melden, Funktion wünschen';
  // Feedback (1.8.0)
  static const feedbackTitle = 'Feedback geben';
  static const settingsFeedbackSubtitle = 'Bug melden oder Funktion wünschen';
  static String feedbackKind(FeedbackKind k) => switch (k) {
    FeedbackKind.bug => 'Bug',
    FeedbackKind.feature => 'Funktionswunsch',
  };
  static String feedbackTextLabel(FeedbackKind k) => switch (k) {
    FeedbackKind.bug => 'Was ist passiert?',
    FeedbackKind.feature => 'Was wünschst du dir?',
  };
  static String feedbackTextHint(FeedbackKind k) => switch (k) {
    FeedbackKind.bug =>
      'Wo in der App, was hast du getan, was ist passiert, was hättest du '
          'erwartet?',
    FeedbackKind.feature =>
      'Was soll body.fit() können, und wofür brauchst du es?',
  };
  static const feedbackNoPersonalData = 'Bitte keine persönlichen Daten.';
  static String feedbackSentAlong(
    String version,
    String channel,
    String android,
  ) =>
      'Wird an das Feedback-Formular von body.fit() (Google) gesendet, mit '
      'App-Version $version ($channel)${android.isEmpty ? '' : ', $android'}.';
  static const feedbackSend = 'Senden';
  static const feedbackSending = 'Wird gesendet …';
  static const feedbackThanks = 'Danke! Dein Feedback ist angekommen.';
  static const feedbackFailed =
      'Senden hat nicht geklappt (kein Netz?). Der Text bleibt gespeichert – '
      'später erneut senden oder im Browser öffnen.';
  static const feedbackInBrowser = 'Im Browser öffnen';
  static const sectionReminders = 'Erinnerungen';
  static const sectionDuringTraining = 'Während des Trainings';
  static const sectionUpdates = 'Updates';
  static const sectionBackup = 'Backup';
  static const sectionExport = 'Export';
  static const sectionDefaults = 'Standardwerte';
  static const sectionRestTimer = 'Pause und Display';
  static const planNameLabel = 'Name';
  static const planMore = 'Plan';
  static const noPlansYet =
      'Noch kein Trainingsplan. Lege deinen ersten Plan an, z. B. '
      '„Oberkörper“ oder „Spontan“.';
  static const createFirstPlan = 'Plan anlegen';

  // Plans: training days
  static const planSchedule = 'Trainingstage';
  static const planActive = 'Aktiv';
  static const planActiveSubtitle =
      'Wird gerade trainiert: Erinnerungen an diesen Tagen. Inaktive Pläne '
      'sind ausgegraut.';
  static const weekdays = [
    'Montag',
    'Dienstag',
    'Mittwoch',
    'Donnerstag',
    'Freitag',
    'Samstag',
    'Sonntag',
  ];
  static const changeTime = 'Uhrzeit ändern';
  static const noTrainingDays = 'Keine festen Trainingstage';
  static const planInactive = 'inaktiv';

  /// Motivational lines for the reminder before a training (1.2.0).
  static const motivation = [
    'Keine Ausreden, du faule Sau. Die Hanteln warten nicht.',
    'Nicht nur LLMs wollen trainiert werden. Heute bist du dran.',
    'Deine Muskeln haben einen Pull Request gestellt. Approve it.',
    'Gradient Descent gilt auch fürs Bauchfett: ein Schritt nach dem anderen.',
    'Overfitting aufs Sofa erkannt. Mehr Trainingsdaten nötig!',
    'Your body called. It wants more than 2 FPS.',
    'Skip leg day? Segmentation fault (core dumped).',
    'Hardware-Upgrade fällig. Bitte im Studio abholen.',
    'Kein Training ist wie Code ohne Tests: rächt sich später.',
    'Torque it up! Deine Aktuatoren brauchen Last.',
    'Wer rastet, der rostet. Frag mal die alten Industrieroboter.',
    'Dein Sofa hat 99 % Uptime. Zeit für einen geplanten Ausfall.',
    'Loss Function: Ausreden. Minimiere sie.',
    'sudo make me strong – funktioniert nur im Studio.',
    'while (alive) { train(); } – heute kein break.',
    'Muskelkater ist nur ein Warning, kein Error.',
    'Error 404: Motivation not found. Zum Glück gibt es Disziplin.',
    'Your neural net is fine. Your glutes need backprop.',
    'Kein Roboter wird im Standby-Modus stärker.',
    'Die KI kann dir viel abnehmen. Die Klimmzüge nicht.',
    'Echtzeit-Anforderung: Training startet bald. Keine Latenz!',
    'Deine Endeffektoren vermissen die Langhantel.',
    'Reinforcement Learning live: Reward ist der Pump.',
    'Du bist kein Embedded-System. Du darfst mehr als 3 Watt verbrauchen.',
    'Merge-Konflikt zwischen Couch und Gym? Gym gewinnt.',
    'Kalibrierung abgeschlossen. Jetzt fehlt nur noch die Last.',
    'Faul rumliegen kann jeder Staubsaugerroboter. Du kannst mehr.',
    'Deploy to production: dein Bizeps. Heute.',
    'Low battery? Das Studio ist deine Ladestation.',
    'Attention is all you need – und ein bisschen Eisen.',
    'Schwach sein ist ein Bug. Training ist der Fix.',
    'Your gains are not going to train themselves. Not even with GPUs.',
    // 1.8.1: more lines, shown one after the other.
    'Heute kein Ruhemodus. Dein Firmware-Update heißt Training.',
    "git commit -m 'Training erledigt' – fehlt nur noch der Inhalt.",
    'Dein Puls wartet auf Input. Liefere ihn im Studio.',
    'Muskeln skalieren nicht horizontal. Nur durch Last.',
    'Kein Cloud-Service der Welt hebt deine Gewichte für dich.',
    'Ping von deinen Muskeln: Timeout droht. Bitte antworten.',
    'Rost ist bei Robotern ein Wartungsfehler. Bei dir auch.',
    'Mehr Epochen, weniger Ausreden: heute ist eine davon.',
    'Dein Körper ist das einzige System ohne Ersatzteil-Lager.',
    'Batch Size heute: drei Sätze. Learning Rate: maximal.',
    'Kaffee ist kein Pre-Workout-Ersatz für Disziplin. Los.',
    'Das Studio hat 0 % Downtime. Deine Ausreden 100 %.',
    'Servomotoren brauchen Strom, du brauchst Eisen.',
    'Kein Benchmark ohne Bankdrücken.',
    'Stack Overflow kennt keine Antwort auf Faulheit. Training schon.',
    'Dein innerer Roboter fordert ein Kraft-Upgrade an.',
    'Heute wird nicht gescrollt, heute wird gehoben.',
    'Garbage Collection für schlechte Laune: einmal Training, bitte.',
    'Wer heute trainiert, muss morgen nicht refactoren.',
    'Push to main: deine Brust. Pull Request: dein Rücken.',
    'Das Sofa hat genug Trainingsdaten von dir gesammelt.',
    'Ein Satz mehr ist kein Overhead, sondern ein Feature.',
    'Unit Test für deinen Willen: geh ins Studio und bestehe ihn.',
    'Auch der beste Algorithmus braucht Wiederholungen.',
    'Bewegung ist das beste Debugging für den Kopf.',
    'Deine Gelenke sind Lager. Lager wollen bewegt werden.',
    'Keine Panik, nur Progressive Overload.',
    'Latenz zwischen Plan und Studio: bitte minimieren.',
    'Dein Streak hat Hunger. Füttere ihn.',
    'Heute ist kein Rest Day. Der Kalender hat es geprüft.',
    'Die Hantel ist geduldig. Aber nicht ewig.',
    'Systemstart in einer Stunde: Aufwärmen nicht vergessen.',
  ];
}
