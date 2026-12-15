import 'access_policy.dart';
import 'errors.dart';
import 'event.dart';
import 'identifiers.dart';
import 'result.dart';
import 'ticket_status.dart';
import 'user.dart';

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

/// The usher's check against the downloaded roster. The server checks the same scan again when it arrives.
Result<AdmissionTicket> admitFromRoster(AdmissionTicket ticket, {required User by, required DateTime now}) {
  if (!AccessPolicy.canAdmit(by)) return const Failure(NotAllowed());
  final current = ticket.status;
  if (current is Used) return const Failure(TicketAlreadyUsed());
  final next = Used(scannedAt: now.toUtc(), scannedBy: by.id);
  if (!canTransition(current, next)) return Failure(InvalidTransition(from: current, to: next));
  return Success(AdmissionTicket(id: ticket.id, code: ticket.code, status: next));
}
