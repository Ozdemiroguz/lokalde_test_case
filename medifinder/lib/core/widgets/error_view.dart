import 'package:flutter/material.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/ui_state/error_type.dart';
import 'package:medifinder/core/widgets/app_button.dart';

/// Centered error-state view (icon + title + message + optional Retry),
/// driven by [ErrorType]. Retry is shown only when [onRetry] is provided and
/// the error type supports it.
class AppErrorView extends StatelessWidget {
  const AppErrorView({super.key, required this.type, this.onRetry});

  final ErrorType type;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final showRetry = onRetry != null && type.canRetry;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(type.icon, size: 64, color: context.colors.error),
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
            if (showRetry) ...[
              SizedBox(height: context.spacing.lg),
              AppButton(
                label: AppStrings.retry,
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
