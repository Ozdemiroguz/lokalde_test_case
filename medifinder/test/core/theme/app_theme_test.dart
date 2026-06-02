import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/core/theme/app_colors.dart';
import 'package:medifinder/core/theme/app_elevation.dart';
import 'package:medifinder/core/theme/app_spacing.dart';
import 'package:medifinder/core/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('light and dark themes register all app theme extensions', () {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        expect(theme.extension<AppSpacing>(), isNotNull);
        expect(theme.extension<AppColors>(), isNotNull);
        expect(theme.extension<AppElevation>(), isNotNull);
      }
    });

    test('category palette covers every provider category', () {
      for (final colors in [AppColors.light, AppColors.dark]) {
        expect(
          colors.categoryPalette.length,
          greaterThanOrEqualTo(ProviderCategory.values.length),
        );
      }
    });

    test('spacing tokens keep an increasing rhythm', () {
      const spacing = AppSpacing();

      expect(spacing.xs, lessThan(spacing.sm));
      expect(spacing.sm, lessThan(spacing.md));
      expect(spacing.md, lessThan(spacing.lg));
      expect(spacing.lg, lessThan(spacing.xl));
      expect(spacing.xl, lessThan(spacing.xxl));
      expect(spacing.radiusSm, lessThan(spacing.radiusMd));
      expect(spacing.radiusMd, lessThan(spacing.radiusLg));
    });

    test('dark elevation stays flat while light cards have depth', () {
      expect(AppElevation.light.card, isNotEmpty);
      expect(AppElevation.dark.card, isEmpty);
    });

    test('theme uses Material 3 and the app font family', () {
      expect(AppTheme.light.useMaterial3, isTrue);
      expect(AppTheme.dark.useMaterial3, isTrue);
      expect(AppTheme.light.textTheme.bodyMedium?.fontFamily, 'Inter');
      expect(AppTheme.dark.textTheme.bodyMedium?.fontFamily, 'Inter');
    });
  });
}
