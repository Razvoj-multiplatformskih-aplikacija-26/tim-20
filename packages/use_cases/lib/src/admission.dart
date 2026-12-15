import 'package:domain/domain.dart';

import 'clock.dart';
import 'ports/admission_feed.dart';
import 'ports/ticket_scanner.dart';

final class WatchAdmissionEvents {
  const WatchAdmissionEvents({required this.feed});

  final AdmissionFeed feed;

  Stream<AdmissionEvents?> call() => feed.watchEvents();
}

final class RefreshAdmissionEvents {
  const RefreshAdmissionEvents({required this.feed});

  final AdmissionFeed feed;

  Future<void> call() => feed.refreshEvents();
}

final class WatchAdmissionRoster {
  const WatchAdmissionRoster({required this.feed});

  final AdmissionFeed feed;

  Stream<AdmissionSnapshot?> call(EventId eventId) => feed.watch(eventId);
}

final class RefreshAdmissionRoster {
  const RefreshAdmissionRoster({required this.feed});

  final AdmissionFeed feed;

  Future<void> call(EventId eventId) => feed.refresh(eventId);
}

final class WatchAdmissionQueue {
  const WatchAdmissionQueue({required this.feed});

  final AdmissionFeed feed;

  Stream<AdmissionQueue> call() => feed.watchQueue();
}

final class SendAdmissions {
  const SendAdmissions({required this.feed});

  final AdmissionFeed feed;

  Future<void> call() => feed.send();
}

final class AcknowledgeAdmissionRejection {
  const AcknowledgeAdmissionRejection({required this.feed});

  final AdmissionFeed feed;

  Future<void> call(String key) => feed.acknowledge(key);
}

final class ScanTicket {
  const ScanTicket({required this.scanner});

  final TicketScanner scanner;

  Future<TicketScanResult> call() => scanner.scan();
}

/// Checks the ticket against the roster on the device and queues the admission; the server decides again later.
final class RecordAdmission {
  const RecordAdmission({required this.feed, required this.clock});

  final AdmissionFeed feed;
  final Clock clock;

  Future<Result<AdmissionTicket>> call(AdmissionRoster roster, {required TicketId id, required User by}) =>
      _record(roster, roster.tickets.where((ticket) => ticket.id == id).firstOrNull, by: by);

  Future<Result<AdmissionTicket>> scanned(AdmissionRoster roster, {required String code, required User by}) =>
      _record(roster, roster.tickets.where((ticket) => ticket.code == code).firstOrNull, by: by);

  Future<Result<AdmissionTicket>> _record(AdmissionRoster roster, AdmissionTicket? ticket, {required User by}) async {
    if (ticket == null) return const Failure(NotFound());
    final now = clock.now();
    final result = admitFromRoster(ticket, by: by, now: now);
    if (result case Success(:final value)) await feed.record(value, eventId: roster.event.id, scannedAt: now);
    return result;
  }
}
