import 'package:domain/domain.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/local/local_database.dart';
import 'package:mobile/data/local_first_sessions.dart';
import 'package:mobile/data/seed.dart';
import 'package:use_cases/use_cases.dart';

import 'kt3/fixture.dart';

final class MovingClock implements Clock {
  MovingClock(this.instant);

  DateTime instant;

  @override
  DateTime now() => instant;
}

void main() {
  late Kt3Fixture fixture;
  late LocalDatabase database;
  late MovingClock clock;
  late LocalFirstSessions sessions;

  final expired = isA<RepositoryException>().having(
    (error) => error.failure,
    'failure',
    RepositoryFailure.sessionExpired,
  );

  Future<int> rows(String table) async =>
      (await database.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle()).read<int>('n');

  Future<void> queueScan(User owner) => database
      .into(database.outbox)
      .insert(
        OutboxCompanion.insert(
          idempotencyKey: 'kljuc-${owner.id.value}',
          scanId: 'sken-${owner.id.value}',
          ownerId: owner.id.value,
          eventId: admissionEvent.value,
          ticketId: paidTicket.value,
          code: paidCode,
          scannedAt: '2026-12-09T11:50:00.000Z',
        ),
      );

  Future<void> cacheEvent() => database
      .into(database.storedEvents)
      .insert(StoredEventsCompanion.insert(id: admissionEvent.value, contract: '{}'));

  setUp(() {
    fixture = Kt3Fixture();
    addTearDown(fixture.close);
    database = LocalDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(database.close);
    clock = MovingClock(fixture.clock.now());
    sessions = LocalFirstSessions(remote: fixture.sessions, database: database, clock: clock);
  });

  test('the app started without the network opens with the usher who signed in last', () async {
    expect(await sessions.logIn(username: 'redar', password: 'fixture'), usher);
    fixture.sessions.online = false;

    expect(await sessions.current(), usher);
  });

  test('without the network an expired sign-in is not restored and its data is removed', () async {
    await sessions.logIn(username: 'redar', password: 'fixture');
    await cacheEvent();
    fixture.sessions.online = false;
    clock.instant = clock.instant.add(const Duration(hours: 9));

    await expectLater(sessions.current(), throwsA(expired));
    expect(await rows('stored_events'), 0);
    expect(await rows('signed_in_users'), 0);
  });

  test('a session the server ended removes the cached data but keeps the queue', () async {
    await sessions.logIn(username: 'redar', password: 'fixture');
    await cacheEvent();
    await queueScan(usher);

    final cleared = sessions.expirations.first;
    fixture.sessions.expire();
    await cleared;

    expect(await rows('stored_events'), 0);
    expect(await rows('outbox'), 1);
  });

  test('signing out without the network removes the data of the sign-in but not the unsent scans', () async {
    await sessions.logIn(username: 'redar', password: 'fixture');
    await cacheEvent();
    await queueScan(usher);
    fixture.sessions.online = false;

    await sessions.logOut();

    expect(await rows('signed_in_users'), 0);
    expect(await rows('stored_events'), 0);
    expect(await rows('outbox'), 1);
    expect(await sessions.current(), isNull);
  });

  test('another account signing in on the same phone does not find the data of the previous one', () async {
    await sessions.logIn(username: 'redar', password: 'fixture');
    await cacheEvent();

    expect(await sessions.logIn(username: 'ana', password: 'fixture'), ana);

    expect(await rows('stored_events'), 0);
    expect(await sessions.current(), ana);
  });

  test('a phone without a stored token starts signed out', () async {
    await sessions.logIn(username: 'redar', password: 'fixture');
    await fixture.sessions.logOut();
    fixture.sessions.online = false;

    expect(await sessions.current(), isNull);
    expect(await rows('signed_in_users'), 0);
  });
}
