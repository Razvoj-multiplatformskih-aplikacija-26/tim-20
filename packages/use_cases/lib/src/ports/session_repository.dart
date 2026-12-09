import 'package:domain/domain.dart';

abstract interface class SessionRepository {
  /// Null when the username or the password is wrong.
  Future<User?> logIn({required String username, required String password});

  Future<User?> current();

  Future<void> logOut();

  /// Fires when the server no longer accepts the session.
  Stream<void> get expirations;
}

/// Server-verified details needed to restore the session while offline.
/// Credentials are handled separately by the platform token store.
final class SessionDetails {
  const SessionDetails({required this.user, required this.expiresAt});

  final User user;
  final DateTime expiresAt;
}

abstract interface class SessionDetailsRepository implements SessionRepository {
  Future<SessionDetails?> logInSession({required String username, required String password});

  Future<SessionDetails?> currentSession();

  /// Checks only the device token store. An HttpOnly cookie is opaque to Dart.
  Future<bool> hasStoredToken();
}
