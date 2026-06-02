import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/core/enums/organization_type.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/domain/entities/provider_ref.dart';
import 'package:medifinder/features/providers/presentation/models/doctor_card_model.dart';
import 'package:medifinder/features/providers/presentation/models/organization_card_model.dart';

void main() {
  group('DoctorCardModel', () {
    test('fromDoctor maps full data incl. location + organization name', () {
      final model = DoctorCardModel.fromDoctor(
        Doctor(
          id: 'd1',
          name: 'Dr. Ada',
          country: 'Türkiye',
          city: 'İstanbul',
          category: ProviderCategory.cardiology,
          rating: 4.8,
          organization: const ProviderRef(
            id: 'o1',
            name: 'Hamburg Hospital',
            kind: ProviderKind.organization,
          ),
        ),
      );
      expect(model.category, ProviderCategory.cardiology);
      expect(model.rating, 4.8);
      expect(model.location, 'İstanbul, Türkiye');
      expect(model.organizationName, 'Hamburg Hospital');
    });

    test('fromRef has no location/organization (relation card)', () {
      const ref = ProviderRef(
        id: 'd1',
        name: 'Dr. Ada',
        kind: ProviderKind.person,
        specialty: ProviderCategory.dermatology,
      );
      final model = DoctorCardModel.fromRef(ref);
      expect(model.category, ProviderCategory.dermatology);
      expect(model.location, isNull);
      expect(model.organizationName, isNull);
    });

    test('fromRef falls back to generalPractice when specialty is null', () {
      const ref = ProviderRef(id: 'd', name: 'X', kind: ProviderKind.person);
      expect(
        DoctorCardModel.fromRef(ref).category,
        ProviderCategory.generalPractice,
      );
    });

    test('fromDoctor hides missing location and organization rows', () {
      final model = DoctorCardModel.fromDoctor(
        const Doctor(
          id: 'd1',
          name: 'Independent Doctor',
          country: '',
          city: '',
          category: ProviderCategory.generalPractice,
        ),
      );

      expect(model.location, isNull);
      expect(model.organizationName, isNull);
    });
  });

  group('OrganizationCardModel', () {
    test('fromOrganization carries doctorCount + departments', () {
      final model = OrganizationCardModel.fromOrganization(
        Organization(
          id: 'o1',
          name: 'Madrid Clinic',
          country: 'Spain',
          city: 'Madrid',
          type: OrganizationType.clinic,
          departments: const [ProviderCategory.cardiology],
          doctorIds: const ['d1', 'd2', 'd3'],
        ),
      );
      expect(model.type, OrganizationType.clinic);
      expect(model.location, 'Madrid, Spain');
      expect(model.departments, [ProviderCategory.cardiology]);
      expect(model.doctorCount, 3);
    });

    test('fromRef has null doctorCount + empty departments (no footer)', () {
      const ref = ProviderRef(
        id: 'o1',
        name: 'NY Hospital',
        kind: ProviderKind.organization,
        orgType: OrganizationType.hospital,
        city: 'New York',
      );
      final model = OrganizationCardModel.fromRef(ref);
      expect(model.type, OrganizationType.hospital);
      expect(model.location, 'New York');
      expect(model.departments, isEmpty);
      expect(model.doctorCount, isNull);
    });

    test('fromRef falls back to clinic and hides missing location', () {
      const ref = ProviderRef(
        id: 'o2',
        name: 'Unknown Facility',
        kind: ProviderKind.organization,
      );

      final model = OrganizationCardModel.fromRef(ref);

      expect(model.type, OrganizationType.clinic);
      expect(model.location, isNull);
      expect(model.rating, isNull);
      expect(model.photoUrl, isNull);
    });
  });
}
