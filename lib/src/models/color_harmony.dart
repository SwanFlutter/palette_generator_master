import 'package:material_ui/material_ui.dart';

import '../tools/harmony_type.dart';

/// Helper for generating color harmonies based on color theory.
class ColorHarmonyMaster {
  const ColorHarmonyMaster(this.type, this.colors);

  final HarmonyType type;

  final List<Color> colors;

  /// Generates all supported harmony variations for [base].
  static List<ColorHarmonyMaster> generateHarmonyColors(Color base) {
    final HSLColor hsl = HSLColor.fromColor(base);
    return [
      ColorHarmonyMaster(HarmonyType.complementary, [
        hsl.withHue((hsl.hue + 180) % 360).toColor(),
      ]),
      ColorHarmonyMaster(HarmonyType.analogous, [
        hsl.withHue((hsl.hue + 30) % 360).toColor(),
        hsl.withHue((hsl.hue - 30 + 360) % 360).toColor(),
      ]),
      ColorHarmonyMaster(HarmonyType.triadic, [
        hsl.withHue((hsl.hue + 120) % 360).toColor(),
        hsl.withHue((hsl.hue + 240) % 360).toColor(),
      ]),
      ColorHarmonyMaster(HarmonyType.splitComplementary, [
        hsl.withHue((hsl.hue + 150) % 360).toColor(),
        hsl.withHue((hsl.hue + 210) % 360).toColor(),
      ]),
    ];
  }
}
