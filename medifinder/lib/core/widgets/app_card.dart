import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';

/// The standard surface used for list items and grouped content.
///
/// Wraps Material's [Material]/[InkWell] rather than extending them
/// (composition over inheritance), applying the app's radius and elevation
/// tokens so every card looks the same. Tapping is optional via [onTap].
///
/// Two looks:
/// - default (raised): shadow from the elevation token,
/// - [AppCard.flat]: no shadow, a hairline outline — for nested/secondary
///   groupings where a drop shadow would be too heavy.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.onTap, this.padding})
    : flat = false;

  const AppCard.flat({super.key, required this.child, this.onTap, this.padding})
    : flat = true;

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.spacing.radiusMd);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: flat
            ? context.colors.surfaceContainerLowest
            : context.colors.surfaceContainerLow,
        borderRadius: radius,
        boxShadow: flat ? null : context.appElevation.card,
        // Hairline border on both variants keeps card edges crisp on the
        // tinted background (minimal-premium look).
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Material(
        type: MaterialType.transparency,
        // Clip to the rounded shape so any ink/ripple from inner tappable
        // rows (e.g. contact rows) stays within the card's corners.
        clipBehavior: Clip.antiAlias,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: padding ?? EdgeInsets.all(context.spacing.md),
            child: child,
          ),
        ),
      ),
    );
  }
}
