@Tags(['db'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:api_contract/api_contract.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart';
import 'package:relic/relic.dart' show IOAdapter, RelicServer;
import 'package:server/server.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

late Pool<void> database;
late RelicServer server;
late Uri base;
late String demoPassword;
late String jwtSecret;

const browser = 'http://localhost:8081';

Future<void> migrateWithDbmate(Uri databaseUrl) async {
  final insideCompose = databaseUrl.replace(host: 'db', port: 5432, path: '/tim20_test');
  final result = await Process.run('docker', [
    'compose',
    'run',
    '--rm',
    '-e',
    'DATABASE_URL=$insideCompose',
    'migrate',
  ], workingDirectory: '../..');
  if (result.exitCode != 0) throw StateError('dbmate failed: ${result.stderr}');
}

Future<http.Response> get(String path, {String? token}) =>
    http.get(base.replace(path: path), headers: {'Authorization': ?bearer(token)});

String? bearer(String? token) => token == null ? null : 'Bearer $token';

Map<String, String> as(String token) => {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};

Future<http.Response> signIn(String login, {String? password, bool cookie = false}) => http.post(
  base.replace(path: ApiPaths.sessions),
  headers: {'Content-Type': 'application/json'},
  body: jsonEncode(LoginDto(username: login, password: password ?? demoPassword, cookie: cookie).toJson()),
);

Future<String> logIn(String login) async =>
    SessionDto.fromJson(jsonDecode((await signIn(login)).body) as Map<String, Object?>).token!;

Future<http.Response> reserve(String token, String eventId, int quantity) => http.post(
  base.replace(path: ApiPaths.reservations(eventId)),
  headers: as(token),
  body: jsonEncode(NewReservationDto(quantity: quantity).toJson()),
);

Future<http.Response> act(String token, String path, {Object? body}) => http.post(
  base.replace(path: path),
  headers: as(token),
  body: body == null ? null : jsonEncode(body),
);

Future<http.Response> scanTicket(
  String token,
  String ticket,
  String key, {
  String scan = 'scan-1',
  String event = 'e-1',
}) => http.post(
  base.replace(path: ApiPaths.admission(ticket)),
  headers: {...as(token), ApiHeaders.idempotencyKey: key},
  body: jsonEncode(AdmissionScanDto(eventId: event, scanId: scan, scannedAt: DateTime.utc(2026, 1, 1)).toJson()),
);

Map<String, Object?> problemOf(http.Response response) => jsonDecode(response.body) as Map<String, Object?>;

Future<int> activeTickets(String eventId) async {
  final rows = await database.execute(
    Sql.named('''
      SELECT count(*) FROM tickets
      WHERE event_id = @event AND (status IN ('paid', 'used') OR (status = 'reserved' AND expires_at > now()))
    '''),
    parameters: {'event': eventId},
  );
  return rows.single[0]! as int;
}

String tokenFor(String userId, String role, {required String secret, Duration expiresIn = const Duration(hours: 1)}) =>
    JWT({'name': userId, 'role': role}, subject: userId).sign(SecretKey(secret), expiresIn: expiresIn);

String codeOf(http.Response response) => (jsonDecode(response.body) as Map<String, Object?>)['code']! as String;

void main() {
  setUpAll(() async {
    final config = ServerConfig.fromEnvironment(serverEnvironment());
    demoPassword = config.demoPassword!;
    jwtSecret = config.jwtSecret;
    final admin = Pool<void>.withUrl(config.databaseUrl);
    await admin.execute('DROP DATABASE IF EXISTS tim20_test WITH (FORCE)');
    await admin.execute('CREATE DATABASE tim20_test');
    await admin.close();
    final url = Uri.parse(config.databaseUrl);
    database = Pool<void>.withUrl(
      url
          .replace(path: '/tim20_test', queryParameters: {...url.queryParameters, 'max_connection_count': '4'})
          .toString(),
    );
    await migrateWithDbmate(Uri.parse(config.databaseUrl));
    await seedDemoData(database, now: DateTime.now(), demoPassword: config.demoPassword);
    const clock = SystemClock();
    final handlers = TicketingHandlers(
      ticketing: PostgresTicketing(database),
      clock: clock,
      payments: FakePaymentGateway(apiKey: config.paymentApiKey),
    );
    server = RelicServer(() => IOAdapter.bind(InternetAddress.loopbackIPv4, port: 0));
    final sessions = SessionHandlers(
      accounts: AccountStore(database),
      secret: jwtSecret,
      ttl: const Duration(hours: 1),
    );
    await server.mountAndStart(buildHandler(handlers, sessions, corsOrigins: const [browser]));
    base = Uri.parse('http://localhost:${server.port}');
  });

  tearDownAll(() async {
    await server.close();
    await database.close();
  });

  test('events are public and sorted by start', () async {
    final answer = await get(ApiPaths.events);

    expect(answer.statusCode, 200);
    final events = [
      for (final item in jsonDecode(answer.body) as List<Object?>) EventDto.fromJson(item! as Map<String, Object?>),
    ];
    expect(events.length, greaterThanOrEqualTo(5));
    final starts = [for (final event in events) event.startsAt];
    expect(starts, [...starts]..sort());
    expect(events.first.price.currency, MoneyDto.rsd);
  });

  test('an unknown event is 404 not-found as a problem', () async {
    final answer = await get(ApiPaths.event('e-missing'));

    expect(answer.statusCode, 404);
    expect(answer.headers['content-type'], startsWith(ProblemDto.mediaType));
    expect(codeOf(answer), ErrorCodes.notFound);
  });

  test('the last-seat event has exactly one seat left', () async {
    final answer = await get(ApiPaths.seats('e-3'));

    expect(answer.statusCode, 200);
    expect(SeatsDto.fromJson(jsonDecode(answer.body) as Map<String, Object?>).remaining, 1);
  });

  test('the seed has ten tickets or more and every status at least twice', () async {
    final rows = await database.execute('''
      SELECT CASE WHEN status = 'reserved' AND expires_at < now() THEN 'expired' ELSE status END, count(*)
      FROM tickets
      GROUP BY 1
    ''');
    final counts = {for (final row in rows) row[0]! as String: row[1]! as int};

    expect(counts.values.fold(0, (sum, count) => sum + count), greaterThanOrEqualTo(10));
    for (final status in ['reserved', 'paid', 'used', 'cancelled', 'expired']) {
      expect(counts[status], greaterThanOrEqualTo(2), reason: status);
    }
  });

  test('the seed has an account for every role and two for the mobile app', () async {
    final rows = await database.execute('SELECT role, count(*) FROM users WHERE login IS NOT NULL GROUP BY role');
    final accounts = {for (final row in rows) row[0]! as String: row[1]! as int};

    expect(accounts, {'visitor': 2, 'organizer': 1, 'usher': 2});
  });

  test('an unknown route is 404 and a wrong method is 405', () async {
    expect((await get('/api/v1/nothing')).statusCode, 404);
    expect((await http.post(base.replace(path: ApiPaths.events))).statusCode, 405);
  });

  test('ana signs in and the session names her', () async {
    final answer = await signIn('ana');

    expect(answer.statusCode, 201);
    final session = SessionDto.fromJson(jsonDecode(answer.body) as Map<String, Object?>);
    expect(session.user.role, UserDto.visitor);
    final current = await get(ApiPaths.currentSession, token: session.token);
    expect(current.statusCode, 200);
    expect(SessionDto.fromJson(jsonDecode(current.body) as Map<String, Object?>).user.id, 'u-ana');
  });

  test('a wrong password and an unknown login are both 401 invalid-credentials', () async {
    final answers = [await signIn('ana', password: 'pogresna'), await signIn('niko')];

    expect(answers.map((answer) => answer.statusCode), [401, 401]);
    expect(answers.map(codeOf), everyElement(ErrorCodes.invalidCredentials));
  });

  test('without a token the server asks to sign in', () async {
    final answer = await get(ApiPaths.currentSession);

    expect(answer.statusCode, 401);
    expect(codeOf(answer), ErrorCodes.signInRequired);
  });

  test('a forged, foreign or expired token is 401 session-expired', () async {
    final tokens = [
      'lazni.token.ovde',
      tokenFor('u-ana', 'visitor', secret: 'another-secret-that-is-long-enough-0123456789'),
      tokenFor('u-ana', 'visitor', secret: jwtSecret, expiresIn: const Duration(minutes: -1)),
      JWT(
        const {'name': 'Ana', 'role': 'visitor'},
        subject: 'u-ana',
      ).sign(SecretKey(jwtSecret), algorithm: JWTAlgorithm.HS512, expiresIn: const Duration(hours: 1)),
    ];

    final answers = [for (final token in tokens) await get(ApiPaths.currentSession, token: token)];

    expect(answers.map((answer) => answer.statusCode), everyElement(401));
    expect(answers.map(codeOf), everyElement(ErrorCodes.sessionExpired));
    expect(answers.first.headers['www-authenticate'], 'Bearer');
  });

  test('a browser sign-in keeps the session in an HttpOnly cookie and signing out clears it', () async {
    final answer = await signIn('organizator', cookie: true);

    expect(answer.statusCode, 201);
    expect(SessionDto.fromJson(jsonDecode(answer.body) as Map<String, Object?>).token, isNull);
    final cookie = answer.headers['set-cookie']!;
    expect(cookie, allOf(startsWith('${ApiCookies.session}='), contains('HttpOnly'), contains('SameSite=Lax')));

    final session = cookie.split(';').first;
    final current = await http.get(base.replace(path: ApiPaths.currentSession), headers: {'Cookie': session});
    expect(current.statusCode, 200);
    final out = await http.delete(base.replace(path: ApiPaths.currentSession), headers: {'Cookie': session});
    expect(out.statusCode, 204);
    expect(out.headers['set-cookie'], contains('Max-Age=0'));
  });

  test('passwords are stored only as Argon2id hashes', () async {
    final rows = await database.execute('SELECT password_hash FROM users WHERE login IS NOT NULL');

    expect(rows, hasLength(5));
    for (final row in rows) {
      expect(row[0], startsWith(r'$argon2id$'));
    }
  });

  test('the browser origin from CORS_ORIGINS passes the preflight and another origin may not write', () async {
    final request = http.Request('OPTIONS', base.replace(path: ApiPaths.sessions))
      ..headers['Origin'] = browser
      ..headers['Access-Control-Request-Method'] = 'POST';
    final preflight = await http.Response.fromStream(await request.send());
    final foreign = await http.post(base.replace(path: ApiPaths.sessions), headers: {'Origin': 'http://evil.example'});

    expect(preflight.statusCode, 204);
    expect(preflight.headers['access-control-allow-origin'], browser);
    expect(preflight.headers['access-control-allow-credentials'], 'true');
    expect(foreign.statusCode, 403);
  });

  test('two visitors buying the last seat at once get one 201 and one 409 not-enough-seats', () async {
    final ana = await logIn('ana');
    final marko = await logIn('marko');

    final answers = await Future.wait([reserve(ana, 'e-3', 1), reserve(marko, 'e-3', 1)]);

    expect(answers.map((answer) => answer.statusCode), unorderedEquals([201, 409]));
    final late = answers.firstWhere((answer) => answer.statusCode == 409);
    expect(codeOf(late), ErrorCodes.notEnoughSeats);
    expect(problemOf(late)['value'], 0);
    expect(await activeTickets('e-3'), 5);
  });

  test('one visitor buying 3 and 3 from two devices at once gets one 201 and one 409 ticket-limit-exceeded', () async {
    final phone = await logIn('ana');
    final tablet = await logIn('ana');

    final answers = await Future.wait([reserve(phone, 'e-4', 3), reserve(tablet, 'e-4', 3)]);

    expect(answers.map((answer) => answer.statusCode), unorderedEquals([201, 409]));
    final late = answers.firstWhere((answer) => answer.statusCode == 409);
    expect(codeOf(late), ErrorCodes.ticketLimitExceeded);
    expect(problemOf(late)['max'], 4);
    expect(await activeTickets('e-4'), 3);
  });

  test('two admissions of one paid ticket at once give 200 and 409 ticket-already-used', () async {
    final organizer = await logIn('organizator');
    final usher = await logIn('redar');

    final answers = await Future.wait([
      act(organizer, ApiPaths.admission('t-03')),
      act(usher, ApiPaths.admission('t-03')),
    ]);

    expect(answers.map((answer) => answer.statusCode), unorderedEquals([200, 409]));
    expect(codeOf(answers.firstWhere((answer) => answer.statusCode == 409)), ErrorCodes.ticketAlreadyUsed);
  });

  test('only an usher can download the compact paid and used roster for an event', () async {
    final path = ApiPaths.admissionRoster('e-1');
    expect((await get(path)).statusCode, 401);
    for (final account in ['ana', 'organizator']) {
      expect((await get(path, token: await logIn(account))).statusCode, 403);
    }
    final usher = await logIn('redar2');
    expect((await get(ApiPaths.admissionRoster('missing'), token: usher)).statusCode, 404);
    final response = await get(path, token: usher);
    expect(response.statusCode, 200);
    final body = problemOf(response);
    final roster = AdmissionRosterDto.fromJson(body);
    expect(roster.event.id, 'e-1');
    expect(roster.tickets.map((t) => t.id), containsAll(['t-02', 't-03']));
    for (final entry in jsonObjects(body, 'tickets')) {
      expect(entry.keys, unorderedEquals(['id', 'code', 'status']));
      expect(AdmissionTicketDto.fromJson(entry).status.kind, isIn(['paid', 'used']));
    }
  });

  test('replay, same intent with a new key, and a competing usher produce one admission', () async {
    final first = await logIn('redar');
    final second = await logIn('redar2');
    final winner = await scanTicket(first, 't-22', 'lost-reply');
    expect(winner.statusCode, 200);
    final accepted = AdmissionTicketDto.fromJson(problemOf(winner));
    expect(accepted.status.at, isNot(DateTime.utc(2026, 1, 1)));
    expect(accepted.status.by, 'u-usher');

    final replay = await scanTicket(first, 't-22', 'lost-reply');
    expect(replay.headers['idempotent-replayed'], 'true');
    expect(replay.body, winner.body);
    final sameIntent = await scanTicket(first, 't-22', 'new-key');
    expect(sameIntent.body, winner.body);
    for (final reused in [
      await scanTicket(first, 't-22', 'lost-reply', scan: 'different-scan'),
      await scanTicket(first, 't-23', 'lost-reply'),
    ]) {
      expect(reused.statusCode, 422);
      expect(codeOf(reused), ErrorCodes.idempotencyKeyReused);
    }
    final loser = await scanTicket(second, 't-22', 'lost-reply');
    expect(loser.statusCode, 409);
    expect(codeOf(loser), ErrorCodes.ticketAlreadyUsed);
    final rejectedAgain = await scanTicket(second, 't-22', 'lost-reply');
    expect(rejectedAgain.headers['idempotent-replayed'], 'true');
    expect(rejectedAgain.body, loser.body);
    final rows = await database.execute("SELECT actor_id, observed_at FROM admission_scans WHERE ticket_id = 't-22'");
    expect(rows.single.first, 'u-usher');
    expect((rows.single.last! as DateTime).toUtc(), DateTime.utc(2026, 1, 1));
  });

  test('two concurrent independent scans converge on the winning usher and server time', () async {
    final ushers = await Future.wait([logIn('redar'), logIn('redar2')]);
    final responses = await Future.wait([
      scanTicket(ushers.first, 't-23', 'door-a'),
      scanTicket(ushers.last, 't-23', 'door-b', scan: 'scan-b'),
    ]);
    expect(responses.map((r) => r.statusCode), unorderedEquals([200, 409]));
    expect(codeOf(responses.singleWhere((r) => r.statusCode == 409)), ErrorCodes.ticketAlreadyUsed);
    final winner = problemOf(responses.singleWhere((r) => r.statusCode == 200));
    for (final token in ushers) {
      final body = problemOf(await get(ApiPaths.admissionRoster('e-1'), token: token));
      expect(jsonObjects(body, 'tickets').singleWhere((t) => t['id'] == 't-23'), winner);
    }
  });

  test('a busy key can retry and an incomplete or unauthorized scan cannot admit', () async {
    final usher = await logIn('redar');
    await database.runTx((tx) async {
      await tx.execute(
        Sql.named('SELECT pg_advisory_xact_lock(hashtextextended(@scope, 0))'),
        parameters: {
          'scope': jsonEncode(['u-usher', 'busy']),
        },
      );
      final busy = await scanTicket(usher, 't-29', 'busy');
      expect(busy.statusCode, 409);
      expect(codeOf(busy), ErrorCodes.idempotencyKeyInUse);
    });
    expect((await scanTicket(await logIn('ana'), 't-29', 'no')).statusCode, 403);
    expect((await scanTicket(usher, 't-29', 'wrong-event', event: 'e-5')).statusCode, 404);
    expect((await act(usher, ApiPaths.admission('t-29'), body: {'eventId': 'e-1'})).statusCode, 400);
    expect((await scanTicket(usher, 't-29', 'busy')).statusCode, 200);
  });

  test('a visitor may not confirm a payment or admit a ticket, even their own', () async {
    final ana = await logIn('ana');

    final answers = [await act(ana, ApiPaths.paymentConfirmation('t-01')), await act(ana, ApiPaths.admission('t-02'))];

    expect(answers.map((answer) => answer.statusCode), [403, 403]);
    expect(answers.map(codeOf), everyElement(ErrorCodes.notAllowed));
  });

  test("a visitor neither sees nor cancels someone else's ticket", () async {
    final ana = await logIn('ana');

    final seen = await get(ApiPaths.ticket('t-28'), token: ana);
    final cancelled = await act(ana, ApiPaths.cancellation('t-28'), body: const CancellationDto().toJson());

    expect([seen.statusCode, cancelled.statusCode], [404, 404]);
    expect(codeOf(cancelled), ErrorCodes.notFound);
  });

  test('a visitor cancelling within 24 hours gets 422 cancellation-too-late, the organizer may void', () async {
    final late = await act(await logIn('ana'), ApiPaths.cancellation('t-04'), body: const CancellationDto().toJson());
    final voided = await act(
      await logIn('organizator'),
      ApiPaths.cancellation('t-18'),
      body: const CancellationDto(reason: 'Duplikat.').toJson(),
    );

    expect(late.statusCode, 422);
    expect(codeOf(late), ErrorCodes.cancellationTooLate);
    expect(problemOf(late)['min'], 1440);
    expect(voided.statusCode, 200);
    expect(TicketDto.fromJson(problemOf(voided)).status.kind, TicketStatusDto.cancelled);
  });

  test('five tickets at once are 422 invalid-ticket-quantity with the limits of the rule', () async {
    final answer = await reserve(await logIn('ana'), 'e-1', 5);

    expect(answer.statusCode, 422);
    expect(codeOf(answer), ErrorCodes.invalidTicketQuantity);
    expect([problemOf(answer)['min'], problemOf(answer)['max']], [1, 4]);
  });

  test('paying a reservation past its deadline is 409 reservation-expired', () async {
    final answer = await act(await logIn('marko'), ApiPaths.payment('t-05'));

    expect(answer.statusCode, 409);
    expect(codeOf(answer), ErrorCodes.reservationExpired);
  });

  test('ana pays her reservation through the fake gateway', () async {
    final answer = await act(await logIn('ana'), ApiPaths.payment('t-01'));

    expect(answer.statusCode, 200);
    expect(TicketDto.fromJson(problemOf(answer)).status.kind, TicketStatusDto.paid);
  });

  test('a visitor reads only their own tickets and never the tickets of an event', () async {
    final ana = await logIn('ana');

    final own = await get(ApiPaths.ticketsOfUser('u-ana'), token: ana);
    final others = await get(ApiPaths.ticketsOfUser('u-marko'), token: ana);
    final event = await get(ApiPaths.eventTickets('e-1'), token: ana);

    expect((jsonDecode(own.body) as List<Object?>), isNotEmpty);
    expect(jsonDecode(others.body), isEmpty);
    expect(event.statusCode, 403);
    expect(codeOf(event), ErrorCodes.notAllowed);
  });

  test('the usher sees the tickets of every event', () async {
    final answer = await get(ApiPaths.eventTickets('e-1'), token: await logIn('redar'));

    expect(answer.statusCode, 200);
    expect((jsonDecode(answer.body) as List<Object?>).length, greaterThanOrEqualTo(10));
  });

  test('an organizer cannot list another organizer\'s event tickets', () async {
    final otherOrganizer = tokenFor('u-other', 'organizer', secret: jwtSecret);
    final answer = await get(ApiPaths.eventTickets('e-1'), token: otherOrganizer);

    expect(answer.statusCode, 404);
    expect(codeOf(answer), ErrorCodes.notFound);
  });

  test('a reservation without a token is 401 sign-in-required', () async {
    final answer = await http.post(
      base.replace(path: ApiPaths.reservations('e-1')),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(const NewReservationDto(quantity: 1).toJson()),
    );

    expect(answer.statusCode, 401);
    expect(codeOf(answer), ErrorCodes.signInRequired);
  });
}
