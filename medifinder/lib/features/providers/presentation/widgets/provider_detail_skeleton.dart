import 'package:flutter/material.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/widgets/app_card.dart';
import 'package:medifinder/core/widgets/section_header.dart';
import 'package:medifinder/core/widgets/skeleton.dart';
import 'package:medifinder/core/widgets/skeleton_text_line.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_profile_header.dart';

/// Loading placeholder for the detail screen. The header is the *same*
/// [ProviderProfileHeader] in its loading variant (so it is byte-for-byte the
/// same size as the loaded header), followed by the Contact/About sections
/// with matching padding, cards and dividers.
///
/// [kind] (when known from the list) shapes the header placeholder to match the
/// provider type — a round avatar for a doctor, an angular block for an org.
class ProviderDetailSkeleton extends StatelessWidget {
  const ProviderDetailSkeleton({super.key, this.kind});

  final ProviderKind? kind;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Loading variant of the real header — identical structure & height.
        ProviderProfileHeader(loadingKind: kind),

        // Body — same padding & structure as the loaded page.
        Padding(
          padding: EdgeInsets.fromLTRB(s.lg, s.xl, s.lg, s.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(AppStrings.detailContact),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < 3; i++)
                      _ContactRowSkeleton(isLast: i == 2),
                  ],
                ),
              ),
              SizedBox(height: s.xl),
              SectionHeader(AppStrings.detailAbout),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonTextLine(
                      style: context.text.bodyMedium,
                      width: double.infinity,
                      barHeight: 12,
                    ),
                    SizedBox(height: s.sm),
                    SkeletonTextLine(
                      style: context.text.bodyMedium,
                      width: 220,
                      barHeight: 12,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Mirrors a single _ContactRow (icon + label/value + divider) one-to-one.
class _ContactRowSkeleton extends StatelessWidget {
  const _ContactRowSkeleton({required this.isLast});

  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: s.md, vertical: s.md),
          child: Row(
            children: [
              const Skeleton.circle(size: 20),
              SizedBox(width: s.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonTextLine(
                      style: context.text.labelMedium,
                      width: 60,
                      barHeight: 10,
                    ),
                    const SizedBox(height: 2),
                    SkeletonTextLine(
                      style: context.text.bodyLarge,
                      width: 160,
                      barHeight: 13,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Padding(
            padding: EdgeInsets.only(left: s.md + 20 + s.md),
            child: Divider(height: 1, color: context.colors.outlineVariant),
          ),
      ],
    );
  }
}
