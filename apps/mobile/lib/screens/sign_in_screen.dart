import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../dependencies.dart';

/// Signing in is asked only when an action needs it; the screen pops with true once the visitor is signed in.
Future<bool> ensureSignedIn(BuildContext context) async =>
    context.read<SessionBloc>().state is SignedIn || (await context.push<bool>('/prijava') ?? false);

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionBloc>();
    return BlocConsumer<SessionBloc, SessionState>(
      listenWhen: (previous, current) => current is SignedIn,
      listener: (context, state) => context.pop(true),
      builder: (context, state) => LoginScreen(
        title: 'Prijava',
        appBar: AppBar(title: const Text('Prijava')),
        logIn: context.read<AppDependencies>().logIn,
        reason: switch (state) {
          SignedOut(:final reason) => reason,
          SessionUnknown() || SignedIn() => null,
        },
        roleNotAllowedMessage: context.read<AppDependencies>().entrance == null
            ? 'Aplikacija je za posetioce. Osoblje koristi backoffice.'
            : 'Aplikacija je za posetioce i redare. Organizatori koriste backoffice.',
        onSignedIn: (user) => session.add(SessionStarted(user)),
      ),
    );
  }
}
