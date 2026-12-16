import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/scan.dart';
import '../providers/providers.dart';
import '../services/score.dart';
import '../widgets/error_retry.dart';
import '../widgets/page_body.dart';
import '../widgets/score_ring.dart';
import 'chat_screen.dart';
import 'email_check_screen.dart';
import 'image_scanner_screen.dart';
import 'password_check_screen.dart';
import 'plan_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scans = ref.watch(scansProvider);
    final latest = latestScans(scans.valueOrNull ?? const []);

    void open(Widget screen) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));

    Widget tool(IconData icon, String title, ScanType type, Widget screen) {
      final scan = latest[type];
      return Card(
        child: ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(scan == null ? 'Not checked yet' : resultText(scan)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => open(screen),
        ),
      );
    }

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
        scans.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorRetry(
            message: 'Could not load your history.',
            onRetry: () => ref.invalidate(scansProvider),
          ),
          data: (list) {
            final score = privacyScore(list);
            return score == null
                ? const Text('No checks yet. Run your first one below.',
                    textAlign: TextAlign.center)
                : ScoreRing(score: score);
          },
        ),
        const SizedBox(height: 24),
        tool(Icons.alternate_email, 'Email check', ScanType.email,
            const EmailCheckScreen()),
        tool(Icons.password, 'Password check', ScanType.password,
            const PasswordCheckScreen()),
        tool(Icons.image_search, 'Image scanner', ScanType.image,
            const ImageScannerScreen()),
        Card(
          child: ListTile(
            leading: const Icon(Icons.forum),
            title: const Text('Community chat'),
            subtitle: const Text('Talk with other users in real time'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => open(const ChatScreen()),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => open(const PlanScreen()),
          child: const Text('Action plan and history'),
        ),
      ]),
    );
  }
}
