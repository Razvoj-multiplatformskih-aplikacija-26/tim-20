import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ticket_scanner/ticket_scanner.dart';
import 'package:use_cases/use_cases.dart';

import 'kt3/fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Kt3Fixture fixture;

  setUp(() {
    fixture = Kt3Fixture();
    addTearDown(fixture.close);
  });

  AdmissionScan scan(String id) => AdmissionScan(
    eventId: admissionEvent,
    ticketId: paidTicket,
    scanId: id,
    scannedAt: fixture.clock.now().subtract(const Duration(minutes: 10)),
  );

  final unreachable = isA<RepositoryException>().having(
    (error) => error.failure,
    'failure',
    RepositoryFailure.unreachable,
  );
  final expired = isA<RepositoryException>().having(
    (error) => error.failure,
    'failure',
    RepositoryFailure.sessionExpired,
  );
  final refused = isA<RepositoryException>().having((error) => error.failure, 'failure', RepositoryFailure.refused);

  test('the mobile dependencies can run admission without a server or camera', () async {
    final dependencies = fixture.dependencies.admission!;
    final session = (await dependencies.sessions.logInSession(username: 'redar', password: 'fixture'))!;
    expect(session.user, usher);
    expect(session.expiresAt, fixture.clock.now().add(const Duration(hours: 8)));
    expect(await dependencies.sessions.hasStoredToken(), isTrue);

    final events = await dependencies.gateway.fetchEvents(owner: session.user.id);
    expect(events.map((event) => event.id), contains(admissionEvent));
    expect(events.any((event) => event.startsAt.isBefore(fixture.clock.now())), isTrue);

    final roster = await dependencies.gateway.fetchRoster(admissionEvent, owner: session.user.id);
    expect(roster.event.id, admissionEvent);
    final reading = await dependencies.scanner.scan() as TicketScanned;
    final selected = roster.tickets.singleWhere((ticket) => ticket.code == reading.code);
    expect(selected.id, paidTicket);
    expect(selected.status, isA<Paid>());

    final request = scan('first-scan');
    fixture.sessions.online = false;
    await expectLater(
      dependencies.gateway.submit(request, owner: session.user.id, idempotencyKey: 'first-key'),
      throwsA(unreachable),
    );
    fixture.sessions.online = true;
    fixture.gateway.loseNextReply = true;
    await expectLater(
      dependencies.gateway.submit(request, owner: session.user.id, idempotencyKey: 'first-key'),
      throwsA(unreachable),
    );
    final answer = await dependencies.gateway.submit(request, owner: session.user.id, idempotencyKey: 'first-key');
    expect(
      answer,
      isA<AdmissionAccepted>()
          .having((value) => value.replayed, 'replayed', isTrue)
          .having(
            (value) => value.ticket.status,
            'admission',
            Used(scannedAt: fixture.clock.now(), scannedBy: usher.id),
          ),
    );
    expect(
      await dependencies.gateway.submit(scan('different-scan'), owner: session.user.id, idempotencyKey: 'first-key'),
      isA<AdmissionKeyReused>(),
    );
    expect(
      await dependencies.gateway.submit(request, owner: session.user.id, idempotencyKey: 'other-key-for-same-scan'),
      isA<AdmissionAccepted>(),
    );

    final second = (await dependencies.sessions.logInSession(username: 'redar2', password: 'fixture'))!;
    expect(second.user, otherUsher);
    await expectLater(dependencies.gateway.fetchRoster(admissionEvent, owner: usher.id), throwsA(refused));
    await expectLater(
      dependencies.gateway.submit(request, owner: usher.id, idempotencyKey: 'first-key'),
      throwsA(refused),
    );
    final conflict = await dependencies.gateway.submit(
      scan('other-usher-scan'),
      owner: second.user.id,
      idempotencyKey: 'other-usher-key',
    );
    expect(conflict, isA<AdmissionRejected>().having((value) => value.error, 'reason', isA<TicketAlreadyUsed>()));
  });

  test('the fixture supplies a temporary refusal, expiration, and scanner fallback', () async {
    final dependencies = fixture.dependencies.admission!;
    await dependencies.sessions.logInSession(username: 'redar', password: 'fixture');
    fixture.gateway.nextRetry = const AdmissionRetryLater(retryAfter: Duration(seconds: 5));
    expect(
      await dependencies.gateway.submit(scan('scan'), owner: usher.id, idempotencyKey: 'key'),
      isA<AdmissionRetryLater>().having((retry) => retry.retryAfter, 'delay', const Duration(seconds: 5)),
    );
    final expiration = dependencies.sessions.expirations.first;
    fixture.sessions.expire();
    await expiration;
    await expectLater(dependencies.sessions.currentSession(), throwsA(expired));
    await dependencies.sessions.logOut();
    expect(await dependencies.sessions.hasStoredToken(), isFalse);

    fixture.scanner.result = const TicketScanPermissionDenied();
    expect(await dependencies.scanner.scan(), isA<TicketScanPermissionDenied>());
    expect(await const PlatformTicketScanner().scan(), isA<TicketScannerUnavailable>());
  });

  test('visitor accounts only load their own tickets and cannot fetch the admission roster', () async {
    final dependencies = fixture.dependencies;
    final admission = dependencies.admission!;
    final anaSession = (await admission.sessions.logInSession(username: 'ana', password: 'fixture'))!;
    final markoSession = (await admission.sessions.logInSession(username: 'marko', password: 'fixture'))!;
    for (final session in [anaSession, markoSession]) {
      final result = await dependencies.getMyTickets(session.user);
      expect(result, isNotEmpty);
      expect(result.every((item) => item.ticket.holderId == session.user.id), isTrue);
    }
    await expectLater(admission.gateway.fetchRoster(admissionEvent, owner: markoSession.user.id), throwsA(refused));
  });
}
