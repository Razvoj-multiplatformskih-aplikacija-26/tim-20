import 'dart:convert';

import 'package:api_client/api_client.dart';
import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

const owner = UserId('usher');
const other = UserId('other');
final scan = AdmissionScan(
  eventId: const EventId('e'),
  ticketId: const TicketId('t'),
  scanId: 's',
  scannedAt: DateTime.utc(2026),
);
final entry = AdmissionTicket(
  id: scan.ticketId,
  code: 'T20-t',
  status: Used(scannedAt: DateTime.utc(2026, 12), scannedBy: owner),
);

http.Response session(UserId id) => http.Response(
  jsonEncode(
    SessionDto(
      user: UserDto(id: id.value, role: 'usher', name: 'Redar'),
      expiresAt: DateTime.utc(2027),
    ).toJson(),
  ),
  200,
);

Future<HttpAdmissionGateway> gateway(Future<http.Response> Function(http.Request) handle, {TokenStore? tokens}) async {
  final store = tokens ?? MemoryTokenStore();
  await store.write('original');
  return HttpAdmissionGateway(
    ApiClient(
      baseUri: Uri.parse('https://example.test'),
      tokens: store,
      httpClient: MockClient(handle),
      keepsSessionInCookie: false,
    ),
  );
}

void main() {
  test('a login change during verification cannot send a scan as the new usher', () async {
    final tokens = MemoryTokenStore();
    final adapter = await gateway((request) async {
      if (request.url.path == ApiPaths.currentSession) {
        await tokens.write('replacement');
        return session(request.headers['authorization'] == 'Bearer original' ? owner : other);
      }
      expect(request.headers['authorization'], 'Bearer original');
      expect(request.headers['idempotency-key'], 'one');
      expect(request.url.path, ApiPaths.admission('t'));
      expect(jsonDecode(request.body), scan.toDto().toJson());
      return http.Response(jsonEncode(entry.toDto().toJson()), 200, headers: {'idempotent-replayed': 'true'});
    }, tokens: tokens);
    final result = await adapter.submit(scan, owner: owner, idempotencyKey: 'one') as AdmissionAccepted;
    expect(result.ticket.status, entry.status);
    expect(result.replayed, isTrue);
    await expectLater(
      adapter.submit(scan, owner: owner, idempotencyKey: 'one'),
      throwsA(isA<RepositoryException>().having((e) => e.failure, 'failure', RepositoryFailure.refused)),
    );
  });

  test('the queue distinguishes busy, throttled, expired and permanently refused scans', () async {
    late http.Response answer;
    final adapter = await gateway((r) async => r.url.path == ApiPaths.currentSession ? session(owner) : answer);
    Future<AdmissionOutcome> send() => adapter.submit(scan, owner: owner, idempotencyKey: 'one');
    for (final status in [408, 429, 503]) {
      answer = http.Response('temporarily unavailable', status, headers: {'retry-after': '12'});
      expect(
        await send(),
        isA<AdmissionRetryLater>().having((o) => o.retryAfter, 'retry', const Duration(seconds: 12)),
      );
    }
    for (final (code, status, matcher) in [
      (ErrorCodes.idempotencyKeyInUse, 409, isA<AdmissionRetryLater>()),
      (ErrorCodes.idempotencyKeyReused, 422, isA<AdmissionKeyReused>()),
      (
        ErrorCodes.ticketAlreadyUsed,
        409,
        isA<AdmissionRejected>().having((r) => r.error, 'error', const TicketAlreadyUsed()),
      ),
    ]) {
      answer = http.Response(jsonEncode(ProblemDto(code: code, status: status, title: code).toJson()), status);
      expect(await send(), matcher);
    }
    answer = http.Response('', 401);
    await expectLater(
      send(),
      throwsA(isA<RepositoryException>().having((e) => e.failure, 'failure', RepositoryFailure.sessionExpired)),
    );
  });

  test('an unknown status in an admission rejection becomes a repository server error', () async {
    final problem = ProblemDto(
      status: 409,
      code: ErrorCodes.invalidTransition,
      title: 'Invalid transition',
      from: const TicketStatusDto(kind: 'refunded'),
      to: entry.status.toDto(),
    );
    final adapter = await gateway((request) async {
      if (request.url.path == ApiPaths.currentSession) return session(owner);
      return http.Response(jsonEncode(problem.toJson()), problem.status);
    });

    await expectLater(
      adapter.submit(scan, owner: owner, idempotencyKey: 'one'),
      throwsA(isA<RepositoryException>().having((e) => e.failure, 'failure', RepositoryFailure.serverError)),
    );
  });
}
