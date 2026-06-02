import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:medifinder/core/enums/organization_type.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/features/providers/data/dto/provider_ref/provider_ref_dto.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/domain/entities/provider_ref.dart';

part 'provider_dto.freezed.dart';
part 'provider_dto.g.dart';

/// Data-layer model for a provider as it arrives from the API (mock JSON).
///
/// One DTO covers both kinds (doctor / organization). `fromJson` is generated
/// by json_serializable; enum fields decode straight from wire strings via the
/// enums' `@JsonValue`s, with `unknownEnumValue` fallbacks so a stray value
/// never throws. Nested relations are [ProviderRefDto]s. [toEntity] branches on
/// `kind` to build the right sealed [HealthcareProvider] variant.
@Freezed(toJson: false)
abstract class ProviderDto with _$ProviderDto {
  const ProviderDto._();

  const factory ProviderDto({
    // Required identity/locator fields; default to '' so a missing key in the
    // payload degrades gracefully instead of throwing.
    @JsonKey(defaultValue: '') required String id,
    @JsonKey(defaultValue: '') required String name,
    @JsonKey(unknownEnumValue: ProviderKind.person)
    @Default(ProviderKind.person)
    ProviderKind kind,
    @JsonKey(defaultValue: '') required String country,
    @JsonKey(defaultValue: '') required String city,
    // Doctor-specific.
    @JsonKey(unknownEnumValue: ProviderCategory.generalPractice)
    ProviderCategory? category,
    int? experienceYears,
    String? organizationId,
    @JsonKey(includeToJson: false) ProviderRefDto? organization,
    @Default(<String>[]) List<String> services,
    // Organization-specific.
    @JsonKey(unknownEnumValue: OrganizationType.clinic) OrganizationType? type,
    @Default(<String>[]) List<String> doctorIds,
    @JsonKey(includeToJson: false)
    @Default(<ProviderRefDto>[])
    List<ProviderRefDto> doctors,
    @JsonKey(unknownEnumValue: ProviderCategory.generalPractice)
    @Default(<ProviderCategory>[])
    List<ProviderCategory> departments,
    // Common.
    double? rating,
    String? bio,
    String? phone,
    String? email,
    String? website,
    String? address,
    String? photoUrl,
    String? detailSummary,
    @Default(<String>[]) List<String> languages,
    @Default(<String>[]) List<String> acceptedInsurances,
    @Default(<String>[]) List<String> workingHours,
  }) = _ProviderDto;

  factory ProviderDto.fromJson(Map<String, dynamic> json) =>
      _$ProviderDtoFromJson(json);

  HealthcareProvider toEntity() {
    return switch (kind) {
      ProviderKind.organization => Organization(
        id: id,
        name: name,
        country: country,
        city: city,
        type: type ?? OrganizationType.clinic,
        rating: rating,
        bio: bio,
        phone: phone,
        email: email,
        website: website,
        address: address,
        photoUrl: photoUrl,
        detailSummary: detailSummary,
        departments: departments,
        doctorIds: doctorIds,
        doctors: _validRefs(doctors),
        languages: languages,
        acceptedInsurances: acceptedInsurances,
        workingHours: workingHours,
      ),
      ProviderKind.person => Doctor(
        id: id,
        name: name,
        country: country,
        city: city,
        category: category ?? ProviderCategory.generalPractice,
        rating: rating,
        bio: bio,
        phone: phone,
        email: email,
        website: website,
        address: address,
        photoUrl: photoUrl,
        detailSummary: detailSummary,
        experienceYears: experienceYears,
        organizationId: organizationId,
        organization: organization?.isValid == true
            ? organization!.toRef()
            : null,
        services: services,
        languages: languages,
        acceptedInsurances: acceptedInsurances,
        workingHours: workingHours,
      ),
    };
  }

  static List<ProviderRef> _validRefs(List<ProviderRefDto> refs) {
    return refs
        .where((r) => r.isValid)
        .map((r) => r.toRef())
        .toList(growable: false);
  }
}
