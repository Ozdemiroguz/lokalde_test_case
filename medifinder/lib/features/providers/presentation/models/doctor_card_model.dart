import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/domain/entities/provider_ref.dart';

/// Presentation model for the doctor list/relation card.
///
/// Built from a full [Doctor] (list) or a lightweight [ProviderRef] (relation
/// card). Optional fields are null when the source doesn't carry them, so the
/// card shows/hides rows from the data itself — no `show*` flags, no fake
/// entities.
class DoctorCardModel {
  const DoctorCardModel({
    required this.id,
    required this.name,
    required this.category,
    this.rating,
    this.photoUrl,
    this.location,
    this.organizationName,
  });

  final String id;
  final String name;
  final ProviderCategory category;
  final double? rating;
  final String? photoUrl;

  /// "City, Country" — null when unknown (e.g. a relation ref).
  final String? location;

  /// Name of the organization the doctor works at — null when none/unknown.
  final String? organizationName;

  factory DoctorCardModel.fromDoctor(Doctor d) {
    return DoctorCardModel(
      id: d.id,
      name: d.name,
      category: d.category,
      rating: d.rating,
      photoUrl: d.photoUrl,
      location: _location(d.city, d.country),
      organizationName: d.organization?.name,
    );
  }

  factory DoctorCardModel.fromRef(ProviderRef r) {
    return DoctorCardModel(
      id: r.id,
      name: r.name,
      category: r.specialty ?? ProviderCategory.generalPractice,
      photoUrl: r.photoUrl,
      // A ref carries no location or employer — those rows simply don't show.
    );
  }

  static String? _location(String city, String country) {
    if (city.isEmpty && country.isEmpty) return null;
    if (city.isEmpty) return country;
    if (country.isEmpty) return city;
    return '$city, $country';
  }
}
