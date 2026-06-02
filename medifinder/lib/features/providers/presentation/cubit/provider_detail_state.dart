import 'package:medifinder/core/error/failures.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';

/// State for the provider detail screen. Sealed (Dart 3) for exhaustive
/// switching in the UI. `NotFound` is split out from `Failure` so a missing
/// provider can show a dedicated empty view rather than a generic error.
sealed class ProviderDetailState {
  const ProviderDetailState();
}

class ProviderDetailLoading extends ProviderDetailState {
  const ProviderDetailLoading();
}

class ProviderDetailSuccess extends ProviderDetailState {
  const ProviderDetailSuccess(this.provider);

  final HealthcareProvider provider;
}

class ProviderDetailNotFound extends ProviderDetailState {
  const ProviderDetailNotFound();
}

class ProviderDetailFailure extends ProviderDetailState {
  const ProviderDetailFailure(this.failure);

  final Failure failure;
}
