/// Device capability used to read a ticket QR code.
abstract interface class TicketScanner {
  Future<TicketScanResult> scan();
}

sealed class TicketScanResult {
  const TicketScanResult();
}

final class TicketScanned extends TicketScanResult {
  const TicketScanned(this.code);

  final String code;
}

final class TicketScanCancelled extends TicketScanResult {
  const TicketScanCancelled();
}

final class TicketScanPermissionDenied extends TicketScanResult {
  const TicketScanPermissionDenied();
}

final class TicketScannerUnavailable extends TicketScanResult {
  const TicketScannerUnavailable();
}
