import 'package:medifinder/core/enums/provider_kind.dart';

/// Arguments for the provider detail route.
///
/// [id] is required (the detail is fetched by it). [kind] is an optional hint
/// from the list/relation card so the loading skeleton can match the provider
/// type (a round doctor header vs an angular organization header) before the
/// real data arrives. It's null for deep-links where the type isn't known yet,
/// in which case the skeleton falls back to the neutral (doctor) shape.
class ProviderDetailArgs {
  const ProviderDetailArgs({required this.id, this.kind});

  final String id;
  final ProviderKind? kind;
}
