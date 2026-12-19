import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';
import 'package:use_cases/use_cases.dart';

part 'admission_event.dart';
part 'admission_state.dart';

/// The roster of one entrance. The screen shows only what the device holds; a refresh only writes into it.
final class AdmissionBloc extends Bloc<AdmissionEvent, AdmissionState> {
  AdmissionBloc({
    required this.watchAdmissionRoster,
    required this.refreshAdmissionRoster,
    required this.recordAdmission,
    required this.scanTicket,
    required this.usher,
    this.refreshEvery,
  }) : super(const AdmissionLoading()) {
    on<AdmissionRequested>(_onRequested);
    on<_AdmissionArrived>(_onArrived);
    on<AdmissionRefreshed>((event, emit) => _refresh(emit));
    on<AdmissionTicketAdmitted>(
      (event, emit) => _record(emit, (roster) => recordAdmission(roster, id: event.id, by: usher)),
    );
    on<AdmissionScanRequested>(_onScanRequested);
    on<AdmissionNoticeAcknowledged>((event, emit) {
      final current = state;
      if (current is AdmissionLoaded && current.notice != null) emit(current.copyWith(clearNotice: true));
    });
  }

  final WatchAdmissionRoster watchAdmissionRoster;
  final RefreshAdmissionRoster refreshAdmissionRoster;
  final RecordAdmission recordAdmission;
  final ScanTicket scanTicket;
  final User usher;
  final Duration? refreshEvery;
  StreamSubscription<AdmissionSnapshot?>? _feed;
  Timer? _poll;
  EventId? _eventId;

  /// The entrance on screen; the usher screens share one bloc and ask for another event only when it changes.
  EventId? get eventId => _eventId;

  Future<void> _onRequested(AdmissionRequested event, Emitter<AdmissionState> emit) async {
    await _feed?.cancel();
    _eventId = event.eventId;
    emit(const AdmissionLoading());
    _feed = watchAdmissionRoster(event.eventId).listen((snapshot) => add(_AdmissionArrived(event.eventId, snapshot)));
    _poll?.cancel();
    if (refreshEvery case final every?) _poll = Timer.periodic(every, (_) => add(const AdmissionRefreshed()));
    await _refresh(emit);
  }

  void _onArrived(_AdmissionArrived event, Emitter<AdmissionState> emit) {
    final snapshot = event.snapshot;
    if (event.eventId != _eventId || snapshot == null) return;
    final current = state;
    emit(switch (current) {
      AdmissionLoaded() => current.copyWith(
        roster: snapshot.roster,
        refreshedAt: snapshot.refreshedAt,
        waiting: snapshot.waiting,
      ),
      AdmissionLoading() || AdmissionFailure() => AdmissionLoaded(
        roster: snapshot.roster,
        refreshedAt: snapshot.refreshedAt,
        waiting: snapshot.waiting,
        refreshFailure: current is AdmissionFailure ? current.cause : null,
      ),
    });
  }

  Future<void> _refresh(Emitter<AdmissionState> emit) async {
    final eventId = _eventId;
    if (eventId == null) return;
    final before = state;
    if (before is AdmissionLoaded) emit(before.copyWith(refreshing: true));
    try {
      await refreshAdmissionRoster(eventId);
      final current = state;
      if (current is AdmissionLoaded) emit(current.copyWith(refreshing: false, clearRefreshFailure: true));
    } on Exception catch (cause) {
      if (eventId != _eventId) return;
      final current = state;
      emit(switch (current) {
        AdmissionLoaded() => current.copyWith(refreshing: false, refreshFailure: cause),
        AdmissionLoading() || AdmissionFailure() => AdmissionFailure(cause),
      });
    }
  }

  Future<void> _onScanRequested(AdmissionScanRequested event, Emitter<AdmissionState> emit) async {
    if (state is! AdmissionLoaded) return;
    switch (await scanTicket()) {
      case TicketScanned(:final code):
        await _record(emit, (roster) => recordAdmission.scanned(roster, code: code, by: usher));
      case TicketScanCancelled():
        return;
      case TicketScanPermissionDenied():
        _notify(emit, const AdmissionScanPermissionDenied());
      case TicketScannerUnavailable():
        _notify(emit, const AdmissionScannerUnavailable());
    }
  }

  void _notify(Emitter<AdmissionState> emit, AdmissionNotice notice) {
    final current = state;
    if (current is AdmissionLoaded) emit(current.copyWith(notice: notice));
  }

  Future<void> _record(
    Emitter<AdmissionState> emit,
    Future<Result<AdmissionTicket>> Function(AdmissionRoster roster) record,
  ) async {
    final current = state;
    if (current is! AdmissionLoaded) return;
    try {
      _notify(emit, switch (await record(current.roster)) {
        Success(:final value) => AdmissionRecorded(value),
        Failure(:final error) => AdmissionRefused(error),
      });
    } on Exception catch (cause) {
      _notify(emit, AdmissionNotRecorded(cause));
    }
  }

  @override
  Future<void> close() async {
    _poll?.cancel();
    await _feed?.cancel();
    return super.close();
  }
}
