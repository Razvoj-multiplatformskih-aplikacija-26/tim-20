import 'package:api_client/api_client.dart';
import 'package:domain/domain.dart';
import 'package:ticket_scanner/ticket_scanner.dart';
import 'package:use_cases/testing.dart';
import 'package:use_cases/use_cases.dart';

import 'data/fake_ticketing.dart';
import 'data/local/local_database.dart';
import 'data/local_first_admission.dart';
import 'data/local_first_sessions.dart';
import 'data/seed.dart';

typedef MobileAdmissionDependencies = ({
  AdmissionGateway gateway,
  SessionDetailsRepository sessions,
  TicketScanner scanner,
});

/// The usher's use cases; they read the entrance from the device and queue the scans for the server.
final class EntranceDependencies {
  EntranceDependencies({required AdmissionFeed feed, required TicketScanner scanner, required Clock clock})
    : watchAdmissionEvents = WatchAdmissionEvents(feed: feed),
      refreshAdmissionEvents = RefreshAdmissionEvents(feed: feed),
      watchAdmissionRoster = WatchAdmissionRoster(feed: feed),
      refreshAdmissionRoster = RefreshAdmissionRoster(feed: feed),
      recordAdmission = RecordAdmission(feed: feed, clock: clock),
      scanTicket = ScanTicket(scanner: scanner),
      watchAdmissionQueue = WatchAdmissionQueue(feed: feed),
      sendAdmissions = SendAdmissions(feed: feed),
      acknowledgeAdmissionRejection = AcknowledgeAdmissionRejection(feed: feed);

  final WatchAdmissionEvents watchAdmissionEvents;
  final RefreshAdmissionEvents refreshAdmissionEvents;
  final WatchAdmissionRoster watchAdmissionRoster;
  final RefreshAdmissionRoster refreshAdmissionRoster;
  final RecordAdmission recordAdmission;
  final ScanTicket scanTicket;
  final WatchAdmissionQueue watchAdmissionQueue;
  final SendAdmissions sendAdmissions;
  final AcknowledgeAdmissionRejection acknowledgeAdmissionRejection;
}

/// Every use case is built here once; screens and blocs only receive them.
final class AppDependencies {
  AppDependencies({
    required this.clock,
    required EventRepository events,
    required TicketRepository tickets,
    required SessionRepository sessions,
    this.fake,
    this.admission,
    this.entrance,
  }) : getUpcomingEvents = GetUpcomingEvents(events: events, clock: clock),
       getMyTickets = GetMyTickets(events: events, tickets: tickets, clock: clock),
       getPurchaseContext = GetPurchaseContext(events: events, tickets: tickets, clock: clock),
       reserveTickets = ReserveTickets(events: events, tickets: tickets, clock: clock),
       payTicket = PayTicket(events: events, tickets: tickets, clock: clock),
       cancelTicket = CancelTicket(events: events, tickets: tickets, clock: clock),
       logIn = LogIn(sessions: sessions),
       restoreSession = RestoreSession(sessions: sessions),
       logOut = LogOut(sessions: sessions),
       sessionExpirations = sessions.expirations;

  /// The same ports over HTTP; the session token lives in [tokens], never in the app.
  /// The account and the usher's entrance are kept in [database], so both survive a start without the network.
  factory AppDependencies.server({
    required Uri baseUri,
    required TokenStore tokens,
    required LocalDatabase database,
    Clock clock = const SystemClock(),
  }) {
    final api = ApiClient(baseUri: baseUri, tokens: tokens);
    final sessions = HttpSessionRepository(api);
    final gateway = HttpAdmissionGateway(api);
    const scanner = PlatformTicketScanner();
    return AppDependencies(
      clock: clock,
      events: HttpEventRepository(api),
      tickets: HttpTicketRepository(api),
      sessions: LocalFirstSessions(remote: sessions, database: database, clock: clock),
      admission: (gateway: gateway, sessions: sessions, scanner: scanner),
      entrance: EntranceDependencies(
        feed: LocalFirstAdmission(gateway: gateway, database: database, clock: clock),
        scanner: scanner,
        clock: clock,
      ),
    );
  }

  factory AppDependencies.fake({
    Clock clock = const SystemClock(),
    Duration latency = const Duration(milliseconds: 700),
    bool signedIn = true,
    User user = ana,
  }) {
    final fake = FakeTicketing(clock: clock, latency: latency);
    return AppDependencies(
      clock: clock,
      events: fake,
      tickets: fake,
      sessions: InMemorySessions(user, signedIn: signedIn),
      fake: fake,
    );
  }

  final Clock clock;
  final GetUpcomingEvents getUpcomingEvents;
  final GetMyTickets getMyTickets;
  final GetPurchaseContext getPurchaseContext;
  final ReserveTickets reserveTickets;
  final PayTicket payTicket;
  final CancelTicket cancelTicket;
  final LogIn logIn;
  final RestoreSession restoreSession;
  final LogOut logOut;
  final Stream<void> sessionExpirations;

  final MobileAdmissionDependencies? admission;

  /// Present when the app can work as an usher's entrance; without it only visitors are admitted.
  final EntranceDependencies? entrance;

  /// Only the debug menu uses it, to simulate an outage or an empty answer.
  final FakeTicketing? fake;
}
