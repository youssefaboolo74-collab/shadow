import 'dart:typed_data';

/// Returns true if a JPEG stores a GPS latitude in its EXIF data.
///
/// A JPEG is a list of segments: FF, marker, 2-byte length, content.
/// We skip every segment until the EXIF one.
bool hasGpsLocation(Uint8List bytes) {
  if (bytes.length < 4 || bytes[0] != 0xFF || bytes[1] != 0xD8) return false;

  var i = 2;
  while (i + 4 <= bytes.length && bytes[i] == 0xFF) {
    final marker = bytes[i + 1];
    if (marker == 0xDA) break; // image pixels start here
    final end = i + 2 + (bytes[i + 2] << 8 | bytes[i + 3]);
    if (end > bytes.length) break;
    final isExif = marker == 0xE1 &&
        end - i >= 18 &&
        String.fromCharCodes(bytes, i + 4, i + 8) == 'Exif';
    if (isExif) return _hasLatitude(Uint8List.sublistView(bytes, i + 10, end));
    i = end;
  }
  return false;
}

/// [tiff] is the EXIF content: a header followed by tables of 12-byte entries.
bool _hasLatitude(Uint8List tiff) {
  final data = ByteData.sublistView(tiff);
  final endian = tiff[0] == 0x49 ? Endian.little : Endian.big;

  /// Offset of the entry with [tag] in the table at [table], or null.
  int? find(int table, int tag) {
    if (table + 2 > tiff.length) return null;
    final count = data.getUint16(table, endian);
    for (var n = 0; n < count; n++) {
      final entry = table + 2 + n * 12;
      if (entry + 12 > tiff.length) return null;
      if (data.getUint16(entry, endian) == tag) return entry;
    }
    return null;
  }

  final gps = find(data.getUint32(4, endian), 0x8825); // GPS table pointer
  if (gps == null) return false;
  return find(data.getUint32(gps + 8, endian), 0x0002) != null; // latitude
}
