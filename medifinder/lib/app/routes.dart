/// Named routes for the app's pushed (full-screen) pages.
///
/// The two bottom-nav destinations (Home, Settings) live inside the shell and
/// aren't routes; these are the screens pushed on top of it.
abstract final class Routes {
  const Routes._();

  /// Filter page — pushed from the list, pops back a `ProviderFilter`.
  static const filter = '/filter';

  /// Provider detail — pushed with the provider id as the route argument.
  static const detail = '/detail';
}
