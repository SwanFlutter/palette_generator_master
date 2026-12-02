import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'models/accessible_color_pair.dart';
import 'models/color_harmony.dart';
import 'models/encoded_image.dart';
import 'models/palette_color.dart';
import 'models/palette_target.dart';
import 'tools/accessibility_helper.dart';
import 'tools/color_cut_quantizer.dart';
import 'tools/color_space.dart';

/// Professional palette generator with optimized algorithms and accessibility features.
class PaletteGeneratorMaster with Diagnosticable {
  /// Create a [PaletteGeneratorMaster] from a set of colors and targets.
  PaletteGeneratorMaster.fromColors(
    this.paletteColors, {
    this.targets = const <PaletteTargetMaster>[],
    this.sourceImageInfo,
  }) : selectedSwatches = <PaletteTargetMaster, PaletteColorMaster>{} {
    _sortSwatches();
    _selectSwatches();
    _generateHarmonyColors();
  }

  /// Creates a palette from encoded image byte data.
  static Future<PaletteGeneratorMaster> fromByteData(
    EncodedImageMaster encodedImage, {
    Rect? region,
    int maximumColorCount = 16,
    List<PaletteFilterMaster> filters = const <PaletteFilterMaster>[
      avoidRedBlackWhitePaletteFilterMaster,
    ],
    List<PaletteTargetMaster> targets = const <PaletteTargetMaster>[],
    ColorSpace colorSpace = ColorSpace.rgb,
    bool generateHarmony = true,
  }) async {
    final ColorCutQuantizerMaster quantizer = ColorCutQuantizerMaster(
      encodedImage,
      maxColors: maximumColorCount,
      filters: filters,
      region: region,
    );
    final List<PaletteColorMaster> colors = await quantizer.quantizedColors;

    return PaletteGeneratorMaster.fromColors(
      colors,
      targets: targets.isEmpty ? PaletteTargetMaster.baseTargets : targets,
      sourceImageInfo: ImageInfoMaster(
        width: encodedImage.width,
        height: encodedImage.height,
        name: encodedImage.name,
        pixelCount: encodedImage.pixelCount,
      ),
    );
  }

  /// Creates a palette from a [ui.Image].
  static Future<PaletteGeneratorMaster> fromImage(
    ui.Image image, {
    Rect? region,
    int maximumColorCount = 16,
    List<PaletteFilterMaster> filters = const <PaletteFilterMaster>[
      avoidRedBlackWhitePaletteFilterMaster,
    ],
    List<PaletteTargetMaster> targets = const <PaletteTargetMaster>[],
    ColorSpace colorSpace = ColorSpace.rgb,
    bool generateHarmony = true,
  }) async {
    final ByteData? imageData = await image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );
    if (imageData == null) throw StateError('Failed to encode image');

    return fromByteData(
      EncodedImageMaster(
        imageData,
        width: image.width,
        height: image.height,
        format: ui.ImageByteFormat.rawRgba,
      ),
      region: region,
      maximumColorCount: maximumColorCount,
      filters: filters,
      targets: targets,
      colorSpace: colorSpace,
      generateHarmony: generateHarmony,
    );
  }

  /// Creates a palette from an [ImageProvider].
  static Future<PaletteGeneratorMaster> fromImageProvider(
    ImageProvider imageProvider, {
    Size? size,
    Rect? region,
    int maximumColorCount = 16,
    List<PaletteFilterMaster> filters = const <PaletteFilterMaster>[
      avoidRedBlackWhitePaletteFilterMaster,
    ],
    List<PaletteTargetMaster> targets = const <PaletteTargetMaster>[],
    Duration timeout = const Duration(seconds: 15),
    ColorSpace colorSpace = ColorSpace.rgb,
    bool generateHarmony = true,
  }) async {
    final ui.Image image = await _resolveImage(imageProvider, size, timeout);

    return fromImage(
      image,
      region: region,
      maximumColorCount: maximumColorCount,
      filters: filters,
      targets: targets,
      colorSpace: colorSpace,
      generateHarmony: generateHarmony,
    );
  }

  /// Resolves an [ImageProvider] to a [ui.Image], failing after [timeout].
  static Future<ui.Image> _resolveImage(
    ImageProvider imageProvider,
    Size? size,
    Duration timeout,
  ) {
    final ImageStream stream = imageProvider.resolve(
      ImageConfiguration(size: size),
    );
    final Completer<ui.Image> completer = Completer<ui.Image>();

    late ImageStreamListener listener;
    listener = ImageStreamListener(
      (ImageInfo info, _) {
        stream.removeListener(listener);
        if (!completer.isCompleted) completer.complete(info.image);
      },
      onError: (Object exception, StackTrace? stackTrace) {
        stream.removeListener(listener);
        if (!completer.isCompleted) {
          completer.completeError(exception, stackTrace);
        }
      },
    );

    stream.addListener(listener);
    return completer.future.timeout(
      timeout,
      onTimeout: () {
        stream.removeListener(listener);
        throw TimeoutException('Image loading timed out after $timeout');
      },
    );
  }

  /// The list of [PaletteColorMaster]s that make up the palette.
  final List<PaletteColorMaster> paletteColors;

  /// The list of targets that the palette uses for custom color selection.
  final List<PaletteTargetMaster> targets;

  /// Provides a map of the selected colors for each target.
  final Map<PaletteTargetMaster, PaletteColorMaster> selectedSwatches;

  /// Information about the source image.
  final ImageInfoMaster? sourceImageInfo;

  List<ColorHarmonyMaster>? _harmonyColors;
  PaletteColorMaster? _dominantColor;

  /// A list of all colors in the palette, sorted from most dominant to least dominant.
  Iterable<Color> get colors =>
      paletteColors.map((PaletteColorMaster p) => p.color);

  /// Returns the dominant color (the color with the largest population).
  PaletteColorMaster? get dominantColor => _dominantColor;

  /// Returns a vibrant color from the palette.
  PaletteColorMaster? get vibrantColor =>
      selectedSwatches[PaletteTargetMaster.vibrant];

  /// Returns a light and vibrant color from the palette.
  PaletteColorMaster? get lightVibrantColor =>
      selectedSwatches[PaletteTargetMaster.lightVibrant];

  /// Returns a dark and vibrant color from the palette.
  PaletteColorMaster? get darkVibrantColor =>
      selectedSwatches[PaletteTargetMaster.darkVibrant];

  /// Returns a muted color from the palette.
  PaletteColorMaster? get mutedColor =>
      selectedSwatches[PaletteTargetMaster.muted];

  /// Returns a muted and light color from the palette.
  PaletteColorMaster? get lightMutedColor =>
      selectedSwatches[PaletteTargetMaster.lightMuted];

  /// Returns a muted and dark color from the palette.
  PaletteColorMaster? get darkMutedColor =>
      selectedSwatches[PaletteTargetMaster.darkMuted];

  /// Returns generated harmony colors based on the dominant color.
  List<ColorHarmonyMaster> get harmonyColors => _harmonyColors ?? const [];

  void _sortSwatches() {
    if (paletteColors.isEmpty) return;
    paletteColors.sort(
      (PaletteColorMaster a, PaletteColorMaster b) =>
          b.population.compareTo(a.population),
    );
    _dominantColor = paletteColors.first;
  }

  void _selectSwatches() {
    final Set<PaletteTargetMaster> allTargets = <PaletteTargetMaster>{
      ...targets,
      ...PaletteTargetMaster.baseTargets,
    };
    final Set<Color> usedColors = <Color>{};

    for (final PaletteTargetMaster target in allTargets) {
      final PaletteColorMaster? best = _findBestColorForTarget(
        target,
        usedColors,
      );
      if (best != null) {
        selectedSwatches[target] = best;
        if (target.isExclusive) usedColors.add(best.color);
      }
    }
  }

  PaletteColorMaster? _findBestColorForTarget(
    PaletteTargetMaster target,
    Set<Color> used,
  ) {
    double maxScore = -1.0;
    PaletteColorMaster? best;

    for (final PaletteColorMaster pColor in paletteColors) {
      if (used.contains(pColor.color)) continue;

      final HSLColor hsl = HSLColor.fromColor(pColor.color);
      final bool inRange =
          hsl.saturation >= target.minimumSaturation &&
          hsl.saturation <= target.maximumSaturation &&
          hsl.lightness >= target.minimumLightness &&
          hsl.lightness <= target.maximumLightness;
      if (!inRange) continue;

      final double score = _calculateScore(hsl, pColor.population, target);
      if (score > maxScore) {
        maxScore = score;
        best = pColor;
      }
    }
    return best;
  }

  double _calculateScore(
    HSLColor hsl,
    int population,
    PaletteTargetMaster target,
  ) {
    final double sScore =
        target.saturationWeight *
        (1.0 - (hsl.saturation - target.targetSaturation).abs());
    final double lScore =
        target.lightnessWeight *
        (1.0 - (hsl.lightness - target.targetLightness).abs());
    final double pScore = target.populationWeight > 0 && _dominantColor != null
        ? target.populationWeight * (population / _dominantColor!.population)
        : 0.0;
    return sScore + lScore + pScore;
  }

  void _generateHarmonyColors() {
    final PaletteColorMaster? dominant = _dominantColor;
    if (dominant == null) return;
    _harmonyColors = ColorHarmonyMaster.generateHarmonyColors(dominant.color);
  }

  /// Returns the best text color (black or white) for readability on the given background.
  Color getBestTextColorFor(Color background, {double minimumContrast = 4.5}) {
    return AccessibilityHelperMaster.getBestTextColor(background);
  }

  /// Generates pairs of accessible colors from the extracted palette.
  List<AccessibleColorPair> getAccessibleColorPairs({
    double minimumContrast = 4.5,
  }) {
    return AccessibilityHelperMaster.generateAccessiblePairs(
      paletteColors,
      minimumContrast: minimumContrast,
    );
  }
}
