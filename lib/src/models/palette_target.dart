import 'package:material_ui/material_ui.dart';

/// Filter function type for palette color filtering.
typedef PaletteFilterMaster = bool Function(HSLColor color);

/// Default filter to avoid near-black, near-white, and monochromatic colors.
bool avoidRedBlackWhitePaletteFilterMaster(HSLColor color) {
  return color.lightness > 0.05 &&
      color.lightness < 0.95 &&
      color.saturation > 0.05;
}

/// Defines target characteristics for color extraction.
class PaletteTargetMaster {
  PaletteTargetMaster({
    this.minimumSaturation = 0.0,
    this.targetSaturation = 0.5,
    this.maximumSaturation = 1.0,
    this.minimumLightness = 0.0,
    this.targetLightness = 0.5,
    this.maximumLightness = 1.0,
    this.isExclusive = true,
    this.saturationWeight = 0.24,
    this.lightnessWeight = 0.52,
    this.populationWeight = 0.24,
  });

  final double minimumSaturation;
  final double targetSaturation;
  final double maximumSaturation;

  final double minimumLightness;
  final double targetLightness;
  final double maximumLightness;

  final bool isExclusive;

  final double saturationWeight;
  final double lightnessWeight;
  final double populationWeight;

  static final PaletteTargetMaster vibrant = PaletteTargetMaster(
    minimumSaturation: 0.35,
    targetSaturation: 1.0,
    minimumLightness: 0.3,
    targetLightness: 0.5,
    maximumLightness: 0.7,
  );

  static final PaletteTargetMaster lightVibrant = PaletteTargetMaster(
    minimumSaturation: 0.35,
    targetSaturation: 1.0,
    minimumLightness: 0.55,
    targetLightness: 0.74,
  );

  static final PaletteTargetMaster darkVibrant = PaletteTargetMaster(
    minimumSaturation: 0.35,
    targetSaturation: 1.0,
    maximumLightness: 0.45,
    targetLightness: 0.26,
  );

  static final PaletteTargetMaster muted = PaletteTargetMaster(
    maximumSaturation: 0.4,
    targetSaturation: 0.3,
    minimumLightness: 0.3,
    targetLightness: 0.5,
    maximumLightness: 0.7,
  );

  static final PaletteTargetMaster lightMuted = PaletteTargetMaster(
    maximumSaturation: 0.4,
    targetSaturation: 0.3,
    minimumLightness: 0.55,
    targetLightness: 0.74,
  );

  static final PaletteTargetMaster darkMuted = PaletteTargetMaster(
    maximumSaturation: 0.4,
    targetSaturation: 0.3,
    maximumLightness: 0.45,
    targetLightness: 0.26,
  );

  static final List<PaletteTargetMaster> baseTargets = [
    vibrant,
    lightVibrant,
    darkVibrant,
    muted,
    lightMuted,
    darkMuted,
  ];
}
