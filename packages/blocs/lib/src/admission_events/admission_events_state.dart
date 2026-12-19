part of 'admission_events_bloc.dart';

sealed class AdmissionEventsState extends Equatable {
  const AdmissionEventsState();

  @override
  List<Object?> get props => const [];

  @override
  String toString() => '$runtimeType';
}

final class AdmissionEventsLoading extends AdmissionEventsState {
  const AdmissionEventsLoading();
}

final class AdmissionEventsFailure extends AdmissionEventsState {
  const AdmissionEventsFailure(this.cause);

  final Object cause;

  @override
  List<Object?> get props => [cause];
}

final class AdmissionEventsLoaded extends AdmissionEventsState {
  const AdmissionEventsLoaded({
    required this.events,
    required this.refreshedAt,
    this.refreshing = false,
    this.refreshFailure,
  });

  final List<Event> events;
  final DateTime refreshedAt;
  final bool refreshing;
  final Object? refreshFailure;

  @override
  List<Object?> get props => [events, refreshedAt, refreshing, refreshFailure];

  AdmissionEventsLoaded copyWith({
    List<Event>? events,
    DateTime? refreshedAt,
    bool? refreshing,
    Object? refreshFailure,
    bool clearRefreshFailure = false,
  }) => AdmissionEventsLoaded(
    events: events ?? this.events,
    refreshedAt: refreshedAt ?? this.refreshedAt,
    refreshing: refreshing ?? this.refreshing,
    refreshFailure: clearRefreshFailure ? null : (refreshFailure ?? this.refreshFailure),
  );
}
