import 'package:domain/domain.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/fake_ticketing.dart';
import 'package:mobile/data/local/local_database.dart';
import 'package:mobile/data/local_first_admission.dart';
import 'package:mobile/data/local_first_sessions.dart';
import 'package:mobile/dependencies.dart';

import 'kt3/fixture.dart';
import 'support.dart';

/// The usher's app over the KT3 fake server, with the device database in memory.
final class Entrance {
  Entrance() {
    final ticketing = FakeTicketing(clock: fixture.clock, latency: Duration.zero);
    sessions = LocalFirstSessions(remote: fixture.sessions, database: database, clock: fixture.clock);
    feed = LocalFirstAdmission(
      gateway: fixture.gateway,
      database: database,
      clock: fixture.clock,
      delays: const [Duration(hours: 1)],
    );
    dependencies = AppDependencies(
      clock: fixture.clock,
      events: ticketing,
      tickets: ticketing,
      sessions: sessions,
      admission: (gateway: fixture.gateway, sessions: fixture.sessions, scanner: fixture.scanner),
      entrance: EntranceDependencies(feed: feed, scanner: fixture.scanner, clock: fixture.clock),
    );
  }

  final fixture = Kt3Fixture();
  final database = LocalDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  late final LocalFirstSessions sessions;
  late final LocalFirstAdmission feed;
  late final AppDependencies dependencies;

  /// The usher used the app once with the network, so the device holds the entrance.
  Future<void> downloaded() async {
    await sessions.logIn(username: 'redar', password: 'fixture');
    await feed.refreshEvents();
    await feed.refresh(admissionEvent);
    await feed.send();
  }

  Future<void> scannedOffline() async {
    fixture.sessions.online = false;
    final roster = (await feed.watch(admissionEvent).first)!.roster;
    final ticket = roster.tickets.singleWhere((ticket) => ticket.id == paidTicket);
    final admitted = admitFromRoster(ticket, by: usher, now: fixture.clock.now()).valueOrNull!;
    await feed.record(admitted, eventId: admissionEvent, scannedAt: fixture.clock.now());
    await feed.send();
  }

  Future<int> waitingInDatabase() async => (await database.select(database.outbox).get()).length;

  Future<void> close() async {
    feed.close();
    await database.close();
    await fixture.close();
  }
}

void main() {
  late Entrance entrance;

  setUp(() => entrance = Entrance());
  tearDown(() => entrance.close());

  /// The retry timer of the queue lives in the test's fake time, so it is stopped before the test ends.
  Future<void> finish(WidgetTester tester) async {
    entrance.feed.close();
    await tester.pumpWidget(const SizedBox());
  }

  Future<void> open(WidgetTester tester, {String at = '/'}) async {
    usePhoneSize(tester);
    await tester.pumpWidget(appWith(entrance.dependencies, initialLocation: at));
    await settle(tester);
  }

  testWidgets('an usher signs in, opens an entrance and scans a ticket while the network is gone', (tester) async {
    await open(tester, at: '/ulaz');
    expect(find.text('Ulaz je za redare.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Prijavi se'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).at(0), 'redar');
    await tester.enterText(find.byType(TextField).at(1), 'lozinka');
    await tester.tap(find.widgetWithText(FilledButton, 'Prijavi se'));
    await settle(tester);

    expect(appBarTitle('Ulaz'), findsOneWidget);
    expect(find.text('Povezano sa serverom'), findsOneWidget);
    await tester.tap(find.text('Brucošijada 2026'));
    await settle(tester);
    expect(find.text(paidCode), findsOneWidget);

    entrance.fixture.sessions.online = false;
    await tester.tap(find.text('Skeniraj'));
    await settle(tester);

    expect(find.text('Ulaz zabeležen: $paidCode. Šalje se serveru.'), findsOneWidget);
    expect(find.text('Čeka slanje serveru'), findsOneWidget);
    expect(find.textContaining('čeka slanje: 1'), findsOneWidget);
    expect(await tester.runAsync(entrance.waitingInDatabase), 1);

    entrance.fixture.sessions.online = true;
    await pullToRefresh(tester, find.text(paidCode));
    await settle(tester);

    expect(find.text('Čeka slanje serveru'), findsNothing);
    expect(find.textContaining('čeka slanje'), findsNothing);
    expect(await tester.runAsync(entrance.waitingInDatabase), 0);
    await finish(tester);
  });

  testWidgets('started without the network the app opens the entrance from the device with its last refresh', (
    tester,
  ) async {
    await tester.runAsync(entrance.downloaded);
    entrance.fixture.sessions.online = false;

    await open(tester);

    expect(appBarTitle('Ulaz'), findsOneWidget);
    expect(find.text('Bez veze: Nema veze sa serverom.'), findsOneWidget);
    expect(find.textContaining('Osveženo'), findsOneWidget);
    await tester.tap(find.text('Brucošijada 2026'));
    await settle(tester);

    expect(find.text(paidCode), findsOneWidget);
    expect(find.text('Bez veze: Nema veze sa serverom.'), findsOneWidget);

    await tester.tap(find.text(paidCode));
    await settle(tester);
    await tester.tap(find.text('Pusti unutra'));
    await settle(tester);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Pusti unutra')));
    await settle(tester);

    expect(find.text('Ulaz je zabeležen na uređaju i čeka slanje serveru.'), findsOneWidget);
    expect(find.text('Pusti unutra'), findsNothing);
    await finish(tester);
  });

  testWidgets('a scan the server refused stays in sight until the usher has read it', (tester) async {
    await tester.runAsync(() async {
      await entrance.downloaded();
      await entrance.scannedOffline();
      entrance.fixture.sessions.online = true;
      await entrance.fixture.sessions.logInSession(username: 'redar2', password: 'fixture');
      await entrance.fixture.gateway.submit(
        AdmissionScan(
          eventId: admissionEvent,
          ticketId: paidTicket,
          scanId: 'drugi-redar',
          scannedAt: entrance.fixture.clock.now(),
        ),
        owner: otherUsher.id,
        idempotencyKey: 'drugi-redar',
      );
      await entrance.fixture.sessions.logInSession(username: 'redar', password: 'fixture');
    });

    await open(tester);

    expect(find.text('Server nije prihvatio ulaz $paidCode. Karta je već iskorišćena.'), findsOneWidget);
    await tester.tap(find.text('U redu'));
    await settle(tester);
    expect(find.textContaining('Server nije prihvatio'), findsNothing);
    await finish(tester);
  });

  testWidgets('signing out says how many scans wait and leaves them on the device', (tester) async {
    await tester.runAsync(() async {
      await entrance.downloaded();
      await entrance.scannedOffline();
    });

    await open(tester);
    await tester.tap(find.byTooltip('Odjavi se'));
    await settle(tester);
    expect(find.textContaining('1 ulaz čeka slanje'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Odjavi se'));
    await settle(tester);

    expect(appBarTitle('Događaji'), findsOneWidget);
    expect(await tester.runAsync(entrance.waitingInDatabase), 1);
    expect(await tester.runAsync(() => entrance.database.select(entrance.database.storedEvents).get()), isEmpty);
    await finish(tester);
  });
}
