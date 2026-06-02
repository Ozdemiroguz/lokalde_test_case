import 'package:medifinder/core/enums/organization_type.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/features/providers/domain/entities/provider_ref.dart';

/// A healthcare provider - the brief's "People & Places": either a [Doctor]
/// (a person/specialist) or an [Organization] (a clinic/hospital). Both share a
/// common core (identity, location, contact, rich detail) and add their own
/// type-specific fields.
///
/// Sealed so the UI can `switch` exhaustively and render each kind with its own
/// layout. Named [HealthcareProvider] (not `Provider`) to avoid clashing with
/// the Flutter/Bloc `Provider` widget. Pure domain - knows nothing about JSON,
/// the data layer, Flutter or code generation.
sealed class HealthcareProvider {
  const HealthcareProvider({
    required this.id,
    required this.name,
    required this.country,
    required this.city,
    this.rating,
    this.bio,
    this.phone,
    this.email,
    this.website,
    this.address,
    this.photoUrl,
    this.detailSummary,
    this.languages = const [],
    this.acceptedInsurances = const [],
    this.workingHours = const [],
  });

  final String id;
  final String name;
  final String country;
  final String city;

  /// Average rating in the 0..5 range. Nullable: a provider may be unrated.
  final double? rating;

  /// Short description / bio. May be missing.
  final String? bio;

  // Contact details - all optional; the UI must tolerate any being absent.
  final String? phone;
  final String? email;
  final String? website;
  final String? address;

  final String? photoUrl;
  final String? detailSummary;
  final List<String> languages;
  final List<String> acceptedInsurances;
  final List<String> workingHours;

  /// Person vs organization - lets widgets branch without pattern-matching the
  /// sealed type everywhere.
  ProviderKind get kind;

  /// Whether this provider has at least one usable contact channel.
  bool get hasContact =>
      (phone != null && phone!.isNotEmpty) ||
      (email != null && email!.isNotEmpty) ||
      (website != null && website!.isNotEmpty) ||
      (address != null && address!.isNotEmpty);

  bool get hasRichDetail =>
      (detailSummary != null && detailSummary!.isNotEmpty) ||
      languages.isNotEmpty ||
      acceptedInsurances.isNotEmpty ||
      workingHours.isNotEmpty;
}

/// A person: a doctor / specialist. Has a specialty ([category]), optional
/// years of [experienceYears], and may belong to an [Organization]
/// ([organizationId] / resolved [organization] ref). An independent doctor has
/// no organization.
class Doctor extends HealthcareProvider {
  const Doctor({
    required super.id,
    required super.name,
    required super.country,
    required super.city,
    required this.category,
    super.rating,
    super.bio,
    super.phone,
    super.email,
    super.website,
    super.address,
    super.photoUrl,
    super.detailSummary,
    super.languages,
    super.acceptedInsurances,
    super.workingHours,
    this.experienceYears,
    this.organizationId,
    this.organization,
    this.services = const [],
  });

  /// Branch / specialty (e.g. Cardiology) - a closed set the filter relies on.
  final ProviderCategory category;
  final int? experienceYears;

  /// The organization this doctor works at, if any. [organizationId] is present
  /// in both list and detail payloads; [organization] (a resolved summary) is
  /// only populated for the detail screen.
  final String? organizationId;
  final ProviderRef? organization;

  final List<String> services;

  @override
  ProviderKind get kind => ProviderKind.person;
}

/// A place: a clinic or hospital. Has an [OrganizationType], the [departments]
/// it covers, and a [doctorIds] roster (resolved [doctors] refs on detail).
class Organization extends HealthcareProvider {
  const Organization({
    required super.id,
    required super.name,
    required super.country,
    required super.city,
    required this.type,
    super.rating,
    super.bio,
    super.phone,
    super.email,
    super.website,
    super.address,
    super.photoUrl,
    super.detailSummary,
    super.languages,
    super.acceptedInsurances,
    super.workingHours,
    this.departments = const [],
    this.doctorIds = const [],
    this.doctors = const [],
  });

  final OrganizationType type;

  /// Specialties / departments the organization covers.
  final List<ProviderCategory> departments;

  /// Roster of doctor ids. [doctors] (resolved summaries) is only populated for
  /// the detail screen; the list payload carries just the count.
  final List<String> doctorIds;
  final List<ProviderRef> doctors;

  @override
  ProviderKind get kind => ProviderKind.organization;
}
