import 'dart:typed_data';

/// Strip EXIF segments from JPEG bytes in pure Dart — no external package.
///
/// JPEG segments consist of a 2-byte marker (0xFF + type) followed by a
/// 2-byte big-endian length (including the length bytes). APP1 segments
/// (marker 0xFFE1) carry the EXIF block which may contain GPS coordinates,
/// device make/model, and capture location. This function rebuilds the JPEG
/// without those segments.
///
/// Returns the input unchanged if it is not a valid JPEG (no SOI marker).
/// Non-JPEG uploads (voice notes, PDFs) are unaffected.
Uint8List stripJpegExif(List<int> bytes) {
  if (bytes.length < 4 || bytes[0] != 0xFF || bytes[1] != 0xD8) {
    return Uint8List.fromList(bytes);
  }

  final out = BytesBuilder(copy: false);
  out.addByte(0xFF);
  out.addByte(0xD8); // SOI preserved

  var i = 2;
  while (i + 1 < bytes.length) {
    if (bytes[i] != 0xFF) break; // Malformed — stop and emit remainder

    final marker = bytes[i + 1];

    // SOS (0xDA) starts the compressed image data.
    // Everything from here to EOI is raw — copy verbatim.
    if (marker == 0xDA) {
      out.add(Uint8List.fromList(bytes.sublist(i)));
      return out.toBytes();
    }

    // Standalone markers (no length field): SOI (0xD8), EOI (0xD9), RST (0xD0-0xD7).
    if (marker == 0xD8 ||
        marker == 0xD9 ||
        (marker >= 0xD0 && marker <= 0xD7)) {
      out.addByte(0xFF);
      out.addByte(marker);
      i += 2;
      continue;
    }

    if (i + 3 >= bytes.length) break; // Truncated segment
    final length = (bytes[i + 2] << 8) | bytes[i + 3]; // includes length bytes
    final end = i + 2 + length;
    if (end > bytes.length) break;

    // APP1 (0xE1) = EXIF, XMP. APP0 (0xE0) = JFIF (harmless, keep).
    // Drop APP1 to strip GPS + device metadata.
    if (marker != 0xE1) {
      out.add(Uint8List.fromList(bytes.sublist(i, end)));
    }
    i = end;
  }

  // Append any trailing bytes (shouldn't happen in a well-formed JPEG).
  if (i < bytes.length) {
    out.add(Uint8List.fromList(bytes.sublist(i)));
  }
  return out.toBytes();
}
