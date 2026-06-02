import 'package:flutter/material.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/widgets/app_card.dart';
import 'package:medifinder/core/widgets/app_snackbar.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Grouped, tappable contact rows for a provider detail screen.
class ProviderContactCard extends StatelessWidget {
  const ProviderContactCard({super.key, required this.provider});

  final HealthcareProvider provider;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _ContactRow(
            icon: Icons.phone_outlined,
            label: AppStrings.detailPhone,
            value: provider.phone,
            uri: provider.phone == null
                ? null
                : Uri(scheme: 'tel', path: provider.phone),
          ),
          _ContactRow(
            icon: Icons.email_outlined,
            label: AppStrings.detailEmail,
            value: provider.email,
            uri: provider.email == null
                ? null
                : Uri(scheme: 'mailto', path: provider.email),
          ),
          _ContactRow(
            icon: Icons.language_outlined,
            label: AppStrings.detailWebsite,
            value: provider.website,
            uri: provider.website == null
                ? null
                : Uri.tryParse(provider.website!),
          ),
          _ContactRow(
            icon: Icons.location_on_outlined,
            label: AppStrings.detailAddress,
            value: provider.address,
            uri: provider.address == null
                ? null
                : Uri(
                    scheme: 'https',
                    host: 'www.google.com',
                    path: '/maps/search/',
                    queryParameters: {'api': '1', 'query': provider.address},
                  ),
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    this.uri,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String? value;
  final Uri? uri;
  final bool isLast;

  Future<void> _launch(BuildContext context) async {
    final target = uri;
    if (target == null) return;
    var opened = false;
    try {
      opened = await launchUrl(target, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      context.showError(AppStrings.detailCannotOpen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = value;
    if (text == null || text.isEmpty) return const SizedBox.shrink();

    final s = context.spacing;
    return Column(
      children: [
        InkWell(
          onTap: uri == null ? null : () => _launch(context),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: s.md, vertical: s.md),
            child: Row(
              children: [
                Icon(icon, size: 20, color: context.colors.primary),
                SizedBox(width: s.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: context.text.labelMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(text, style: context.text.bodyLarge),
                    ],
                  ),
                ),
                if (uri != null)
                  Icon(
                    Icons.north_east_rounded,
                    size: 16,
                    color: context.colors.onSurfaceVariant,
                  ),
              ],
            ),
          ),
        ),
        if (!isLast)
          Padding(
            padding: EdgeInsets.only(left: s.md + 20 + s.md),
            child: Divider(height: 1, color: context.colors.outlineVariant),
          ),
      ],
    );
  }
}
