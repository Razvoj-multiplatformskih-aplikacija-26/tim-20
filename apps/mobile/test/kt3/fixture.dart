import 'dart:async';

import 'package:domain/domain.dart';
import 'package:mobile/data/fake_ticketing.dart';
import 'package:mobile/data/seed.dart';
import 'package:mobile/dependencies.dart';
import 'package:use_cases/use_cases.dart';

const usher = User(id: UserId('u-usher'), name: 'Petar Redar', role: Role.usher);
const otherUsher = User(id: UserId('u-usher-2'), name: 'Mina Redar', role: Role.usher);
const admissionEvent = EventId('e-1');
const paidTicket = TicketId('a-1');
const paidCode = 'ULZ-a-1';

/// Register close with addTearDown. Set online, loseNextReply, or nextRetry
/// to exercise the mobile queue without a running server.
final class Kt3Fixture {
  Kt3Fixture() {
    final ticketing = FakeTicketing(clock: clock, latency: Duration.zero);
    gateway = FakeAdmissionGateway(sessions: sessions, ticketing: ticketing, clock: clock);
    dependencies = AppDependencies(
      clock: clock,
      events: ticketing,
      tickets: ticketing,
      sessions: sessions,
      admission: (gateway: gateway, sessions: sessions, scanner: scanner),
    );
  }

  final Clock clock = FixedClock(DateTime.utc(2026, 12, 9, 12));
  late final sessions = FakeAdmissionSessions(clock);
  final scanner = FakeTicketScanner();
  late final FakeAdmissionGateway gateway;
  late final AppDependencies dependencies;

  Future<void> close() => sessions.close();
}

final class FakeAdmissionSessions implements SessionDetailsRepository {
  FakeAdmissionSessions(this._clock);

  final Clock _clock;
  final _expirations = StreamController<void>.broadcast();
  SessionDetails? _current;
  bool _expired = false;
  bool online = true;

  void requireServer() {
    if (!online) {
      throw const RepositoryException('Simulated outage', failure: RepositoryFailure.unreachable);
    }
  }

  void expire() {
    if (_current == null || _expired) return;
    _expired = true;
    _expirations.add(null);
  }

  @override
  Future<SessionDetails?> logInSession({required String username, required String password}) async {
    requireServer();
    final user = switch (username) {
      'redar' => usher,
      'redar2' => otherUsher,
      'ana' => ana,
      'marko' => marko,
      _ => null,
    };
    if (user == null || password.isEmpty) return null;
    _expired = false;
    return _current = SessionDetails(user: user, expiresAt: _clock.now().add(const Duration(hours: 8)));
  }

  @override
  Future<SessionDetails?> currentSession() async {
    requireServer();
    if (_expired) throw const RepositoryException('Simulated expiration', failure: RepositoryFailure.sessionExpired);
    return _current;
  }

  @override
  Future<bool> hasStoredToken() async => _current != null;

  @override
  Future<User?> logIn({required String username, required String password}) async =>
      (await logInSession(username: username, password: password))?.user;

  @override
  Future<User?> current() async => (await currentSession())?.user;

  @override
  Future<void> logOut() async {
    _current = null;
    _expired = false;
  }

  @override
  Stream<void> get expirations => _expirations.stream;

  Future<void> close() => _expirations.close();
}

final class FakeAdmissionGateway implements AdmissionGateway {
  FakeAdmissionGateway({required this.sessions, required FakeTicketing ticketing, required Clock clock})
    : _ticketing = ticketing,
      _admit = AdmitTicket(events: ticketing, tickets: ticketing, clock: clock);

  final FakeAdmissionSessions sessions;
  final FakeTicketing _ticketing;
  final AdmitTicket _admit;
  final _answers = <(UserId, String), (AdmissionScan, AdmissionOutcome)>{};
  final _recorded = <(UserId, TicketId, String), AdmissionAccepted>{};
  bool loseNextReply = false;
  AdmissionRetryLater? nextRetry;

  @override
  Future<List<Event>> fetchEvents({required UserId owner}) async {
    await _usher(owner);
    return _ticketing.upcoming();
  }

  @override
  Future<AdmissionRoster> fetchRoster(EventId eventId, {required UserId owner}) async {
    await _usher(owner);
    final event = await _ticketing.findEvent(eventId);
    if (event == null) throw const RepositoryException('Unknown event', failure: RepositoryFailure.refused);
    return AdmissionRoster(
      event: event,
      tickets: (await _ticketing.ticketsFor(eventId))
          .where((ticket) => ticket.status is Paid || ticket.status is Used)
          .map(_entry),
    );
  }

  @override
  Future<AdmissionOutcome> submit(AdmissionScan scan, {required UserId owner, required String idempotencyKey}) async {
    final actor = await _usher(owner);
    if (nextRetry case final retry?) {
      nextRetry = null;
      return retry;
    }
    final key = (actor.id, idempotencyKey);
    if (_answers[key] case (final previous, final answer)) {
      if (previous.ticketId != scan.ticketId ||
          previous.eventId != scan.eventId ||
          previous.scanId != scan.scanId ||
          !previous.scannedAt.isAtSameMomentAs(scan.scannedAt)) {
        return const AdmissionKeyReused();
      }
      return switch (answer) {
        AdmissionAccepted(:final ticket) => AdmissionAccepted(ticket, replayed: true),
        _ => answer,
      };
    }

    final ticket = await _ticketing.findTicket(scan.ticketId);
    final intent = (actor.id, scan.ticketId, scan.scanId);
    final answer = switch (ticket) {
      Ticket(:final eventId) when eventId == scan.eventId =>
        _recorded[intent] ??
            switch (await _admit(id: scan.ticketId, by: actor)) {
              Success(:final value) => _recorded[intent] = AdmissionAccepted(_entry(value)),
              Failure(:final error) => AdmissionRejected(error),
            },
      _ => const AdmissionRejected(NotFound()),
    };
    _answers[key] = (scan, answer);
    if (loseNextReply) {
      loseNextReply = false;
      throw const RepositoryException('Simulated lost reply', failure: RepositoryFailure.unreachable);
    }
    return answer;
  }

  Future<User> _usher(UserId owner) async {
    final session = await sessions.currentSession();
    if (session == null) {
      throw const RepositoryException('Sign-in needed', failure: RepositoryFailure.sessionExpired);
    }
    final user = session.user;
    if (user.id != owner || !AccessPolicy.canUseMobileAdmission(user)) {
      throw const RepositoryException('Cannot access this account queue', failure: RepositoryFailure.refused);
    }
    return user;
  }

  AdmissionTicket _entry(Ticket ticket) => AdmissionTicket(id: ticket.id, code: ticket.code, status: ticket.status);
}

final class FakeTicketScanner implements TicketScanner {
  TicketScanResult result = const TicketScanned(paidCode);

  @override
  Future<TicketScanResult> scan() async => result;
}
