part of 'admission_bloc.dart';

sealed class AdmissionState extends Equatable {
  const AdmissionState();

  @override
  List<Object?> get props => const [];

  @override
  String toString() => '$runtimeType';
}

/// Nothing on the device yet and the first download is running.
final class AdmissionLoading extends AdmissionState {
  const AdmissionLoading();
}

/// Nothing on the device and the download failed.
final class AdmissionFailure extends AdmissionState {
  const AdmissionFailure(this.cause);

  final Object cause;

  @override
  List<Object?> get props => [cause];
}

final class AdmissionLoaded extends AdmissionState {
  const AdmissionLoaded({
    required this.roster,
    required this.refreshedAt,
    this.waiting = const {},
    this.refreshing = false,
    this.refreshFailure,
    this.notice,
  });

  final AdmissionRoster roster;

  /// The last download that succeeded.
  final DateTime refreshedAt;

  final Set<TicketId> waiting;
  final bool refreshing;

  /// Why the last refresh failed; the roster on screen is then the one from [refreshedAt].
  final Object? refreshFailure;

  final AdmissionNotice? notice;

  @override
  List<Object?> get props => [roster, refreshedAt, waiting, refreshing, refreshFailure, notice];

  List<AdmissionTicket> get tickets => roster.tickets;

  AdmissionTicket? byId(TicketId id) => tickets.where((ticket) => ticket.id == id).firstOrNull;

  int get admitted => tickets.where((ticket) => ticket.status is Used).length;

  @override
  String toString() => [
    'AdmissionLoaded(${tickets.length} tickets',
    if (waiting.isNotEmpty) ', ${waiting.length} waiting',
    if (refreshFailure != null) ', not refreshed',
    if (notice case final notice?) ', ${notice.runtimeType}',
    ')',
  ].join();

  AdmissionLoaded copyWith({
    AdmissionRoster? roster,
    DateTime? refreshedAt,
    Set<TicketId>? waiting,
    bool? refreshing,
    Object? refreshFailure,
    bool clearRefreshFailure = false,
    AdmissionNotice? notice,
    bool clearNotice = false,
  }) => AdmissionLoaded(
    roster: roster ?? this.roster,
    refreshedAt: refreshedAt ?? this.refreshedAt,
    waiting: waiting ?? this.waiting,
    refreshing: refreshing ?? this.refreshing,
    refreshFailure: clearRefreshFailure ? null : (refreshFailure ?? this.refreshFailure),
    notice: clearNotice ? null : (notice ?? this.notice),
  );
}

sealed class AdmissionNotice extends Equatable {
  const AdmissionNotice();

  @override
  List<Object?> get props => const [];
}

/// Recorded on the device; it waits in the queue until the server answers.
final class AdmissionRecorded extends AdmissionNotice {
  const AdmissionRecorded(this.ticket);

  final AdmissionTicket ticket;

  @override
  List<Object?> get props => [ticket.id, ticket.status];
}

final class AdmissionRefused extends AdmissionNotice {
  const AdmissionRefused(this.error);

  final DomainError error;

  @override
  List<Object?> get props => [error];
}

final class AdmissionNotRecorded extends AdmissionNotice {
  const AdmissionNotRecorded(this.cause);

  final Object cause;

  @override
  List<Object?> get props => [cause];
}

final class AdmissionScannerUnavailable extends AdmissionNotice {
  const AdmissionScannerUnavailable();
}

final class AdmissionScanPermissionDenied extends AdmissionNotice {
  const AdmissionScanPermissionDenied();
}
