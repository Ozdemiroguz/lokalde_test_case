import 'package:medifinder/core/enums/organization_type.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/domain/entities/provider_ref.dart';

/// Presentation model for the organization list/relation card.
///
/// Built from a full [Organization] (list) or a lightweight [ProviderRef]
/// (relation card). Optional fields are null/empty when the source doesn't
/// carry them, so the card shows/hides the location, department chips and the
/// doctor-count footer from the data itself — no `show*` flags, no fake
/// entities.
class OrganizationCardModel {
  const OrganizationCardModel({
    required this.id,
    required this.name,
    required this.type,
    this.rating,
    this.photoUrl,
    this.location,
    this.departments = const [],
    this.doctorCount,
  });

  final String id;
  final String name;
  final OrganizationType type;
  final double? rating;
  final String? photoUrl;

  /// "City, Country" — null when unknown.
  final String? location;

  /// Departments the org covers — empty hides the chip row.
  final List<ProviderCategory> departments;

  /// Staff size — null hides the footer (e.g. a relation ref has no count).
  final int? doctorCount;

  factory OrganizationCardModel.fromOrganization(Organization o) {
    return OrganizationCardModel(
      id: o.id,
      name: o.name,
      type: o.type,
      rating: o.rating,
      photoUrl: o.photoUrl,
      location: _location(o.city, o.country),
      departments: o.departments,
      doctorCount: o.doctorIds.length,
    );
  }

  factory OrganizationCardModel.fromRef(ProviderRef r) {
    return OrganizationCardModel(
      id: r.id,
      name: r.name,
      type: r.orgType ?? OrganizationType.clinic,
      photoUrl: r.photoUrl,
      location: _location(r.city ?? '', ''),
      // A ref carries no departments or staff count → those parts don't show.
    );
  }

  static String? _location(String city, String country) {
    if (city.isEmpty && country.isEmpty) return null;
    if (city.isEmpty) return country;
    if (country.isEmpty) return city;
    return '$city, $country';
  }
}
