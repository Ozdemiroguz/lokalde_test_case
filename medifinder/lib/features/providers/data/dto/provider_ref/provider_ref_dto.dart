import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:medifinder/core/enums/organization_type.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/features/providers/domain/entities/provider_ref.dart';

part 'provider_ref_dto.freezed.dart';
part 'provider_ref_dto.g.dart';

/// Data-layer model for a related-provider reference (a doctor's organization,
/// or one member of an organization's roster).
///
/// Enum fields decode straight from wire strings via `@JsonValue`; unknown
/// values fall back so a stray category/type never throws. [toRef] maps to the
/// domain [ProviderRef]; [isValid] guards refs with no usable id/name.
@Freezed(toJson: false)
abstract class ProviderRefDto with _$ProviderRefDto {
  const ProviderRefDto._();

  const factory ProviderRefDto({
    @JsonKey(defaultValue: '') required String id,
    @JsonKey(defaultValue: '') required String name,
    @JsonKey(unknownEnumValue: ProviderKind.person)
    @Default(ProviderKind.person)
    ProviderKind kind,
    ProviderCategory? specialty,
    OrganizationType? orgType,
    String? city,
    String? photoUrl,
  }) = _ProviderRefDto;

  factory ProviderRefDto.fromJson(Map<String, dynamic> json) =>
      _$ProviderRefDtoFromJson(json);

  /// A ref is usable only with both an id and a name.
  bool get isValid => id.isNotEmpty && name.isNotEmpty;

  ProviderRef toRef() {
    return ProviderRef(
      id: id,
      name: name,
      kind: kind,
      specialty: specialty,
      orgType: orgType,
      city: city,
      photoUrl: photoUrl,
    );
  }
}
