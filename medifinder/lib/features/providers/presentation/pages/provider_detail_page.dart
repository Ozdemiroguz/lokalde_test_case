import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medifinder/core/error/failures.dart';
import 'package:medifinder/core/error/failure_x.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/ui_state/empty_type.dart';
import 'package:medifinder/core/widgets/app_card.dart';
import 'package:medifinder/core/widgets/app_snackbar.dart';
import 'package:medifinder/core/widgets/empty_view.dart';
import 'package:medifinder/core/widgets/error_view.dart';
import 'package:medifinder/core/widgets/section_header.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/features/providers/domain/entities/provider_ref.dart';
import 'package:medifinder/features/providers/presentation/cubit/provider_detail_cubit.dart';
import 'package:medifinder/features/providers/presentation/cubit/provider_detail_state.dart';
import 'package:medifinder/features/providers/presentation/provider_category_x.dart';
import 'package:medifinder/features/providers/presentation/widgets/chip_list_card.dart';
import 'package:medifinder/features/providers/presentation/widgets/debug_state_fab.dart';
import 'package:medifinder/features/providers/presentation/widgets/icon_bullet_list_card.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_book_bar.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_contact_card.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_detail_skeleton.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_pick_doctor_sheet.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_profile_header.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_rate_sheet.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_ref_card.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_ref_list.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_stat_strip.dart';

/// Screen 3 — provider detail. Loads by id through its own Cubit and renders
/// loading / success / not-found / failure. Optional fields are hidden when
/// absent rather than shown empty.
class ProviderDetailPage extends StatelessWidget {
  const ProviderDetailPage({
    super.key,
    required this.providerId,
    this.kindHint,
  });

  final String providerId;

  /// Optional provider-kind hint (from the list) so the loading skeleton can
  /// match the type before the real data arrives. Null → neutral skeleton.
  final ProviderKind? kindHint;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProviderDetailCubit, ProviderDetailState>(
      builder: (context, state) {
        final screen = _buildForState(context, state);
        // Keep the debug FAB visible across every state (it lives outside the
        // per-state Scaffolds). Debug-only — never ships in release.
        if (!kDebugMode) return screen;
        return Stack(
          children: [
            screen,
            Positioned(
              right: context.spacing.lg,
              bottom: context.spacing.lg,
              child: _DetailDebugFab(providerId: providerId),
            ),
          ],
        );
      },
    );
  }

  Widget _buildForState(BuildContext context, ProviderDetailState state) {
    // Success & loading use the immersive hero layout (full-bleed, top-to-edge);
    // not-found / failure use a plain scaffold + app bar.
    switch (state) {
      case ProviderDetailSuccess(:final provider):
        return _DetailContent(provider: provider);
      case ProviderDetailLoading():
        // Same Scaffold setup as _DetailContent (transparent app bar +
        // extendBodyBehindAppBar) so the header sits at the exact same vertical
        // position as the loaded screen — no jump on load.
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            elevation: 0,
            leadingWidth: context.spacing.lg + 40 + context.spacing.sm,
            leading: const _CircleBackButton(),
          ),
          body: ProviderDetailSkeleton(kind: kindHint),
        );
      case ProviderDetailNotFound():
      case ProviderDetailFailure():
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 20),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            title: Text(AppStrings.detailTitle),
          ),
          body: switch (state) {
            ProviderDetailFailure(:final failure) => AppErrorView(
              type: failure.toErrorType(),
              onRetry: () =>
                  context.read<ProviderDetailCubit>().load(providerId),
            ),
            _ => const AppEmptyView(type: EmptyType.noData),
          },
        );
    }
  }
}

class _DetailContent extends StatefulWidget {
  const _DetailContent({required this.provider});

  final HealthcareProvider provider;

  @override
  State<_DetailContent> createState() => _DetailContentState();
}

class _DetailContentState extends State<_DetailContent> {
  // Local-only mock actions (no backend): favorite toggle.
  bool _favorite = false;

  HealthcareProvider get provider => widget.provider;

  void _toggleFavorite() {
    setState(() => _favorite = !_favorite);
    context.showSuccess(
      _favorite
          ? AppStrings.detailFavoriteAdded
          : AppStrings.detailFavoriteRemoved,
    );
  }

  Future<void> _openRateSheet() async {
    final rating = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProviderRateSheet(provider: provider),
    );
    if (rating != null && mounted) {
      context.showSuccess(AppStrings.detailRateThanks);
    }
  }

  Future<void> _book() async {
    final current = provider;
    // For an organization with staff, booking first asks which doctor; for a
    // doctor (or an organization with no roster) it confirms directly.
    if (current is Organization && current.doctors.isNotEmpty) {
      final picked = await showModalBottomSheet<ProviderRef>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => ProviderPickDoctorSheet(doctors: current.doctors),
      );
      if (picked != null && mounted) {
        context.showSuccess(AppStrings.detailBookWithConfirmed(picked.name));
      }
      return;
    }
    context.showSuccess(AppStrings.detailBookConfirmed);
  }

  /// Sections that differ by provider kind. A [Doctor] shows experience,
  /// services and the organization they work at; an [Organization] shows its
  /// departments and doctor roster. Empty/absent relations render nothing.
  List<Widget> _typeSpecificSections(
    BuildContext context,
    HealthcareProvider provider,
  ) {
    final s = context.spacing;
    return switch (provider) {
      // People: the doctor's own context first (where they work, what they do).
      // Experience now lives in the stat strip, so it's no longer a section.
      Doctor(:final services, :final organization) => [
        if (organization != null) ...[
          SizedBox(height: s.xl),
          SectionHeader(AppStrings.detailWorksAt),
          ProviderRefCard.organization(refItem: organization),
        ],
        if (services.isNotEmpty) ...[
          SizedBox(height: s.xl),
          SectionHeader(AppStrings.detailServices),
          ChipListCard(items: services),
        ],
      ],
      // Places: lead with the staff roster (the place's most useful info),
      // then the departments it covers.
      Organization(:final departments, :final doctors) => [
        if (doctors.isNotEmpty) ...[
          SizedBox(height: s.xl),
          SectionHeader(AppStrings.detailDoctors),
          ProviderRefList(refs: doctors),
        ],
        if (departments.isNotEmpty) ...[
          SizedBox(height: s.xl),
          SectionHeader(AppStrings.detailDepartments),
          ChipListCard(
            items: departments.map((d) => d.localizedLabel).toList(),
          ),
        ],
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return Scaffold(
      // The banner extends under the transparent app bar / back button.
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        leadingWidth: s.lg + 40 + s.sm,
        leading: const _CircleBackButton(),
        actions: [
          _CircleIconButton(
            icon: _favorite ? Icons.favorite : Icons.favorite_border,
            onTap: _toggleFavorite,
          ),
          SizedBox(width: s.lg),
        ],
      ),
      bottomNavigationBar: ProviderBookBar(onBook: _book),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ProviderProfileHeader(provider: provider),
          Padding(
            padding: EdgeInsets.fromLTRB(s.lg, s.xl, s.lg, s.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Type-specific summary stats (People vs Places).
                ProviderStatStrip(provider: provider),
                SizedBox(height: s.xl),
                _RateRow(rating: provider.rating, onRate: _openRateSheet),
                SizedBox(height: s.xl),
                if (provider.hasContact) ...[
                  SectionHeader(AppStrings.detailContact),
                  ProviderContactCard(provider: provider),
                  SizedBox(height: s.xl),
                ],
                SectionHeader(AppStrings.detailAbout),
                AppCard(
                  child: Text(
                    provider.detailSummary ??
                        provider.bio ??
                        AppStrings.detailNoBio,
                    style: context.text.bodyMedium?.copyWith(
                      color:
                          provider.detailSummary == null && provider.bio == null
                          ? context.colors.onSurfaceVariant
                          : null,
                    ),
                  ),
                ),
                // Type-specific sections (People vs Places).
                ..._typeSpecificSections(context, provider),
                if (provider.languages.isNotEmpty) ...[
                  SizedBox(height: s.xl),
                  SectionHeader(AppStrings.detailLanguages),
                  ChipListCard(items: provider.languages),
                ],
                if (provider.acceptedInsurances.isNotEmpty) ...[
                  SizedBox(height: s.xl),
                  SectionHeader(AppStrings.detailInsurance),
                  ChipListCard(items: provider.acceptedInsurances),
                ],
                if (provider.workingHours.isNotEmpty) ...[
                  SizedBox(height: s.xl),
                  SectionHeader(AppStrings.detailWorkingHours),
                  IconBulletListCard(items: provider.workingHours),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A card row showing the current rating with a "Rate" action.
class _RateRow extends StatelessWidget {
  const _RateRow({required this.rating, required this.onRate});

  final double? rating;
  final VoidCallback onRate;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return AppCard.flat(
      onTap: onRate,
      child: Row(
        children: [
          Icon(Icons.star_rounded, color: context.appColors.rating),
          SizedBox(width: s.sm),
          Expanded(
            child: Text(
              rating != null
                  ? rating!.toStringAsFixed(1)
                  : AppStrings.detailRate,
              style: context.text.titleMedium,
            ),
          ),
          Text(
            AppStrings.detailRate,
            style: context.text.labelLarge?.copyWith(
              color: context.colors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: context.colors.primary),
        ],
      ),
    );
  }
}

/// A circular translucent back button that floats over the banner.
class _CircleBackButton extends StatelessWidget {
  const _CircleBackButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Left-align with the body content padding (lg).
      padding: EdgeInsets.only(left: context.spacing.lg),
      child: _CircleIconButton(
        icon: Icons.arrow_back_ios_new,
        iconSize: 18,
        onTap: () => Navigator.of(context).maybePop(),
      ),
    );
  }
}

/// A circular translucent icon button that floats over the colored banner.
class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onTap,
    this.iconSize = 20,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.35),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: Colors.white, size: iconSize),
        ),
      ),
    );
  }
}

/// Debug-only FAB to preview the detail screen's UI states without hitting the
/// network. Emits states directly via the cubit's `debugEmit`.
class _DetailDebugFab extends StatelessWidget {
  const _DetailDebugFab({required this.providerId});

  final String providerId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProviderDetailCubit>();
    // "Success" re-emits the currently loaded provider, if any.
    final current = cubit.state;
    final loaded = current is ProviderDetailSuccess ? current.provider : null;

    void emitFailure(Failure failure) =>
        cubit.debugEmit(ProviderDetailFailure(failure));

    return DebugStateFab(
      options: [
        DebugStateOption(
          label: 'Loading',
          onSelected: () => cubit.debugEmit(const ProviderDetailLoading()),
        ),
        DebugStateOption(
          label: 'Not found',
          onSelected: () => cubit.debugEmit(const ProviderDetailNotFound()),
        ),
        DebugStateOption(
          label: 'Error · network',
          onSelected: () => emitFailure(const NetworkFailure()),
        ),
        DebugStateOption(
          label: 'Error · server',
          onSelected: () => emitFailure(const ServerFailure()),
        ),
        DebugStateOption(
          label: 'Error · timeout',
          onSelected: () => emitFailure(const TimeoutFailure()),
        ),
        DebugStateOption(
          label: 'Success (loaded data)',
          enabled: loaded != null,
          onSelected: () {
            if (loaded != null) {
              cubit.debugEmit(ProviderDetailSuccess(loaded));
            }
          },
        ),
        DebugStateOption(
          label: 'Reload (real data)',
          onSelected: () => cubit.load(providerId),
        ),
      ],
    );
  }
}
