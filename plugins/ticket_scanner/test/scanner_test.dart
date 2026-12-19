import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ticket_scanner/src/scanner.g.dart';
import 'package:ticket_scanner/ticket_scanner.dart';
import 'package:use_cases/use_cases.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('an unsupported platform returns the fallback through the shared port', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    expect(await const PlatformTicketScanner().scan(), isA<TicketScannerUnavailable>());
  });

  test('Android replies pass through the generated channel to the shared port', () async {
    const scanner = PlatformTicketScanner();
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final channel = BasicMessageChannel<Object?>(
      'dev.flutter.pigeon.ticket_scanner.ScannerApi.scan',
      ScannerApi.pigeonChannelCodec,
    );
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    addTearDown(() => messenger.setMockDecodedMessageHandler<Object?>(channel, null));
    for (final (reply, expected) in [
      (
        ScanReply(status: ScanStatus.scanned, code: 'T20-t-02'),
        isA<TicketScanned>().having((r) => r.code, 'code', 'T20-t-02'),
      ),
      (ScanReply(status: ScanStatus.cancelled), isA<TicketScanCancelled>()),
      (ScanReply(status: ScanStatus.permissionDenied), isA<TicketScanPermissionDenied>()),
      (ScanReply(status: ScanStatus.unavailable), isA<TicketScannerUnavailable>()),
    ]) {
      messenger.setMockDecodedMessageHandler<Object?>(channel, (_) async => [reply]);
      expect(await scanner.scan(), expected);
    }
  }, skip: kIsWeb);
}
