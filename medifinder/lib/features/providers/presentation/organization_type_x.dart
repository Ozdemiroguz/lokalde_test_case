import 'package:flutter/material.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/enums/organization_type.dart';

/// Presentation helpers for [OrganizationType]: a localized label and an icon.
/// Kept in the presentation layer so the domain enum stays free of UI and
/// localization concerns.
extension OrganizationTypeX on OrganizationType {
  String get localizedLabel => switch (this) {
    OrganizationType.clinic => AppStrings.typeClinic,
    OrganizationType.hospital => AppStrings.typeHospital,
  };

  IconData get icon => switch (this) {
    OrganizationType.clinic => Icons.local_pharmacy_rounded,
    OrganizationType.hospital => Icons.local_hospital_rounded,
  };
}
