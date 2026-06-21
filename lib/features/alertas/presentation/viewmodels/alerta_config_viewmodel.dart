import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/configuracion_alerta.dart';
import '../providers/alerta_config_providers.dart';
import '../providers/notificacion_agendador.dart';

class AlertaConfigState {
  final bool isLoading;
  final AlertaConfig? config;
  final String? errorMessage;
  final bool isSaving;

  const AlertaConfigState({
    this.isLoading = false,
    this.config,
    this.errorMessage,
    this.isSaving = false,
  });

  AlertaConfigState copyWith({
    bool? isLoading,
    AlertaConfig? config,
    String? errorMessage,
    bool? isSaving,
  }) {
    return AlertaConfigState(
      isLoading: isLoading ?? this.isLoading,
      config: config ?? this.config,
      errorMessage: errorMessage ?? this.errorMessage,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

class AlertaConfigViewModel extends Notifier<AlertaConfigState> {
  @override
  AlertaConfigState build() {
    Future.microtask(() => loadConfig());
    return const AlertaConfigState();
  }

  Future<void> loadConfig() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final useCase = ref.read(getAlertaConfigUseCaseProvider);
    final result = await useCase(NoParams());
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (config) => state = state.copyWith(isLoading: false, config: config),
    );
  }

  Future<bool> saveConfig(AlertaConfig config) async {
    state = state.copyWith(isSaving: true, errorMessage: null);
    final useCase = ref.read(updateAlertaConfigUseCaseProvider);
    final updated = config.copyWith(updatedAt: DateTime.now());
    final result = await useCase(updated);
    bool success = false;
    result.fold(
      (failure) => state = state.copyWith(isSaving: false, errorMessage: failure.message),
      (_) {
        state = state.copyWith(isSaving: false, config: updated);
        success = true;
      },
    );
    if (success) {
      if (updated.activado) {
        await registerPeriodicTask();
      } else {
        await cancelPeriodicTask();
      }
    }
    return success;
  }
}

final alertaConfigViewModelProvider = NotifierProvider<AlertaConfigViewModel, AlertaConfigState>(() {
  return AlertaConfigViewModel();
});
