import 'package:json_annotation/json_annotation.dart';

/// Whether a [HealthcareProvider] is a person (a doctor/specialist) or an
/// organization (a clinic/hospital) — the "People & Places" split from the
/// brief.
///
/// Kept as a small enum so list/detail widgets can branch on the kind without
/// pattern-matching the sealed type everywhere. The wire value for a person is
/// `doctor` (the API term), decoded straight by DTOs.
enum ProviderKind {
  @JsonValue('doctor')
  person,
  @JsonValue('organization')
  organization,
}
