import 'package:flutter/material.dart';
import 'package:medifinder/core/localization/app_strings.dart';

/// Kinds of "nothing to show" states, shared by Home and Detail.
///
/// Each case carries its own icon and localized title/message, so callers just
/// pass the type and the view renders consistently everywhere.
enum EmptyType {
  /// A search/filter returned nothing.
  noResults(Icons.search_off_rounded),

  /// There is simply no data.
  noData(Icons.inbox_outlined);

  const EmptyType(this.icon);

  final IconData icon;

  String get title => switch (this) {
    EmptyType.noResults => AppStrings.emptyNoResultsTitle,
    EmptyType.noData => AppStrings.emptyNoDataTitle,
  };

  String get message => switch (this) {
    EmptyType.noResults => AppStrings.emptyNoResultsMessage,
    EmptyType.noData => AppStrings.emptyNoDataMessage,
  };
}
