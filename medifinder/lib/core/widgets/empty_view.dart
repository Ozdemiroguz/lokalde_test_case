import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/ui_state/empty_type.dart';
import 'package:medifinder/core/widgets/app_button.dart';
import 'package:medifinder/core/widgets/app_button_variant.dart';

/// Centered empty-state view (icon + title + message) driven by [EmptyType].
///
/// When [actionLabel] and [onAction] are provided, a secondary button is shown
/// underneath — e.g. "Clear filters" on a no-results-for-this-search state.
class AppEmptyView extends StatelessWidget {
  const AppEmptyView({
    super.key,
    this.type = EmptyType.noResults,
    this.actionLabel,
    this.onAction,
  });

  final EmptyType type;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final showAction = actionLabel != null && onAction != null;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(type.icon, size: 64, color: context.colors.onSurfaceVariant),
            SizedBox(height: context.spacing.md),
            Text(
              type.title,
              style: context.text.titleMedium,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: context.spacing.xs),
            Text(
              type.message,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (showAction) ...[
              SizedBox(height: context.spacing.lg),
              AppButton(
                label: actionLabel!,
                variant: AppButtonVariant.secondary,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
