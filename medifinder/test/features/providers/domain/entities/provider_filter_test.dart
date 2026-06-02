import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/core/enums/organization_type.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';
import 'package:medifinder/core/enums/provider_kind.dart';

void main() {
  Doctor doctor({
    ProviderCategory category = ProviderCategory.cardiology,
    double? rating,
    String name = 'Dr. Test',
  }) => Doctor(
    id: 'd',
    name: name,
    country: 'Türkiye',
    city: 'İstanbul',
    category: category,
    rating: rating,
  );

  Organization org({
    List<ProviderCategory> departments = const [ProviderCategory.neurology],
    double? rating,
    String name = 'Test Clinic',
  }) => Organization(
    id: 'o',
    name: name,
    country: 'Türkiye',
    city: 'İstanbul',
    type: OrganizationType.clinic,
    departments: departments,
    rating: rating,
  );

  group('ProviderFilter.matches', () {
    test('empty filter matches everything', () {
      const filter = ProviderFilter.empty();
      expect(filter.matches(doctor()), isTrue);
      expect(filter.matches(org()), isTrue);
    });

    test('kind filter narrows to doctors or organizations', () {
      const doctorsOnly = ProviderFilter(kind: ProviderKind.person);
      expect(doctorsOnly.matches(doctor()), isTrue);
      expect(doctorsOnly.matches(org()), isFalse);

      const orgsOnly = ProviderFilter(kind: ProviderKind.organization);
      expect(orgsOnly.matches(doctor()), isFalse);
      expect(orgsOnly.matches(org()), isTrue);
    });

    test('multi-category uses OR over a doctor specialty', () {
      const filter = ProviderFilter(
        categories: {ProviderCategory.cardiology, ProviderCategory.dermatology},
      );
      expect(
        filter.matches(doctor(category: ProviderCategory.cardiology)),
        isTrue,
      );
      expect(
        filter.matches(doctor(category: ProviderCategory.dentistry)),
        isFalse,
      );
    });

    test('category matches an organization by any of its departments', () {
      const filter = ProviderFilter(categories: {ProviderCategory.dermatology});
      // Org has dermatology among departments → matches.
      expect(
        filter.matches(
          org(
            departments: const [
              ProviderCategory.dermatology,
              ProviderCategory.neurology,
            ],
          ),
        ),
        isTrue,
      );
      // Org without dermatology → excluded.
      expect(
        filter.matches(org(departments: const [ProviderCategory.neurology])),
        isFalse,
      );
    });

    test('minRating excludes lower-rated and unrated providers', () {
      const filter = ProviderFilter(minRating: 4.5);
      expect(filter.matches(doctor(rating: 4.8)), isTrue);
      expect(filter.matches(doctor(rating: 4.0)), isFalse);
      expect(filter.matches(doctor(rating: null)), isFalse);
    });

    test('query matches against the name (case-insensitive)', () {
      const filter = ProviderFilter(query: 'clinic');
      expect(filter.matches(org(name: 'Madrid Clinic')), isTrue);
      expect(filter.matches(doctor(name: 'Dr. Ada')), isFalse);
    });
  });

  group('ProviderFilter helpers', () {
    test('activeCount counts facets but not sort', () {
      const filter = ProviderFilter(
        country: 'Türkiye',
        categories: {ProviderCategory.cardiology, ProviderCategory.neurology},
        kind: ProviderKind.person,
        minRating: 4.0,
      );
      // country(1) + categories(2) + kind(1) + minRating(1) = 5
      expect(filter.activeCount, 5);
    });

    test('toggleCategory adds then removes', () {
      const base = ProviderFilter.empty();
      final added = base.toggleCategory(ProviderCategory.cardiology);
      expect(added.categories, {ProviderCategory.cardiology});
      final removed = added.toggleCategory(ProviderCategory.cardiology);
      expect(removed.categories, isEmpty);
    });

    test('withKind preserves query and sort', () {
      const base = ProviderFilter(query: 'ada');
      final next = base.withKind(ProviderKind.organization);
      expect(next.kind, ProviderKind.organization);
      expect(next.query, 'ada');
    });

    test('copyWith can clear nullable facets explicitly', () {
      const base = ProviderFilter(
        country: 'Türkiye',
        city: 'İstanbul',
        kind: ProviderKind.person,
        minRating: 4.0,
      );

      final cleared = base.copyWith(
        country: null,
        city: null,
        kind: null,
        minRating: null,
      );

      expect(cleared.country, isNull);
      expect(cleared.city, isNull);
      expect(cleared.kind, isNull);
      expect(cleared.minRating, isNull);
    });

    test('clearFacets keeps query, drops facets', () {
      const base = ProviderFilter(
        query: 'ada',
        country: 'Türkiye',
        categories: {ProviderCategory.cardiology},
        minRating: 4.0,
      );
      final cleared = base.clearFacets();
      expect(cleared.query, 'ada');
      expect(cleared.hasActiveFacets, isFalse);
    });

    test('hasAnyCriteria distinguishes a narrowed search from no data', () {
      // Drives the empty state: criteria → "no matches" (+Clear),
      // none → "no data".
      expect(const ProviderFilter.empty().hasAnyCriteria, isFalse);
      expect(const ProviderFilter(query: 'ada').hasAnyCriteria, isTrue);
      expect(const ProviderFilter(query: '   ').hasAnyCriteria, isFalse);
      expect(const ProviderFilter(country: 'Türkiye').hasAnyCriteria, isTrue);
      expect(
        const ProviderFilter(
          categories: {ProviderCategory.cardiology},
        ).hasAnyCriteria,
        isTrue,
      );
    });
  });
}
