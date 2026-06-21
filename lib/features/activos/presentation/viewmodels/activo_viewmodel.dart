import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/activo.dart';
import '../providers/activo_providers.dart';
import '../../../estados/domain/entities/estado_tipo_activo.dart';
import '../../../estados/presentation/providers/estado_providers.dart';

class ActivoState {
  final bool isLoading;
  final List<Activo> activos;
  final String? errorMessage;

  const ActivoState({
    this.isLoading = false,
    this.activos = const [],
    this.errorMessage,
  });

  ActivoState copyWith({
    bool? isLoading,
    List<Activo>? activos,
    String? errorMessage,
  }) {
    return ActivoState(
      isLoading: isLoading ?? this.isLoading,
      activos: activos ?? this.activos,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class ActivoViewModel extends Notifier<ActivoState> {
  @override
  ActivoState build() {
    Future.microtask(() => loadActivos());
    return const ActivoState();
  }

  Future<void> loadActivos() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    final getUseCase = ref.read(getActivosUseCaseProvider);
    final result = await getUseCase(NoParams());

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (list) => state = state.copyWith(isLoading: false, activos: list),
    );
  }

  Future<void> addActivo(Activo activo) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    final createUseCase = ref.read(createActivoUseCaseProvider);
    final result = await createUseCase(activo);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) async {
        // Also save the initial status in 'estadosTipoActivos'
        final saveEstadoUseCase = ref.read(saveEstadoUseCaseProvider);
        await saveEstadoUseCase(EstadoTipoActivo(
          idActivo: activo.idActivo.isEmpty ? 'TEMP_ID' : activo.idActivo,
          estado: activo.idEstadoActivo,
          descripcion: 'Estado inicial del activo',
        ));
        loadActivos();
      },
    );
  }

  Future<void> editActivo(Activo activo) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    final updateUseCase = ref.read(updateActivoUseCaseProvider);
    final result = await updateUseCase(activo);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) async {
        // Update the status in 'estadosTipoActivos'
        final saveEstadoUseCase = ref.read(saveEstadoUseCaseProvider);
        await saveEstadoUseCase(EstadoTipoActivo(
          idActivo: activo.idActivo,
          estado: activo.idEstadoActivo,
          descripcion: 'Estado actualizado del activo',
        ));
        loadActivos();
      },
    );
  }

  Future<void> removeActivo(String id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    final deleteUseCase = ref.read(deleteActivoUseCaseProvider);
    final result = await deleteUseCase(id);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) => loadActivos(),
    );
  }
}

final activoViewModelProvider = NotifierProvider<ActivoViewModel, ActivoState>(() {
  return ActivoViewModel();
});
