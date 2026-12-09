import 'package:api_contract/api_contract.dart';
import 'package:domain/domain.dart';

import 'event_mapping.dart';
import 'ticket_mapping.dart';

extension AdmissionTicketMapping on AdmissionTicket {
  AdmissionTicketDto toDto() => AdmissionTicketDto(id: id.value, code: code, status: status.toDto());
}

extension AdmissionTicketDtoMapping on AdmissionTicketDto {
  AdmissionTicket toDomain() => AdmissionTicket(id: TicketId(id), code: code, status: status.toDomain());
}

extension AdmissionRosterMapping on AdmissionRoster {
  AdmissionRosterDto toDto() =>
      AdmissionRosterDto(event: event.toDto(), tickets: tickets.map((ticket) => ticket.toDto()));
}

extension AdmissionRosterDtoMapping on AdmissionRosterDto {
  AdmissionRoster toDomain() =>
      AdmissionRoster(event: event.toDomain(), tickets: tickets.map((ticket) => ticket.toDomain()));
}

extension AdmissionScanMapping on AdmissionScan {
  AdmissionScanDto toDto() => AdmissionScanDto(eventId: eventId.value, scanId: scanId, scannedAt: scannedAt);
}

extension AdmissionScanDtoMapping on AdmissionScanDto {
  AdmissionScan toDomain(TicketId ticketId) =>
      AdmissionScan(eventId: EventId(eventId), ticketId: ticketId, scanId: scanId, scannedAt: scannedAt);
}
