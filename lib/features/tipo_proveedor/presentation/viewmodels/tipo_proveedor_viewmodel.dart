import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/tipo_proveedor.dart';
import '../providers/tipo_proveedor_providers.dart';

class TipoProveedorState {
  final bool isLoading;
  final List<TipoProveedor> tiposProveedor;
  final String? errorMessage;

  const TipoProveedorState({
    this.isLoading = false,
    this.tiposProveedor = const [],
    this.errorMessage,
  });

  TipoProveedorState copyWith({
    bool? isLoading,
    List<TipoProveedor>? tiposProveedor,
    String? errorMessage,
  }) {
    return TipoProveedorState(
      isLoading: isLoading ?? this.isLoading,
      tiposProveedor: tiposProveedor ?? this.tiposProveedor,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class TipoProveedorViewModel extends Notifier<TipoProveedorState> {
  @override
  TipoProveedorState build() {
    Future.microtask(() => loadTiposProveedor());
    return const TipoProveedorState();
  }

  Future<void> loadTiposProveedor() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final getUseCase = ref.read(getTiposProveedorUseCaseProvider);
    final result = await getUseCase(NoParams());

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (list) => state = state.copyWith(isLoading: false, tiposProveedor: list),
    );
  }

  Future<void> addTipoProveedor(TipoProveedor tipo) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final createUseCase = ref.read(createTipoProveedorUseCaseProvider);
    final result = await createUseCase(tipo);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) => loadTiposProveedor(),
    );
  }

  Future<void> editTipoProveedor(TipoProveedor tipo) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final updateUseCase = ref.read(updateTipoProveedorUseCaseProvider);
    final result = await updateUseCase(tipo);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) => loadTiposProveedor(),
    );
  }

  Future<void> removeTipoProveedor(String id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final deleteUseCase = ref.read(deleteTipoProveedorUseCaseProvider);
    final result = await deleteUseCase(id);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) => loadTiposProveedor(),
    );
  }
}

final tipoProveedorViewModelProvider =
    NotifierProvider<TipoProveedorViewModel, TipoProveedorState>(() {
  return TipoProveedorViewModel();
});
