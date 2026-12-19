import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/scanner.g.dart',
    kotlinOut: 'android/src/main/kotlin/rs/raf/tim20/ticket_scanner/ScannerApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'rs.raf.tim20.ticket_scanner'),
  ),
)
enum ScanStatus { scanned, cancelled, permissionDenied, unavailable }

class ScanReply {
  ScanReply(this.status, this.code);
  ScanStatus status;
  String? code;
}

@HostApi()
abstract class ScannerApi {
  @async
  ScanReply scan();
}
