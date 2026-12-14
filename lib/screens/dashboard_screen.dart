import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/providers.dart';
import '../services/score.dart';
import '../widgets/error_retry.dart';
import '../widgets/page_body.dart';
import 'email_check_screen.dart';
import 'image_scanner_screen.dart';
import 'password_check_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void open(Widget screen) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your privacy score'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: ref.read(authServiceProvider).signOut,
          ),
        ],
      ),
      body: PageBody(children: [
        ref.watch(scansProvider).when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErrorRetry(
                message: 'Could not load your history.',
                onRetry: () => ref.invalidate(scansProvider),
              ),
              data: (scans) {
                final score = privacyScore(scans);
                if (score == null) {
                  return const Text('No checks yet. Run your first one below.',
                      textAlign: TextAlign.center);
                }
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: score.toDouble()),
                  duration: const Duration(milliseconds: 700),
                  builder: (context, value, _) => Text(
                    '${value.round()} / 100',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                );
              },
            ),
        const SizedBox(height: 24),
        Card(
          child: ListTile(
            leading: const Icon(Icons.alternate_email),
            title: const Text('Email check'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => open(const EmailCheckScreen()),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.password),
            title: const Text('Password check'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => open(const PasswordCheckScreen()),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.image_search),
            title: const Text('Image scanner'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => open(const ImageScannerScreen()),
          ),
        ),
      ]),
    );
  }
}
