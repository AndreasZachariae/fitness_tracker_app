import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/core/robot_exchange.dart';

/// The QR scanner of the Play services failed silently (2.2.1); now every
/// error of the scanner channel becomes a [ScanException] with a reason.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('de.gymlog.app/scanner');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void answer(Object? Function() handler) =>
      messenger.setMockMethodCallHandler(channel, (call) async => handler());

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Future<Object?> scan() async {
    try {
      return await MethodChannelRobotExchange().scanQr();
    } on ScanException catch (e) {
      return e;
    }
  }

  test('a scanned code and a cancelled scan', () async {
    answer(() => 'BF7-code');
    expect(await scan(), 'BF7-code');
    answer(() => null);
    expect(await scan(), isNull);
  });

  test('errors become reasons', () async {
    answer(() => throw PlatformException(code: 'loading'));
    expect((await scan() as ScanException).problem, ScanProblem.loading);

    answer(() => throw PlatformException(code: 'scan', details: 202));
    expect((await scan() as ScanException).problem, ScanProblem.camera);

    answer(() => throw PlatformException(code: 'scan', details: 207));
    expect(
      (await scan() as ScanException).problem,
      ScanProblem.playServicesOld,
    );

    answer(() => throw PlatformException(code: 'scan', details: 200));
    final other = await scan() as ScanException;
    expect(other.problem, ScanProblem.unavailable);
    expect(other.errorCode, 200);

    // A scanner that is already open: nothing to say.
    answer(() => throw PlatformException(code: 'scan', details: 204));
    expect(await scan(), isNull);
  });

  test('the messages name the reason', () {
    expect(
      S.robotScanProblem(ScanProblem.camera, null),
      contains('Google Play-Dienste > Berechtigungen > Kamera'),
    );
    expect(
      S.robotScanProblem(ScanProblem.unavailable, 200),
      contains('(Fehler 200)'),
    );
    expect(
      S.robotScanProblem(ScanProblem.unavailable, null),
      isNot(contains('Fehler')),
    );
  });
}
