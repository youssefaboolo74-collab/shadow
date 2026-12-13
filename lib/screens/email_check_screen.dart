import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/providers.dart';
import '../widgets/error_retry.dart';
import '../widgets/page_body.dart';

class EmailCheckScreen extends ConsumerWidget {
  const EmailCheckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final check = ref.watch(emailCheckProvider);
    final email = ref.watch(userProvider).valueOrNull?.email ?? '';
    void run() => ref.read(emailCheckProvider.notifier).run();

    return Scaffold(
      appBar: AppBar(title: const Text('Email check')),
      body: PageBody(children: [
        Text('Checking your verified email: $email'),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: check.isLoading ? null : run,
          child: const Text('Check now'),
        ),
        const SizedBox(height: 24),
        if (check.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (check.hasError)
          ErrorRetry(message: '${check.error}', onRetry: run)
        else if (check.valueOrNull case final report?) ...[
          Text(
            report.breaches.isEmpty
                ? 'Good news: no known breaches.'
                : 'Found in ${report.breaches.length} breaches',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          for (final breach in report.breaches)
            Card(
              child: ListTile(
                title: Text(breach.name),
                subtitle: Text(breach.exposedData.join(', ')),
                trailing: Text(breach.year),
              ),
            ),
        ],
      ]),
    );
  }
}
