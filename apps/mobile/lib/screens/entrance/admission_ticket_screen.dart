import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui/ui.dart';

import 'roster_screen.dart';

class AdmissionTicketScreen extends StatefulWidget {
  const AdmissionTicketScreen({super.key, required this.eventId, required this.id});

  final EventId eventId;
  final TicketId id;

  @override
  State<AdmissionTicketScreen> createState() => _AdmissionTicketScreenState();
}

class _AdmissionTicketScreenState extends State<AdmissionTicketScreen> {
  @override
  void initState() {
    super.initState();
    showEntrance(context, widget.eventId);
  }

  Future<void> _admit(AdmissionTicket ticket) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pustiti unutra?'),
        content: Text('Karta ${ticket.code} postaje iskorišćena i ne može ponovo na ulaz.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Odustani')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Pusti unutra')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    context.read<AdmissionBloc>().add(AdmissionTicketAdmitted(ticket.id));
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AdmissionBloc>();
    return Scaffold(
      appBar: AppBar(title: const Text('Karta')),
      body: BlocBuilder<AdmissionBloc, AdmissionState>(
        builder: (context, state) => switch (state) {
          AdmissionLoading() => const LoadingView(),
          AdmissionFailure(:final cause) => FailureView(
            cause: cause,
            onRetry: () => bloc.add(AdmissionRequested(widget.eventId)),
          ),
          AdmissionLoaded() => switch (state.byId(widget.id)) {
            null => const EmptyView(title: 'Karta nije na spisku za ovaj ulaz.'),
            final ticket => ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(ticket.code, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 12),
                Align(alignment: Alignment.centerLeft, child: StatusBadge(ticket.status)),
                const SizedBox(height: 12),
                if (ticket.status case Used(:final scannedAt))
                  Text('Ušao: ${formatDateTime(scannedAt)}')
                else if (ticket.status case Paid(:final paidAt))
                  Text('Plaćena: ${formatDateTime(paidAt)}'),
                if (state.waiting.contains(ticket.id)) ...[
                  const SizedBox(height: 8),
                  const Text('Ulaz je zabeležen na uređaju i čeka slanje serveru.'),
                ],
                const SizedBox(height: 24),
                if (ticket.status is! Used)
                  FilledButton.icon(
                    onPressed: () => _admit(ticket),
                    icon: const Icon(Icons.login),
                    label: const Text('Pusti unutra'),
                  ),
              ],
            ),
          },
        },
      ),
    );
  }
}
