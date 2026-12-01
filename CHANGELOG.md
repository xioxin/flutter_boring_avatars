## 2.2.0

### Breaking toolchain changes

- Requires Dart 3.14 and Flutter 3.50 or newer.
- `package:flutter/material.dart` and `package:flutter/cupertino.dart` are deprecated in favor of the standalone `material_ui` and `cupertino_ui` packages. The library no longer imports either shim.

### Performance

- **Ring painter:** replaced eight per-paint `Path.transform` allocations with a single `canvas.save()`/`canvas.scale()`/`canvas.restore()`. In the local paint benchmark this made ring paint roughly 2.4x faster, with pixel-identical output.
- **Paint reuse:** the pixel and ring painters now reuse one `Paint` per paint pass instead of allocating a `Paint` per cell/path. Removed redundant canvas `save`/`restore` pairs and `Matrix4.invert()` round-trips in the bauhaus/beam/cross painters.
- **Data generation:** `getDigit` uses integer division instead of `pow`/`floor`, the avatar hash uses a loop instead of `reduce`, and redundant `toDouble()` conversions were removed. Local benchmark: marble data generation improved by roughly 25%.
- `BoringAvatarDecoration` now implements `==`/`hashCode`, so an equal decoration no longer causes `DecoratedBox` to repaint.
- `BoringAvatarData.toImage` disposes its `Picture`; the example now disposes `TextEditingController`/`ui.Image` and caches `ThemeData` instead of rebuilding it on every color change.
- The marble painter still uses `Path.transform` on its cached static paths: switching to a canvas transform changed antialiased/blurred pixels, so it was intentionally left unchanged. All avatar variants retain identical rendering hashes and the marble pixel-regression test still passes.

### Changed

- **The package is now design-system agnostic.** `lib/` only depends on `flutter/widgets`, `flutter/painting`, `flutter/foundation`, and `dart:ui`. The two `Colors` usages were replaced with `Color` constants, so the package no longer pulls in Material or Cupertino. It works in `material_ui`, `cupertino_ui`, or custom widget trees.
- Modernized the library with Dart 3.14 syntax: primary constructors for the immutable data classes (`BoringAvatarPalette`, `BoringAvatarData`, `BoringAvatarPainter`, `BoringAvatarCrossData`), a switch expression with dot shorthands for `BoringAvatarType`, `Size` division, and explicit return types.
- Enabled strict analyzer modes (`strict-casts`, `strict-inference`, `strict-raw-types`) and the new 3.13/3.14 lints; formatted with the Dart 3.14 formatter.
- Removed the unused type parameter from `BoringAvatarPalette.getColor`; existing calls are unaffected.
- The example app now uses `material_ui` and `flex_color_picker` 4.0.0, which is the SDK-decoupled release supporting `material_ui`.
- Fixed the example widget test and the palette examples in both READMEs.

## 2.1.0

*Special thanks to [blopker](https://github.com/blopker) for the performance improvements in this release!*

### Performance

- **Marble painter: cached static paths and single-pass transforms** — The two SVG-like `Path` objects in the marble variant had constant geometry but were rebuilt from scratch on every paint call. They are now top-level constants, created once. Additionally, the per-element transform and resize transform (previously applied as two separate `Path.transform()` calls, producing 4 `Path` allocations per frame) are now combined into a single `Matrix4`, halving path allocations. Benchmarked at ~2x faster paint calls.

- **Widget data caching** — `BoringAvatar` and `AnimatedBoringAvatar` were `StatelessWidget`s that called `BoringAvatarData.generate()` on every `build()`, re-running the hash function and property calculations even when inputs hadn't changed. Both are now `StatefulWidget`s that cache the generated `BoringAvatarData` and only regenerate when the resolved `name`, `type`, `palette`, or `shape` actually change. This eliminates redundant work during parent rebuilds (e.g. scrolling lists, unrelated `setState` calls).

- **Animated paint hint** — The `CustomPaint` inside `AnimatedBoringCanvas` now sets `willChange: true`, telling the raster cache not to waste effort caching frames that are immediately invalidated during animation.

### Fixes

- Resolved all deprecated API warnings: `Matrix4.translate`/`scale` migrated to `translateByDouble`/`scaleByDouble`, `Color.withOpacity` to `withValues`, `Color.red`/`green`/`blue` to the new component accessors, and `Color.value` to `toARGB32`.


## 2.0.1
- Modify the image link in README to display correctly on pub.dev

## 2.0.0
- Completely refactored the code with a brand new API
- Avatars of different types now also support transition animations
- Supports using avatars in a Decoration manner
- Supports defining shapes and borders
- Supports exporting avatars as images
- Maintains the same generation algorithm as the original project
- Removed the dependency on `svg_path_parser`, now relying only on the Flutter SDK
- A beautiful [Web Demo](https://xioxin.github.io/flutter_boring_avatars/) is available to experience the effect

## 1.1.0
Updated hash algorithm to match the changes made in version 1.6.0 of the original JavaScript project, ensuring consistent avatar generation. (#1)
Special thanks to [fieldOfView](https://github.com/fieldOfView) for discovering and fixing this issue!

## 1.0.2
Fix AvatarMarble blur effect fidelity

## 1.0.1
Fix the wrong link address in the readme file.

## 1.0.0
Initial release