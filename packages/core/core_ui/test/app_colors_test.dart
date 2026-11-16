import 'package:core_ui/core_ui.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppColors', () {
    test('brand tokens match the palette', () {
      expect(AppColors.brand.blue, const Color(0xFF2563EB));
      expect(AppColors.brand.blueDark, const Color(0xFF1D4ED8));
      expect(AppColors.brand.blueTint, const Color(0xFFEFF6FF));
      expect(AppColors.brand.blueTint2, const Color(0xFFDBEAFE));
    });

    test('ink, line, and surface tokens match the palette', () {
      expect(AppColors.ink.c900, const Color(0xFF16181D));
      expect(AppColors.ink.c700, const Color(0xFF2B2F36));
      expect(AppColors.ink.c500, const Color(0xFF5F6675));
      expect(AppColors.ink.c400, const Color(0xFF9AA0AC));
      expect(AppColors.line.soft, const Color(0xFFE3E6EC));
      expect(AppColors.line.control, const Color(0xFF858C9C));
      expect(AppColors.surface.white, const Color(0xFFFFFFFF));
      expect(AppColors.surface.field, const Color(0xFFEEF0F4));
      expect(AppColors.surface.canvas, const Color(0xFFF3F4F9));
      expect(AppColors.surface.page, const Color(0xFFD5D9E7));
    });

    test('status and link tokens match the palette', () {
      expect(AppColors.red.main, const Color(0xFFE5484D));
      expect(AppColors.red.text, const Color(0xFFC23B3B));
      expect(AppColors.red.tint, const Color(0xFFFBDADB));
      expect(AppColors.orange.main, const Color(0xFFE8A04A));
      expect(AppColors.orange.tint, const Color(0xFFFCEBD9));
      expect(AppColors.green.main, const Color(0xFF3FA060));
      expect(AppColors.green.text, const Color(0xFF25804A));
      expect(AppColors.green.tint, const Color(0xFFDDF0E3));
      expect(AppColors.purpleMain, const Color(0xFF8E3FA8));
      expect(AppColors.linkBlue, const Color(0xFF1B73D1));
    });

    test('body text on white keeps WCAG AA contrast', () {
      for (final ink in [
        AppColors.ink.c900,
        AppColors.ink.c700,
        AppColors.ink.c500
      ]) {
        final ratio = _contrast(ink, AppColors.surface.white);
        expect(ratio, greaterThanOrEqualTo(4.5));
      }
    });
  });
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}
