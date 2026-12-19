import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../../text.dart';
import '../../widgets/entrance_status.dart';

class EntranceEventsScreen extends StatelessWidget {
  const EntranceEventsScreen({super.key});

  Future<void> _refresh(AdmissionEventsBloc bloc) {
    bloc.add(const AdmissionEventsRefreshed());
    return bloc.stream.firstWhere((state) => state is! AdmissionEventsLoaded || !state.refreshing);
  }

  Future<void> _logOut(BuildContext context) async {
    final waiting = context.read<AdmissionQueueBloc>().state.waiting;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Odjava'),
        content: Text(
          waiting == 0
              ? 'Spiskovi sa ovog uređaja biće obrisani.'
              : 'Spiskovi sa ovog uređaja biće obrisani. ${admissionsLabel(waiting)} čeka slanje; '
                    'ostaće na uređaju i biće poslati kad se ponovo prijavite.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Odustani')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Odjavi se')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<SessionBloc>().add(const SessionLogOutRequested());
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AdmissionEventsBloc>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ulaz'),
        actions: [IconButton(tooltip: 'Odjavi se', icon: const Icon(Icons.logout), onPressed: () => _logOut(context))],
      ),
      body: BlocBuilder<AdmissionEventsBloc, AdmissionEventsState>(
        builder: (context, state) => switch (state) {
          AdmissionEventsLoading() => const LoadingView(),
          AdmissionEventsFailure(:final cause) => FailureView(
            cause: cause,
            onRetry: () => bloc.add(const AdmissionEventsRequested()),
          ),
          AdmissionEventsLoaded(:final events, :final refreshedAt, :final refreshFailure, :final refreshing) => Column(
            children: [
              EntranceStatus(refreshedAt: refreshedAt, failure: refreshFailure, refreshing: refreshing),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => _refresh(bloc),
                  child: events.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [EmptyView(title: 'Nema događaja na kojima ste redar.')],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: events.length,
                          separatorBuilder: (context, index) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final event = events[index];
                            return ListTile(
                              title: Text(event.name),
                              subtitle: Text('${event.venue} · ${formatDateTime(event.startsAt)}'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => context.push('/ulaz/${event.id.value}'),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        },
      ),
    );
  }
}
