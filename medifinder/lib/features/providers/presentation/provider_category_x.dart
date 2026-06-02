import 'package:flutter/widgets.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/theme/app_colors.dart';
import 'package:medifinder/core/enums/provider_category.dart';

/// Presentation helpers for [ProviderCategory]: a localized label and a tint
/// color. Kept in the presentation layer so the domain enum stays free of UI
/// and localization concerns. The color comes from the [AppColors] palette
/// token, indexed by the enum's position.
extension ProviderCategoryX on ProviderCategory {
  String get localizedLabel => switch (this) {
    ProviderCategory.cardiology => AppStrings.categoryCardiology,
    ProviderCategory.dermatology => AppStrings.categoryDermatology,
    ProviderCategory.dentistry => AppStrings.categoryDentistry,
    ProviderCategory.neurology => AppStrings.categoryNeurology,
    ProviderCategory.orthopedics => AppStrings.categoryOrthopedics,
    ProviderCategory.pediatrics => AppStrings.categoryPediatrics,
    ProviderCategory.ophthalmology => AppStrings.categoryOphthalmology,
    ProviderCategory.generalPractice => AppStrings.categoryGeneralPractice,
  };

  Color color(AppColors colors) => colors.categoryColor(index);
}
