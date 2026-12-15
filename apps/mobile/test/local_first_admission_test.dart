import 'dart:convert';

import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/local/local_database.dart';
import 'package:mobile/data/local_first_admission.dart';
import 'package:use_cases/use_cases.dart';

import 'kt3/fixture.dart';

void main() {
  late Kt3Fixture fixture;
  late LocalDatabase database;
  late LocalFirstAdmission feed;

  LocalFirstAdmission newFeed() {
    final created = LocalFirstAdmission(
      gateway: fixture.gateway,
      database: database,
      clock: fixture.clock,
      delays: const [Duration(hours: 1)],
    );
    addTearDown(created.close);
    return created;
  }

  Future<void> signIn(User user, String username) async {
    await fixture.sessions.logInSession(username: username, password: 'fixture');
    await database.clearCache();
    await database
        .into(database.signedInUsers)
        .insert(
          SignedInUsersCompanion.insert(
            id: user.id.value,
            contract: jsonEncode(user.toDto().toJson()),
            expiresAt: fixture.clock.now().add(const Duration(hours: 8)),
          ),
        );
  }

  Future<AdmissionSnapshot> snapshot() async => (await feed.watch(admissionEvent).first)!;

  AdmissionTicket ticketIn(AdmissionSnapshot snapshot) =>
      snapshot.roster.tickets.singleWhere((ticket) => ticket.id == paidTicket);

  setUp(() async {
    fixture = Kt3Fixture();
    addTearDown(fixture.close);
    database = LocalDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(database.close);
    feed = newFeed();
    await signIn(usher, 'redar');
  });

  test('nothing is shown before the first download', () async {
    expect(await feed.watch(admissionEvent).first, isNull);
    expect(await feed.watchEvents().first, isNull);
  });

  test('a refresh writes the roster into the database and the screen gets it from there', () async {
    final updates = feed.watch(admissionEvent).where((snapshot) => snapshot != null);
    final first = updates.first;

    await feed.refresh(admissionEvent);

    final shown = (await first)!;
    expect(shown.roster.event.id, admissionEvent);
    expect(ticketIn(shown).code, paidCode);
    expect(ticketIn(shown).status, isA<Paid>());
    expect(shown.refreshedAt, fixture.clock.now());
  });

  test('a failed refresh leaves the last roster on the device', () async {
    await feed.refresh(admissionEvent);
    fixture.sessions.online = false;

    await expectLater(feed.refresh(admissionEvent), throwsA(isA<RepositoryException>()));

    expect(ticketIn(await snapshot()).status, isA<Paid>());
  });

  test('the list of events is kept for choosing an entrance without the network', () async {
    await feed.refreshEvents();
    fixture.sessions.online = false;

    final events = (await feed.watchEvents().first)!;
    expect(events.events.map((event) => event.id), contains(admissionEvent));
    expect(events.refreshedAt, fixture.clock.now());
  });

  test(
    'a scan without the network is shown at once as used and waiting, and leaves when the server accepts it',
    () async {
      await feed.refresh(admissionEvent);
      fixture.sessions.online = false;
      final admitted = admitFromRoster(ticketIn(await snapshot()), by: usher, now: fixture.clock.now()).valueOrNull!;

      await feed.record(admitted, eventId: admissionEvent, scannedAt: fixture.clock.now());
      await feed.send();

      final waiting = await snapshot();
      expect(ticketIn(waiting).status, isA<Used>());
      expect(waiting.waiting, {paidTicket});
      expect((await feed.watchQueue().first).waiting, 1);
      expect(feed.nextRetry, const Duration(hours: 1));

      fixture.sessions.online = true;
      await feed.send();

      final sent = await snapshot();
      expect(sent.waiting, isEmpty);
      expect(ticketIn(sent).status, isA<Used>());
      expect((await feed.watchQueue().first).waiting, 0);
      expect(feed.nextRetry, isNull);
    },
  );

  test('a lost answer is sent again with the same key and the server admits the ticket once', () async {
    await feed.refresh(admissionEvent);
    final admitted = admitFromRoster(ticketIn(await snapshot()), by: usher, now: fixture.clock.now()).valueOrNull!;
    fixture.sessions.online = false;
    await feed.record(admitted, eventId: admissionEvent, scannedAt: fixture.clock.now());
    await feed.send();

    fixture.sessions.online = true;
    fixture.gateway.loseNextReply = true;
    await feed.send();
    expect((await feed.watchQueue().first).waiting, 1);

    await feed.send();

    expect((await feed.watchQueue().first).waiting, 0);
    expect((await feed.watchQueue().first).rejected, isEmpty);
  });

  test('the queue survives a restart of the app and is sent by the next instance', () async {
    await feed.refresh(admissionEvent);
    fixture.sessions.online = false;
    final admitted = admitFromRoster(ticketIn(await snapshot()), by: usher, now: fixture.clock.now()).valueOrNull!;
    await feed.record(admitted, eventId: admissionEvent, scannedAt: fixture.clock.now());
    await feed.send();
    feed.close();

    fixture.sessions.online = true;
    feed = newFeed();
    await feed.send();

    expect((await feed.watchQueue().first).waiting, 0);
  });

  test('a scan the server rejects leaves the queue with the reason and the ticket shows the server state', () async {
    await feed.refresh(admissionEvent);
    fixture.sessions.online = false;
    final admitted = admitFromRoster(ticketIn(await snapshot()), by: usher, now: fixture.clock.now()).valueOrNull!;
    await feed.record(admitted, eventId: admissionEvent, scannedAt: fixture.clock.now());
    await feed.send();

    fixture.sessions.online = true;
    await fixture.sessions.logInSession(username: 'redar2', password: 'fixture');
    final first = await fixture.gateway.submit(
      AdmissionScan(
        eventId: admissionEvent,
        ticketId: paidTicket,
        scanId: 'drugi-redar',
        scannedAt: fixture.clock.now(),
      ),
      owner: otherUsher.id,
      idempotencyKey: 'drugi-redar',
    );
    expect(first, isA<AdmissionAccepted>());
    await fixture.sessions.logInSession(username: 'redar', password: 'fixture');

    await feed.send();

    final queue = await feed.watchQueue().first;
    expect(queue.waiting, 0);
    expect(queue.rejected.single.reason, const TicketAlreadyUsed());
    expect(queue.rejected.single.code, paidCode);
    final shown = await snapshot();
    expect(shown.waiting, isEmpty);
    expect((ticketIn(shown).status as Used).scannedBy, otherUsher.id);

    await feed.acknowledge(queue.rejected.single.key);
    expect((await feed.watchQueue().first).rejected, isEmpty);
  });

  test('another usher on the same phone neither sees nor sends the first usher queue', () async {
    await feed.refresh(admissionEvent);
    fixture.sessions.online = false;
    final admitted = admitFromRoster(ticketIn(await snapshot()), by: usher, now: fixture.clock.now()).valueOrNull!;
    await feed.record(admitted, eventId: admissionEvent, scannedAt: fixture.clock.now());

    fixture.sessions.online = true;
    await signIn(otherUsher, 'redar2');
    await feed.send();

    expect((await feed.watchQueue().first).waiting, 0);
    expect(await feed.watch(admissionEvent).first, isNull);

    await signIn(usher, 'redar');
    expect((await feed.watchQueue().first).waiting, 1);
    await feed.send();
    expect((await feed.watchQueue().first).waiting, 0);
  });
}
