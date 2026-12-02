import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../models/encoded_image.dart';
import '../models/palette_color.dart';
import '../models/palette_target.dart';

/// Internal quantizer that reduces raw RGBA pixel data to a set of dominant
/// colors using 5-bit-per-channel bucketing.
///
/// Not part of the public API.
class ColorCutQuantizerMaster {
  const ColorCutQuantizerMaster(
    this.encodedImage, {
    this.maxColors = 16,
    this.region,
    this.filters = const [],
  });

  final EncodedImageMaster encodedImage;

  final int maxColors;

  final Rect? region;

  final List<PaletteFilterMaster> filters;

  /// Counts sampled pixels, then returns the dominant quantized colors.
  Future<List<PaletteColorMaster>> get quantizedColors async {
    final Map<int, int> counts = _countQuantizedPixels();
    return _dominantColors(counts);
  }

  Map<int, int> _countQuantizedPixels() {
    final Map<int, int> counts = <int, int>{};
    final ByteData pixels = encodedImage.byteData;

    if (pixels.lengthInBytes < 4) return counts;

    final int startX =
        region?.left.toInt().clamp(0, encodedImage.width - 1) ?? 0;
    final int startY =
        region?.top.toInt().clamp(0, encodedImage.height - 1) ?? 0;
    final int endX =
        region?.right.toInt().clamp(startX + 1, encodedImage.width) ??
        encodedImage.width;
    final int endY =
        region?.bottom.toInt().clamp(startY + 1, encodedImage.height) ??
        encodedImage.height;

    // Sample every other pixel for performance while maintaining accuracy.
    for (int y = startY; y < endY; y += 2) {
      for (int x = startX; x < endX; x += 2) {
        final int i = (y * encodedImage.width + x) * 4;
        if (i + 3 >= pixels.lengthInBytes) continue;

        // Skip transparent pixels.
        if (pixels.getUint8(i + 3) < 128) continue;

        final int r = pixels.getUint8(i);
        final int g = pixels.getUint8(i + 1);
        final int b = pixels.getUint8(i + 2);

        // Quantize to 5 bits (32 levels per channel) to group similar colors.
        final int qColor = ((r >> 3) << 10) | ((g >> 3) << 5) | (b >> 3);
        counts.update(qColor, (int count) => count + 1, ifAbsent: () => 1);
      }
    }
    return counts;
  }

  List<PaletteColorMaster> _dominantColors(Map<int, int> counts) {
    final List<PaletteColorMaster> result = <PaletteColorMaster>[];

    counts.forEach((int q, int count) {
      final int r = (q >> 10) << 3;
      final int g = ((q >> 5) & 0x1F) << 3;
      final int b = (q & 0x1F) << 3;
      final Color color = Color.fromARGB(255, r, g, b);
      final HSLColor hsl = HSLColor.fromColor(color);

      final bool accepted = filters.every(
        (PaletteFilterMaster filter) => filter(hsl),
      );
      if (accepted) result.add(PaletteColorMaster(color, count));
    });

    result.sort((a, b) => b.population.compareTo(a.population));
    return result.take(maxColors * 2).toList();
  }
}
