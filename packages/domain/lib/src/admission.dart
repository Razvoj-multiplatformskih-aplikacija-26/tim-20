import 'event.dart';
import 'identifiers.dart';
import 'ticket_status.dart';

/// Only the fields an usher needs to recognize the QR and check admission.
final class AdmissionTicket {
  const AdmissionTicket({required this.id, required this.code, required this.status});

  final TicketId id;
  final String code;
  final TicketStatus status;
}

final class AdmissionRoster {
  AdmissionRoster({required this.event, required Iterable<AdmissionTicket> tickets})
    : tickets = List.unmodifiable(tickets);

  final Event event;
  final List<AdmissionTicket> tickets;
}

/// The same physical scan retains its identity even if it has to be sent again.
final class AdmissionScan {
  const AdmissionScan({required this.eventId, required this.ticketId, required this.scanId, required this.scannedAt});

  final EventId eventId;
  final TicketId ticketId;
  final String scanId;

  /// Device observation time. The server chooses when the admission takes effect.
  final DateTime scannedAt;
}
