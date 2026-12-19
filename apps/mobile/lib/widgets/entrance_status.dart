import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui/ui.dart';

/// Always on an usher screen: whether the last refresh reached the server, when the data was last fresh,
/// how many scans still wait and which ones the server refused.
class EntranceStatus extends StatelessWidget {
  const EntranceStatus({super.key, required this.refreshedAt, this.failure, this.refreshing = false});

  final DateTime refreshedAt;
  final Object? failure;
  final bool refreshing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final queue = context.watch<AdmissionQueueBloc>().state;
    final connected = failure == null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: connected ? scheme.secondaryContainer : scheme.errorContainer,
          child: ListTile(
            dense: true,
            leading: Icon(
              connected ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
              color: connected ? scheme.onSecondaryContainer : scheme.onErrorContainer,
            ),
            title: Text(
              connected ? 'Povezano sa serverom' : 'Bez veze: ${failureMessage(failure)}',
              style: TextStyle(color: connected ? scheme.onSecondaryContainer : scheme.onErrorContainer),
            ),
            subtitle: Text(
              [
                refreshing ? 'Osvežava se…' : 'Osveženo ${formatDateTime(refreshedAt)}',
                if (queue.waiting > 0) 'čeka slanje: ${queue.waiting}',
              ].join(' · '),
              style: TextStyle(color: connected ? scheme.onSecondaryContainer : scheme.onErrorContainer),
            ),
          ),
        ),
        for (final rejected in queue.rejected)
          MaterialBanner(
            leading: Icon(Icons.block, color: scheme.error),
            content: Text(
              'Server nije prihvatio ulaz ${rejected.code}. '
              '${rejected.reason?.message ?? 'Pokušajte ponovo posle osvežavanja.'}',
            ),
            actions: [
              TextButton(
                onPressed: () => context.read<AdmissionQueueBloc>().add(AdmissionRejectionAcknowledged(rejected.key)),
                child: const Text('U redu'),
              ),
            ],
          ),
      ],
    );
  }
}
