/*
 * MIT License
 *
 * Copyright (c) 2016-present, CriticalBlue Ltd.
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy of this software and
 * associated documentation files (the "Software"), to deal in the Software without restriction,
 * including without limitation the rights to use, copy, modify, merge, publish, distribute,
 * sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in all copies or
 * substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT
 * NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
 * NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,
 * DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT
 * OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
 */

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// The colour tokens of the Shapes app, one set for light and one for dark.
@immutable
class ShapesColors extends ThemeExtension<ShapesColors> {
  const ShapesColors({
    required this.canvas,
    required this.surface,
    required this.surfaceSunken,
    required this.line,
    required this.lineStrong,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.shapeCircle,
    required this.shapeSquare,
    required this.shapeTriangle,
    required this.shapeRectangle,
    required this.stageOutline,
    required this.markOk,
    required this.markError,
    required this.markNetwork,
    required this.statusOk,
    required this.statusError,
    required this.statusNetwork,
    required this.onStatus,
    required this.actionPrimary,
    required this.onActionPrimary,
    required this.focus,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceSunken;
  final Color line;
  final Color lineStrong;
  final Color ink;
  final Color inkMuted;
  final Color inkFaint;
  final Color shapeCircle;
  final Color shapeSquare;
  final Color shapeTriangle;
  final Color shapeRectangle;
  final Color stageOutline;
  final Color markOk;
  final Color markError;
  final Color markNetwork;
  final Color statusOk;
  final Color statusError;
  final Color statusNetwork;
  final Color onStatus;
  final Color actionPrimary;
  final Color onActionPrimary;
  final Color focus;

  static const ShapesColors light = ShapesColors(
    canvas: Color(0xFFFAF9F6),
    surface: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFECEBE5),
    line: Color(0xFFE4E1D8),
    lineStrong: Color(0xFF8C887E),
    ink: Color(0xFF16161A),
    inkMuted: Color(0xFF55555F),
    inkFaint: Color(0xFF6B6B74),
    shapeCircle: Color(0xFFFFC01F),
    shapeSquare: Color(0xFFEF4136),
    shapeTriangle: Color(0xFF2F6BFF),
    shapeRectangle: Color(0xFF12A873),
    stageOutline: Color(0xFFB9B5AA),
    markOk: Color(0xFF0B7A53),
    markError: Color(0xFFC42B23),
    markNetwork: Color(0xFF9A5A06),
    statusOk: Color(0xFF0B7A53),
    statusError: Color(0xFFC42B23),
    statusNetwork: Color(0xFF9A5A06),
    onStatus: Color(0xFFFFFFFF),
    actionPrimary: Color(0xFF16161A),
    onActionPrimary: Color(0xFFFAF9F6),
    focus: Color(0xFF2F6BFF),
  );

  static const ShapesColors dark = ShapesColors(
    canvas: Color(0xFF111114),
    surface: Color(0xFF1C1C21),
    surfaceSunken: Color(0xFF26262C),
    line: Color(0xFF2E2E35),
    lineStrong: Color(0xFF6E6E78),
    ink: Color(0xFFF1EFE9),
    inkMuted: Color(0xFFA3A3AD),
    inkFaint: Color(0xFF8A8A94),
    shapeCircle: Color(0xFFFFC01F),
    shapeSquare: Color(0xFFEF4136),
    shapeTriangle: Color(0xFF4D82FF),
    shapeRectangle: Color(0xFF1DBA82),
    stageOutline: Color(0xFF4A4A52),
    markOk: Color(0xFF3CCB8F),
    markError: Color(0xFFFF6B61),
    markNetwork: Color(0xFFE59A3A),
    statusOk: Color(0xFF0B7A53),
    statusError: Color(0xFFC42B23),
    statusNetwork: Color(0xFF9A5A06),
    onStatus: Color(0xFFFFFFFF),
    actionPrimary: Color(0xFFF1EFE9),
    onActionPrimary: Color(0xFF111114),
    focus: Color(0xFF6E9BFF),
  );

  static ShapesColors of(BuildContext context) => Theme.of(context).extension<ShapesColors>()!;

  @override
  ShapesColors copyWith() => this;

  @override
  ShapesColors lerp(ShapesColors? other, double t) => t < 0.5 || other == null ? this : other;
}

/// Spacing, radius and size tokens.
abstract final class Space {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double radiusSm = 6;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double button = 52;
  static const double tap = 48;
  static const double stage = 168;
  static const double stageMin = 88;
  static const double stroke = 1.5;
}

/// The type styles. Sizes scale with the user's text size setting.
abstract final class TextStyles {
  static String get _mono => defaultTargetPlatform == TargetPlatform.iOS ? 'Menlo' : 'monospace';

  static const title = TextStyle(fontSize: 28, height: 34 / 28, fontWeight: FontWeight.w600, letterSpacing: -0.4);
  static const subtitle = TextStyle(fontSize: 15, height: 20 / 15, fontWeight: FontWeight.w400);
  static const cardTitle = TextStyle(fontSize: 17, height: 22 / 17, fontWeight: FontWeight.w600);
  static const body = TextStyle(fontSize: 15, height: 21 / 15, fontWeight: FontWeight.w400);
  static const caption = TextStyle(fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w400);
  static const button = TextStyle(fontSize: 17, height: 22 / 17, fontWeight: FontWeight.w600);
  static TextStyle get code => TextStyle(fontFamily: _mono, fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w400);
  static TextStyle get pill => TextStyle(fontFamily: _mono, fontSize: 13, height: 16 / 13, fontWeight: FontWeight.w600);
  static TextStyle get path => TextStyle(fontFamily: _mono, fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w400);
}

/// ThemeData for light and dark from the tokens. The app follows the system setting.
ThemeData shapesTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? ShapesColors.dark : ShapesColors.light;
  final base = ThemeData(brightness: brightness, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: c.canvas,
    colorScheme: base.colorScheme.copyWith(
      brightness: brightness,
      primary: c.actionPrimary,
      onPrimary: c.onActionPrimary,
      surface: c.canvas,
      onSurface: c.ink,
      error: c.statusError,
      onError: c.onStatus,
      outline: c.lineStrong,
      outlineVariant: c.line,
    ),
    textTheme: base.textTheme.apply(bodyColor: c.ink, displayColor: c.ink),
    focusColor: c.focus.withAlpha(0x33),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.ink,
      contentTextStyle: TextStyles.body.copyWith(color: c.canvas),
      behavior: SnackBarBehavior.floating,
    ),
    extensions: [c],
  );
}
