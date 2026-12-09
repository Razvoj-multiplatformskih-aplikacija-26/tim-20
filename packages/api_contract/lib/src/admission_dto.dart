import 'event_dto.dart';
import 'json.dart';
import 'ticket_dto.dart';

final class AdmissionTicketDto {
  const AdmissionTicketDto({required this.id, required this.code, required this.status});

  final String id;
  final String code;
  final TicketStatusDto status;

  Map<String, Object?> toJson() => {'id': id, 'code': code, 'status': status.toJson()};

  factory AdmissionTicketDto.fromJson(Map<String, Object?> json) => AdmissionTicketDto(
    id: jsonString(json, 'id'),
    code: jsonString(json, 'code'),
    status: TicketStatusDto.fromJson(jsonObject(json['status'])),
  );
}

final class AdmissionRosterDto {
  AdmissionRosterDto({required this.event, required Iterable<AdmissionTicketDto> tickets})
    : tickets = List.unmodifiable(tickets);

  final EventDto event;
  final List<AdmissionTicketDto> tickets;

  Map<String, Object?> toJson() => {
    'event': event.toJson(),
    'tickets': [for (final ticket in tickets) ticket.toJson()],
  };

  factory AdmissionRosterDto.fromJson(Map<String, Object?> json) => AdmissionRosterDto(
    event: EventDto.fromJson(jsonObject(json['event'])),
    tickets: jsonObjects(json, 'tickets').map(AdmissionTicketDto.fromJson),
  );
}

/// Ticket identity comes from the URL. The operation key comes from the header.
final class AdmissionScanDto {
  const AdmissionScanDto({required this.eventId, required this.scanId, required this.scannedAt});

  final String eventId;
  final String scanId;
  final DateTime scannedAt;

  Map<String, Object?> toJson() => {'eventId': eventId, 'scanId': scanId, 'scannedAt': instantToJson(scannedAt)};

  factory AdmissionScanDto.fromJson(Map<String, Object?> json) => AdmissionScanDto(
    eventId: jsonString(json, 'eventId'),
    scanId: jsonString(json, 'scanId'),
    scannedAt: jsonInstant(json, 'scannedAt'),
  );
}
