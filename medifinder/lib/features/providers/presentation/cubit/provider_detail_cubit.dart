import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medifinder/core/error/failures.dart';
import 'package:medifinder/features/providers/domain/usecases/get_provider_by_id.dart';
import 'package:medifinder/features/providers/presentation/cubit/provider_detail_state.dart';

/// Loads a single provider by id for the detail screen and manages its own
/// loading / success / not-found / failure states (so the screen is
/// self-contained and deep-link friendly).
class ProviderDetailCubit extends Cubit<ProviderDetailState> {
  ProviderDetailCubit(this._getProviderById)
    : super(const ProviderDetailLoading());

  final GetProviderById _getProviderById;

  int _requestId = 0;

  Future<void> load(String id) async {
    final requestId = ++_requestId;
    emit(const ProviderDetailLoading());
    try {
      final provider = await _getProviderById(id);
      // Ignore a stale response if a newer load() started in the meantime.
      if (requestId != _requestId || isClosed) return;
      emit(ProviderDetailSuccess(provider));
    } on NotFoundFailure {
      if (requestId != _requestId || isClosed) return;
      emit(const ProviderDetailNotFound());
    } on Failure catch (failure) {
      if (requestId != _requestId || isClosed) return;
      emit(ProviderDetailFailure(failure));
    }
  }

  /// Emits an arbitrary [state] directly — used only by the debug UI-state FAB
  /// (guarded by `kDebugMode`) to preview each screen state without touching
  /// data/network.
  void debugEmit(ProviderDetailState state) => emit(state);
}
