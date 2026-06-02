import 'package:medifinder/core/enums/organization_type.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/core/enums/provider_kind.dart';

/// A lightweight reference to a related provider — just enough to render a
/// tappable card and navigate to its detail by [id].
///
/// Used for the relations between people and places: a [Doctor]'s
/// `organization`, and an [Organization]'s `doctors` roster. The full provider
/// is fetched lazily by [id] when its detail screen opens, so a ref stays small
/// and avoids embedding (and duplicating) whole provider objects.
///
/// Carries structured fields ([specialty] / [orgType] / [city]) rather than a
/// pre-formatted subtitle string, so the UI localizes labels itself and no
/// string→enum re-parsing is needed (the wire→enum conversion happens once, at
/// the data boundary).
class ProviderRef {
  const ProviderRef({
    required this.id,
    required this.name,
    required this.kind,
    this.specialty,
    this.orgType,
    this.city,
    this.photoUrl,
  });

  final String id;
  final String name;
  final ProviderKind kind;

  /// A doctor's specialty (when [kind] is person).
  final ProviderCategory? specialty;

  /// An organization's type (when [kind] is organization).
  final OrganizationType? orgType;

  /// City — used as a secondary line for organizations.
  final String? city;

  final String? photoUrl;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProviderRef &&
          other.id == id &&
          other.name == name &&
          other.kind == kind &&
          other.specialty == specialty &&
          other.orgType == orgType &&
          other.city == city &&
          other.photoUrl == photoUrl;

  @override
  int get hashCode =>
      Object.hash(id, name, kind, specialty, orgType, city, photoUrl);
}
