import 'package:use_cases/use_cases.dart';

/// Default adapter for a target without a native scanner.
final class PlatformTicketScanner implements TicketScanner {
  const PlatformTicketScanner();

  @override
  Future<TicketScanResult> scan() async => const TicketScannerUnavailable();
}
