import 'dart:ui' show Color;

/// Represents a color in the palette with its population.
class PaletteColorMaster {
  const PaletteColorMaster(this.color, this.population);

  final Color color;

  final int population;

  /// Returns the luminance of the color (0.0 to 1.0).
  double get luminance => color.computeLuminance();

  /// Returns true if the color is dark (luminance < 0.5).
  bool get isDark => luminance < 0.5;

  /// Returns true if the color is light (luminance >= 0.5).
  bool get isLight => luminance >= 0.5;

  @override
  String toString() =>
      'PaletteColorMaster(color: $color, population: $population)';
}
