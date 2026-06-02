import 'package:flutter/material.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/widgets/app_button.dart';
import 'package:medifinder/core/widgets/app_dropdown_field.dart';
import 'package:medifinder/core/widgets/app_selectable_chip.dart';
import 'package:medifinder/core/widgets/section_header.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/core/enums/provider_sort.dart';
import 'package:medifinder/features/providers/presentation/filter_options.dart';
import 'package:medifinder/features/providers/presentation/provider_category_x.dart';

/// Screen 2 — full-page filter. Edits a local copy of the [ProviderFilter] and
/// returns it via `Navigator.pop` on "Apply". Doesn't share the list Cubit;
/// the query text is preserved (only facets/sort are edited here).
class ProviderFilterPage extends StatefulWidget {
  const ProviderFilterPage({super.key, required this.initialFilter});

  final ProviderFilter initialFilter;

  @override
  State<ProviderFilterPage> createState() => _ProviderFilterPageState();
}

class _ProviderFilterPageState extends State<ProviderFilterPage> {
  /// Selectable minimum-rating thresholds. Null = any rating.
  static const _ratingThresholds = [3.5, 4.0, 4.5];

  late ProviderKind? _kind;
  String? _country;
  String? _city;
  late Set<ProviderCategory> _categories;
  double? _minRating;
  late ProviderSort _sort;

  @override
  void initState() {
    super.initState();
    final f = widget.initialFilter;
    _kind = f.kind;
    _country = f.country;
    _city = f.city;
    _categories = Set.of(f.categories);
    _minRating = f.minRating;
    _sort = f.sort;
  }

  void _clear() {
    setState(() {
      _kind = null;
      _country = null;
      _city = null;
      _categories = {};
      _minRating = null;
      _sort = ProviderSort.relevance;
    });
  }

  void _apply() {
    // Keep the existing query; replace facets/sort with the local selection.
    // Build directly (not copyWith) so cleared facets can go back to null.
    Navigator.of(context).pop(
      ProviderFilter(
        query: widget.initialFilter.query,
        kind: _kind,
        country: _country,
        city: _city,
        categories: _categories,
        minRating: _minRating,
        sort: _sort,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(AppStrings.filterTitle),
        actions: [TextButton(onPressed: _clear, child: Text(AppStrings.clear))],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(s.lg, s.sm, s.lg, s.lg),
        children: [
          SectionHeader(AppStrings.filterType),
          _KindChips(
            value: _kind,
            onChanged: (kind) => setState(() => _kind = kind),
          ),
          SizedBox(height: s.xl),
          SectionHeader(AppStrings.filterCountry),
          _CountryDropdown(
            value: _country,
            onChanged: (country) => setState(() {
              _country = country;
              _city = null; // city depends on country
            }),
          ),
          SizedBox(height: s.xl),
          SectionHeader(AppStrings.filterCity),
          _CityDropdown(
            country: _country,
            value: _city,
            onChanged: (city) => setState(() => _city = city),
          ),
          SizedBox(height: s.xl),
          SectionHeader(AppStrings.filterCategory),
          _CategoryChips(
            selected: _categories,
            onToggle: (category) => setState(() {
              if (!_categories.add(category)) _categories.remove(category);
            }),
          ),
          SizedBox(height: s.xl),
          SectionHeader(AppStrings.filterMinRating),
          _MinRatingChips(
            thresholds: _ratingThresholds,
            value: _minRating,
            onChanged: (rating) => setState(() => _minRating = rating),
          ),
          SizedBox(height: s.xl),
          SectionHeader(AppStrings.filterSort),
          _SortChips(
            value: _sort,
            onChanged: (sort) => setState(() => _sort = sort),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: context.colors.surface,
          border: Border(top: BorderSide(color: context.colors.outlineVariant)),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(s.lg),
            child: AppButton(
              label: AppStrings.apply,
              fullWidth: true,
              onPressed: _apply,
            ),
          ),
        ),
      ),
    );
  }
}

/// Provider type: All / Doctor / Organization.
class _KindChips extends StatelessWidget {
  const _KindChips({required this.value, required this.onChanged});

  final ProviderKind? value;
  final ValueChanged<ProviderKind?> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return Wrap(
      spacing: s.md,
      runSpacing: s.md,
      children: [
        AppSelectableChip(
          label: AppStrings.listKindAll,
          selected: value == null,
          onTap: () => onChanged(null),
        ),
        AppSelectableChip(
          label: AppStrings.listKindDoctors,
          selected: value == ProviderKind.person,
          onTap: () => onChanged(ProviderKind.person),
        ),
        AppSelectableChip(
          label: AppStrings.listKindOrganizations,
          selected: value == ProviderKind.organization,
          onTap: () => onChanged(ProviderKind.organization),
        ),
      ],
    );
  }
}

class _CountryDropdown extends StatelessWidget {
  const _CountryDropdown({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppDropdownField<String?>(
      value: value,
      hintText: AppStrings.filterAnyCountry,
      onSelected: onChanged,
      entries: [
        DropdownMenuEntry(value: null, label: AppStrings.filterAnyCountry),
        for (final country in FilterOptions.countries)
          DropdownMenuEntry(value: country, label: country),
      ],
    );
  }
}

class _CityDropdown extends StatelessWidget {
  const _CityDropdown({
    required this.country,
    required this.value,
    required this.onChanged,
  });

  final String? country;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final cities = FilterOptions.citiesOf(country);
    return AppDropdownField<String?>(
      // Re-create when country changes so the displayed value resets.
      key: ValueKey(country),
      value: value,
      enabled: cities.isNotEmpty,
      hintText: AppStrings.filterAnyCity,
      onSelected: onChanged,
      entries: [
        DropdownMenuEntry(value: null, label: AppStrings.filterAnyCity),
        for (final city in cities) DropdownMenuEntry(value: city, label: city),
      ],
    );
  }
}

/// Multi-select category chips (OR semantics).
class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selected, required this.onToggle});

  final Set<ProviderCategory> selected;
  final ValueChanged<ProviderCategory> onToggle;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return Wrap(
      spacing: s.md,
      runSpacing: s.md,
      children: [
        for (final category in ProviderCategory.values)
          AppSelectableChip(
            label: category.localizedLabel,
            selected: selected.contains(category),
            onTap: () => onToggle(category),
          ),
      ],
    );
  }
}

/// Minimum-rating chips: Any / 3.5+ / 4.0+ / 4.5+.
class _MinRatingChips extends StatelessWidget {
  const _MinRatingChips({
    required this.thresholds,
    required this.value,
    required this.onChanged,
  });

  final List<double> thresholds;
  final double? value;
  final ValueChanged<double?> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return Wrap(
      spacing: s.md,
      runSpacing: s.md,
      children: [
        AppSelectableChip(
          label: AppStrings.filterAnyRating,
          selected: value == null,
          onTap: () => onChanged(null),
        ),
        for (final threshold in thresholds)
          AppSelectableChip(
            label: AppStrings.filterRatingPlus(threshold.toStringAsFixed(1)),
            selected: value == threshold,
            onTap: () => onChanged(value == threshold ? null : threshold),
          ),
      ],
    );
  }
}

/// Result ordering: Suggested / Rating / Name.
class _SortChips extends StatelessWidget {
  const _SortChips({required this.value, required this.onChanged});

  final ProviderSort value;
  final ValueChanged<ProviderSort> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    String labelFor(ProviderSort sort) => switch (sort) {
      ProviderSort.relevance => AppStrings.sortRelevance,
      ProviderSort.ratingDesc => AppStrings.sortRating,
      ProviderSort.nameAsc => AppStrings.sortName,
    };
    return Wrap(
      spacing: s.md,
      runSpacing: s.md,
      children: [
        for (final sort in ProviderSort.values)
          AppSelectableChip(
            label: labelFor(sort),
            selected: value == sort,
            onTap: () => onChanged(sort),
          ),
      ],
    );
  }
}
