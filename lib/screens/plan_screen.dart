import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/scan.dart';
import '../providers/providers.dart';
import '../services/score.dart';
import '../widgets/page_body.dart';

/// What to fix, followed by the previous checks.
class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  static const _advice = {
    ScanType.email: (
      'Secure your breached accounts',
      'Change those passwords and turn on two-step verification.'
    ),
    ScanType.password: (
      'Replace the leaked password',
      'Use a long, unique passphrase or a password manager.'
    ),
    ScanType.image: (
      'Clean photos before sharing',
      'Save a blurred copy and turn off camera location.'
    ),
  };

  static String _time(DateTime? t) => t == null
      ? 'Just now'
      : '${t.day}/${t.month}/${t.year}  '
          '${t.hour}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scans = ref.watch(scansProvider).valueOrNull ?? const <Scan>[];
    final toFix =
        latestScans(scans).values.where((s) => penaltyFor(s) > 0).toList();
    final titles = Theme.of(context).textTheme.titleLarge;

    return Scaffold(
      appBar: AppBar(title: const Text('Action plan')),
      body: PageBody(children: [
        Text('What to fix', style: titles),
        const SizedBox(height: 8),
        if (toFix.isEmpty)
          const Text('Nothing to fix from your latest checks.'),
        for (final scan in toFix)
          Card(
            child: ListTile(
              title: Text(_advice[scan.type]!.$1),
              subtitle: Text(_advice[scan.type]!.$2),
              trailing: Text('+${penaltyFor(scan)}'),
            ),
          ),
        const SizedBox(height: 24),
        Text('History', style: titles),
        const SizedBox(height: 8),
        if (scans.isEmpty) const Text('No checks yet.'),
        for (final scan in scans)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(resultText(scan)),
            subtitle: Text('${scan.type.name} · ${_time(scan.createdAt)}'),
          ),
      ]),
    );
  }
}
