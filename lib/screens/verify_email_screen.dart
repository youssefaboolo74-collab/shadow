import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/providers.dart';
import '../widgets/page_body.dart';

class VerifyEmailScreen extends ConsumerWidget {
  const VerifyEmailScreen({super.key});

  Future<void> _run(BuildContext context, Future<void> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      messenger.showSnackBar(
          SnackBar(content: Text(e.message ?? 'Something went wrong.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.read(authServiceProvider);
    return Scaffold(
      body: PageBody(children: [
        const SizedBox(height: 48),
        Text('Verify your email',
            style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        const Text('Open the link we sent you, then continue.'),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => _run(context, auth.refreshUser),
          child: const Text('I verified it'),
        ),
        TextButton(
          onPressed: () => _run(context, auth.resendVerification),
          child: const Text('Send again'),
        ),
        TextButton(onPressed: auth.signOut, child: const Text('Sign out')),
      ]),
    );
  }
}
