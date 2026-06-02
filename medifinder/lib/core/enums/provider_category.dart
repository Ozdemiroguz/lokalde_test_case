import 'package:json_annotation/json_annotation.dart';

/// Branch / specialty of a [HealthcareProvider].
///
/// A closed set is preferred over free-form strings so the list, filter and
/// detail screens can share one source of truth and the filter can offer a
/// fixed set of options. The `@JsonValue`s are the wire strings; DTOs decode
/// straight into this enum (unknown values fall back via `unknownEnumValue` on
/// the DTO field).
enum ProviderCategory {
  @JsonValue('cardiology')
  cardiology,
  @JsonValue('dermatology')
  dermatology,
  @JsonValue('dentistry')
  dentistry,
  @JsonValue('neurology')
  neurology,
  @JsonValue('orthopedics')
  orthopedics,
  @JsonValue('pediatrics')
  pediatrics,
  @JsonValue('ophthalmology')
  ophthalmology,
  @JsonValue('generalPractice')
  generalPractice,
}
