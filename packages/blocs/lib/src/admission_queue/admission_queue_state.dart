part of 'admission_queue_bloc.dart';

final class AdmissionQueueState extends Equatable {
  const AdmissionQueueState({this.waiting = 0, this.rejected = const []});

  final int waiting;
  final List<RejectedAdmission> rejected;

  @override
  List<Object?> get props => [waiting, rejected];

  @override
  String toString() => 'AdmissionQueueState($waiting waiting, ${rejected.length} rejected)';
}
