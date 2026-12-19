import 'package:domain/domain.dart';

/// The usher's copy of the entrance on the device. Screens read only from it, a refresh writes the server's answer
/// into it, and a scan waits in its queue until the server accepts or rejects it.
abstract interface class AdmissionFeed {
  /// Null until the first successful download for the signed-in usher.
  Stream<AdmissionEvents?> watchEvents();

  Future<void> refreshEvents();

  /// Null until the roster of [eventId] was downloaded once.
  Stream<AdmissionSnapshot?> watch(EventId eventId);

  Future<void> refresh(EventId eventId);

  /// Queues [ticket], already marked used, for the signed-in usher and shows it at once as waiting.
  Future<void> record(AdmissionTicket ticket, {required EventId eventId, required DateTime scannedAt});

  Stream<AdmissionQueue> watchQueue();

  /// Removes a rejected scan from the list once the usher has read why.
  Future<void> acknowledge(String key);

  /// Sends what waits in the queue; does nothing when nobody is signed in.
  Future<void> send();
}

final class AdmissionEvents {
  AdmissionEvents(Iterable<Event> events, {required this.refreshedAt}) : events = List.unmodifiable(events);

  final List<Event> events;
  final DateTime refreshedAt;
}

final class AdmissionSnapshot {
  const AdmissionSnapshot(this.roster, {required this.refreshedAt, this.waiting = const {}});

  final AdmissionRoster roster;
  final DateTime refreshedAt;

  /// Tickets whose scan the server has not answered yet.
  final Set<TicketId> waiting;
}

final class AdmissionQueue {
  AdmissionQueue({required this.waiting, Iterable<RejectedAdmission> rejected = const []})
    : rejected = List.unmodifiable(rejected);

  final int waiting;
  final List<RejectedAdmission> rejected;
}

final class RejectedAdmission {
  const RejectedAdmission({
    required this.key,
    required this.eventId,
    required this.ticketId,
    required this.code,
    required this.scannedAt,
    required this.reason,
  });

  final String key;
  final EventId eventId;
  final TicketId ticketId;
  final String code;
  final DateTime scannedAt;

  /// Null when the server refused the request itself, for example a reused key.
  final DomainError? reason;

  @override
  bool operator ==(Object other) => other is RejectedAdmission && other.key == key && other.reason == reason;

  @override
  int get hashCode => Object.hash(key, reason);
}
