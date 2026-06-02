import 'package:flutter/material.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/features/providers/domain/entities/provider_ref.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_ref_card.dart';

/// Modal sheet to pick which staff doctor to book with at an organization.
class ProviderPickDoctorSheet extends StatelessWidget {
  const ProviderPickDoctorSheet({super.key, required this.doctors});

  final List<ProviderRef> doctors;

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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.detailPickDoctorTitle,
            style: context.text.titleMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: s.lg),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (var i = 0; i < doctors.length; i++) ...[
                    if (i > 0) SizedBox(height: s.sm),
                    ProviderRefCard.pickerDoctor(
                      refItem: doctors[i],
                      onTap: () => Navigator.of(context).pop(doctors[i]),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
