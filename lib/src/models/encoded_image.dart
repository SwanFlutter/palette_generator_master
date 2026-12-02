import 'dart:typed_data';
import 'dart:ui' show ImageByteFormat;

/// Encoded image information for processing with enhanced metadata.
class EncodedImageMaster {
  const EncodedImageMaster(
    this.byteData, {
    required this.width,
    required this.height,
    this.format = ImageByteFormat.rawRgba,
    this.name,
  });

  /// Encoded image byte data.
  final ByteData byteData;

  /// Image width in pixels.
  final int width;

  /// Image height in pixels.
  final int height;

  /// Image format.
  final ImageByteFormat format;

  /// Optional name for the image.
  final String? name;

  /// Returns the total number of pixels.
  int get pixelCount => width * height;

  /// Returns the aspect ratio of the image (width / height).
  double get aspectRatio => width / height;
}

/// Metadata about the source image used for palette generation.
class ImageInfoMaster {
  const ImageInfoMaster({
    required this.width,
    required this.height,
    this.name,
    required this.pixelCount,
  });

  final int width;

  final int height;

  final int pixelCount;

  final String? name;

  /// Returns the aspect ratio of the image (width / height).
  double get aspectRatio => width / height;
}
