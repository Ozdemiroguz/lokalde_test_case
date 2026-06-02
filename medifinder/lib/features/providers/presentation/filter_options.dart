/// Available country/city options for the filter page.
///
/// Mirrors the locations present in `assets/mock/providers.json`. With a real
/// backend these would come from an endpoint; for the mock they're a small
/// static map (country → cities), kept in one place so the filter selectors
/// stay in sync. Country and city values are the raw strings stored in the
/// data (not localized), matched 1:1 by the mock backend's filtering.
abstract final class FilterOptions {
  const FilterOptions._();

  static const Map<String, List<String>> countriesWithCities = {
    'Türkiye': ['İstanbul', 'Ankara', 'İzmir', 'Bursa', 'Antalya'],
    'Germany': ['Berlin', 'Munich', 'Hamburg'],
    'United Kingdom': ['London', 'Manchester'],
    'United States': ['New York', 'San Francisco', 'Chicago'],
    'France': ['Paris', 'Lyon'],
    'Spain': ['Madrid', 'Barcelona'],
  };

  static List<String> get countries => countriesWithCities.keys.toList();

  static List<String> citiesOf(String? country) =>
      country == null ? const [] : (countriesWithCities[country] ?? const []);
}
