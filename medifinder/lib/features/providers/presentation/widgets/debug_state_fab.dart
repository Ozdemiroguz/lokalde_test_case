import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';

/// One selectable UI-state option in the [DebugStateFab].
class DebugStateOption {
  const DebugStateOption({
    required this.label,
    required this.onSelected,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onSelected;

  /// When false the option is shown greyed-out and isn't tappable (e.g.
  /// "Success" with no data currently loaded).
  final bool enabled;
}

/// A debug-only floating button that previews a screen's UI states.
///
/// Tap to expand a vertical menu of [options]; tapping one triggers it (the
/// hosting screen emits that UI state directly — no data/network involved) and
/// closes the menu. Tap the button again to collapse. Intended to be wrapped in
/// `if (kDebugMode)` by the caller so it never ships in release builds.
class DebugStateFab extends StatefulWidget {
  const DebugStateFab({super.key, required this.options});

  final List<DebugStateOption> options;

  @override
  State<DebugStateFab> createState() => _DebugStateFabState();
}

class _DebugStateFabState extends State<DebugStateFab> {
  bool _open = false;

  void _toggle() => setState(() => _open = !_open);

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_open)
          Padding(
            padding: EdgeInsets.only(bottom: s.sm),
            child: _OptionsCard(
              options: widget.options,
              onPicked: () => setState(() => _open = false),
            ),
          ),
        FloatingActionButton.small(
          heroTag: 'debug_state_fab',
          backgroundColor: context.colors.inverseSurface,
          foregroundColor: context.colors.onInverseSurface,
          onPressed: _toggle,
          child: Icon(_open ? Icons.close : Icons.bug_report_outlined),
        ),
      ],
    );
  }
}

class _OptionsCard extends StatelessWidget {
  const _OptionsCard({required this.options, required this.onPicked});

  final List<DebugStateOption> options;
  final VoidCallback onPicked;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final radius = BorderRadius.circular(s.radiusMd);
    return Container(
      constraints: const BoxConstraints(maxWidth: 240),
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: context.colors.outlineVariant),
        boxShadow: context.appElevation.card,
      ),
      // A Material provides the surface color, clips children to the rounded
      // shape, and (crucially) is the required ancestor for the inner InkWells.
      child: Material(
        color: context.colors.surfaceContainerHighest,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(s.md, s.sm, s.md, s.xs),
              child: Text(
                'Debug · UI state',
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final option in options)
              InkWell(
                onTap: option.enabled
                    ? () {
                        option.onSelected();
                        onPicked();
                      }
                    : null,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: s.md,
                    vertical: s.sm,
                  ),
                  child: Text(
                    option.label,
                    style: context.text.bodyMedium?.copyWith(
                      color: option.enabled
                          ? context.colors.onSurface
                          : context.colors.onSurfaceVariant.withValues(
                              alpha: 0.5,
                            ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
