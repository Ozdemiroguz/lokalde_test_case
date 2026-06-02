import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_cubit.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_state.dart';

/// Search field + filter button for the providers list.
///
/// Stateful so the text field can stay in sync with the cubit's `query`: when
/// the filter is cleared elsewhere (e.g. the empty-state "Clear" action), the
/// field is emptied too instead of keeping stale text.
class ProvidersSearchBar extends StatefulWidget {
  const ProvidersSearchBar({super.key, required this.onOpenFilter});

  final void Function(ProviderFilter current) onOpenFilter;

  @override
  State<ProvidersSearchBar> createState() => _ProvidersSearchBarState();
}

class _ProvidersSearchBarState extends State<ProvidersSearchBar> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.text = context.read<ProvidersListCubit>().state.filter.query;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;

    // Only react to the query being cleared from outside the field (e.g. the
    // empty-state "Clear" action). We don't mirror every query change — the
    // field is the source of truth while typing (debounced), so touching it
    // here would fight the user's caret.
    return BlocListener<ProvidersListCubit, ProvidersListState>(
      listenWhen: (prev, next) =>
          next.filter.query.isEmpty && _controller.text.isNotEmpty,
      listener: (_, _) => _controller.clear(),
      child: Padding(
        padding: EdgeInsets.fromLTRB(s.lg, s.sm, s.lg, s.md),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                onChanged: context.read<ProvidersListCubit>().search,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: AppStrings.listSearchHint,
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            SizedBox(width: s.sm),
            _FilterButtonConnector(onOpenFilter: widget.onOpenFilter),
          ],
        ),
      ),
    );
  }
}

/// Reads the active filter for the badge count and forwards the open action.
class _FilterButtonConnector extends StatelessWidget {
  const _FilterButtonConnector({required this.onOpenFilter});

  final void Function(ProviderFilter current) onOpenFilter;

  @override
  Widget build(BuildContext context) {
    final filter = context.select<ProvidersListCubit, ProviderFilter>(
      (cubit) => cubit.state.filter,
    );
    return _FilterButton(
      activeCount: filter.activeCount,
      onPressed: () => onOpenFilter(filter),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.activeCount, required this.onPressed});

  final int activeCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final active = activeCount > 0;
    final button = Material(
      color: active
          ? context.colors.primary
          : context.colors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(s.radiusMd),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(s.radiusMd),
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(s.radiusMd),
            border: Border.all(
              color: active
                  ? context.colors.primary
                  : context.colors.outlineVariant,
            ),
          ),
          child: Icon(
            Icons.tune_rounded,
            color: active ? context.colors.onPrimary : context.colors.onSurface,
          ),
        ),
      ),
    );
    if (!active) return button;

    return Badge.count(count: activeCount, child: button);
  }
}
