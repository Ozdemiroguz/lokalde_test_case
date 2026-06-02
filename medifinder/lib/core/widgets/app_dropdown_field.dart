import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';

/// App-styled wrapper around Material [DropdownMenu].
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.entries,
    required this.onSelected,
    this.value,
    this.hintText,
    this.label,
    this.enabled = true,
  });

  final T? value;
  final String? hintText;
  final String? label;
  final bool enabled;
  final ValueChanged<T?> onSelected;
  final List<DropdownMenuEntry<T>> entries;

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<T>(
      initialSelection: value,
      enabled: enabled,
      expandedInsets: EdgeInsets.zero,
      hintText: hintText,
      label: label == null ? null : Text(label!),
      textStyle: context.text.bodyLarge,
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      onSelected: onSelected,
      dropdownMenuEntries: entries,
    );
  }
}
