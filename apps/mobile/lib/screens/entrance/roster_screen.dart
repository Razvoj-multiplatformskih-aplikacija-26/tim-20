import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../../widgets/entrance_status.dart';

/// Asks the shared roster bloc for [id] when it shows another entrance, so a deep link opens the right one.
void showEntrance(BuildContext context, EventId id) {
  final bloc = context.read<AdmissionBloc>();
  if (bloc.eventId != id) bloc.add(AdmissionRequested(id));
}

class RosterScreen extends StatefulWidget {
  const RosterScreen({super.key, required this.id});

  final EventId id;

  @override
  State<RosterScreen> createState() => _RosterScreenState();
}

class _RosterScreenState extends State<RosterScreen> {
  @override
  void initState() {
    super.initState();
    showEntrance(context, widget.id);
  }

  Future<void> _refresh(AdmissionBloc bloc) {
    bloc.add(const AdmissionRefreshed());
    return bloc.stream.firstWhere((state) => state is! AdmissionLoaded || !state.refreshing);
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AdmissionBloc>();
    return BlocBuilder<AdmissionBloc, AdmissionState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: Text(switch (state) {
            AdmissionLoaded(:final roster) => roster.event.name,
            AdmissionLoading() || AdmissionFailure() => 'Spisak',
          }),
        ),
        floatingActionButton: state is AdmissionLoaded
            ? FloatingActionButton.extended(
                onPressed: () => bloc.add(const AdmissionScanRequested()),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Skeniraj'),
              )
            : null,
        body: switch (state) {
          AdmissionLoading() => const LoadingView(),
          AdmissionFailure(:final cause) => FailureView(
            cause: cause,
            onRetry: () => bloc.add(AdmissionRequested(widget.id)),
          ),
          AdmissionLoaded() => Column(
            children: [
              EntranceStatus(
                refreshedAt: state.refreshedAt,
                failure: state.refreshFailure,
                refreshing: state.refreshing,
              ),
              ListTile(dense: true, title: Text('Ušlo ${state.admitted} od ${state.tickets.length}')),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => _refresh(bloc),
                  child: state.tickets.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [EmptyView(title: 'Nema plaćenih karata za ovaj događaj.')],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.only(bottom: 88),
                          itemCount: state.tickets.length,
                          separatorBuilder: (context, index) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final ticket = state.tickets[index];
                            final waiting = state.waiting.contains(ticket.id);
                            return ListTile(
                              title: Text(ticket.code),
                              subtitle: waiting ? const Text('Čeka slanje serveru') : null,
                              leading: waiting
                                  ? const Icon(Icons.cloud_upload_outlined, semanticLabel: 'Čeka slanje')
                                  : const Icon(Icons.confirmation_number_outlined),
                              trailing: StatusBadge(ticket.status),
                              onTap: () => context.push('/ulaz/${widget.id.value}/${ticket.id.value}'),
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
