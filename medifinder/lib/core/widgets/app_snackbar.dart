import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';

/// Visual tone of an app snackbar.
enum AppSnackType { info, success, error }

extension _AppSnackTypeX on AppSnackType {
  IconData get icon => switch (this) {
    AppSnackType.info => Icons.info_outline_rounded,
    AppSnackType.success => Icons.check_circle_rounded,
    AppSnackType.error => Icons.error_rounded,
  };

  Color accent(BuildContext context) => switch (this) {
    AppSnackType.info => context.colors.primary,
    AppSnackType.success => context.appColors.success,
    AppSnackType.error => context.colors.error,
  };
}

/// One place to show app-styled snackbars, called from anywhere via a
/// [BuildContext] extension:
///
/// ```dart
/// context.showSnack('Saved');
/// context.showError('Something went wrong');
/// context.showSuccess('Done');
/// ```
///
/// Styled like the rest of the app (an [AppCard]-style surface: soft shadow,
/// hairline border, rounded corners, a tinted icon chip) rather than the
/// default Material look, so it feels native to the design system in both
/// light and dark themes.
extension AppSnackbar on BuildContext {
  void showSnack(String message, {AppSnackType type = AppSnackType.info}) {
    final messenger = ScaffoldMessenger.of(this)..hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        // Fully custom content; strip the default chrome.
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        margin: EdgeInsets.all(spacing.md),
        duration: const Duration(seconds: 3),
        content: _AppSnackContent(message: message, type: type),
      ),
    );
  }

  void showInfo(String message) => showSnack(message);

  void showSuccess(String message) =>
      showSnack(message, type: AppSnackType.success);

  void showError(String message) =>
      showSnack(message, type: AppSnackType.error);
}

/// The card-styled body of the snackbar — matches [AppCard]'s surface, border
/// and shadow, with a small tinted icon chip leading the message. Fades and
/// slides in on appear so it doesn't snap into view.
class _AppSnackContent extends StatefulWidget {
  const _AppSnackContent({required this.message, required this.type});

  final String message;
  final AppSnackType type;

  @override
  State<_AppSnackContent> createState() => _AppSnackContentState();
}

class _AppSnackContentState extends State<_AppSnackContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  )..forward();

  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );
  late final Animation<Offset> _slide = Tween(
    begin: const Offset(0, 0.25),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final type = widget.type;
    final accent = type.accent(context);

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Container(
          padding: EdgeInsets.all(s.sm),
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(s.radiusMd),
            border: Border.all(color: context.colors.outlineVariant),
            boxShadow: context.appElevation.card,
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(s.radiusSm),
                ),
                child: Icon(type.icon, color: accent, size: 20),
              ),
              SizedBox(width: s.sm),
              Expanded(
                child: Text(
                  widget.message,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(width: s.xs),
            ],
          ),
        ),
      ),
    );
  }
}
