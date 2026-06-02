import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/widgets/app_card.dart';
import 'package:medifinder/core/widgets/app_chip.dart';

class ChipListCard extends StatelessWidget {
  const ChipListCard({super.key, required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return AppCard(
      child: Wrap(
        spacing: s.sm,
        runSpacing: s.sm,
        children: [for (final item in items) AppChip(label: item)],
      ),
    );
  }
}
