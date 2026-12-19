part of 'admission_bloc.dart';

sealed class AdmissionEvent {
  const AdmissionEvent();
}

final class AdmissionRequested extends AdmissionEvent {
  const AdmissionRequested(this.eventId);

  final EventId eventId;
}

final class _AdmissionArrived extends AdmissionEvent {
  const _AdmissionArrived(this.eventId, this.snapshot);

  final EventId eventId;
  final AdmissionSnapshot? snapshot;
}

final class AdmissionRefreshed extends AdmissionEvent {
  const AdmissionRefreshed();
}

/// The usher let the holder in after checking the ticket by hand.
final class AdmissionTicketAdmitted extends AdmissionEvent {
  const AdmissionTicketAdmitted(this.id);

  final TicketId id;
}

final class AdmissionScanRequested extends AdmissionEvent {
  const AdmissionScanRequested();
}

final class AdmissionNoticeAcknowledged extends AdmissionEvent {
  const AdmissionNoticeAcknowledged();
}
