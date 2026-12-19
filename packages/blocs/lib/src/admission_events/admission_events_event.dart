part of 'admission_events_bloc.dart';

sealed class AdmissionEventsEvent {
  const AdmissionEventsEvent();
}

final class AdmissionEventsRequested extends AdmissionEventsEvent {
  const AdmissionEventsRequested();
}

final class _AdmissionEventsArrived extends AdmissionEventsEvent {
  const _AdmissionEventsArrived(this.events);

  final AdmissionEvents? events;
}

final class AdmissionEventsRefreshed extends AdmissionEventsEvent {
  const AdmissionEventsRefreshed();
}
