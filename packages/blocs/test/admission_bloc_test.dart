import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

import 'fake_admission_feed.dart';

void main() {
  late FakeAdmissionFeed feed;
  late ScriptedScanner scanner;

  AdmissionBloc build() {
    final bloc = AdmissionBloc(
      watchAdmissionRoster: WatchAdmissionRoster(feed: feed),
      refreshAdmissionRoster: RefreshAdmissionRoster(feed: feed),
      recordAdmission: RecordAdmission(feed: feed, clock: FixedClock(now)),
      scanTicket: ScanTicket(scanner: scanner),
      usher: usher,
    );
    addTearDown(bloc.close);
    return bloc;
  }

  Future<AdmissionLoaded> loaded(AdmissionBloc bloc) async {
    bloc.add(AdmissionRequested(entrance.id));
    return await bloc.stream.firstWhere((state) => state is AdmissionLoaded && !state.refreshing) as AdmissionLoaded;
  }

  setUp(() {
    feed = FakeAdmissionFeed();
    scanner = ScriptedScanner(TicketScanned(paidEntry.code));
  });

  test('the roster comes from the device copy after the refresh writes it', () async {
    final state = await loaded(build());

    expect(state.tickets.single.code, paidEntry.code);
    expect(state.refreshedAt, now);
    expect(state.refreshFailure, isNull);
  });

  test('without the network and without a copy the screen shows the failure', () async {
    feed.online = false;
    final bloc = build()..add(AdmissionRequested(entrance.id));

    expect(await bloc.stream.firstWhere((state) => state is AdmissionFailure), const AdmissionFailure(unreachable));
  });

  test('a failed refresh keeps the last roster and says why', () async {
    final bloc = build();
    await loaded(bloc);
    feed.online = false;

    bloc.add(const AdmissionRefreshed());
    final state = await bloc.stream.firstWhere(
      (state) => state is AdmissionLoaded && state.refreshFailure != null,
    ) as AdmissionLoaded;

    expect(state.tickets.single.status, isA<Paid>());
    expect(state.refreshFailure, unreachable);
    expect(state.refreshedAt, now);
  });

  test('a scanned ticket is recorded, shown as used and waiting, with a notice', () async {
    final bloc = build();
    await loaded(bloc);
    feed.online = false;

    bloc.add(const AdmissionScanRequested());
    final state = await bloc.stream.firstWhere(
      (state) => state is AdmissionLoaded && state.notice != null && state.waiting.isNotEmpty,
    ) as AdmissionLoaded;

    expect(state.notice, isA<AdmissionRecorded>());
    expect(feed.recorded.single.id, paidEntry.id);
    expect(state.waiting, {paidEntry.id});
    expect(state.byId(paidEntry.id)!.status, isA<Used>());
  });

  test('a second scan of the same ticket is refused on the device', () async {
    final bloc = build();
    await loaded(bloc);
    bloc.add(AdmissionTicketAdmitted(paidEntry.id));
    await bloc.stream.firstWhere((state) => state is AdmissionLoaded && state.waiting.isNotEmpty);
    bloc.add(const AdmissionNoticeAcknowledged());

    bloc.add(const AdmissionScanRequested());
    final state = await bloc.stream.firstWhere(
      (state) => state is AdmissionLoaded && state.notice is AdmissionRefused,
    ) as AdmissionLoaded;

    expect((state.notice! as AdmissionRefused).error, const TicketAlreadyUsed());
    expect(feed.recorded, hasLength(1));
  });

  test('a code that is not on the roster is refused as not found', () async {
    scanner.result = const TicketScanned('T20-nepoznata');
    final bloc = build();
    await loaded(bloc);

    bloc.add(const AdmissionScanRequested());
    final state =
        await bloc.stream.firstWhere((state) => state is AdmissionLoaded && state.notice != null) as AdmissionLoaded;

    expect(state.notice, const AdmissionRefused(NotFound()));
  });

  test('a phone without the scanner and a refused camera tell the usher, and nothing is recorded', () async {
    final bloc = build();
    await loaded(bloc);

    scanner.result = const TicketScannerUnavailable();
    bloc.add(const AdmissionScanRequested());
    expect(
      (await bloc.stream.firstWhere(
        (state) => state is AdmissionLoaded && state.notice != null,
      ) as AdmissionLoaded).notice,
      const AdmissionScannerUnavailable(),
    );

    scanner.result = const TicketScanPermissionDenied();
    bloc
      ..add(const AdmissionNoticeAcknowledged())
      ..add(const AdmissionScanRequested());
    expect(
      (await bloc.stream.firstWhere(
        (state) => state is AdmissionLoaded && state.notice is AdmissionScanPermissionDenied,
      ) as AdmissionLoaded).notice,
      const AdmissionScanPermissionDenied(),
    );
    expect(feed.recorded, isEmpty);
  });
}
