import 'dart:typed_data';

import 'package:lib_core/src/adapters/jpeg_exif_strip.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('stripJpegExif', () {
    // Minimal valid JPEG: SOI + APP0(JFIF) + SOS marker.
    // APP0: marker=0xFFE0, length=0x0010 (16 bytes total including length field).
    Uint8List makeMinimalJpeg({bool withApp1 = false}) {
      final soi = [0xFF, 0xD8];
      // APP0 segment (JFIF, harmless metadata — should be kept)
      final app0 = [
        0xFF, 0xE0, // marker
        0x00, 0x10, // length = 16 (includes these 2 bytes)
        0x4A, 0x46, 0x49, 0x46, 0x00, // 'JFIF\0'
        0x01, 0x01, // version
        0x00, // aspect ratio units
        0x00, 0x01, 0x00, 0x01, // X/Y density
        0x00, 0x00, // thumbnail size
      ];
      // APP1 segment (EXIF — should be stripped)
      final app1 = [
        0xFF, 0xE1, // marker
        0x00, 0x0C, // length = 12
        0x45, 0x78, 0x69, 0x66, 0x00, 0x00, // 'Exif\0\0'
        0x47, 0x50, 0x53, 0x21, // fake GPS data
      ];
      // SOS + minimal scan data
      final sos = [
        0xFF,
        0xDA,
        0x00,
        0x08,
        0x01,
        0x01,
        0x00,
        0x00,
        0x3F,
        0x00,
        0x7F
      ];
      final out = <int>[...soi, ...app0];
      if (withApp1) out.addAll(app1);
      out.addAll(sos);
      return Uint8List.fromList(out);
    }

    test('returns non-JPEG bytes unchanged', () {
      final png = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);
      expect(stripJpegExif(png), equals(png));
    });

    test('preserves JPEG without APP1', () {
      final jpeg = makeMinimalJpeg(withApp1: false);
      final stripped = stripJpegExif(jpeg);
      expect(stripped, equals(jpeg));
    });

    test('removes APP1 (EXIF) segment', () {
      final jpeg = makeMinimalJpeg(withApp1: true);
      final stripped = stripJpegExif(jpeg);
      // Result must be smaller — APP1 was removed
      expect(stripped.length, lessThan(jpeg.length));
      // No APP1 marker in output
      final hasApp1 = _containsMarker(stripped, 0xE1);
      expect(hasApp1, isFalse);
    });

    test('preserves SOI marker', () {
      final jpeg = makeMinimalJpeg(withApp1: true);
      final stripped = stripJpegExif(jpeg);
      expect(stripped[0], equals(0xFF));
      expect(stripped[1], equals(0xD8));
    });

    test('preserves APP0 (JFIF) segment', () {
      final jpeg = makeMinimalJpeg(withApp1: true);
      final stripped = stripJpegExif(jpeg);
      final hasApp0 = _containsMarker(stripped, 0xE0);
      expect(hasApp0, isTrue);
    });

    test('handles empty bytes', () {
      expect(stripJpegExif(<int>[]).length, equals(0));
    });
  });
}

bool _containsMarker(Uint8List bytes, int markerByte) {
  for (var i = 0; i < bytes.length - 1; i++) {
    if (bytes[i] == 0xFF && bytes[i + 1] == markerByte) return true;
  }
  return false;
}
