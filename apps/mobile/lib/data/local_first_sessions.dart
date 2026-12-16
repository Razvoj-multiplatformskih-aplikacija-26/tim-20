import 'dart:convert';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

import 'local/local_database.dart';

/// Remembers who signed in, so the app opens with that account and its data when the server cannot be reached.
final class LocalFirstSessions implements SessionRepository {
  LocalFirstSessions({required this.remote, required this.database, required this.clock});

  final SessionDetailsRepository remote;
  final LocalDatabase database;
  final Clock clock;

  @override
  Future<User?> logIn({required String username, required String password}) async {
    final session = await remote.logInSession(username: username, password: password);
    if (session != null) await _remember(session);
    return session?.user;
  }

  /// Without the network only a stored token with an unexpired sign-in of the same account is restored.
  @override
  Future<User?> current() async {
    if (!await remote.hasStoredToken()) {
      await database.clearCache();
      return null;
    }
    try {
      final session = await remote.currentSession();
      if (session == null) {
        await database.clearCache();
        return null;
      }
      await _remember(session);
      return session.user;
    } on RepositoryException catch (error) {
      switch (error.failure) {
        case RepositoryFailure.unreachable || RepositoryFailure.serverError || RepositoryFailure.unavailable:
          return _rememberedOrExpired(error);
        case RepositoryFailure.sessionExpired:
          await database.clearCache();
          rethrow;
        case RepositoryFailure.refused:
          rethrow;
      }
    }
  }

  /// Signing out without the network still forgets the account here; the unsent scans wait for their owner.
  @override
  Future<void> logOut() async {
    try {
      await remote.logOut();
    } on RepositoryException {
      return;
    } finally {
      await database.clearCache();
    }
  }

  @override
  Stream<void> get expirations => remote.expirations.asyncMap((_) => database.clearCache());

  Future<User> _rememberedOrExpired(RepositoryException cause) async {
    final row = await database.select(database.signedInUsers).getSingleOrNull();
    if (row == null) throw cause;
    if (!clock.now().isBefore(row.expiresAt)) {
      await database.clearCache();
      throw RepositoryException('The sign-in expired', failure: RepositoryFailure.sessionExpired, cause: cause);
    }
    return UserDto.fromJson(jsonDecode(row.contract) as Map<String, Object?>).toDomain();
  }

  Future<void> _remember(SessionDetails session) => database.transaction(() async {
    final user = session.user;
    final remembered = await database.select(database.signedInUsers).getSingleOrNull();
    if (remembered != null && remembered.id != user.id.value) await database.clearCache();
    await database
        .into(database.signedInUsers)
        .insertOnConflictUpdate(
          SignedInUsersCompanion.insert(
            id: user.id.value,
            contract: jsonEncode(user.toDto().toJson()),
            expiresAt: session.expiresAt,
          ),
        );
  });
}
