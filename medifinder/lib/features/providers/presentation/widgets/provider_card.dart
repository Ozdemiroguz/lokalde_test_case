import 'package:flutter/material.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/presentation/models/doctor_card_model.dart';
import 'package:medifinder/features/providers/presentation/models/organization_card_model.dart';
import 'package:medifinder/features/providers/presentation/widgets/doctor_card.dart';
import 'package:medifinder/features/providers/presentation/widgets/organization_card.dart';

/// List row for a provider. Dispatches on the sealed [HealthcareProvider] type
/// so a [Doctor] and an [Organization] each get their own card layout — the
/// brief's "People & Places" distinction made visible in the list.
class ProviderCard extends StatelessWidget {
  const ProviderCard({super.key, required this.provider, this.onTap});

  final HealthcareProvider provider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return switch (provider) {
      final Doctor d => DoctorCard(
        key: ValueKey('doctor-${d.id}'),
        model: DoctorCardModel.fromDoctor(d),
        onTap: onTap,
      ),
      final Organization o => OrganizationCard(
        key: ValueKey('org-${o.id}'),
        model: OrganizationCardModel.fromOrganization(o),
        onTap: onTap,
      ),
    };
  }
}
