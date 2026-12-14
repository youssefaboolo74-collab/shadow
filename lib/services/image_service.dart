import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;

import 'jpeg_gps.dart';

class SensitiveItem {
  const SensitiveItem(this.label, this.text, this.box);
  final String label;
  final String text;
  final Rect box;
}

class ImageReport {
  const ImageReport(this.path, this.hasLocation, this.items);
  final String path;
  final bool hasLocation;
  final List<SensitiveItem> items;

  int get findings => items.length + (hasLocation ? 1 : 0);
}

/// Returns what kind of private data a line of text holds, or null.
String? classify(String line) {
  if (RegExp(r'[\w.+-]+@[\w-]+\.[\w.]+').hasMatch(line)) return 'Email';
  final number = RegExp(r'\+?\d[\d\s-]{7,}\d').stringMatch(line);
  if (number == null) return null;
  final digits = number.replaceAll(RegExp(r'\D'), '').length;
  return digits >= 13 ? 'Card or ID number' : 'Phone number';
}

/// Everything here runs on the device. Nothing is uploaded.
class ImageService {
  Future<ImageReport> scan(String path, Uint8List bytes) async {
    final hasLocation = hasGpsLocation(bytes);

    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result =
          await recognizer.processImage(InputImage.fromFilePath(path));
      final items = <SensitiveItem>[];
      for (final block in result.blocks) {
        for (final line in block.lines) {
          final label = classify(line.text);
          if (label != null) {
            items.add(SensitiveItem(label, line.text, line.boundingBox));
          }
        }
      }
      return ImageReport(path, hasLocation, items);
    } finally {
      await recognizer.close();
    }
  }
}

/// Blurs the given areas and removes all metadata, including GPS.
Uint8List cleanImage((Uint8List, List<Rect>) input) {
  final (bytes, boxes) = input;
  final decoded = img.decodeImage(bytes);
  if (decoded == null) throw const FormatException('Unsupported image');
  final image = img.bakeOrientation(decoded);

  for (final box in boxes) {
    final x = box.left.toInt().clamp(0, image.width - 1);
    final y = box.top.toInt().clamp(0, image.height - 1);
    final width = box.width.toInt().clamp(1, image.width - x);
    final height = box.height.toInt().clamp(1, image.height - y);
    final part =
        img.copyCrop(image, x: x, y: y, width: width, height: height);
    img.compositeImage(
      image,
      img.gaussianBlur(part, radius: (height ~/ 2).clamp(8, 40)),
      dstX: x,
      dstY: y,
    );
  }
  image.exif = img.ExifData();
  return img.encodeJpg(image, quality: 90);
}
