part of 'admission_queue_bloc.dart';

sealed class AdmissionQueueEvent {
  const AdmissionQueueEvent();
}

/// Starts following the queue and sends what waits, as when the app starts.
final class AdmissionQueueWatched extends AdmissionQueueEvent {
  const AdmissionQueueWatched();
}

final class _AdmissionQueueArrived extends AdmissionQueueEvent {
  const _AdmissionQueueArrived(this.queue);

  final AdmissionQueue queue;
}

/// The app came back to the foreground, so the queue tries again without waiting for its timer.
final class AdmissionQueueResumed extends AdmissionQueueEvent {
  const AdmissionQueueResumed();
}

final class AdmissionRejectionAcknowledged extends AdmissionQueueEvent {
  const AdmissionRejectionAcknowledged(this.key);

  final String key;
}
