import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_card_skeleton.dart';

/// A list of [ProviderCardSkeleton]s for the full-screen first-load state.
/// Uses the exact list padding/spacing of the real list to avoid any shift.
class ProviderListSkeleton extends StatelessWidget {
  const ProviderListSkeleton({super.key, this.itemCount = 8});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(s.lg, s.xs, s.lg, s.lg),
      itemCount: itemCount,
      separatorBuilder: (_, _) => SizedBox(height: s.md),
      itemBuilder: (_, _) => const ProviderCardSkeleton(),
    );
  }
}
