import 'dart:ui' show Color;

/// Represents a pair of colors that meet a specific contrast ratio.
class AccessibleColorPair {
  const AccessibleColorPair(
    this.foreground,
    this.background,
    this.contrastRatio,
  );

  final Color foreground;

  final Color background;

  final double contrastRatio;

  /// Checks if this color pair meets WCAG AA standards.
  bool get meetsWcagAA => contrastRatio >= 4.5;

  /// Checks if this color pair meets WCAG AAA standards.
  bool get meetsWcagAAA => contrastRatio >= 7.0;

  /// Checks if this color pair meets WCAG AA standards for large text.
  bool get meetsWcagAALarge => contrastRatio >= 3.0;

  /// Checks if this color pair meets WCAG AAA standards for large text.
  bool get meetsWcagAAALarge => contrastRatio >= 4.5;

  @override
  String toString() =>
      'AccessibleColorPair(foreground: $foreground, background: $background, contrast: ${contrastRatio.toStringAsFixed(2)})';
}
