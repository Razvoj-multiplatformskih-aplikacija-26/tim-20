import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:use_cases/use_cases.dart';

part 'admission_queue_event.dart';
part 'admission_queue_state.dart';

/// What the signed-in usher's queue still holds, shown on every usher screen so a rejection is never missed.
final class AdmissionQueueBloc extends Bloc<AdmissionQueueEvent, AdmissionQueueState> {
  AdmissionQueueBloc({
    required this.watchAdmissionQueue,
    required this.sendAdmissions,
    required this.acknowledgeAdmissionRejection,
  }) : super(const AdmissionQueueState()) {
    on<AdmissionQueueWatched>((event, emit) async {
      await _queue?.cancel();
      _queue = watchAdmissionQueue().listen((queue) => add(_AdmissionQueueArrived(queue)));
      await sendAdmissions();
    });
    on<_AdmissionQueueArrived>(
      (event, emit) => emit(AdmissionQueueState(waiting: event.queue.waiting, rejected: event.queue.rejected)),
    );
    on<AdmissionQueueResumed>((event, emit) => sendAdmissions());
    on<AdmissionRejectionAcknowledged>((event, emit) => acknowledgeAdmissionRejection(event.key));
  }

  final WatchAdmissionQueue watchAdmissionQueue;
  final SendAdmissions sendAdmissions;
  final AcknowledgeAdmissionRejection acknowledgeAdmissionRejection;
  StreamSubscription<AdmissionQueue>? _queue;

  @override
  Future<void> close() async {
    await _queue?.cancel();
    return super.close();
  }
}
