import 'package:flutter/material.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/widgets/app_button.dart';

/// Bottom bar with the primary "Book appointment" action.
class ProviderBookBar extends StatelessWidget {
  const ProviderBookBar({super.key, required this.onBook});

  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(top: BorderSide(color: context.colors.outlineVariant)),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(s.lg),
          child: AppButton(
            label: AppStrings.detailBook,
            icon: Icons.calendar_today_rounded,
            fullWidth: true,
            onPressed: onBook,
          ),
        ),
      ),
    );
  }
}
