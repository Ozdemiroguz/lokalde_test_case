import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/features/providers/domain/repositories/providers_repository.dart';
import 'package:medifinder/features/providers/domain/usecases/get_providers.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_cubit.dart';
import 'package:medifinder/features/providers/presentation/pages/providers_list_page.dart';
import 'package:medifinder/features/settings/presentation/pages/settings_page.dart';

/// Root scaffold with the two bottom-nav destinations (Home, Settings).
///
/// Tabs are kept alive across switches via [IndexedStack]. The list Cubit is
/// scoped here (to the Home tab subtree) and started on creation. Filter and
/// detail are pushed full-screen on top of this shell (see `router.dart`).
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          BlocProvider(
            create: (context) => ProvidersListCubit(
              GetProviders(context.read<ProvidersRepository>()),
            )..load(),
            child: const ProvidersListPage(),
          ),
          const SettingsPage(),
        ],
      ),
      bottomNavigationBar: _SplitBottomNav(
        selectedIndex: _index,
        onSelected: (index) => setState(() => _index = index),
      ),
    );
  }
}

class _SplitBottomNav extends StatelessWidget {
  const _SplitBottomNav({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: _SegmentedNavSurface(
        selectedIndex: selectedIndex,
        onSelected: onSelected,
      ),
    );
  }
}

class _SegmentedNavSurface extends StatelessWidget {
  const _SegmentedNavSurface({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerLowest,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / 2;
          return SizedBox(
            height: 82,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  top: 0,
                  left: selectedIndex == 0 ? 0 : segmentWidth,
                  width: segmentWidth,
                  height: 3,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: colors.primary),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _SegmentedNavItem(
                        label: AppStrings.navHome,
                        icon: Icons.search_outlined,
                        selectedIcon: Icons.search_rounded,
                        selected: selectedIndex == 0,
                        onTap: () => onSelected(0),
                      ),
                    ),
                    VerticalDivider(
                      width: 1,
                      thickness: 1,
                      indent: 14,
                      endIndent: 14,
                      color: colors.outlineVariant,
                    ),
                    Expanded(
                      child: _SegmentedNavItem(
                        label: AppStrings.navSettings,
                        icon: Icons.settings_outlined,
                        selectedIcon: Icons.settings_rounded,
                        selected: selectedIndex == 1,
                        onTap: () => onSelected(1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SegmentedNavItem extends StatelessWidget {
  const _SegmentedNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final targetColor = selected ? colors.primary : colors.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: TweenAnimationBuilder<Color?>(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          tween: ColorTween(end: targetColor),
          builder: (context, color, _) {
            final foreground = color ?? targetColor;
            return Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
              child: AnimatedScale(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                scale: selected ? 1.03 : 1,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              scale: animation,
                              child: child,
                            ),
                          );
                        },
                        child: Icon(
                          selected ? selectedIcon : icon,
                          key: ValueKey(
                            selected ? selectedIcon.codePoint : icon.codePoint,
                          ),
                          color: foreground,
                          size: 23,
                        ),
                      ),
                      const SizedBox(height: 5),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: foreground,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ) ??
                            TextStyle(
                              color: foreground,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
