import 'package:flutter/material.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/widgets/app_button.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/presentation/widgets/star_rating_input.dart';

/// Modal sheet to pick a 1-5 star rating.
class ProviderRateSheet extends StatefulWidget {
  const ProviderRateSheet({super.key, required this.provider});

  final HealthcareProvider provider;

  @override
  State<ProviderRateSheet> createState() => _ProviderRateSheetState();
}

class _ProviderRateSheetState extends State<ProviderRateSheet> {
  int _value = 0;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return Container(
      margin: EdgeInsets.all(s.md),
      padding: EdgeInsets.all(s.lg),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(s.radiusLg),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStrings.detailRateTitle,
            style: context.text.titleMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: s.xs),
          Text(
            widget.provider.name,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: s.lg),
          StarRatingInput(
            value: _value,
            onChanged: (v) => setState(() => _value = v),
          ),
          SizedBox(height: s.lg),
          AppButton(
            label: AppStrings.detailRateSubmit,
            fullWidth: true,
            onPressed: _value == 0
                ? null
                : () => Navigator.of(context).pop(_value),
          ),
        ],
      ),
    );
  }
}
