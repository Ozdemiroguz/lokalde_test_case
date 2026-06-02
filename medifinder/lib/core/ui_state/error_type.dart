import 'package:flutter/material.dart';
import 'package:medifinder/core/localization/app_strings.dart';

/// UI-layer error categories, shared by Home and Detail.
///
/// This is the presentation counterpart of the domain `Failure`. The mapping
/// `Failure -> ErrorType` lives in the error layer (`failure_x.dart`) so the
/// domain stays UI-agnostic. Each case carries its own icon, localized
/// title/message, and whether a retry action makes sense.
enum ErrorType {
  network(Icons.wifi_off_rounded),
  server(Icons.cloud_off_rounded),
  timeout(Icons.timer_off_outlined),
  notFound(Icons.search_off_rounded, canRetry: false),
  unknown(Icons.error_outline_rounded);

  const ErrorType(this.icon, {this.canRetry = true});

  final IconData icon;
  final bool canRetry;

  String get title => switch (this) {
    ErrorType.network => AppStrings.errorNetworkTitle,
    ErrorType.server => AppStrings.errorServerTitle,
    ErrorType.timeout => AppStrings.errorTimeoutTitle,
    ErrorType.notFound => AppStrings.errorNotFoundTitle,
    ErrorType.unknown => AppStrings.errorUnknownTitle,
  };

  String get message => switch (this) {
    ErrorType.network => AppStrings.errorNetworkMessage,
    ErrorType.server => AppStrings.errorServerMessage,
    ErrorType.timeout => AppStrings.errorTimeoutMessage,
    ErrorType.notFound => AppStrings.errorNotFoundMessage,
    ErrorType.unknown => AppStrings.errorUnknownMessage,
  };
}
