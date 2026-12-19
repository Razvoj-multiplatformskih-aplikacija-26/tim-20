import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

final now = DateTime.utc(2026, 12, 15, 19);
const usher = User(id: UserId('u-usher'), name: 'Redar', role: Role.usher);
const ana = User(id: UserId('u-ana'), name: 'Ana Anić', role: Role.visitor);

final event = Event(
  id: const EventId('e-1'),
  name: 'Brucošijada',
  venue: 'Dom omladine',
  startsAt: now,
  priceRsd: 1200,
  capacity: 50,
  organizerId: const UserId('u-org'),
);

AdmissionRoster roster(List<AdmissionTicket> tickets) => AdmissionRoster(event: event, tickets: tickets);

final paid = AdmissionTicket(
  id: const TicketId('t-1'),
  code: 'T20-t-1',
  status: Paid(paidAt: now.subtract(const Duration(days: 1))),
);
final used = AdmissionTicket(
  id: const TicketId('t-2'),
  code: 'T20-t-2',
  status: Used(scannedAt: now, scannedBy: usher.id),
);

final class RecordingFeed implements AdmissionFeed {
  final recorded = <(AdmissionTicket, EventId, DateTime)>[];

  @override
  Future<void> record(AdmissionTicket ticket, {required EventId eventId, required DateTime scannedAt}) async =>
      recorded.add((ticket, eventId, scannedAt));

  @override
  Future<void> acknowledge(String key) async {}

  @override
  Future<void> refresh(EventId eventId) async {}

  @override
  Future<void> refreshEvents() async {}

  @override
  Future<void> send() async {}

  @override
  Stream<AdmissionSnapshot?> watch(EventId eventId) => const Stream.empty();

  @override
  Stream<AdmissionEvents?> watchEvents() => const Stream.empty();

  @override
  Stream<AdmissionQueue> watchQueue() => const Stream.empty();
}

void main() {
  late RecordingFeed feed;
  late RecordAdmission recordAdmission;

  setUp(() {
    feed = RecordingFeed();
    recordAdmission = RecordAdmission(feed: feed, clock: FixedClock(now));
  });

  test('a scanned paid ticket goes into the queue as used, with the time of the scan', () async {
    final result = await recordAdmission.scanned(roster([paid, used]), code: 'T20-t-1', by: usher);

    final admitted = result.valueOrNull!;
    expect(admitted.status, Used(scannedAt: now, scannedBy: usher.id));
    expect(feed.recorded, hasLength(1));
    expect(feed.recorded.single.$1.id, paid.id);
    expect(feed.recorded.single.$2, event.id);
    expect(feed.recorded.single.$3, now);
  });

  test('a code that is not on the roster is not found and nothing is queued', () async {
    expect(
      await recordAdmission.scanned(roster([paid]), code: 'T20-nema', by: usher),
      const Failure<AdmissionTicket>(NotFound()),
    );
    expect(feed.recorded, isEmpty);
  });

  test('a ticket the roster already shows as used is refused on the device', () async {
    expect(
      await recordAdmission(roster([paid, used]), id: used.id, by: usher),
      const Failure<AdmissionTicket>(TicketAlreadyUsed()),
    );
    expect(feed.recorded, isEmpty);
  });

  test('a visitor cannot record an admission', () async {
    expect(await recordAdmission(roster([paid]), id: paid.id, by: ana), const Failure<AdmissionTicket>(NotAllowed()));
  });
}
