import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/empresa.dart';
import '../../../sucursales/domain/entities/sucursal.dart';
import '../providers/empresa_providers.dart';
import '../../../sucursales/presentation/providers/sucursal_providers.dart';
import '../../../../core/usecases/usecase.dart';

class EmpresaSucursalState {
  final bool isLoading;
  final List<Empresa> empresas;
  final List<Sucursal> sucursalesDeEmpresaSeleccionada;
  final String? idEmpresaSeleccionada;
  final String? errorMessage;

  const EmpresaSucursalState({
    this.isLoading = false,
    this.empresas = const [],
    this.sucursalesDeEmpresaSeleccionada = const [],
    this.idEmpresaSeleccionada,
    this.errorMessage,
  });

  EmpresaSucursalState copyWith({
    bool? isLoading,
    List<Empresa>? empresas,
    List<Sucursal>? sucursalesDeEmpresaSeleccionada,
    String? idEmpresaSeleccionada,
    String? errorMessage,
  }) {
    return EmpresaSucursalState(
      isLoading: isLoading ?? this.isLoading,
      empresas: empresas ?? this.empresas,
      sucursalesDeEmpresaSeleccionada: sucursalesDeEmpresaSeleccionada ?? this.sucursalesDeEmpresaSeleccionada,
      idEmpresaSeleccionada: idEmpresaSeleccionada ?? this.idEmpresaSeleccionada,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class EmpresaSucursalViewModel extends Notifier<EmpresaSucursalState> {
  @override
  EmpresaSucursalState build() {
    Future.microtask(() => loadEmpresas());
    return const EmpresaSucursalState();
  }

  Future<void> loadEmpresas() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final getEmpresas = ref.read(getEmpresasUseCaseProvider);
    final result = await getEmpresas(NoParams());

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (list) {
        state = state.copyWith(isLoading: false, empresas: list);
        if (list.isNotEmpty && state.idEmpresaSeleccionada == null) {
          selectEmpresa(list.first.id);
        }
      },
    );
  }

  Future<void> selectEmpresa(String idEmpresa) async {
    state = state.copyWith(idEmpresaSeleccionada: idEmpresa, isLoading: true, errorMessage: null);
    final getSucursales = ref.read(getSucursalesByEmpresaUseCaseProvider);
    final result = await getSucursales(idEmpresa);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (list) => state = state.copyWith(isLoading: false, sucursalesDeEmpresaSeleccionada: list),
    );
  }

  Future<void> addEmpresa(String nombre) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final createEmpresa = ref.read(createEmpresaUseCaseProvider);
    final result = await createEmpresa(Empresa(id: '', nombre: nombre));

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) => loadEmpresas(),
    );
  }

  Future<void> addSucursal(String nombre, String idEmpresa) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final createSucursal = ref.read(createSucursalUseCaseProvider);
    final result = await createSucursal(Sucursal(id: '', idEmpresa: idEmpresa, nombre: nombre));

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) => selectEmpresa(idEmpresa),
    );
  }

  Future<void> updateEmpresa(String id, String nombre) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final updateEmpresa = ref.read(updateEmpresaUseCaseProvider);
    final result = await updateEmpresa(Empresa(id: id, nombre: nombre));

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) => loadEmpresas(),
    );
  }

  Future<void> deleteEmpresa(String id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final deleteEmpresa = ref.read(deleteEmpresaUseCaseProvider);
    final result = await deleteEmpresa(id);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) => loadEmpresas(),
    );
  }

  Future<void> updateSucursal(String id, String nombre, String idEmpresa) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final updateSucursal = ref.read(updateSucursalUseCaseProvider);
    final result = await updateSucursal(Sucursal(id: id, idEmpresa: idEmpresa, nombre: nombre));

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) => selectEmpresa(idEmpresa),
    );
  }

  Future<void> deleteSucursal(String id, String idEmpresa) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final deleteSucursal = ref.read(deleteSucursalUseCaseProvider);
    final result = await deleteSucursal(id);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) => selectEmpresa(idEmpresa),
    );
  }
}

final empresaSucursalViewModelProvider = NotifierProvider<EmpresaSucursalViewModel, EmpresaSucursalState>(() {
  return EmpresaSucursalViewModel();
});
