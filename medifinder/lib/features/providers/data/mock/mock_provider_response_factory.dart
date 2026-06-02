/// Shapes provider mock records into API-like list and detail payloads.
///
/// All provider data (including services, languages, working hours, etc.) lives
/// in `assets/mock/providers.json` — the single source of truth. This factory
/// does NOT invent data; it only:
///  - [summaryPayload]: trims a record down to a lean list row (+ a relation
///    hint: a doctor's organization, an organization's department/doctor ids),
///  - [detailPayload]: returns the full record and resolves relation ids into
///    compact refs (a doctor's `organization`, an organization's `doctors`).
class MockProviderResponseFactory {
  const MockProviderResponseFactory();

  bool _isOrg(Map<String, dynamic> provider) {
    final kind = '${provider['kind'] ?? ''}'.toLowerCase();
    if (kind == 'organization') return true;
    if (kind == 'doctor') return false;
    // Fallback for older records without an explicit kind.
    return _looksLikeFacility(provider);
  }

  bool _looksLikeFacility(Map<String, dynamic> provider) {
    final name = '${provider['name'] ?? ''}'.toLowerCase();
    return name.contains('hospital') ||
        name.contains('clinic') ||
        name.contains('center') ||
        name.contains('institute');
  }

  Map<String, dynamic>? _byId(List<Map<String, dynamic>> all, String? id) {
    if (id == null) return null;
    for (final e in all) {
      if (e['id'] == id) return e;
    }
    return null;
  }

  /// A compact reference to a related provider, for relation cards/rosters.
  /// Carries structured wire fields so the client converts to enums once and
  /// localizes labels itself.
  Map<String, dynamic> _ref(Map<String, dynamic> provider) {
    final org = _isOrg(provider);
    return {
      'id': provider['id'],
      'name': provider['name'],
      'kind': org ? 'organization' : 'doctor',
      if (org) ...{
        'orgType': provider['type'],
        'city': provider['city'],
      } else
        'specialty': provider['category'],
      if (provider['photoUrl'] != null) 'photoUrl': provider['photoUrl'],
    };
  }

  /// Lean list row: identity, location, rating/photo and a relation hint.
  Map<String, dynamic> summaryPayload(
    Map<String, dynamic> provider,
    List<Map<String, dynamic>> all,
  ) {
    final org = _isOrg(provider);
    return {
      'id': provider['id'],
      'name': provider['name'],
      'kind': org ? 'organization' : 'doctor',
      'country': provider['country'],
      'city': provider['city'],
      if (provider.containsKey('rating')) 'rating': provider['rating'],
      if (provider.containsKey('photoUrl')) 'photoUrl': provider['photoUrl'],
      if (org) ...{
        'type': provider['type'],
        'doctorIds': (provider['doctorIds'] as List?) ?? const [],
        'departments': (provider['departments'] as List?) ?? const [],
      } else ...{
        'category': provider['category'],
        if (provider['experienceYears'] != null)
          'experienceYears': provider['experienceYears'],
        if (_byId(all, provider['organizationId'] as String?) case final o?)
          'organization': {'id': o['id'], 'name': o['name'], 'kind': 'org'},
      },
    };
  }

  /// Full record (data comes straight from the JSON) plus resolved relations:
  /// an organization's `doctors` roster, or a doctor's `organization`.
  Map<String, dynamic> detailPayload(
    Map<String, dynamic> provider,
    List<Map<String, dynamic>> all,
  ) {
    final org = _isOrg(provider);
    return {
      ...provider,
      if (org)
        'doctors': [
          for (final id in (provider['doctorIds'] as List?) ?? const [])
            if (_byId(all, '$id') case final d?) _ref(d),
        ]
      else if (_byId(all, provider['organizationId'] as String?) case final o?)
        'organization': _ref(o),
    };
  }
}
