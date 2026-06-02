import 'package:flutter/material.dart';
import 'package:medifinder/core/widgets/app_button_size.dart';
import 'package:medifinder/core/widgets/app_button_variant.dart';

/// App-wide button with variant, size, full-width and loading support.
///
/// Wraps Material's [FilledButton]/[OutlinedButton] so every action shares one
/// look. By default the button sizes to its content; set [fullWidth] to make
/// it stretch (useful as a primary CTA at the bottom of a form/sheet) while
/// the same widget can sit side-by-side when [fullWidth] is false.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.normal,
    this.fullWidth = false,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool fullWidth;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isSmall = size == AppButtonSize.small;
    final spinnerSize = isSmall ? 16.0 : 20.0;

    final height = isSmall ? 40.0 : 56.0;
    // Fix the height for BOTH variants: FilledButton and OutlinedButton have
    // different default vertical padding / tap-target handling, which makes
    // them render at slightly different heights otherwise. Pinning minimumSize
    // + fixedSize height and shrink-wrapping the tap target keeps them equal.
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, height)),
      fixedSize: WidgetStatePropertyAll(Size.fromHeight(height)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: isSmall ? 16 : 24),
      ),
      textStyle: WidgetStatePropertyAll(
        isSmall
            ? const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)
            : const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    );

    final child = isLoading
        ? SizedBox(
            height: spinnerSize,
            width: spinnerSize,
            child: const CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label);

    final effectiveOnPressed = isLoading ? null : onPressed;
    final showIcon = icon != null && !isLoading;

    final Widget button = switch (variant) {
      AppButtonVariant.primary =>
        showIcon
            ? FilledButton.icon(
                onPressed: effectiveOnPressed,
                style: style,
                icon: Icon(icon),
                label: Text(label),
              )
            : FilledButton(
                onPressed: effectiveOnPressed,
                style: style,
                child: child,
              ),
      AppButtonVariant.secondary =>
        showIcon
            ? OutlinedButton.icon(
                onPressed: effectiveOnPressed,
                style: style,
                icon: Icon(icon),
                label: Text(label),
              )
            : OutlinedButton(
                onPressed: effectiveOnPressed,
                style: style,
                child: child,
              ),
    };

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}
