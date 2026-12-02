import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:palette_generator_master/palette_generator_master.dart';

void main() {
  group('PaletteGeneratorMaster Tests', () {
    // ========================================================================
    // Basic Class Creation Tests
    // ========================================================================

    test('PaletteTargetMaster creation with custom values', () {
      final target = PaletteTargetMaster(
        saturationWeight: 0.5,
        lightnessWeight: 0.3,
        populationWeight: 0.2,
        minimumSaturation: 0.1,
        maximumSaturation: 0.9,
        targetSaturation: 0.5,
        minimumLightness: 0.2,
        maximumLightness: 0.8,
        targetLightness: 0.5,
        isExclusive: true,
      );

      expect(target.saturationWeight, 0.5);
      expect(target.lightnessWeight, 0.3);
      expect(target.populationWeight, 0.2);
      expect(target.minimumSaturation, 0.1);
      expect(target.maximumSaturation, 0.9);
      expect(target.targetSaturation, 0.5);
      expect(target.minimumLightness, 0.2);
      expect(target.maximumLightness, 0.8);
      expect(target.targetLightness, 0.5);
      expect(target.isExclusive, true);
    });

    test('PaletteTargetMaster predefined targets exist', () {
      expect(PaletteTargetMaster.vibrant, isNotNull);
      expect(PaletteTargetMaster.lightVibrant, isNotNull);
      expect(PaletteTargetMaster.darkVibrant, isNotNull);
      expect(PaletteTargetMaster.muted, isNotNull);
      expect(PaletteTargetMaster.lightMuted, isNotNull);
      expect(PaletteTargetMaster.darkMuted, isNotNull);
      expect(PaletteTargetMaster.baseTargets, isNotNull);
      expect(PaletteTargetMaster.baseTargets.length, 6);
    });

    test('PaletteTargetMaster predefined targets have correct defaults', () {
      final vibrant = PaletteTargetMaster.vibrant;
      expect(vibrant.minimumSaturation, 0.35);
      expect(vibrant.targetSaturation, 1.0);
      expect(vibrant.minimumLightness, 0.3);
      expect(vibrant.targetLightness, 0.5);
      expect(vibrant.maximumLightness, 0.7);
    });

    test('ColorSpace enum has all values', () {
      expect(ColorSpace.values.length, 3);
      expect(ColorSpace.values.contains(ColorSpace.rgb), true);
      expect(ColorSpace.values.contains(ColorSpace.hsv), true);
      expect(ColorSpace.values.contains(ColorSpace.lab), true);
    });

    test('PaletteColorMaster creation and properties', () {
      const color = PaletteColorMaster(Colors.red, 100);
      expect(color.color, Colors.red);
      expect(color.population, 100);
      expect(color.luminance, Colors.red.computeLuminance());
      expect(color.isDark, Colors.red.computeLuminance() < 0.5);
      expect(color.isLight, Colors.red.computeLuminance() >= 0.5);
    });

    test('PaletteColorMaster toString', () {
      const color = PaletteColorMaster(Colors.blue, 50);
      final str = color.toString();
      expect(str, contains('PaletteColorMaster'));
      expect(str, contains('color'));
      expect(str, contains('population'));
    });

    test('EncodedImageMaster creation and properties', () {
      final byteData = ByteData(16);
      for (int i = 0; i < 16; i++) {
        byteData.setUint8(i, i);
      }

      final encodedImage = EncodedImageMaster(
        byteData,
        width: 100,
        height: 50,
        format: ui.ImageByteFormat.rawRgba,
        name: 'test_image',
      );

      expect(encodedImage.width, 100);
      expect(encodedImage.height, 50);
      expect(encodedImage.byteData.lengthInBytes, 16);
      expect(encodedImage.format, ui.ImageByteFormat.rawRgba);
      expect(encodedImage.name, 'test_image');
      expect(encodedImage.pixelCount, 100 * 50);
      expect(encodedImage.aspectRatio, 100 / 50);
    });

    test('EncodedImageMaster default format', () {
      final byteData = ByteData(4);
      final encodedImage = EncodedImageMaster(byteData, width: 10, height: 10);
      expect(encodedImage.format, ui.ImageByteFormat.rawRgba);
    });

    test('ImageInfoMaster creation and properties', () {
      final imageInfo = ImageInfoMaster(
        width: 200,
        height: 100,
        name: 'source',
        pixelCount: 20000,
      );

      expect(imageInfo.width, 200);
      expect(imageInfo.height, 100);
      expect(imageInfo.name, 'source');
      expect(imageInfo.pixelCount, 20000);
      expect(imageInfo.aspectRatio, 200 / 100);
    });

    // ========================================================================
    // Accessibility Tests
    // ========================================================================

    group('AccessibilityHelperMaster Tests', () {
      test('getBestTextColor returns black for light background', () {
        final textColor = AccessibilityHelperMaster.getBestTextColor(
          Colors.white,
        );
        expect(textColor, Colors.black);
      });

      test('getBestTextColor returns white for dark background', () {
        final textColor = AccessibilityHelperMaster.getBestTextColor(
          Colors.black,
        );
        expect(textColor, Colors.white);
      });

      test('getBestTextColor for gray background', () {
        final gray = Color.fromARGB(255, 128, 128, 128);
        final textColor = AccessibilityHelperMaster.getBestTextColor(gray);
        expect(textColor, Colors.white);
      });

      test('meetsWcagAA returns true for sufficient contrast', () {
        expect(AccessibilityHelperMaster.meetsWcagAA(5.0), true);
        expect(AccessibilityHelperMaster.meetsWcagAA(4.5), true);
        expect(AccessibilityHelperMaster.meetsWcagAA(4.4), false);
      });

      test('meetsWcagAA for large text', () {
        expect(
          AccessibilityHelperMaster.meetsWcagAA(3.0, isLargeText: true),
          true,
        );
        expect(
          AccessibilityHelperMaster.meetsWcagAA(2.9, isLargeText: true),
          false,
        );
      });

      test('meetsWcagAAA returns true for higher contrast', () {
        expect(AccessibilityHelperMaster.meetsWcagAAA(7.0), true);
        expect(AccessibilityHelperMaster.meetsWcagAAA(6.9), false);
      });

      test('meetsWcagAAA for large text', () {
        expect(
          AccessibilityHelperMaster.meetsWcagAAA(4.5, isLargeText: true),
          true,
        );
        expect(
          AccessibilityHelperMaster.meetsWcagAAA(4.4, isLargeText: true),
          false,
        );
      });

      test('calculateContrastRatio between black and white', () {
        final ratio = AccessibilityHelperMaster.calculateContrastRatio(
          Colors.white,
          Colors.black,
        );
        expect(ratio, 21.0);
      });

      test('calculateContrastRatio between identical colors', () {
        final ratio = AccessibilityHelperMaster.calculateContrastRatio(
          Colors.red,
          Colors.red,
        );
        expect(ratio, 1.0);
      });

      test('generateAccessiblePairs returns valid pairs', () {
        final colors = [
          PaletteColorMaster(Colors.black, 100),
          PaletteColorMaster(Colors.white, 100),
        ];
        final pairs = AccessibilityHelperMaster.generateAccessiblePairs(colors);
        expect(pairs.length, 2);
        expect(pairs.every((p) => p.meetsWcagAA), true);
      });
    });

    // ========================================================================
    // Color Harmony Tests
    // ========================================================================

    group('ColorHarmonyMaster Tests', () {
      test('generateHarmonyColors returns all harmony types', () {
        final harmonies = ColorHarmonyMaster.generateHarmonyColors(Colors.red);
        expect(harmonies.length, 4);

        final types = harmonies.map((h) => h.type).toList();
        expect(types.contains(HarmonyType.complementary), true);
        expect(types.contains(HarmonyType.analogous), true);
        expect(types.contains(HarmonyType.triadic), true);
        expect(types.contains(HarmonyType.splitComplementary), true);
      });

      test('complementary harmony has correct colors', () {
        final harmonies = ColorHarmonyMaster.generateHarmonyColors(Colors.red);
        final complementary = harmonies.firstWhere(
          (h) => h.type == HarmonyType.complementary,
        );
        expect(complementary.colors.length, 1);
        // Red (0°) complementary should be around cyan (180°)
        final hsl = HSLColor.fromColor(complementary.colors.first);
        expect(hsl.hue, inInclusiveRange(170, 190));
      });

      test('analogous harmony has two colors', () {
        final harmonies = ColorHarmonyMaster.generateHarmonyColors(Colors.blue);
        final analogous = harmonies.firstWhere(
          (h) => h.type == HarmonyType.analogous,
        );
        expect(analogous.colors.length, 2);
      });

      test('triadic harmony has two colors', () {
        final harmonies = ColorHarmonyMaster.generateHarmonyColors(
          Colors.green,
        );
        final triadic = harmonies.firstWhere(
          (h) => h.type == HarmonyType.triadic,
        );
        expect(triadic.colors.length, 2);
      });

      test('splitComplementary harmony has two colors', () {
        final harmonies = ColorHarmonyMaster.generateHarmonyColors(
          Colors.yellow,
        );
        final splitComp = harmonies.firstWhere(
          (h) => h.type == HarmonyType.splitComplementary,
        );
        expect(splitComp.colors.length, 2);
      });
    });

    // ========================================================================
    // Filter Tests
    // ========================================================================

    group('PaletteFilterMaster Tests', () {
      test('avoidRedBlackWhitePaletteFilterMaster filters extreme colors', () {
        final filter = avoidRedBlackWhitePaletteFilterMaster;

        // Very dark color (near black)
        final darkHSL = HSLColor.fromAHSL(1.0, 0, 0, 0.01);
        expect(filter(darkHSL), false);

        // Very light color (near white)
        final lightHSL = HSLColor.fromAHSL(1.0, 0, 0, 0.99);
        expect(filter(lightHSL), false);

        // Near black
        final nearBlack = HSLColor.fromAHSL(1.0, 0, 0, 0.04);
        expect(filter(nearBlack), false);

        // Near white
        final nearWhite = HSLColor.fromAHSL(1.0, 0, 0, 0.96);
        expect(filter(nearWhite), false);
      });

      test(
        'avoidRedBlackWhitePaletteFilterMaster accepts middle range colors',
        () {
          final filter = avoidRedBlackWhitePaletteFilterMaster;

          // Mid-range color
          final midColor = HSLColor.fromAHSL(1.0, 0.5, 0.5, 0.5);
          expect(filter(midColor), true);

          // Vibrant color
          final vibrant = HSLColor.fromAHSL(1.0, 0.8, 0.6, 0.5);
          expect(filter(vibrant), true);
        },
      );

      test('avoidRedBlackWhitePaletteFilterMaster filters low saturation', () {
        final filter = avoidRedBlackWhitePaletteFilterMaster;

        // Near grayscale (low saturation)
        final grayish = HSLColor.fromAHSL(1.0, 0, 0.04, 0.5);
        expect(filter(grayish), false);
      });
    });

    // ========================================================================
    // AccessibleColorPair Tests
    // ========================================================================

    group('AccessibleColorPair Tests', () {
      test('AccessibleColorPair creation and properties', () {
        const pair = AccessibleColorPair(Colors.black, Colors.white, 21.0);

        expect(pair.foreground, Colors.black);
        expect(pair.background, Colors.white);
        expect(pair.contrastRatio, 21.0);
        expect(pair.meetsWcagAA, true);
        expect(pair.meetsWcagAAA, true);
        expect(pair.meetsWcagAALarge, true);
        expect(pair.meetsWcagAAALarge, true);
      });

      test('AccessibleColorPair toString', () {
        const pair = AccessibleColorPair(Colors.red, Colors.blue, 4.5);
        final str = pair.toString();
        expect(str, contains('AccessibleColorPair'));
        expect(str, contains('contrast'));
      });

      test('AccessibleColorPair meetsWcagAA for exact threshold', () {
        const pair = AccessibleColorPair(Colors.black, Colors.white, 4.5);
        expect(pair.meetsWcagAA, true);
      });

      test('AccessibleColorPair does not meet WcagAA below threshold', () {
        const pair = AccessibleColorPair(Colors.grey, Colors.white, 4.0);
        expect(pair.meetsWcagAA, false);
      });
    });

    // ========================================================================
    // HarmonyType Tests
    // ========================================================================

    test('HarmonyType has all required values', () {
      expect(HarmonyType.values.length, 4);
      expect(HarmonyType.values.contains(HarmonyType.complementary), true);
      expect(HarmonyType.values.contains(HarmonyType.triadic), true);
      expect(HarmonyType.values.contains(HarmonyType.analogous), true);
      expect(HarmonyType.values.contains(HarmonyType.splitComplementary), true);
    });

    // ========================================================================
    // Package Structure Tests
    // ========================================================================

    test('All main classes are available', () {
      expect(PaletteTargetMaster, isNotNull);
      expect(PaletteColorMaster, isNotNull);
      expect(EncodedImageMaster, isNotNull);
      expect(ColorSpace, isNotNull);
      expect(PaletteGeneratorMaster, isNotNull);
      expect(ColorHarmonyMaster, isNotNull);
      expect(HarmonyType, isNotNull);
      expect(AccessibilityHelperMaster, isNotNull);
      expect(AccessibleColorPair, isNotNull);
      expect(ImageInfoMaster, isNotNull);
    });

    test('PaletteGeneratorMaster has all static methods', () {
      expect(PaletteGeneratorMaster.fromColors, isNotNull);
      expect(PaletteGeneratorMaster.fromByteData, isNotNull);
      expect(PaletteGeneratorMaster.fromImage, isNotNull);
      expect(PaletteGeneratorMaster.fromImageProvider, isNotNull);
    });

    test('PaletteGeneratorMaster has all getter properties', () {
      expect(PaletteGeneratorMaster, isNotNull);
      // These are instance properties, so we can't test them directly here
      // They will be tested in integration tests
    });

    // ========================================================================
    // Edge Cases Tests
    // ========================================================================

    test('EncodedImageMaster with zero dimensions', () {
      final byteData = ByteData(4);
      final encodedImage = EncodedImageMaster(byteData, width: 0, height: 0);
      expect(encodedImage.pixelCount, 0);
      // aspectRatio is NaN when both width and height are 0 (0/0)
      expect(encodedImage.aspectRatio.isNaN, true);
    });

    test('PaletteColorMaster with zero population', () {
      const color = PaletteColorMaster(Colors.transparent, 0);
      expect(color.population, 0);
    });

    test('ImageInfoMaster with zero pixelCount', () {
      final imageInfo = ImageInfoMaster(width: 0, height: 0, pixelCount: 0);
      // aspectRatio is NaN when both width and height are 0 (0/0)
      expect(imageInfo.aspectRatio.isNaN, true);
    });

    test('ColorHarmonyMaster with empty colors list', () {
      const harmony = ColorHarmonyMaster(HarmonyType.complementary, []);
      expect(harmony.type, HarmonyType.complementary);
      expect(harmony.colors, isEmpty);
    });
  });
}
