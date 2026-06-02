import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medifinder/app/routes.dart';
import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';
import 'package:medifinder/features/providers/domain/repositories/providers_repository.dart';
import 'package:medifinder/features/providers/domain/usecases/get_provider_by_id.dart';
import 'package:medifinder/features/providers/presentation/cubit/provider_detail_cubit.dart';
import 'package:medifinder/features/providers/presentation/pages/provider_detail_page.dart';
import 'package:medifinder/features/providers/presentation/provider_detail_args.dart';
import 'package:medifinder/features/providers/presentation/pages/provider_filter_page.dart';

/// Builds the full-screen pushed routes ([Routes]). The bottom-nav
/// destinations live in the shell and aren't generated here.
///
/// Each route resolves its own dependencies from the repository provided above
/// it, so pages stay free of construction details. Unknown routes fall through
/// to a simple not-found scaffold.
Route<dynamic>? onGenerateRoute(RouteSettings settings) {
  switch (settings.name) {
    case Routes.filter:
      final current =
          settings.arguments as ProviderFilter? ?? const ProviderFilter.empty();
      return MaterialPageRoute<ProviderFilter>(
        settings: settings,
        builder: (_) => ProviderFilterPage(initialFilter: current),
      );

    case Routes.detail:
      // Accept either a bare id (deep-link) or ProviderDetailArgs (with a kind
      // hint for the loading skeleton).
      final args = settings.arguments;
      final detailArgs = switch (args) {
        ProviderDetailArgs() => args,
        String id when id.trim().isNotEmpty => ProviderDetailArgs(id: id),
        _ => null,
      };
      if (detailArgs == null) return null;
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (context) => BlocProvider(
          create: (context) => ProviderDetailCubit(
            GetProviderById(context.read<ProvidersRepository>()),
          )..load(detailArgs.id),
          child: ProviderDetailPage(
            providerId: detailArgs.id,
            kindHint: detailArgs.kind,
          ),
        ),
      );

    default:
      return null;
  }
}
