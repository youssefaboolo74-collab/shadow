import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:file_selector/file_selector.dart';

import '../providers/providers.dart';
import '../services/image_service.dart';
import '../widgets/error_retry.dart';
import '../widgets/page_body.dart';

class ImageScannerScreen extends ConsumerStatefulWidget {
  const ImageScannerScreen({super.key});

  @override
  ConsumerState<ImageScannerScreen> createState() => _State();
}

class _State extends ConsumerState<ImageScannerScreen> {
  bool _saving = false;

  Future<void> _pick() async {
    // Open the original file: gallery pickers can strip the GPS location.
    final file = await openFile(acceptedTypeGroups: const [
      XTypeGroup(label: 'Images', mimeTypes: ['image/jpeg', 'image/png']),
    ]);
    if (file == null || !mounted) return;
    ref.read(imageCheckProvider.notifier).run(file.path);
  }

  Future<void> _save(ImageReport report) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final bytes = await File(report.path).readAsBytes();
      final clean = await compute(
        cleanImage,
        (bytes, report.items.map((i) => i.box).toList()),
      );
      await Gal.putImageBytes(clean, name: 'shadow_clean');
      messenger.showSnackBar(
          const SnackBar(content: Text('Clean copy saved to your gallery.')));
    } catch (_) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Could not save the image.')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final check = ref.watch(imageCheckProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Image scanner')),
      body: PageBody(children: [
        const Text('Your photo is analysed on this phone only.'),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: check.isLoading ? null : _pick,
          child: const Text('Choose a photo'),
        ),
        const SizedBox(height: 24),
        if (check.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (check.hasError)
          ErrorRetry(message: 'Could not read this image: ${check.error}', onRetry: _pick)
        else if (check.valueOrNull case final report?) ...[
          Image.file(File(report.path), height: 240),
          const SizedBox(height: 12),
          if (report.findings == 0)
            const Text('Nothing sensitive found.',
                textAlign: TextAlign.center),
          if (report.hasLocation)
            const Card(
              child: ListTile(
                leading: Icon(Icons.location_on),
                title: Text('GPS location'),
                subtitle: Text('This photo reveals where it was taken.'),
              ),
            ),
          for (final item in report.items)
            Card(
              child: ListTile(
                leading: const Icon(Icons.visibility),
                title: Text(item.label),
                subtitle: Text(item.text),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton.tonal(
            onPressed: _saving ? null : () => _save(report),
            child: const Text('Blur, clean and save a copy'),
          ),
        ],
      ]),
    );
  }
}
