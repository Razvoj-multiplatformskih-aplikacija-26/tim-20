import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

import 'fake_admission_feed.dart';

void main() {
  late FakeAdmissionFeed feed;

  setUp(() => feed = FakeAdmissionFeed());

  group('AdmissionEventsBloc', () {
    AdmissionEventsBloc build() {
      final bloc = AdmissionEventsBloc(
        watchAdmissionEvents: WatchAdmissionEvents(feed: feed),
        refreshAdmissionEvents: RefreshAdmissionEvents(feed: feed),
      );
      addTearDown(bloc.close);
      return bloc;
    }

    test('lists the downloaded events', () async {
      final bloc = build()..add(const AdmissionEventsRequested());

      final state = await bloc.stream.firstWhere((state) => state is AdmissionEventsLoaded) as AdmissionEventsLoaded;
      expect(state.events.single.id, entrance.id);
      expect(state.refreshedAt, now);
    });

    test('without the network it shows the stored events with the reason', () async {
      feed
        ..storedEvents = AdmissionEvents([entrance], refreshedAt: now)
        ..online = false;
      final bloc = build()..add(const AdmissionEventsRequested());

      final state = await bloc.stream.firstWhere(
        (state) => state is AdmissionEventsLoaded && state.refreshFailure != null,
      ) as AdmissionEventsLoaded;
      expect(state.events.single.id, entrance.id);
      expect(state.refreshFailure, unreachable);
    });

    test('without the network and without a copy it fails', () async {
      feed.online = false;
      final bloc = build()..add(const AdmissionEventsRequested());

      expect(
        await bloc.stream.firstWhere((state) => state is AdmissionEventsFailure),
        const AdmissionEventsFailure(unreachable),
      );
    });
  });

  group('AdmissionQueueBloc', () {
    AdmissionQueueBloc build() {
      final bloc = AdmissionQueueBloc(
        watchAdmissionQueue: WatchAdmissionQueue(feed: feed),
        sendAdmissions: SendAdmissions(feed: feed),
        acknowledgeAdmissionRejection: AcknowledgeAdmissionRejection(feed: feed),
      );
      addTearDown(bloc.close);
      return bloc;
    }

    final rejection = RejectedAdmission(
      key: 'k-1',
      eventId: entrance.id,
      ticketId: paidEntry.id,
      code: paidEntry.code,
      scannedAt: now,
      reason: const TicketAlreadyUsed(),
    );

    test('sends what waits when it starts and when the app comes back', () async {
      final bloc = build()..add(const AdmissionQueueWatched());
      await Future<void>.delayed(Duration.zero);
      expect(feed.sends, 1);

      bloc.add(const AdmissionQueueResumed());
      await Future<void>.delayed(Duration.zero);
      expect(feed.sends, 2);
    });

    test('shows the waiting scans and the rejected ones until the usher has read them', () async {
      final bloc = build()..add(const AdmissionQueueWatched());
      await Future<void>.delayed(Duration.zero);

      feed.queue.add(AdmissionQueue(waiting: 2, rejected: [rejection]));
      final state = await bloc.stream.firstWhere((state) => state.rejected.isNotEmpty);
      expect(state.waiting, 2);
      expect(state.rejected.single.reason, const TicketAlreadyUsed());

      bloc.add(const AdmissionRejectionAcknowledged('k-1'));
      await Future<void>.delayed(Duration.zero);
      expect(feed.acknowledged, ['k-1']);
    });
  });
}
