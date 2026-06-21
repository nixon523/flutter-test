import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/proveedor.dart';
import '../providers/proveedor_providers.dart';

class ProveedorState {
  final bool isLoading;
  final List<Proveedor> proveedores;
  final String? errorMessage;

  const ProveedorState({
    this.isLoading = false,
    this.proveedores = const [],
    this.errorMessage,
  });

  ProveedorState copyWith({
    bool? isLoading,
    List<Proveedor>? proveedores,
    String? errorMessage,
  }) {
    return ProveedorState(
      isLoading: isLoading ?? this.isLoading,
      proveedores: proveedores ?? this.proveedores,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class ProveedorViewModel extends Notifier<ProveedorState> {
  @override
  ProveedorState build() {
    Future.microtask(() => loadProveedores());
    return const ProveedorState();
  }

  Future<void> loadProveedores() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    final getUseCase = ref.read(getProveedoresUseCaseProvider);
    final result = await getUseCase(NoParams());

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (list) => state = state.copyWith(isLoading: false, proveedores: list),
    );
  }

  Future<void> addProveedor(Proveedor proveedor) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    final createUseCase = ref.read(createProveedorUseCaseProvider);
    final result = await createUseCase(proveedor);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) => loadProveedores(),
    );
  }

  Future<void> editProveedor(Proveedor proveedor) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    final updateUseCase = ref.read(updateProveedorUseCaseProvider);
    final result = await updateUseCase(proveedor);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) => loadProveedores(),
    );
  }

  Future<void> removeProveedor(String id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    final deleteUseCase = ref.read(deleteProveedorUseCaseProvider);
    final result = await deleteUseCase(id);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) => loadProveedores(),
    );
  }
}

final proveedorViewModelProvider = NotifierProvider<ProveedorViewModel, ProveedorState>(() {
  return ProveedorViewModel();
});
