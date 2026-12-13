import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/providers.dart';
import '../widgets/error_retry.dart';
import '../widgets/page_body.dart';

class PasswordCheckScreen extends ConsumerStatefulWidget {
  const PasswordCheckScreen({super.key});

  @override
  ConsumerState<PasswordCheckScreen> createState() => _State();
}

class _State extends ConsumerState<PasswordCheckScreen> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _run() {
    if (_password.text.isEmpty) return;
    ref.read(passwordCheckProvider.notifier).run(_password.text);
  }

  @override
  Widget build(BuildContext context) {
    final check = ref.watch(passwordCheckProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Password check')),
      body: PageBody(children: [
        const Text('Your password never leaves the phone. Only the first '
            '5 characters of its hash are sent.'),
        const SizedBox(height: 16),
        TextField(
          controller: _password,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          decoration: const InputDecoration(labelText: 'Password to test'),
          onSubmitted: (_) => _run(),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: check.isLoading ? null : _run,
          child: const Text('Check password'),
        ),
        const SizedBox(height: 24),
        if (check.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (check.hasError)
          ErrorRetry(message: '${check.error}', onRetry: _run)
        else if (check.valueOrNull case final count?)
          Text(
            count == 0
                ? 'Not found in known leaks.'
                : 'Leaked: seen $count times. Do not use it.',
            style: Theme.of(context).textTheme.titleLarge,
          ),
      ]),
    );
  }
}
