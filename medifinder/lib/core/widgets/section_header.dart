import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';

/// A small uppercase-ish section title used to group content on the detail
/// and settings screens (e.g. "Contact", "About").
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.spacing.md),
      child: Text(
        title,
        style: context.text.titleMedium?.copyWith(
          color: context.colors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
