import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/tipo_activo.dart';
import '../providers/tipo_activo_providers.dart';

class TipoActivoState {
  final bool isLoading;
  final List<TipoActivo> tiposActivos;
  final String? errorMessage;

  const TipoActivoState({
    this.isLoading = false,
    this.tiposActivos = const [],
    this.errorMessage,
  });

  TipoActivoState copyWith({
    bool? isLoading,
    List<TipoActivo>? tiposActivos,
    String? errorMessage,
  }) {
    return TipoActivoState(
      isLoading: isLoading ?? this.isLoading,
      tiposActivos: tiposActivos ?? this.tiposActivos,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class TipoActivoViewModel extends Notifier<TipoActivoState> {
  @override
  TipoActivoState build() {
    Future.microtask(() => loadTiposActivos());
    return const TipoActivoState();
  }

  Future<void> loadTiposActivos() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    final getUseCase = ref.read(getTiposActivosUseCaseProvider);
    final result = await getUseCase(NoParams());

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (list) => state = state.copyWith(isLoading: false, tiposActivos: list),
    );
  }

  Future<void> addTipoActivo(String nombre, String descripcion, String idEmpresa, List<String> idSucursal) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    final entity = TipoActivo(
      idTipoActivo: '',
      nombreTipoActivo: nombre,
      descripcion: descripcion,
      idEmpresa: idEmpresa,
      idSucursal: idSucursal,
    );
    final createUseCase = ref.read(createTipoActivoUseCaseProvider);
    final result = await createUseCase(entity);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) {
        loadTiposActivos();
      },
    );
  }
}

final tipoActivoViewModelProvider = NotifierProvider<TipoActivoViewModel, TipoActivoState>(() {
  return TipoActivoViewModel();
});
