import 'package:domain/domain.dart';

/// Remote side of mobile admission. The local adapter watches its own database
/// and calls this port to refresh or send a queued scan.
abstract interface class AdmissionGateway {
  /// Event metadata for choosing a roster. Include events that have started.
  Future<List<Event>> fetchEvents({required UserId owner});

  Future<AdmissionRoster> fetchRoster(EventId eventId, {required UserId owner});

  /// [owner] is a local guard. An implementation must bind the HTTP request to
  /// that account's credential, including if the active account changes during
  /// the call. The server derives the actor from the credential.
  ///
  /// Transport failures and an expired session are RepositoryExceptions.
  Future<AdmissionOutcome> submit(AdmissionScan scan, {required UserId owner, required String idempotencyKey});
}

sealed class AdmissionOutcome {
  const AdmissionOutcome();
}

final class AdmissionAccepted extends AdmissionOutcome {
  const AdmissionAccepted(this.ticket, {this.replayed = false});

  /// The ticket from the original answer. Refresh the roster after a replay.
  final AdmissionTicket ticket;
  final bool replayed;
}

final class AdmissionRejected extends AdmissionOutcome {
  const AdmissionRejected(this.error);

  final DomainError error;
}

final class AdmissionKeyReused extends AdmissionOutcome {
  const AdmissionKeyReused();
}

final class AdmissionRetryLater extends AdmissionOutcome {
  const AdmissionRetryLater({this.retryAfter});

  final Duration? retryAfter;
}
