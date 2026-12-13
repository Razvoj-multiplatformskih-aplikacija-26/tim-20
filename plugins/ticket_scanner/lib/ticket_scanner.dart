import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:use_cases/use_cases.dart';

import 'src/scanner.g.dart';

final class PlatformTicketScanner implements TicketScanner {
  const PlatformTicketScanner();

  @override
  Future<TicketScanResult> scan() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return const TicketScannerUnavailable();
    try {
      final reply = await ScannerApi().scan();
      return switch (reply.status) {
        ScanStatus.scanned when reply.code?.isNotEmpty ?? false => TicketScanned(reply.code!),
        ScanStatus.permissionDenied => const TicketScanPermissionDenied(),
        ScanStatus.cancelled => const TicketScanCancelled(),
        _ => const TicketScannerUnavailable(),
      };
    } on MissingPluginException {
      return const TicketScannerUnavailable();
    } on PlatformException {
      return const TicketScannerUnavailable();
    }
  }
}
