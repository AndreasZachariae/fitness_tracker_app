import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr/qr.dart';

import '../../core/clock.dart';
import '../../core/l10n/strings_de.dart';
import '../../core/offscreen.dart';
import '../../core/platform.dart';
import '../../core/robot_exchange.dart';
import '../../core/router.dart';
import '../../data/providers.dart';
import '../../domain/models/models.dart';
import '../../domain/robot/battle.dart';
import '../../domain/robot/robot_code.dart';
import '../../domain/robot/robot_share.dart';
import '../../domain/robot/snapshot.dart';
import '../../widgets/snackbars.dart';
import 'battle_page.dart' show BattleRequest;
import 'duel_page.dart';
import 'robot_card.dart';
import 'robot_fight.dart';
import 'stat_icons.dart';

/// "Handys aneinander" (2.0.0, docs/ROBOTER.md §5.3): this phone is ready
/// at once (answers as an NFC card with its robot code); "Ich scanne" reads
/// the other phone instead. NFC stops when the page closes.
///
/// One touch swaps both robots (fifteenth phone test: no second touch, no
/// minute to adjust any more): both phones show the opponent and the same
/// coin flip, then "Kämpfen" plays the same battle on both.
class NfcExchangePage extends ConsumerStatefulWidget {
  const NfcExchangePage({super.key});

  @override
  ConsumerState<NfcExchangePage> createState() => _NfcExchangePageState();
}

class _NfcExchangePageState extends ConsumerState<NfcExchangePage> {
  late final RobotExchange _exchange = ref.read(robotExchangeProvider);
  StreamSubscription<String>? _received;
  late final AppLifecycleListener _lifecycle;
  NfcStatus? _status;
  bool _scanning = false;

  // The duel after the touch: both codes as swapped, fixed.
  String? _ownCode;
  RobotSnapshot? _own;
  String? _otherCode;
  DecodedRobot? _other;
  CoinFlip? _flip;
  bool _flipDone = false;

  bool get _duel => _flip != null;

  @override
  void initState() {
    super.initState();
    _received = _exchange.received.listen(_onCode);
    // NFC switched on in the settings: arm when back.
    _lifecycle = AppLifecycleListener(onResume: _arm);
    unawaited(_arm());
  }

  @override
  void dispose() {
    unawaited(_received?.cancel());
    _lifecycle.dispose();
    unawaited(_exchange.nfcStop());
    super.dispose();
  }

  Future<void> _arm() async {
    if (_duel) return;
    final status = await _exchange.nfcStatus();
    if (!mounted) return;
    setState(() => _status = status);
    final code = ownFighter(ref)?.code;
    if (code == null || !status.supported || !status.enabled) return;
    if (_scanning) {
      await _exchange.nfcScan(code);
    } else {
      await _exchange.nfcReady(code);
    }
  }

  Future<void> _toggle() async {
    setState(() => _scanning = !_scanning);
    await _arm();
  }

  void _onCode(String received) {
    if (!mounted || _duel) return;
    final code = findRobotCode(received) ?? received.trim();
    final own = ownFighter(ref);
    if (own == null) return;
    final DecodedRobot other;
    try {
      other = decodeRobot(code);
    } on RobotCodeException catch (e) {
      showMessage(context, S.robotCodeError(e.error));
      return;
    }
    unawaited(_exchange.nfcStop());
    final today = LocalDate.fromDateTime(ref.read(clockProvider).now());
    setState(() {
      _ownCode = own.code;
      _own = own.robot;
      _otherCode = code;
      _other = other;
      _flip = coinFlip(
        own: own.robot,
        ownCode: own.code,
        other: other.robot,
        otherCode: code,
        day: today.toIsoString(),
      );
    });
  }

  /// Both phones play the battle of the swapped codes.
  void _fight() {
    final ownCode = _ownCode!;
    final otherCode = _otherCode!;
    final other = _other!;
    final today = LocalDate.fromDateTime(ref.read(clockProvider).now());
    final ownIndex = isFirstFighter(ownCode, otherCode) ? 0 : 1;
    final first = _flip!.ownStarts ? ownIndex : 1 - ownIndex;
    final request = BattleRequest(
      own: _own!,
      ownCode: ownCode,
      opponent: other.robot,
      opponentCode: otherCode,
      seed: seedWithStarter(
        battleSeed(ownCode, otherCode, today.toIsoString()),
        first,
      ),
      first: first,
      kind: BattleKind.nfc,
      otherRules: other.rulesVersion != battleRulesVersion,
    );
    unawaited(
      GoRouter.of(context).pushReplacement(AppRoutes.battle, extra: request),
    );
  }

  Widget _duelBody(BuildContext context) {
    final theme = Theme.of(context);
    final flip = _flip!;
    final other = _other!.robot;
    final own = ref.watch(loadoutProvider);
    return ListView(
      key: const ValueKey('nfc-duel'),
      padding: const EdgeInsets.all(16),
      children: [
        OpponentCard(robot: other),
        if (own != null) ...[
          const SizedBox(height: 16),
          OwnProgram(loadout: own),
        ],
        const SizedBox(height: 20),
        InitiativeFlip(
          flip: flip,
          own: _own!,
          other: other,
          onDone: () => setState(() => _flipDone = true),
        ),
        const SizedBox(height: 12),
        AnimatedOpacity(
          opacity: _flipDone ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: Text(
            flip.ownStarts ? S.duelYouStart : S.duelOtherStarts(other.name),
            key: const ValueKey('duel-result'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_flipDone)
          FilledButton.icon(
            key: const ValueKey('nfc-fight'),
            icon: const SwordsIcon(),
            label: const Text(S.robotFight),
            onPressed: _fight,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = _status;
    if (_duel) {
      return Scaffold(
        appBar: AppBar(title: const Text(S.robotNfcTitle)),
        body: _duelBody(context),
      );
    }
    final Widget body;
    if (status == null) {
      body = const SizedBox.shrink();
    } else if (!status.supported) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(S.robotNfcUnsupported, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.go(AppRoutes.robotCode),
            child: const Text(S.robotShowCode),
          ),
        ],
      );
    } else if (!status.enabled) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(S.robotNfcOff, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey('nfc-settings'),
            onPressed: _exchange.openNfcSettings,
            child: const Text(S.robotNfcTurnOn),
          ),
        ],
      );
    } else {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _scanning ? S.robotNfcScanning : S.robotNfcReady,
            key: const ValueKey('nfc-status'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          if (_scanning) const LinearProgressIndicator(),
          const SizedBox(height: 24),
          OutlinedButton(
            key: const ValueKey('nfc-toggle'),
            onPressed: _toggle,
            child: Text(_scanning ? S.robotNfcBackToReady : S.robotNfcScan),
          ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text(S.robotNfcTitle)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.nfc, size: 96, color: theme.colorScheme.primary),
              const SizedBox(height: 24),
              body,
            ],
          ),
        ),
      ),
    );
  }
}

/// "QR-Code" (2.0.0; fourteenth phone test: a page of its own again, NFC
/// has one too): the own QR code big on top, below "Scannen", "Teilen" and
/// "Kopieren" and a field for a sent code. Every code leads to a preview of
/// the opponent first.
class RobotCodePage extends ConsumerStatefulWidget {
  const RobotCodePage({super.key});

  @override
  ConsumerState<RobotCodePage> createState() => _RobotCodePageState();
}

class _RobotCodePageState extends ConsumerState<RobotCodePage> {
  final _entered = TextEditingController();

  @override
  void initState() {
    super.initState();
    // The clear button shows only with text.
    _entered.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _entered.dispose();
    super.dispose();
  }

  Future<void> _preview(String other, BattleKind kind) async {
    if (other.trim().isEmpty) return;
    await openOpponent(context, other, kind);
  }

  bool _sharing = false;

  /// The picture drawn in advance in the web app (2.2.0): Safari opens the
  /// share sheet only right after the tap, not after drawing it.
  ({String code, Uint8List png})? _card;

  Future<Uint8List> _renderCard(
    ({RobotSnapshot robot, String code}) own,
    Brightness brightness,
  ) => ref.read(pngRendererProvider)(
    RobotCard(
      robot: own.robot,
      appName: S.appName,
      streak: ref.read(robotStatusProvider)?.streak,
    ),
    size: robotCardSize,
    pixelRatio: 3,
    brightness: brightness,
  );

  Future<void> _prepareCard() async {
    final own = ownFighter(ref);
    if (own == null || _card?.code == own.code) return;
    try {
      final png = await _renderCard(own, Theme.of(context).brightness);
      if (mounted) _card = (code: own.code, png: png);
    } on Object {
      // Drawn on tap then.
    }
  }

  /// The robot card as a picture with the code as text (2.0.0); only the
  /// text if the picture cannot be made.
  Future<void> _share() async {
    final own = ownFighter(ref);
    if (own == null || _sharing) return;
    _sharing = true;
    final exchange = ref.read(robotExchangeProvider);
    // Only the code: easy to copy (eighth phone test); the picture says
    // where it goes.
    final text = own.code;
    final brightness = Theme.of(context).brightness;
    try {
      final ready = _card;
      final png = ready != null && ready.code == own.code
          ? ready.png
          : await _renderCard(own, brightness);
      await exchange.shareCard(png, text);
    } on Object {
      try {
        await exchange.shareText(text);
      } on Object {
        if (mounted) showMessage(context, S.robotShareFailed);
      }
    } finally {
      _sharing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final code = ownFighter(ref)?.code;
    final features = ref.watch(platformFeaturesProvider);
    if (features.isWeb && code != null && _card?.code != code) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_prepareCard());
      });
    }
    Widget action(
      String key,
      IconData icon,
      String label,
      VoidCallback onPressed,
    ) => Expanded(
      child: OutlinedButton.icon(
        key: ValueKey(key),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
        icon: Icon(icon),
        // Small phones: smaller, never cut off.
        label: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
        onPressed: onPressed,
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text(S.robotQr)),
      body: code == null
          ? const SizedBox.shrink()
          : ListView(
              key: const ValueKey('robot-code-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                // The own code big on top (as in 2.0.0), below the rows.
                LayoutBuilder(
                  builder: (context, box) {
                    final qr = (box.maxWidth - 48).clamp(160.0, 260.0);
                    return Center(
                      child: Container(
                        key: const ValueKey('robot-qr'),
                        // Always dark on white with a quiet zone: scanners
                        // need it.
                        color: Colors.white,
                        padding: const EdgeInsets.all(12),
                        child: SizedBox.square(
                          dimension: qr - 24,
                          child: CustomPaint(painter: QrPainter(code)),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                SelectableText(
                  code,
                  key: const ValueKey('robot-code-text'),
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    // Without the scanner of the Play services (web app,
                    // 2.2.0) the code is shared or typed.
                    if (features.qrScanner) ...[
                      action(
                        'robot-code-scan',
                        Icons.qr_code_scanner,
                        S.robotScanShort,
                        () async {
                          final String? other;
                          try {
                            other = await ref
                                .read(robotExchangeProvider)
                                .scanQr();
                          } on ScanException catch (e) {
                            if (context.mounted) {
                              showMessage(
                                context,
                                S.robotScanProblem(e.problem, e.errorCode),
                              );
                            }
                            return;
                          }
                          if (other == null || !mounted) return;
                          await _preview(other, BattleKind.qr);
                        },
                      ),
                      const SizedBox(width: 8),
                    ],
                    action(
                      'robot-code-share',
                      Icons.share,
                      S.robotShare,
                      _share,
                    ),
                    const SizedBox(width: 8),
                    action(
                      'robot-code-copy',
                      Icons.copy,
                      S.robotCopy,
                      () async {
                        await Clipboard.setData(ClipboardData(text: code));
                        if (context.mounted) {
                          showMessage(context, S.robotCopied);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(S.robotEnterCode, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: TextField(
                          key: const ValueKey('robot-code-field'),
                          controller: _entered,
                          maxLines: 1,
                          textInputAction: TextInputAction.go,
                          onSubmitted: (v) => _preview(v, BattleKind.textCode),
                          decoration: InputDecoration(
                            hintText: S.robotEnterCodeHint,
                            border: const OutlineInputBorder(),
                            // Empty: paste; with text: a round arrow empties
                            // the field at once (fourteenth phone test).
                            suffixIcon: _entered.text.isEmpty
                                ? IconButton(
                                    key: const ValueKey('robot-code-paste'),
                                    icon: const Icon(Icons.content_paste),
                                    tooltip: S.robotPaste,
                                    onPressed: () async {
                                      final clip = await Clipboard.getData(
                                        Clipboard.kTextPlain,
                                      );
                                      final text = clip?.text?.trim() ?? '';
                                      if (text.isNotEmpty) _entered.text = text;
                                    },
                                  )
                                : IconButton(
                                    key: const ValueKey('robot-code-clear'),
                                    icon: const Icon(Icons.replay),
                                    tooltip: S.robotClearCode,
                                    onPressed: _entered.clear,
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        key: const ValueKey('robot-code-fight'),
                        icon: const SwordsIcon(),
                        label: const Text(S.robotFight),
                        onPressed: () =>
                            _preview(_entered.text, BattleKind.textCode),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

/// The robot of another phone before the battle (2.0.0, eleventh phone
/// test): its values, program and modules, with "Programm anpassen" and
/// "Kämpfen" – the battle does not start at once.
class OpponentPage extends ConsumerWidget {
  const OpponentPage({required this.code, required this.kind, super.key});

  final String code;
  final BattleKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DecodedRobot decoded;
    try {
      decoded = decodeRobot(findRobotCode(code) ?? code);
    } on RobotCodeException catch (e) {
      return Scaffold(
        appBar: AppBar(title: const Text(S.robotOpponent)),
        body: Center(child: Text(S.robotCodeError(e.error))),
      );
    }
    final other = decoded.robot;
    final own = ref.watch(loadoutProvider);
    return Scaffold(
      appBar: AppBar(title: const Text(S.robotOpponent)),
      body: ListView(
        key: const ValueKey('opponent-list'),
        padding: const EdgeInsets.all(16),
        children: [
          OpponentCard(robot: other),
          if (own != null) ...[
            const SizedBox(height: 20),
            OwnProgram(loadout: own),
          ],
          const SizedBox(height: 24),
          AdjustButtons(
            adjustKey: const ValueKey('opponent-program'),
            onAdjust: () => context.push(AppRoutes.robotProgram),
            main: FilledButton.icon(
              key: const ValueKey('opponent-fight'),
              icon: const SwordsIcon(),
              label: const Text(S.robotFight),
              onPressed: () {
                // With the program as it is now.
                final request = codeRequest(context, ref, code, kind);
                if (request != null) {
                  GoRouter.of(context)
                      .pushReplacement(AppRoutes.battle, extra: request);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens the preview of the robot of [code], or explains why the code
/// cannot be used.
Future<void> openOpponent(
  BuildContext context,
  String code,
  BattleKind kind,
) async {
  final clean = findRobotCode(code) ?? code.trim();
  try {
    decodeRobot(clean);
  } on RobotCodeException catch (e) {
    showMessage(context, S.robotCodeError(e.error));
    return;
  }
  await context.push(AppRoutes.robotOpponent, extra: (code: clean, kind: kind));
}

/// Paints [data] as a QR code (black modules on the canvas).
class QrPainter extends CustomPainter {
  QrPainter(this.data)
    : _image = QrImage(
        QrCode(
          payload: QrPayload.fromString(data),
          errorCorrectLevel: QrErrorCorrectLevel.medium,
        ),
      );

  final String data;
  final QrImage _image;

  @override
  void paint(Canvas canvas, Size size) {
    final n = _image.moduleCount;
    final unit = size.shortestSide / n;
    final paint = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (_image.isDark(y, x)) {
          canvas.drawRect(
            Rect.fromLTWH(x * unit, y * unit, unit + 0.5, unit + 0.5),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(QrPainter old) => old.data != data;
}
