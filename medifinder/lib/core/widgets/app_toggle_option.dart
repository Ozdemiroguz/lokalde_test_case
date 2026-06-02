/// One choice in an [AppSegmentedToggle].
class AppToggleOption<T> {
  const AppToggleOption({required this.value, required this.label});

  final T value;
  final String label;
}
