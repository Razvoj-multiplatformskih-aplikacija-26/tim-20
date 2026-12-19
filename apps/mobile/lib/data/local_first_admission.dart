import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:use_cases/use_cases.dart';

import 'local/local_database.dart';

/// Waits between attempts while the server cannot be reached; the last value repeats.
const retryDelays = [
  Duration(seconds: 5),
  Duration(seconds: 10),
  Duration(seconds: 20),
  Duration(seconds: 40),
  Duration(seconds: 60),
];

/// The entrance as the device knows it. Screens read only from [database]; the server's answers are written into it.
final class LocalFirstAdmission implements AdmissionFeed {
  LocalFirstAdmission({
    required this.gateway,
    required this.database,
    required this.clock,
    this.delays = retryDelays,
    Random? random,
  }) : _random = random ?? Random.secure();

  final AdmissionGateway gateway;
  final LocalDatabase database;
  final Clock clock;
  final List<Duration> delays;
  final Random _random;
  Future<void>? _sending;
  var _sendAgain = false;
  var _attempt = 0;
  Timer? _retry;

  /// The wait chosen after the last failed attempt; null while nothing waits for a retry.
  Duration? nextRetry;

  @override
  Stream<AdmissionEvents?> watchEvents() =>
      _watch({database.signedInUsers, database.storedEvents, database.refreshes}, () async {
        if (await _owner() == null) return null;
        final refresh = await (database.select(
          database.refreshes,
        )..where((r) => r.scope.equals(_eventsScope))).getSingleOrNull();
        if (refresh == null) return null;
        final events = [
          for (final row in await database.select(database.storedEvents).get())
            EventDto.fromJson(_object(row.contract)).toDomain(),
        ]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
        return AdmissionEvents(events, refreshedAt: refresh.refreshedAt.toUtc());
      });

  @override
  Future<void> refreshEvents() async {
    final owner = await _requireOwner();
    final events = await gateway.fetchEvents(owner: owner);
    await database.transaction(() async {
      if (await _owner() != owner) return;
      await database.delete(database.storedEvents).go();
      await database.batch(
        (batch) => batch.insertAll(database.storedEvents, [
          for (final event in events)
            StoredEventsCompanion.insert(id: event.id.value, contract: jsonEncode(event.toDto().toJson())),
        ]),
      );
      await database
          .into(database.refreshes)
          .insertOnConflictUpdate(RefreshesCompanion.insert(scope: _eventsScope, refreshedAt: clock.now()));
    });
    unawaited(send());
  }

  @override
  Stream<AdmissionSnapshot?> watch(EventId eventId) =>
      _watch({database.signedInUsers, database.storedRosters, database.storedTickets, database.outbox}, () async {
        final owner = await _owner();
        if (owner == null) return null;
        final stored = await (database.select(
          database.storedRosters,
        )..where((r) => r.eventId.equals(eventId.value))).getSingleOrNull();
        if (stored == null) return null;
        final tickets = [
          for (final row
              in await (database.select(database.storedTickets)
                    ..where((t) => t.eventId.equals(eventId.value))
                    ..orderBy([(t) => OrderingTerm.asc(t.id)]))
                  .get())
            AdmissionTicketDto.fromJson(_object(row.contract)).toDomain(),
        ];
        return AdmissionSnapshot(
          AdmissionRoster(event: EventDto.fromJson(_object(stored.event)).toDomain(), tickets: tickets),
          refreshedAt: stored.refreshedAt.toUtc(),
          waiting: {for (final id in await _waiting(owner, eventId: eventId)) TicketId(id)},
        );
      });

  @override
  Future<void> refresh(EventId eventId) async {
    final owner = await _requireOwner();
    final roster = (await gateway.fetchRoster(eventId, owner: owner)).toDto();
    await database.transaction(() async {
      if (await _owner() != owner) return;
      final waiting = await _waiting(owner, eventId: eventId);
      await (database.delete(
        database.storedTickets,
      )..where((t) => t.eventId.equals(eventId.value) & t.id.isNotIn(waiting))).go();
      await database.batch(
        (batch) => batch.insertAll(database.storedTickets, [
          for (final ticket in roster.tickets)
            if (!waiting.contains(ticket.id))
              StoredTicketsCompanion.insert(
                id: ticket.id,
                eventId: eventId.value,
                contract: jsonEncode(ticket.toJson()),
              ),
        ], mode: InsertMode.insertOrReplace),
      );
      await database
          .into(database.storedRosters)
          .insertOnConflictUpdate(
            StoredRostersCompanion.insert(
              eventId: eventId.value,
              event: jsonEncode(roster.event.toJson()),
              refreshedAt: clock.now(),
            ),
          );
    });
    unawaited(send());
  }

  @override
  Future<void> record(AdmissionTicket ticket, {required EventId eventId, required DateTime scannedAt}) async {
    await database.transaction(() async {
      final owner = await _requireOwner();
      await _store(ticket, eventId: eventId);
      await database
          .into(database.outbox)
          .insert(
            OutboxCompanion.insert(
              idempotencyKey: _newKey(),
              scanId: _newKey(),
              ownerId: owner.value,
              eventId: eventId.value,
              ticketId: ticket.id.value,
              code: ticket.code,
              scannedAt: instantToJson(scannedAt),
            ),
          );
    });
    unawaited(send());
  }

  @override
  Stream<AdmissionQueue> watchQueue() => _watch({database.signedInUsers, database.outbox}, () async {
    final owner = await _owner();
    if (owner == null) return AdmissionQueue(waiting: 0);
    final rows =
        await (database.select(database.outbox)
              ..where((o) => o.ownerId.equals(owner.value))
              ..orderBy([(o) => OrderingTerm.asc(o.id)]))
            .get();
    return AdmissionQueue(
      waiting: rows.where((row) => row.problem == null).length,
      rejected: [
        for (final row in rows)
          if (row.problem case final problem?)
            RejectedAdmission(
              key: row.idempotencyKey,
              eventId: EventId(row.eventId),
              ticketId: TicketId(row.ticketId),
              code: row.code,
              scannedAt: DateTime.parse(row.scannedAt),
              reason: ProblemDto.fromJson(_object(problem)).toDomainError(),
            ),
      ],
    );
  });

  @override
  Future<void> acknowledge(String key) async {
    final owner = await _owner();
    if (owner == null) return;
    await (database.delete(
      database.outbox,
    )..where((o) => o.idempotencyKey.equals(key) & o.ownerId.equals(owner.value) & o.problem.isNotNull())).go();
  }

  @override
  Future<void> send() {
    _sendAgain = _sending != null;
    return _sending ??= _sendAll().whenComplete(() => _sending = null);
  }

  /// Stops the retry timer; the queue itself stays in the database.
  void close() => _retry?.cancel();

  Future<void> _sendAll() async {
    do {
      _sendAgain = false;
      while (await _sendNext()) {}
    } while (_sendAgain);
  }

  /// True when the next item may be sent at once.
  Future<bool> _sendNext() async {
    final owner = await _owner();
    if (owner == null) return false;
    final next =
        await (database.select(database.outbox)
              ..where((o) => o.ownerId.equals(owner.value) & o.problem.isNull())
              ..orderBy([(o) => OrderingTerm.asc(o.id)])
              ..limit(1))
            .getSingleOrNull();
    if (next == null) {
      _settled();
      return false;
    }
    final eventId = EventId(next.eventId);
    final scan = AdmissionScan(
      eventId: eventId,
      ticketId: TicketId(next.ticketId),
      scanId: next.scanId,
      scannedAt: DateTime.parse(next.scannedAt),
    );
    final AdmissionOutcome outcome;
    try {
      outcome = await gateway.submit(scan, owner: owner, idempotencyKey: next.idempotencyKey);
    } on RepositoryException catch (error) {
      switch (error.failure) {
        case RepositoryFailure.unreachable || RepositoryFailure.serverError || RepositoryFailure.unavailable:
          _retryLater(null);
        case RepositoryFailure.sessionExpired || RepositoryFailure.refused:
          _settled();
      }
      return false;
    }
    switch (outcome) {
      case AdmissionAccepted(:final ticket, :final replayed):
        await database.transaction(() async {
          await (database.delete(database.outbox)..where((o) => o.id.equals(next.id))).go();
          if (!(await _waiting(owner, eventId: eventId)).contains(ticket.id.value)) {
            await _store(ticket, eventId: eventId);
          }
        });
        _attempt = 0;
        if (replayed) await _refreshQuietly(eventId);
        return true;
      case AdmissionRejected(:final error):
        await _reject(next, error.toProblem());
        return true;
      case AdmissionKeyReused():
        await _reject(
          next,
          const ProblemDto(
            status: 422,
            code: ErrorCodes.idempotencyKeyReused,
            title: 'The key belongs to another scan',
          ),
        );
        return true;
      case AdmissionRetryLater(:final retryAfter):
        _retryLater(retryAfter);
        return false;
    }
  }

  void _retryLater(Duration? retryAfter) {
    final delay = retryAfter ?? delays[min(_attempt, delays.length - 1)];
    _attempt++;
    nextRetry = delay;
    _retry?.cancel();
    _retry = Timer(delay, () => unawaited(send()));
  }

  void _settled() {
    _attempt = 0;
    nextRetry = null;
    _retry?.cancel();
  }

  /// Takes the scan out of the queue and brings the ticket back to what the server holds.
  Future<void> _reject(OutboxData scan, ProblemDto problem) async {
    await (database.update(
      database.outbox,
    )..where((o) => o.id.equals(scan.id))).write(OutboxCompanion(problem: Value(jsonEncode(problem.toJson()))));
    await _refreshQuietly(EventId(scan.eventId));
  }

  Future<void> _refreshQuietly(EventId eventId) async {
    try {
      await refresh(eventId);
    } on RepositoryException {
      return;
    }
  }

  Future<Set<String>> _waiting(UserId owner, {required EventId eventId}) async => {
    for (final row in await (database.select(
      database.outbox,
    )..where((o) => o.ownerId.equals(owner.value) & o.eventId.equals(eventId.value) & o.problem.isNull())).get())
      row.ticketId,
  };

  Future<void> _store(AdmissionTicket ticket, {required EventId eventId}) => database
      .into(database.storedTickets)
      .insertOnConflictUpdate(
        StoredTicketsCompanion.insert(
          id: ticket.id.value,
          eventId: eventId.value,
          contract: jsonEncode(ticket.toDto().toJson()),
        ),
      );

  Future<UserId?> _owner() async {
    final row = await database.select(database.signedInUsers).getSingleOrNull();
    return row == null ? null : UserId(row.id);
  }

  Future<UserId> _requireOwner() async =>
      await _owner() ??
      (throw const RepositoryException('Nobody is signed in', failure: RepositoryFailure.sessionExpired));

  Stream<T> _watch<T>(Set<ResultSetImplementation<Object?, Object?>> tables, Future<T> Function() load) async* {
    yield await load();
    await for (final _ in database.tableUpdates(TableUpdateQuery.onAllTables(tables))) {
      yield await load();
    }
  }

  String _newKey() {
    final bytes = [for (var i = 0; i < 16; i++) _random.nextInt(256)];
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = [for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0')].join();
    return [
      hex.substring(0, 8),
      hex.substring(8, 12),
      hex.substring(12, 16),
      hex.substring(16, 20),
      hex.substring(20),
    ].join('-');
  }

  static const _eventsScope = 'events';

  static Map<String, Object?> _object(String json) => jsonDecode(json) as Map<String, Object?>;
}
