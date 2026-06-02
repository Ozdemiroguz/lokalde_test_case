import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/widgets/app_card.dart';

class IconBulletListCard extends StatelessWidget {
  const IconBulletListCard({
    super.key,
    required this.items,
    this.icon = Icons.schedule_rounded,
  });

  final List<String> items;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, item) in items.indexed) ...[
            if (index > 0) SizedBox(height: s.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 18, color: context.colors.primary),
                SizedBox(width: s.sm),
                Expanded(child: Text(item, style: context.text.bodyMedium)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
