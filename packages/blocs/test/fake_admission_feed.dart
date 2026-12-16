import 'dart:async';

import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

final now = DateTime.utc(2026, 12, 16, 19);
const usher = User(id: UserId('u-usher'), name: 'Redar', role: Role.usher);

final entrance = Event(
  id: const EventId('e-1'),
  name: 'Brucošijada',
  venue: 'Dom omladine',
  startsAt: now,
  priceRsd: 1200,
  capacity: 50,
  organizerId: const UserId('u-org'),
);

final paidEntry = AdmissionTicket(
  id: const TicketId('t-1'),
  code: 'T20-t-1',
  status: Paid(paidAt: now.subtract(const Duration(days: 1))),
);

const unreachable = RepositoryException('Simulated outage', failure: RepositoryFailure.unreachable);

/// The device copy in memory: a refresh copies [server] into it unless [online] is false.
final class FakeAdmissionFeed implements AdmissionFeed {
  FakeAdmissionFeed({List<AdmissionTicket>? server}) : server = server ?? [paidEntry];

  List<AdmissionTicket> server;
  bool online = true;
  AdmissionSnapshot? stored;
  AdmissionEvents? storedEvents;
  final recorded = <AdmissionTicket>[];
  var sends = 0;
  final acknowledged = <String>[];
  final _snapshots = StreamController<AdmissionSnapshot?>.broadcast();
  final _events = StreamController<AdmissionEvents?>.broadcast();
  final queue = StreamController<AdmissionQueue>.broadcast();

  @override
  Stream<AdmissionSnapshot?> watch(EventId eventId) async* {
    yield stored;
    yield* _snapshots.stream;
  }

  @override
  Future<void> refresh(EventId eventId) async {
    if (!online) throw unreachable;
    _store(
      AdmissionRoster(event: entrance, tickets: server),
      refreshedAt: now,
    );
  }

  @override
  Future<void> record(AdmissionTicket ticket, {required EventId eventId, required DateTime scannedAt}) async {
    recorded.add(ticket);
    final current = stored!;
    _store(
      AdmissionRoster(
        event: current.roster.event,
        tickets: [for (final entry in current.roster.tickets) entry.id == ticket.id ? ticket : entry],
      ),
      refreshedAt: current.refreshedAt,
      waiting: {...current.waiting, ticket.id},
    );
  }

  @override
  Stream<AdmissionEvents?> watchEvents() async* {
    yield storedEvents;
    yield* _events.stream;
  }

  @override
  Future<void> refreshEvents() async {
    if (!online) throw unreachable;
    _events.add(storedEvents = AdmissionEvents([entrance], refreshedAt: now));
  }

  @override
  Stream<AdmissionQueue> watchQueue() => queue.stream;

  @override
  Future<void> acknowledge(String key) async => acknowledged.add(key);

  @override
  Future<void> send() async => sends++;

  void _store(AdmissionRoster roster, {required DateTime refreshedAt, Set<TicketId> waiting = const {}}) =>
      _snapshots.add(stored = AdmissionSnapshot(roster, refreshedAt: refreshedAt, waiting: waiting));
}

final class ScriptedScanner implements TicketScanner {
  ScriptedScanner(this.result);

  TicketScanResult result;

  @override
  Future<TicketScanResult> scan() async => result;
}
