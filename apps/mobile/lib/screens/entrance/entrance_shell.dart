import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui/ui.dart';

import '../../dependencies.dart';
import '../sign_in_screen.dart';

/// The usher's part of the app. Its blocs belong to the signed-in usher, so another account starts from nothing.
class EntranceShell extends StatelessWidget {
  const EntranceShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionBloc, SessionState>(
      builder: (context, session) => switch (session) {
        SessionUnknown() => const Scaffold(body: LoadingView()),
        SignedIn(:final user) when AccessPolicy.canUseMobileAdmission(user) => _Entrance(
          key: ValueKey(user.id),
          usher: user,
          child: child,
        ),
        SignedIn() || SignedOut() => Scaffold(
          appBar: AppBar(title: const Text('Ulaz')),
          body: ListView(
            children: [
              const EmptyView(title: 'Ulaz je za redare.', message: 'Prijavite se nalogom redara.'),
              Center(
                child: FilledButton(onPressed: () => ensureSignedIn(context), child: const Text('Prijavi se')),
              ),
            ],
          ),
        ),
      },
    );
  }
}

class _Entrance extends StatelessWidget {
  const _Entrance({super.key, required this.usher, required this.child});

  final User usher;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final entrance = context.read<AppDependencies>().entrance!;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AdmissionQueueBloc(
            watchAdmissionQueue: entrance.watchAdmissionQueue,
            sendAdmissions: entrance.sendAdmissions,
            acknowledgeAdmissionRejection: entrance.acknowledgeAdmissionRejection,
          )..add(const AdmissionQueueWatched()),
        ),
        BlocProvider(
          create: (_) => AdmissionEventsBloc(
            watchAdmissionEvents: entrance.watchAdmissionEvents,
            refreshAdmissionEvents: entrance.refreshAdmissionEvents,
          )..add(const AdmissionEventsRequested()),
        ),
        BlocProvider(
          create: (_) => AdmissionBloc(
            watchAdmissionRoster: entrance.watchAdmissionRoster,
            refreshAdmissionRoster: entrance.refreshAdmissionRoster,
            recordAdmission: entrance.recordAdmission,
            scanTicket: entrance.scanTicket,
            usher: usher,
            refreshEvery: const Duration(seconds: 30),
          ),
        ),
      ],
      child: _Notices(child: child),
    );
  }
}

/// Shows each notice once, wherever the usher is, and tries the queue again when the app comes back.
class _Notices extends StatefulWidget {
  const _Notices({required this.child});

  final Widget child;

  @override
  State<_Notices> createState() => _NoticesState();
}

class _NoticesState extends State<_Notices> {
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: () => context.read<AdmissionQueueBloc>().add(const AdmissionQueueResumed()),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AdmissionBloc, AdmissionState>(
      listenWhen: (previous, current) =>
          current is AdmissionLoaded &&
          current.notice != null &&
          (previous is! AdmissionLoaded || previous.notice != current.notice),
      listener: (context, state) {
        final notice = (state as AdmissionLoaded).notice!;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(_message(notice))));
        context.read<AdmissionBloc>().add(const AdmissionNoticeAcknowledged());
      },
      child: widget.child,
    );
  }

  String _message(AdmissionNotice notice) => switch (notice) {
    AdmissionRecorded(:final ticket) => 'Ulaz zabeležen: ${ticket.code}. Šalje se serveru.',
    AdmissionRefused(:final error) => error.message,
    AdmissionNotRecorded(:final cause) => failureMessage(cause),
    AdmissionScannerUnavailable() => 'Skener nije dostupan na ovom uređaju. Izaberite kartu sa spiska.',
    AdmissionScanPermissionDenied() => 'Kamera nije dozvoljena. Dozvolite je u podešavanjima ili izaberite kartu.',
  };
}
