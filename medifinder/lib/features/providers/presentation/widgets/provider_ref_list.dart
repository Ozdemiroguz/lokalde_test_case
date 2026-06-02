import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/features/providers/domain/entities/provider_ref.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_ref_card.dart';

/// A vertical list of [ProviderRefCard]s — used for an organization's doctor
/// roster. Each row navigates to that provider's detail.
class ProviderRefList extends StatelessWidget {
  const ProviderRefList({super.key, required this.refs});

  final List<ProviderRef> refs;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return Column(
      children: [
        for (var i = 0; i < refs.length; i++) ...[
          if (i > 0) SizedBox(height: s.sm),
          ProviderRefCard.rosterDoctor(refItem: refs[i]),
        ],
      ],
    );
  }
}
