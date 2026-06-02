import 'package:flutter/material.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/features/providers/domain/entities/provider_ref.dart';
import 'package:medifinder/features/providers/presentation/models/doctor_card_model.dart';
import 'package:medifinder/features/providers/presentation/models/organization_card_model.dart';
import 'package:medifinder/features/providers/presentation/provider_detail_navigation.dart';
import 'package:medifinder/features/providers/presentation/provider_detail_args.dart';
import 'package:medifinder/features/providers/presentation/widgets/doctor_card.dart';
import 'package:medifinder/features/providers/presentation/widgets/organization_card.dart';

/// A tappable card for a related provider (a doctor's organization, or one
/// member of an organization's roster). Tapping pushes that provider's detail
/// by id, so navigation can nest indefinitely (doctor → org → doctor → …).
class ProviderRefCard extends StatelessWidget {
  const ProviderRefCard({super.key, required this.refItem, this.onTap})
    : _expectedKind = null;

  const ProviderRefCard.organization({
    super.key,
    required this.refItem,
    this.onTap,
  }) : _expectedKind = ProviderKind.organization;

  const ProviderRefCard.rosterDoctor({
    super.key,
    required this.refItem,
    this.onTap,
  }) : _expectedKind = ProviderKind.person;

  const ProviderRefCard.pickerDoctor({
    super.key,
    required this.refItem,
    required this.onTap,
  }) : _expectedKind = ProviderKind.person;

  final ProviderRef refItem;
  final VoidCallback? onTap;
  final ProviderKind? _expectedKind;

  @override
  Widget build(BuildContext context) {
    assert(
      _expectedKind == null || refItem.kind == _expectedKind,
      'ProviderRefCard variant does not match refItem.kind.',
    );
    final tap = onTap ?? () => _openDetail(context);
    return switch (refItem.kind) {
      ProviderKind.organization => OrganizationCard(
        model: OrganizationCardModel.fromRef(refItem),
        onTap: tap,
      ),
      ProviderKind.person => DoctorCard(
        model: DoctorCardModel.fromRef(refItem),
        onTap: tap,
      ),
    };
  }

  void _openDetail(BuildContext context) {
    ProviderDetailNavigation.open(
      context,
      ProviderDetailArgs(id: refItem.id, kind: refItem.kind),
    );
  }
}
