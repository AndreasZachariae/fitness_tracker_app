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
import '../../widgets/snackbars.dart';
import 'robot_card.dart';
import 'robot_fight.dart';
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
    final request = codeRequest(context, ref, code, BattleKind.nfc);
    if (request == null) return;
    unawaited(_exchange.nfcStop());
    final router = GoRouter.of(context);
    router.pop();
    unawaited(router.push(AppRoutes.battle, extra: request));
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

/// "QR-Code" (2.0.0, docs/ROBOTER.md §5.1/5.2): the own robot code as QR
/// code and text, to copy, share or scan; below, scanning the other robot or
/// typing in a code sent by message.
class RobotCodePage extends ConsumerStatefulWidget {
  const RobotCodePage({super.key});

  @override
  ConsumerState<RobotCodePage> createState() => _RobotCodePageState();
}

class _RobotCodePageState extends ConsumerState<RobotCodePage> {
  final _entered = TextEditingController();

  @override
  void dispose() {
    _entered.dispose();
    super.dispose();
  }

  Future<void> _fight(String other, BattleKind kind) async {
    if (other.trim().isEmpty) return;
    final request = codeRequest(context, ref, other, kind);
    if (request != null) await context.push(AppRoutes.battle, extra: request);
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
    return Scaffold(
      appBar: AppBar(title: const Text(S.robotCodeTitle)),
      body: code == null
          ? const SizedBox.shrink()
          : ListView(
              key: const ValueKey('robot-code-list'),
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: Container(
                    key: const ValueKey('robot-qr'),
                    // Always dark on white with a quiet zone: scanners need it.
                    color: Colors.white,
                    padding: const EdgeInsets.all(16),
                    child: SizedBox.square(
                      dimension: 240,
                      child: CustomPaint(painter: QrPainter(code)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SelectableText(
                  code,
                  key: const ValueKey('robot-code-text'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.copy),
                      label: const Text(S.robotCopy),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: code));
                        if (context.mounted) {
                          showMessage(context, S.robotCopied);
                        }
                      },
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('robot-code-share'),
                      icon: const Icon(Icons.share),
                      label: const Text(S.robotShare),
                      onPressed: _share,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  S.robotCodeExplain,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  key: const ValueKey('robot-code-scan'),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text(S.robotScanCode),
                  onPressed: () async {
                    final other = await ref
                        .read(robotExchangeProvider)
                        .scanQr();
                    if (other == null || !mounted) return;
                    await _fight(other, BattleKind.qr);
                  },
                ),
                const SizedBox(height: 24),
                Text(S.robotEnterCode, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('robot-code-field'),
                  controller: _entered,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.go,
                  onSubmitted: (v) => _fight(v, BattleKind.textCode),
                  decoration: InputDecoration(
                    hintText: S.robotEnterCodeHint,
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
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
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.tonalIcon(
                    key: const ValueKey('robot-code-fight'),
                    icon: const SwordsIcon(),
                    label: const Text(S.robotFight),
                    onPressed: () => _fight(_entered.text, BattleKind.textCode),
                  ),
                ),
              ],
            ),
    );
  }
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
