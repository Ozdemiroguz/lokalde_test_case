import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_cubit.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_state.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_card.dart';
import 'package:medifinder/features/providers/presentation/widgets/staggered_entrance.dart';

/// Data list with append-at-bottom load-more indicator / retry row.
class ProvidersResultList extends StatefulWidget {
  const ProvidersResultList({
    super.key,
    required this.state,
    required this.controller,
    required this.onTapProvider,
    required this.onRetryMore,
  });

  final ProvidersListSuccess state;
  final ScrollController controller;
  final void Function(HealthcareProvider provider) onTapProvider;
  final VoidCallback onRetryMore;

  @override
  State<ProvidersResultList> createState() => _ProvidersResultListState();
}

class _ProvidersResultListState extends State<ProvidersResultList> {
  static const _staggerCount = 8;
  final _animated = <int>{};

  @override
  void didUpdateWidget(ProvidersResultList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.filter != oldWidget.state.filter) {
      _animated.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final state = widget.state;
    final showFooter =
        state.hasMore || state.isLoadingMore || state.loadMoreFailed;

    return RefreshIndicator(
      onRefresh: () => context.read<ProvidersListCubit>().retry(),
      child: ListView.separated(
        controller: widget.controller,
        padding: EdgeInsets.fromLTRB(s.lg, s.xs, s.lg, s.lg),
        itemCount: state.items.length + (showFooter ? 1 : 0),
        separatorBuilder: (_, _) => SizedBox(height: s.md),
        itemBuilder: (context, index) {
          if (index >= state.items.length) {
            return _LoadMoreFooter(
              failed: state.loadMoreFailed,
              onRetry: widget.onRetryMore,
            );
          }
          final provider = state.items[index];
          final animate = index < _staggerCount && _animated.add(index);
          return StaggeredEntrance(
            index: index,
            enabled: animate,
            child: ProviderCard(
              provider: provider,
              onTap: () => widget.onTapProvider(provider),
            ),
          );
        },
      ),
    );
  }
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({required this.failed, required this.onRetry});

  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return Padding(
      padding: EdgeInsets.all(s.md),
      child: Center(
        child: failed
            ? TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(AppStrings.listLoadMoreError),
              )
            : const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
      ),
    );
  }
}
