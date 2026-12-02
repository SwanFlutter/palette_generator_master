# Changelog

---

## 1.3.0

* **Refactoring**: Split the library into modular files under `lib/src` (`models/`, `tools/`) with a barrel export file. The public API is unchanged.
* **Code Quality**: Removed circular dependency between `AccessibleColorPair` and `AccessibilityHelperMaster`; extracted image resolution into `_resolveImage` using `Future.timeout`; minimal per-module imports.
* **SDK**: Update last SDK Flutter.

---

## 1.2.0

* **Enhanced Testing**: Added comprehensive test suite with 39 tests covering all classes and methods.
  - Added tests for `AccessibilityHelperMaster` (contrast calculations, WCAG compliance)
  - Added tests for `ColorHarmonyMaster` (all harmony types)
  - Added tests for `PaletteFilterMaster` (filter validation)
  - Added tests for `AccessibleColorPair` (contrast threshold validation)
  - Added edge case tests for zero dimensions and empty lists
* **Code Quality**: Updated analysis options to exclude build directories.
* **Documentation**: Enhanced test coverage ensures all APIs are properly validated.

---


## 1.1.0

* **Vibrant Fix**: Resolved the issue where the vibrant color was often extracted as too dark.
* **Algorithm Improvement**: Enhanced the color quantization algorithm (5-bit) for more accurate color clustering and better aesthetic results.
* **API Additions**:
  - Added `aspectRatio` getter to `ImageInfoMaster` and `EncodedImageMaster`.
  - Added `colors` getter to `PaletteGeneratorMaster` for quick access to all extracted colors.
* **Stability**: Improved error handling and timeout management during image loading.
* **Documentation**: Updated README with more clear examples and version information.

---


## 1.0.1

* Fix pub points and documentation metadata.

---

## 1.0.0

* Initial release.
* Complete rewrite and enhancement of the legacy palette_generator.
* Multi-color space support (RGB, HSV, LAB).
* Accessibility compliance (WCAG 2.1).
* Color harmony generation.
