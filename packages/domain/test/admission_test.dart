import 'package:domain/domain.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  AdmissionTicket entry(TicketStatus status) =>
      AdmissionTicket(id: const TicketId('t-1'), code: 'T20-t-1', status: status);

  group('admitFromRoster', () {
    test('marks a paid ticket used by the usher at the moment of the scan', () {
      final result = admitFromRoster(entry(paid()), by: usher, now: now);
      expect(result.valueOrNull?.status, Used(scannedAt: now, scannedBy: usher.id));
      expect(result.valueOrNull?.code, 'T20-t-1');
    });

    test('rejects a ticket that the roster already shows as used', () {
      final used = entry(Used(scannedAt: now, scannedBy: usher.id));
      expect(admitFromRoster(used, by: usher, now: now), const Failure<AdmissionTicket>(TicketAlreadyUsed()));
    });

    test('rejects a visitor', () {
      expect(admitFromRoster(entry(paid()), by: ana, now: now), const Failure<AdmissionTicket>(NotAllowed()));
    });

    test('rejects a ticket that is not paid', () {
      expect(admitFromRoster(entry(reserved()), by: usher, now: now).isSuccess, isFalse);
    });
  });
}
