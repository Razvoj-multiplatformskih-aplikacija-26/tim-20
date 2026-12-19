import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';
import 'package:use_cases/use_cases.dart';

part 'admission_events_event.dart';
part 'admission_events_state.dart';

/// The events an usher can choose an entrance from, as the device last downloaded them.
final class AdmissionEventsBloc extends Bloc<AdmissionEventsEvent, AdmissionEventsState> {
  AdmissionEventsBloc({required this.watchAdmissionEvents, required this.refreshAdmissionEvents})
    : super(const AdmissionEventsLoading()) {
    on<AdmissionEventsRequested>(_onRequested);
    on<_AdmissionEventsArrived>(_onArrived);
    on<AdmissionEventsRefreshed>((event, emit) => _refresh(emit));
  }

  final WatchAdmissionEvents watchAdmissionEvents;
  final RefreshAdmissionEvents refreshAdmissionEvents;
  StreamSubscription<AdmissionEvents?>? _feed;

  Future<void> _onRequested(AdmissionEventsRequested event, Emitter<AdmissionEventsState> emit) async {
    await _feed?.cancel();
    emit(const AdmissionEventsLoading());
    _feed = watchAdmissionEvents().listen((events) => add(_AdmissionEventsArrived(events)));
    await _refresh(emit);
  }

  void _onArrived(_AdmissionEventsArrived event, Emitter<AdmissionEventsState> emit) {
    final events = event.events;
    if (events == null) return;
    final current = state;
    emit(switch (current) {
      AdmissionEventsLoaded() => current.copyWith(events: events.events, refreshedAt: events.refreshedAt),
      AdmissionEventsLoading() || AdmissionEventsFailure() => AdmissionEventsLoaded(
        events: events.events,
        refreshedAt: events.refreshedAt,
        refreshFailure: current is AdmissionEventsFailure ? current.cause : null,
      ),
    });
  }

  Future<void> _refresh(Emitter<AdmissionEventsState> emit) async {
    final before = state;
    if (before is AdmissionEventsLoaded) emit(before.copyWith(refreshing: true));
    try {
      await refreshAdmissionEvents();
      final current = state;
      if (current is AdmissionEventsLoaded) emit(current.copyWith(refreshing: false, clearRefreshFailure: true));
    } on Exception catch (cause) {
      final current = state;
      emit(switch (current) {
        AdmissionEventsLoaded() => current.copyWith(refreshing: false, refreshFailure: cause),
        AdmissionEventsLoading() || AdmissionEventsFailure() => AdmissionEventsFailure(cause),
      });
    }
  }

  @override
  Future<void> close() async {
    await _feed?.cancel();
    return super.close();
  }
}
