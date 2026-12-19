import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'local_database.g.dart';

/// The account whose data is on the device; the server's expiry lets the app start signed in without the network.
class SignedInUsers extends Table {
  TextColumn get id => text()();
  TextColumn get contract => text()();
  DateTimeColumn get expiresAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class StoredEvents extends Table {
  TextColumn get id => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Refreshes extends Table {
  TextColumn get scope => text()();
  DateTimeColumn get refreshedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {scope};
}

class StoredRosters extends Table {
  TextColumn get eventId => text()();
  TextColumn get event => text()();
  DateTimeColumn get refreshedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {eventId};
}

class StoredTickets extends Table {
  TextColumn get id => text()();
  TextColumn get eventId => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Scans the server has not answered yet, and the ones it rejected. A row belongs to the usher who scanned.
class Outbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get idempotencyKey => text().unique()();
  TextColumn get scanId => text()();
  TextColumn get ownerId => text()();
  TextColumn get eventId => text()();
  TextColumn get ticketId => text()();
  TextColumn get code => text()();

  /// Kept as sent, to the millisecond, so a retry carries exactly the same body.
  TextColumn get scannedAt => text()();
  TextColumn get problem => text().nullable()();
}

@DriftDatabase(tables: [SignedInUsers, StoredEvents, Refreshes, StoredRosters, StoredTickets, Outbox])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  /// The database file in the app's documents folder.
  LocalDatabase.open() : super(driftDatabase(name: 'ulaz'));

  @override
  int get schemaVersion => 1;

  /// Everything of the signed-in account except the queue, which waits for its owner.
  Future<void> clearCache() => transaction(() async {
    await delete(signedInUsers).go();
    await delete(storedEvents).go();
    await delete(refreshes).go();
    await delete(storedRosters).go();
    await delete(storedTickets).go();
  });
}
