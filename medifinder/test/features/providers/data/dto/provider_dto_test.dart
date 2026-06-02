import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/features/providers/data/dto/provider/provider_dto.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/core/enums/organization_type.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/core/enums/provider_kind.dart';

void main() {
  group('ProviderDto.toEntity', () {
    test('builds a Doctor from a doctor record with its organization ref', () {
      final dto = ProviderDto.fromJson(const {
        'id': 'p01',
        'name': 'Dr. Ada Lovelace',
        'kind': 'doctor',
        'category': 'cardiology',
        'country': 'Türkiye',
        'city': 'İstanbul',
        'rating': 4.8,
        'experienceYears': 12,
        'organizationId': 'p08',
        'services': ['ECG review'],
        'organization': {
          'id': 'p08',
          'name': 'Hamburg Hospital',
          'kind': 'organization',
          'orgType': 'hospital',
          'city': 'Hamburg',
        },
      });

      final entity = dto.toEntity();

      expect(entity, isA<Doctor>());
      final doctor = entity as Doctor;
      expect(doctor.kind, ProviderKind.person);
      expect(doctor.category, ProviderCategory.cardiology);
      expect(doctor.experienceYears, 12);
      expect(doctor.organizationId, 'p08');
      expect(doctor.organization?.id, 'p08');
      expect(doctor.organization?.name, 'Hamburg Hospital');
      // The ref carries structured enums, parsed once at the data boundary.
      expect(doctor.organization?.orgType, OrganizationType.hospital);
      expect(doctor.organization?.city, 'Hamburg');
      expect(doctor.services, ['ECG review']);
    });

    test('builds an Organization with departments and resolved roster', () {
      final dto = ProviderDto.fromJson(const {
        'id': 'p08',
        'name': 'Hamburg Hospital',
        'kind': 'organization',
        'type': 'hospital',
        'country': 'Germany',
        'city': 'Hamburg',
        'departments': ['cardiology', 'neurology'],
        'doctorIds': ['p01', 'p02'],
        'doctors': [
          {'id': 'p01', 'name': 'Dr. Ada Lovelace', 'kind': 'doctor'},
          {'id': 'p02', 'name': 'Dr. Liam Carter', 'kind': 'doctor'},
        ],
      });

      final entity = dto.toEntity();

      expect(entity, isA<Organization>());
      final org = entity as Organization;
      expect(org.kind, ProviderKind.organization);
      expect(org.type, OrganizationType.hospital);
      expect(org.departments, [
        ProviderCategory.cardiology,
        ProviderCategory.neurology,
      ]);
      expect(org.doctorIds, ['p01', 'p02']);
      expect(org.doctors.length, 2);
      expect(org.doctors.first.name, 'Dr. Ada Lovelace');
    });

    test('tolerates missing/blank optional fields (null handling)', () {
      final dto = ProviderDto.fromJson(const {
        'id': 'p15',
        'name': 'Dr. John Nguyen',
        'kind': 'doctor',
        'category': 'ophthalmology',
        'country': 'France',
        'city': 'Lyon',
        // no rating, no experienceYears, no organizationId
      });

      final doctor = dto.toEntity() as Doctor;
      expect(doctor.rating, isNull);
      expect(doctor.experienceYears, isNull);
      expect(doctor.organizationId, isNull);
      expect(doctor.organization, isNull);
    });

    test('falls back to a Doctor when kind is unknown/missing', () {
      final dto = ProviderDto.fromJson(const {
        'id': 'pX',
        'name': 'Someone',
        'country': 'Türkiye',
        'city': 'İstanbul',
      });

      expect(dto.toEntity(), isA<Doctor>());
    });

    test('unknown category wire value falls back to generalPractice', () {
      // The mock data contains specialties not in the enum (e.g. rheumatology);
      // @JsonValue + unknownEnumValue must coerce instead of throwing.
      final dto = ProviderDto.fromJson(const {
        'id': 'p31',
        'name': 'Dr. Unknown Specialty',
        'kind': 'doctor',
        'category': 'rheumatology',
        'country': 'Türkiye',
        'city': 'İstanbul',
      });

      expect(
        (dto.toEntity() as Doctor).category,
        ProviderCategory.generalPractice,
      );
    });

    test('drops a malformed organization ref (missing id/name)', () {
      // Nested relations are parsed defensively: an incomplete ref object
      // becomes null rather than a half-built entry.
      final dto = ProviderDto.fromJson(const {
        'id': 'p99',
        'name': 'Dr. Ref',
        'kind': 'doctor',
        'category': 'cardiology',
        'country': 'Türkiye',
        'city': 'İstanbul',
        'organization': {'name': 'No Id Org'}, // missing id → dropped
      });

      expect((dto.toEntity() as Doctor).organization, isNull);
    });

    test('drops malformed entries from a doctor roster', () {
      final dto = ProviderDto.fromJson(const {
        'id': 'o99',
        'name': 'Mixed Clinic',
        'kind': 'organization',
        'type': 'clinic',
        'country': 'Türkiye',
        'city': 'İstanbul',
        'doctors': [
          {'id': 'd1', 'name': 'Dr. Ok', 'kind': 'doctor'},
          {'name': 'No Id'}, // missing id → dropped
        ],
      });

      final org = dto.toEntity() as Organization;
      expect(org.doctors, hasLength(1));
      expect(org.doctors.single.id, 'd1');
    });
  });
}
