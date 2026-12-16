import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('tokens from Penpot', () {
    test('light semantic colours', () {
      expect(AppColors.light.actionPrimary, const Color(0xFF0A1F4D));
      expect(AppColors.light.bgCanvas, const Color(0xFFF5F8FC));
      expect(AppColors.light.textPrimary, const Color(0xFF141B29));
      expect(AppColors.light.borderFocus, const Color(0xFF1B8AE0));
    });

    test('dark semantic colours', () {
      expect(AppColors.dark.actionPrimary, const Color(0xFFDCE7F7));
      expect(AppColors.dark.bgCanvas, const Color(0xFF0B1220));
      expect(AppColors.dark.textOnPrimary, const Color(0xFF0A1F4D));
    });

    test('overlay scrim keeps its alpha', () {
      expect(AppColors.light.bgOverlay, const Color(0x660B1220));
    });

    test('typography uses the app font and the Penpot sizes', () {
      expect(AppText.titleLarge.fontFamily, 'SecularOne');
      expect(AppText.bodyMedium.fontFamily, 'Heebo');
      expect(AppText.titleLarge.fontSize, 24);
      expect(AppText.bodyMedium.fontSize, 16);
      expect(AppText.amountFieldNumber.fontSize, 36);
      expect(AppText.badgeCount.fontSize, 11);
    });

    test('both themes carry the colour extension and the Hebrew font', () {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        expect(theme.extension<AppColors>(), isNotNull);
        expect(theme.textTheme.bodyMedium?.fontFamily, 'Heebo');
      }
      expect(AppTheme.dark.brightness, Brightness.dark);
    });

    test('lerp halfway between modes stays a valid colour set', () {
      final mid = AppColors.light.lerp(AppColors.dark, 0.5);
      expect(mid.bgCanvas, Color.lerp(AppColors.light.bgCanvas, AppColors.dark.bgCanvas, 0.5));
    });
  });

  test('money is grouped in thousands without decimals', () {
    expect(formatAmount(0), '0');
    expect(formatAmount(999), '999');
    expect(formatAmount(1250), '1,250');
    expect(formatAmount(1000000), '1,000,000');
    expect(formatAmount(-1250), '1,250');
  });
}
