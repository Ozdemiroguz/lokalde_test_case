// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProviderDto _$ProviderDtoFromJson(Map<String, dynamic> json) => _ProviderDto(
  id: json['id'] as String? ?? '',
  name: json['name'] as String? ?? '',
  kind:
      $enumDecodeNullable(
        _$ProviderKindEnumMap,
        json['kind'],
        unknownValue: ProviderKind.person,
      ) ??
      ProviderKind.person,
  country: json['country'] as String? ?? '',
  city: json['city'] as String? ?? '',
  category: $enumDecodeNullable(
    _$ProviderCategoryEnumMap,
    json['category'],
    unknownValue: ProviderCategory.generalPractice,
  ),
  experienceYears: (json['experienceYears'] as num?)?.toInt(),
  organizationId: json['organizationId'] as String?,
  organization: json['organization'] == null
      ? null
      : ProviderRefDto.fromJson(json['organization'] as Map<String, dynamic>),
  services:
      (json['services'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  type: $enumDecodeNullable(
    _$OrganizationTypeEnumMap,
    json['type'],
    unknownValue: OrganizationType.clinic,
  ),
  doctorIds:
      (json['doctorIds'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  doctors:
      (json['doctors'] as List<dynamic>?)
          ?.map((e) => ProviderRefDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ProviderRefDto>[],
  departments:
      (json['departments'] as List<dynamic>?)
          ?.map(
            (e) => $enumDecode(
              _$ProviderCategoryEnumMap,
              e,
              unknownValue: ProviderCategory.generalPractice,
            ),
          )
          .toList() ??
      const <ProviderCategory>[],
  rating: (json['rating'] as num?)?.toDouble(),
  bio: json['bio'] as String?,
  phone: json['phone'] as String?,
  email: json['email'] as String?,
  website: json['website'] as String?,
  address: json['address'] as String?,
  photoUrl: json['photoUrl'] as String?,
  detailSummary: json['detailSummary'] as String?,
  languages:
      (json['languages'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  acceptedInsurances:
      (json['acceptedInsurances'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  workingHours:
      (json['workingHours'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
);

const _$ProviderKindEnumMap = {
  ProviderKind.person: 'doctor',
  ProviderKind.organization: 'organization',
};

const _$ProviderCategoryEnumMap = {
  ProviderCategory.cardiology: 'cardiology',
  ProviderCategory.dermatology: 'dermatology',
  ProviderCategory.dentistry: 'dentistry',
  ProviderCategory.neurology: 'neurology',
  ProviderCategory.orthopedics: 'orthopedics',
  ProviderCategory.pediatrics: 'pediatrics',
  ProviderCategory.ophthalmology: 'ophthalmology',
  ProviderCategory.generalPractice: 'generalPractice',
};

const _$OrganizationTypeEnumMap = {
  OrganizationType.clinic: 'clinic',
  OrganizationType.hospital: 'hospital',
};
