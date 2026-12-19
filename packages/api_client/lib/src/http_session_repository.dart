import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

import 'api_client.dart';

final class HttpSessionRepository implements SessionDetailsRepository {
  const HttpSessionRepository(this._api);

  final ApiClient _api;

  @override
  Future<User?> logIn({required String username, required String password}) async =>
      (await logInSession(username: username, password: password))?.user;

  @override
  Future<SessionDetails?> logInSession({required String username, required String password}) async {
    final login = LoginDto(username: username, password: password, cookie: _api.keepsSessionInCookie);
    final answer = await _api.post(ApiPaths.sessions, body: login.toJson());
    if (answer case ApiRefused(problem: ProblemDto(code: ErrorCodes.invalidCredentials))) return null;
    final session = accepted(answer, (json) => SessionDto.fromJson(object(json)));
    final details = readJson(() => _details(session));
    if (session.token case final token?) await _api.tokens.write(token);
    return details;
  }

  @override
  Future<User?> current() async => (await currentSession())?.user;

  @override
  Future<bool> hasStoredToken() async => !_api.keepsSessionInCookie && await _api.tokens.read() != null;

  /// Report and discard an expired device session.
  @override
  Future<SessionDetails?> currentSession() async {
    if (!_api.keepsSessionInCookie && !await hasStoredToken()) return null;
    try {
      final answer = await _api.get(ApiPaths.currentSession);
      return accepted<SessionDetails>(answer, (json) => _details(SessionDto.fromJson(object(json))));
    } on RepositoryException catch (error) {
      if (error.failure != RepositoryFailure.sessionExpired) rethrow;
      try {
        await _api.tokens.clear();
      } catch (_) {}
      if (_api.keepsSessionInCookie) return null;
      rethrow;
    }
  }

  @override
  Future<void> logOut() async {
    try {
      await _api.delete(ApiPaths.currentSession);
    } finally {
      await _api.tokens.clear();
    }
  }

  SessionDetails _details(SessionDto dto) => SessionDetails(user: dto.user.toDomain(), expiresAt: dto.expiresAt);

  @override
  Stream<void> get expirations => _api.expirations;
}
