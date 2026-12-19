import 'dart:convert';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:use_cases/use_cases.dart';

import 'api_client.dart';

final class HttpAdmissionGateway implements AdmissionGateway {
  const HttpAdmissionGateway(this._api);
  final ApiClient _api;

  /// Verify the bearer with the server and pin it for the subsequent request.
  /// Cookie credentials can change between requests, so are unsuitable for the queue.
  Future<http.Response> _request(
    UserId owner,
    String method,
    String path, {
    Map<String, Object?>? body,
    String? key,
  }) async {
    if (_api.keepsSessionInCookie) {
      throw const RepositoryException('Device credential required', failure: RepositoryFailure.refused);
    }
    final token = await _api.tokens.read();
    if (token == null) throw _expired;
    final response = await _api.requestWithToken('GET', ApiPaths.currentSession, token: token);
    if (response.statusCode != 200) return response;
    final user = _read(response, (json) => SessionDto.fromJson(object(json)).user.toDomain());
    if (user.id != owner || !AccessPolicy.canUseMobileAdmission(user)) {
      throw const RepositoryException('Account cannot send this queue', failure: RepositoryFailure.refused);
    }
    return _api.requestWithToken(method, path, token: token, body: body, idempotencyKey: key);
  }

  @override
  Future<List<Event>> fetchEvents({required UserId owner}) async {
    final response = await _request(owner, 'GET', ApiPaths.events);
    return _read(response, (json) => [for (final item in objects(json)) EventDto.fromJson(item).toDomain()]);
  }

  @override
  Future<AdmissionRoster> fetchRoster(EventId eventId, {required UserId owner}) async {
    final response = await _request(owner, 'GET', ApiPaths.admissionRoster(eventId.value));
    return _read(response, (json) => AdmissionRosterDto.fromJson(object(json)).toDomain());
  }

  @override
  Future<AdmissionOutcome> submit(AdmissionScan scan, {required UserId owner, required String idempotencyKey}) async {
    final response = await _request(
      owner,
      'POST',
      ApiPaths.admission(scan.ticketId.value),
      key: idempotencyKey,
      body: scan.toDto().toJson(),
    );
    final status = response.statusCode;
    if (status == 401) throw _expired;
    if (status == 429 || status == 408 || status >= 500) return _retry(response);
    if (status == 200) {
      final ticket = _read(response, (json) => AdmissionTicketDto.fromJson(object(json)).toDomain());
      return AdmissionAccepted(ticket, replayed: response.headers['idempotent-replayed'] == 'true');
    }
    if (status >= 400 && status < 500) {
      final ProblemDto problem;
      try {
        problem = ProblemDto.fromJson(object(jsonDecode(utf8.decode(response.bodyBytes))));
      } on FormatException {
        throw RepositoryException('Server refused admission ($status)', failure: RepositoryFailure.refused);
      }
      if (status == 409 && problem.code == ErrorCodes.idempotencyKeyInUse) return _retry(response);
      if (status == 422 && problem.code == ErrorCodes.idempotencyKeyReused) return const AdmissionKeyReused();
      if (readJson(problem.toDomainError) case final error?) return AdmissionRejected(error);
      throw RepositoryException('Refused: ${problem.code}', failure: RepositoryFailure.refused);
    }
    throw RepositoryException('Unexpected admission response $status', failure: RepositoryFailure.serverError);
  }

  AdmissionRetryLater _retry(http.Response response) {
    final value = response.headers['retry-after'];
    if (value == null) return const AdmissionRetryLater();
    final seconds = int.tryParse(value);
    if (seconds != null && seconds >= 0) return AdmissionRetryLater(retryAfter: Duration(seconds: seconds));
    try {
      final wait = parseHttpDate(value).difference(DateTime.now().toUtc());
      return AdmissionRetryLater(retryAfter: wait.isNegative ? Duration.zero : wait);
    } on FormatException {
      return const AdmissionRetryLater();
    }
  }
}

const _expired = RepositoryException('Session expired', failure: RepositoryFailure.sessionExpired);

T _read<T>(http.Response response, T Function(Object?) decode) {
  final status = response.statusCode;
  if (status == 401) throw _expired;
  if (status != 200) {
    throw RepositoryException(
      'Server answered $status',
      failure: status >= 500 || status == 429 || status == 408
          ? RepositoryFailure.serverError
          : RepositoryFailure.refused,
    );
  }
  return readJson(() => decode(jsonDecode(utf8.decode(response.bodyBytes))));
}
