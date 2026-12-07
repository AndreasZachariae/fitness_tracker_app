import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr/qr.dart';

import '../../core/l10n/strings_de.dart';
import '../../core/offscreen.dart';
import '../../core/robot_exchange.dart';
import '../../core/router.dart';
import '../../data/providers.dart';
import '../../domain/models/models.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/regions.dart';
import '../../domain/robot/robot_code.dart';
import '../../domain/robot/robot_share.dart';
import '../../widgets/snackbars.dart';
import 'loadout_icons.dart';
import 'robot_card.dart';
import 'robot_fight.dart';
import 'robot_page.dart' show ProgramTile;
import 'robot_sprite_view.dart';
import 'stat_icons.dart';

/// "Handys aneinander" (2.0.0, docs/ROBOTER.md §5.3): this phone is ready
/// at once (answers as an NFC card with its robot code); "Ich scanne" reads
/// the other phone instead. One touch swaps both codes and both phones start
/// the same battle. NFC stops when the page closes.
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
  String? _code;

  @override
  void initState() {
    super.initState();
    _code = ownFighter(ref)?.code;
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
    final status = await _exchange.nfcStatus();
    if (!mounted) return;
    setState(() => _status = status);
    final code = _code;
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

  void _onCode(String code) {
    if (!mounted) return;
    // The preview first (eleventh phone test): look, adjust, then fight.
    unawaited(_exchange.nfcStop());
    final router = GoRouter.of(context);
    router.pop();
    unawaited(
      router.push(
        AppRoutes.robotOpponent,
        extra: (code: code.trim(), kind: BattleKind.nfc),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = _status;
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

/// "Gegen Freunde" on one screen (2.0.0, eleventh phone test): the own QR
/// code with "Scannen", "NFC", "Teilen" and "Kopieren" next to it, below a
/// field for a sent code. Every code leads to a preview of the opponent
/// first.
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
      final png = await ref.read(pngRendererProvider)(
        RobotCard(
          robot: own.robot,
          appName: S.appName,
          streak: ref.read(robotStatusProvider)?.streak,
        ),
        size: robotCardSize,
        pixelRatio: 3,
        brightness: brightness,
      );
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
    Widget action(
      String key,
      IconData icon,
      String label,
      VoidCallback onPressed,
    ) => SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        key: ValueKey(key),
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        icon: Icon(icon),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        onPressed: onPressed,
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text(S.robotVersus)),
      body: code == null
          ? const SizedBox.shrink()
          : ListView(
              key: const ValueKey('robot-code-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                LayoutBuilder(
                  builder: (context, box) {
                    final qr = (box.maxWidth * 0.5).clamp(140.0, 220.0);
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          key: const ValueKey('robot-qr'),
                          // Always dark on white with a quiet zone: scanners
                          // need it.
                          color: Colors.white,
                          padding: const EdgeInsets.all(10),
                          child: SizedBox.square(
                            dimension: qr - 20,
                            child: CustomPaint(painter: QrPainter(code)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            children: [
                              action(
                                'robot-code-scan',
                                Icons.qr_code_scanner,
                                S.robotScanShort,
                                () async {
                                  final other = await ref
                                      .read(robotExchangeProvider)
                                      .scanQr();
                                  if (other == null || !mounted) return;
                                  await _preview(other, BattleKind.qr);
                                },
                              ),
                              const SizedBox(height: 8),
                              action(
                                'robot-code-nfc',
                                Icons.nfc,
                                S.robotNfcShort,
                                () => context.push(AppRoutes.robotNfc),
                              ),
                              const SizedBox(height: 8),
                              action(
                                'robot-code-share',
                                Icons.share,
                                S.robotShare,
                                _share,
                              ),
                              const SizedBox(height: 8),
                              action(
                                'robot-code-copy',
                                Icons.copy,
                                S.robotCopy,
                                () async {
                                  await Clipboard.setData(
                                    ClipboardData(text: code),
                                  );
                                  if (context.mounted) {
                                    showMessage(context, S.robotCopied);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 6),
                SelectableText(
                  code,
                  key: const ValueKey('robot-code-text'),
                  maxLines: 1,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                Text(S.robotEnterCode, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Row(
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
                          isDense: true,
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
                                  icon: const Icon(Icons.clear),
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
    final theme = Theme.of(context);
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
          Card(
            key: const ValueKey('opponent-card'),
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    other.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RobotSpriteView(robot: other, width: 96),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RobotValues(robot: other, spacing: 10),
                            if (other.passives.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              LoadoutIcons(
                                program: const [],
                                passives: other.passives,
                                size: 20,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Its program with damage and healing: its strength.
                  _ProgramRow(
                    key: const ValueKey('opponent-program-row'),
                    program: other.program,
                    values: programValues(
                      other.program,
                      other.strengths,
                      other.mods,
                    ),
                    mods: other.mods,
                  ),
                ],
              ),
            ),
          ),
          if (own != null) ...[
            const SizedBox(height: 20),
            Text(S.robotYourProgram, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            _ProgramRow(
              program: own.program,
              values: own.values,
              mods: own.mods,
            ),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('opponent-program'),
                  icon: const Icon(Icons.tune),
                  label: const Text(S.robotAdjustProgram),
                  onPressed: () => context.push(AppRoutes.robotProgram),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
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
        ],
      ),
    );
  }
}

/// Six actions as tiles with their damage or healing.
class _ProgramRow extends StatelessWidget {
  const _ProgramRow({
    required this.program,
    required this.values,
    this.mods = const {},
    super.key,
  });

  final List<RobotAction?> program;
  final List<int?> values;
  final Map<RobotRegion, AttackMod> mods;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (i, a) in program.indexed) ...[
        if (i > 0) const SizedBox(width: 6),
        Expanded(
          child: ProgramTile(action: a, value: values[i], mod: mods[a?.region]),
        ),
      ],
    ],
  );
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
