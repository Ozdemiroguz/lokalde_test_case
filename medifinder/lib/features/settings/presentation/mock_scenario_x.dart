import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/network/mock_scenario.dart';

/// Localized labels for [MockScenario] (developer settings dropdown).
extension MockScenarioX on MockScenario {
  String get localizedLabel => switch (this) {
    MockScenario.success => AppStrings.scenarioSuccess,
    MockScenario.empty => AppStrings.scenarioEmpty,
    MockScenario.slow => AppStrings.scenarioSlow,
    MockScenario.networkError => AppStrings.scenarioNetworkError,
    MockScenario.serverError => AppStrings.scenarioServerError,
    MockScenario.timeout => AppStrings.scenarioTimeout,
    MockScenario.flaky => AppStrings.scenarioFlaky,
  };
}
