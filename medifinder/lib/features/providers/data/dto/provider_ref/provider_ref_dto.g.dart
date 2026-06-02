// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_ref_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProviderRefDto _$ProviderRefDtoFromJson(Map<String, dynamic> json) =>
    _ProviderRefDto(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      kind:
          $enumDecodeNullable(
            _$ProviderKindEnumMap,
            json['kind'],
            unknownValue: ProviderKind.person,
          ) ??
          ProviderKind.person,
      specialty: $enumDecodeNullable(
        _$ProviderCategoryEnumMap,
        json['specialty'],
      ),
      orgType: $enumDecodeNullable(_$OrganizationTypeEnumMap, json['orgType']),
      city: json['city'] as String?,
      photoUrl: json['photoUrl'] as String?,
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
