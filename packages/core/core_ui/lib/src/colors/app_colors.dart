import 'package:flutter/material.dart';

/// Brand color tokens (`brand/*`).
class AppBrandColors {
  const AppBrandColors({
    required this.blue,
    required this.blueDark,
    required this.blueTint,
    required this.blueTint2,
  });

  /// `brand/blue` (#2563EB)
  final Color blue;

  /// `brand/blue-dark` (#1D4ED8)
  final Color blueDark;

  /// `brand/blue-tint` (#EFF6FF)
  final Color blueTint;

  /// `brand/blue-tint-2` (#DBEAFE)
  final Color blueTint2;
}

/// Ink color tokens for text and icons (`ink/*`).
class AppInkColors {
  const AppInkColors({
    required this.c900,
    required this.c700,
    required this.c500,
    required this.c400,
  });

  /// `ink/900` (#16181D) — Primary headings & high-emphasis text/icons.
  final Color c900;

  /// `ink/700` (#2B2F36) — Body text & standard icons.
  final Color c700;

  /// `ink/500` (#5F6675) — Secondary / supporting text & icons.
  final Color c500;

  /// `ink/400` (#9AA0AC) — Placeholder / hint / disabled text & icons.
  final Color c400;
}

/// Border and divider color tokens (`line/*`).
class AppLineColors {
  const AppLineColors({
    required this.soft,
    required this.control,
  });

  /// `line/soft` (#E3E6EC) — Subtle dividers and card borders.
  final Color soft;

  /// `line/control` (#858C9C) — Form control outlines and stronger borders.
  final Color control;
}

/// Background and container surface tokens (`surface/*`).
class AppSurfaceColors {
  const AppSurfaceColors({
    required this.white,
    required this.field,
    required this.canvas,
    required this.page,
  });

  /// `surface/white` (#FFFFFF)
  final Color white;

  /// `surface/field` (#EEF0F4)
  final Color field;

  /// `surface/canvas` (#F3F4F9)
  final Color canvas;

  /// `surface/page` (#D5D9E7)
  final Color page;
}

/// Status color tokens with `main`, `text`, and `tint` variants (`red/*`, `green/*`).
class AppStatusColors {
  const AppStatusColors({
    required this.main,
    required this.text,
    required this.tint,
  });

  final Color main;
  final Color text;
  final Color tint;
}

/// Status color tokens with `main` and `tint` variants (`orange/*`).
class AppWarningColors {
  const AppWarningColors({
    required this.main,
    required this.tint,
  });

  final Color main;
  final Color tint;
}

/// Default color palette.
abstract final class AppColors {
  // ── Brand ──────────────────────────────────────────────────────────
  static const brand = AppBrandColors(
    blue: Color(0xFF2563EB),
    blueDark: Color(0xFF1D4ED8),
    blueTint: Color(0xFFEFF6FF),
    blueTint2: Color(0xFFDBEAFE),
  );

  // ── Ink (text and icons) ────────────────────────────────────────────
  static const ink = AppInkColors(
    c900: Color(0xFF16181D),
    c700: Color(0xFF2B2F36),
    c500: Color(0xFF5F6675),
    c400: Color(0xFF9AA0AC),
  );

  // ── Lines and surfaces ────────────────────────────────────────────
  static const line = AppLineColors(
    soft: Color(0xFFE3E6EC),
    control: Color(0xFF858C9C),
  );

  static const surface = AppSurfaceColors(
    white: Color(0xFFFFFFFF),
    field: Color(0xFFEEF0F4),
    canvas: Color(0xFFF3F4F9),
    page: Color(0xFFD5D9E7),
  );

  // ── Status and links ──────────────────────────────────────────────
  static const red = AppStatusColors(
    main: Color(0xFFE5484D),
    text: Color(0xFFC23B3B),
    tint: Color(0xFFFBDADB),
  );

  static const orange = AppWarningColors(
    main: Color(0xFFE8A04A),
    tint: Color(0xFFFCEBD9),
  );

  static const green = AppStatusColors(
    main: Color(0xFF3FA060),
    text: Color(0xFF25804A),
    tint: Color(0xFFDDF0E3),
  );

  /// `purple/main` (#8E3FA8)
  static const purpleMain = Color(0xFF8E3FA8);

  /// `link/blue` (#1B73D1)
  static const linkBlue = Color(0xFF1B73D1);
}
