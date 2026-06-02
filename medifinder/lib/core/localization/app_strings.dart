import 'package:easy_localization/easy_localization.dart';

/// Central registry of all localized UI text.
///
/// The UI never touches raw translation keys or `.tr()` — it reads a clean
/// member like `AppStrings.listTitle`, and all the easy_localization plumbing
/// (`.tr()`, `.plural()`, args) is hidden in here.
///
/// - Parameterless text → `static String get` (re-evaluates on each access, so
///   it follows runtime locale changes).
/// - Parameterized text (plural / args) → `static String` functions.
///
/// `const` is intentionally avoided: `.tr()` must run at access time against
/// the active locale, so a `const`/`final` snapshot would freeze on the
/// startup language. See `docs/research/localization.md`.
abstract final class AppStrings {
  const AppStrings._();

  // app
  static String get appName => 'app.name'.tr();

  // nav
  static String get navHome => 'nav.home'.tr();
  static String get navSettings => 'nav.settings'.tr();

  // common
  static String get retry => 'common.retry'.tr();
  static String get refresh => 'common.refresh'.tr();
  static String get apply => 'common.apply'.tr();
  static String get clear => 'common.clear'.tr();
  static String get cancel => 'common.cancel'.tr();
  static String get all => 'common.all'.tr();
  static String get dash => 'common.dash'.tr();

  // list
  static String get listTitle => 'list.title'.tr();
  static String get listSearchHint => 'list.searchHint'.tr();
  static String get listFilter => 'list.filter'.tr();
  static String listResultsCount(int count) =>
      'list.resultsCount'.plural(count);
  static String get listLoadMoreError => 'list.loadMoreError'.tr();

  // filter
  static String get filterTitle => 'filter.title'.tr();
  static String get filterCountry => 'filter.country'.tr();
  static String get filterCity => 'filter.city'.tr();
  static String get filterCategory => 'filter.category'.tr();
  static String get filterAnyCountry => 'filter.anyCountry'.tr();
  static String get filterAnyCity => 'filter.anyCity'.tr();
  static String get filterAnyCategory => 'filter.anyCategory'.tr();
  static String filterActiveCount(int count) =>
      'filter.activeCount'.tr(args: ['$count']);
  static String get filterType => 'filter.type'.tr();
  static String get filterMinRating => 'filter.minRating'.tr();
  static String get filterAnyRating => 'filter.anyRating'.tr();
  static String filterRatingPlus(String value) =>
      'filter.ratingPlus'.tr(args: [value]);
  static String get filterSort => 'filter.sort'.tr();
  static String get sortRelevance => 'filter.sortRelevance'.tr();
  static String get sortRating => 'filter.sortRating'.tr();
  static String get sortName => 'filter.sortName'.tr();

  // list type chips (Tümü / Doktor / Kurum)
  static String get listKindAll => 'list.kindAll'.tr();
  static String get listKindDoctors => 'list.kindDoctors'.tr();
  static String get listKindOrganizations => 'list.kindOrganizations'.tr();

  // active-filter chips
  static String get listClearAll => 'list.clearAll'.tr();

  // detail
  static String get detailTitle => 'detail.title'.tr();
  static String get detailContact => 'detail.contact'.tr();
  static String get detailAbout => 'detail.about'.tr();
  static String get detailPhone => 'detail.phone'.tr();
  static String get detailEmail => 'detail.email'.tr();
  static String get detailWebsite => 'detail.website'.tr();
  static String get detailAddress => 'detail.address'.tr();
  static String get detailNoContact => 'detail.noContact'.tr();
  static String get detailNoBio => 'detail.noBio'.tr();
  static String get detailCannotOpen => 'detail.cannotOpen'.tr();
  static String get detailRate => 'detail.rate'.tr();
  static String get detailRateTitle => 'detail.rateTitle'.tr();
  static String get detailRateSubmit => 'detail.rateSubmit'.tr();
  static String get detailRateThanks => 'detail.rateThanks'.tr();
  static String get detailFavorite => 'detail.favorite'.tr();
  static String get detailFavoriteAdded => 'detail.favoriteAdded'.tr();
  static String get detailFavoriteRemoved => 'detail.favoriteRemoved'.tr();
  static String get detailBook => 'detail.book'.tr();
  static String get detailBookConfirmed => 'detail.bookConfirmed'.tr();
  static String get detailServices => 'detail.services'.tr();
  static String get detailLanguages => 'detail.languages'.tr();
  static String get detailInsurance => 'detail.insurance'.tr();
  static String get detailWorkingHours => 'detail.workingHours'.tr();
  static String get detailWorksAt => 'detail.worksAt'.tr();
  static String get detailDepartments => 'detail.departments'.tr();
  static String get detailDoctors => 'detail.doctors'.tr();
  // stat strip labels
  static String get statExperience => 'detail.statExperience'.tr();
  static String get statSpecialty => 'detail.statSpecialty'.tr();
  static String get statRating => 'detail.statRating'.tr();
  static String get statDoctors => 'detail.statDoctors'.tr();
  static String get statDepartments => 'detail.statDepartments'.tr();
  static String statYears(int years) => 'detail.statYears'.plural(years);
  // booking with doctor selection (organization)
  static String get detailPickDoctorTitle => 'detail.pickDoctorTitle'.tr();
  static String detailBookWithConfirmed(String doctor) =>
      'detail.bookWithConfirmed'.tr(args: [doctor]);

  // provider kind / organization type
  static String get typeDoctor => 'providerType.doctor'.tr();
  static String get typeClinic => 'providerType.clinic'.tr();
  static String get typeHospital => 'providerType.hospital'.tr();
  static String cardDoctorCount(int count) => 'card.doctorCount'.plural(count);
  static String cardDepartmentCount(int count) =>
      'card.departmentCount'.plural(count);

  // settings
  static String get settingsTitle => 'settings.title'.tr();
  static String get settingsProfile => 'settings.profile'.tr();
  static String get settingsProfileName => 'settings.profileName'.tr();
  static String get settingsProfileEmail => 'settings.profileEmail'.tr();
  static String get settingsAppearance => 'settings.appearance'.tr();
  static String get settingsTheme => 'settings.theme'.tr();
  static String get settingsThemeSystem => 'settings.themeSystem'.tr();
  static String get settingsThemeLight => 'settings.themeLight'.tr();
  static String get settingsThemeDark => 'settings.themeDark'.tr();
  static String get settingsLanguage => 'settings.language'.tr();
  static String get settingsLanguageTurkish => 'settings.languageTurkish'.tr();
  static String get settingsLanguageEnglish => 'settings.languageEnglish'.tr();
  static String get settingsDeveloper => 'settings.developer'.tr();
  static String get settingsMockScenario => 'settings.mockScenario'.tr();
  static String get settingsMockScenarioHint =>
      'settings.mockScenarioHint'.tr();
  static String get settingsNote => 'settings.note'.tr();

  // scenario (one entry per MockScenario value)
  static String get scenarioSuccess => 'scenario.success'.tr();
  static String get scenarioEmpty => 'scenario.empty'.tr();
  static String get scenarioSlow => 'scenario.slow'.tr();
  static String get scenarioNetworkError => 'scenario.networkError'.tr();
  static String get scenarioServerError => 'scenario.serverError'.tr();
  static String get scenarioTimeout => 'scenario.timeout'.tr();
  static String get scenarioFlaky => 'scenario.flaky'.tr();

  // category (one entry per ProviderCategory value)
  static String get categoryCardiology => 'category.cardiology'.tr();
  static String get categoryDermatology => 'category.dermatology'.tr();
  static String get categoryDentistry => 'category.dentistry'.tr();
  static String get categoryNeurology => 'category.neurology'.tr();
  static String get categoryOrthopedics => 'category.orthopedics'.tr();
  static String get categoryPediatrics => 'category.pediatrics'.tr();
  static String get categoryOphthalmology => 'category.ophthalmology'.tr();
  static String get categoryGeneralPractice => 'category.generalPractice'.tr();

  // empty states (title/message per EmptyType)
  static String get emptyNoResultsTitle => 'empty.noResults.title'.tr();
  static String get emptyNoResultsMessage => 'empty.noResults.message'.tr();
  static String get emptyNoDataTitle => 'empty.noData.title'.tr();
  static String get emptyNoDataMessage => 'empty.noData.message'.tr();

  // error states (title/message per ErrorType)
  static String get errorNetworkTitle => 'error.network.title'.tr();
  static String get errorNetworkMessage => 'error.network.message'.tr();
  static String get errorServerTitle => 'error.server.title'.tr();
  static String get errorServerMessage => 'error.server.message'.tr();
  static String get errorTimeoutTitle => 'error.timeout.title'.tr();
  static String get errorTimeoutMessage => 'error.timeout.message'.tr();
  static String get errorNotFoundTitle => 'error.notFound.title'.tr();
  static String get errorNotFoundMessage => 'error.notFound.message'.tr();
  static String get errorUnknownTitle => 'error.unknown.title'.tr();
  static String get errorUnknownMessage => 'error.unknown.message'.tr();
}
