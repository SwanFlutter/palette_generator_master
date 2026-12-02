import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/accessible_color_pair.dart';
import '../models/palette_color.dart';

/// Utilities for accessibility and WCAG compliance.
class AccessibilityHelperMaster {
  const AccessibilityHelperMaster._();

  /// Returns the best text color (black or white) for the given background color.
  static Color getBestTextColor(Color background) {
    return background.computeLuminance() > 0.5 ? Colors.black : Colors.white;
  }

  /// Checks if a contrast ratio meets WCAG AA standards.
  static bool meetsWcagAA(double contrastRatio, {bool isLargeText = false}) {
    return isLargeText ? contrastRatio >= 3.0 : contrastRatio >= 4.5;
  }

  /// Checks if a contrast ratio meets WCAG AAA standards.
  static bool meetsWcagAAA(double contrastRatio, {bool isLargeText = false}) {
    return isLargeText ? contrastRatio >= 4.5 : contrastRatio >= 7.0;
  }

  /// Calculates the contrast ratio between two colors.
  static double calculateContrastRatio(Color foreground, Color background) {
    return _contrast(foreground, background);
  }

  /// Generates accessible color pairs from a list of palette colors.
  static List<AccessibleColorPair> generateAccessiblePairs(
    List<PaletteColorMaster> colors, {
    double minimumContrast = 4.5,
  }) {
    final List<AccessibleColorPair> pairs = [];
    for (int i = 0; i < colors.length; i++) {
      for (int j = i + 1; j < colors.length; j++) {
        final double contrast = _contrast(colors[i].color, colors[j].color);
        if (contrast >= minimumContrast) {
          pairs.add(
            AccessibleColorPair(colors[i].color, colors[j].color, contrast),
          );
          pairs.add(
            AccessibleColorPair(colors[j].color, colors[i].color, contrast),
          );
        }
      }
    }
    return pairs;
  }

  static double _contrast(Color c1, Color c2) {
    final double l1 = c1.computeLuminance();
    final double l2 = c2.computeLuminance();
    return (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05);
  }
}
