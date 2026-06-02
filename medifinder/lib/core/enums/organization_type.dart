import 'package:json_annotation/json_annotation.dart';

/// The kind of healthcare organization — a clinic or a hospital.
///
/// A closed set (like [ProviderCategory]) so the UI can show a fixed badge and
/// icon per type. The presentation layer maps these to localized labels/icons
/// in `organization_type_x.dart`. The `@JsonValue`s are the wire strings.
enum OrganizationType {
  @JsonValue('clinic')
  clinic,
  @JsonValue('hospital')
  hospital,
}
