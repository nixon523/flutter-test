import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/mantenimiento.dart';
import '../providers/mantenimiento_providers.dart';
import '../../../activos/presentation/viewmodels/activo_viewmodel.dart';
import '../../../../core/usecases/usecase.dart';

class MantenimientoState {
  final bool isLoading;
  final List<Mantenimiento> mantenimientosActivo;
  final List<Mantenimiento> todosMantenimientos;
  final String? errorMessage;

  const MantenimientoState({
    this.isLoading = false,
    this.mantenimientosActivo = const [],
    this.todosMantenimientos = const [],
    this.errorMessage,
  });

  MantenimientoState copyWith({
    bool? isLoading,
    List<Mantenimiento>? mantenimientosActivo,
    List<Mantenimiento>? todosMantenimientos,
    String? errorMessage,
  }) {
    return MantenimientoState(
      isLoading: isLoading ?? this.isLoading,
      mantenimientosActivo: mantenimientosActivo ?? this.mantenimientosActivo,
      todosMantenimientos: todosMantenimientos ?? this.todosMantenimientos,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class MantenimientoViewModel extends Notifier<MantenimientoState> {
  @override
  MantenimientoState build() {
    Future.microtask(() => loadTodosMantenimientos());
    return const MantenimientoState();
  }

  Future<void> loadMantenimientosActivo(String idActivo) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final getUseCase = ref.read(getMantenimientosPorActivoUseCaseProvider);
    final result = await getUseCase(idActivo);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (list) => state = state.copyWith(isLoading: false, mantenimientosActivo: list),
    );
  }

  Future<void> loadTodosMantenimientos() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final getUseCase = ref.read(getMantenimientosUseCaseProvider);
    final result = await getUseCase(NoParams());

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (list) => state = state.copyWith(isLoading: false, todosMantenimientos: list),
    );
  }

  Future<void> addMantenimiento(Mantenimiento mant) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final createUseCase = ref.read(createMantenimientoUseCaseProvider);
    final result = await createUseCase(mant);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) {
        loadTodosMantenimientos();
        if (mant.idActivo.isNotEmpty) {
          loadMantenimientosActivo(mant.idActivo);
        }
        ref.read(activoViewModelProvider.notifier).loadActivos();
      },
    );
  }

  Future<void> editMantenimiento(Mantenimiento mant) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    DateTime? updatedFechaCierre = mant.fechaCierre;
    final isFinalizado = mant.estado == 'Finalizado';
    
    if (isFinalizado && updatedFechaCierre == null) {
      updatedFechaCierre = DateTime.now().toUtc();
    }

    final updated = mant.copyWith(fechaCierre: updatedFechaCierre);
    final updateUseCase = ref.read(updateMantenimientoUseCaseProvider);
    final result = await updateUseCase(updated);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) async {
        if (isFinalizado) {
          final activoState = ref.read(activoViewModelProvider);
          final index = activoState.activos.indexWhere((a) => a.idActivo == mant.idActivo);
          if (index != -1) {
            final activo = activoState.activos[index];
            final updatedActivo = activo.copyWith(idEstadoActivo: 'HABILITADO');
            await ref.read(activoViewModelProvider.notifier).editActivo(updatedActivo);
          }
        }
        
        loadTodosMantenimientos();
        if (mant.idActivo.isNotEmpty) {
          loadMantenimientosActivo(mant.idActivo);
        }
        ref.read(activoViewModelProvider.notifier).loadActivos();
      },
    );
  }

  Future<void> deleteMantenimiento(String id, String idActivo) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final deleteUseCase = ref.read(deleteMantenimientoUseCaseProvider);
    final result = await deleteUseCase(id);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) {
        loadTodosMantenimientos();
        if (idActivo.isNotEmpty) {
          loadMantenimientosActivo(idActivo);
        }
        ref.read(activoViewModelProvider.notifier).loadActivos();
      },
    );
  }
}

final mantenimientoViewModelProvider = NotifierProvider<MantenimientoViewModel, MantenimientoState>(() {
  return MantenimientoViewModel();
});
