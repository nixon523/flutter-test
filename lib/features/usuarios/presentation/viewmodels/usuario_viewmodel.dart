import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/usuario.dart';
import '../providers/usuario_providers.dart';
import '../../../../core/usecases/usecase.dart';

class UsuarioState {
  final bool isLoading;
  final List<Usuario> usuarios;
  final String? errorMessage;

  const UsuarioState({
    this.isLoading = false,
    this.usuarios = const [],
    this.errorMessage,
  });

  UsuarioState copyWith({
    bool? isLoading,
    List<Usuario>? usuarios,
    String? errorMessage,
  }) {
    return UsuarioState(
      isLoading: isLoading ?? this.isLoading,
      usuarios: usuarios ?? this.usuarios,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class UsuarioViewModel extends Notifier<UsuarioState> {
  @override
  UsuarioState build() {
    Future.microtask(() => loadUsuarios());
    return const UsuarioState();
  }

  Future<void> loadUsuarios() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final getUseCase = ref.read(getUsuariosUseCaseProvider);
    final result = await getUseCase(NoParams());

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (list) => state = state.copyWith(isLoading: false, usuarios: list),
    );
  }

  Future<void> addUsuario(Usuario usuario) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final createUseCase = ref.read(createUsuarioUseCaseProvider);
    final result = await createUseCase(usuario);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) {
        loadUsuarios();
      },
    );
  }

  Future<void> editUsuario(Usuario usuario) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final updateUseCase = ref.read(updateUsuarioUseCaseProvider);
    final result = await updateUseCase(usuario);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) {
        loadUsuarios();
      },
    );
  }

  Future<void> removeUsuario(String id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final deleteUseCase = ref.read(deleteUsuarioUseCaseProvider);
    final result = await deleteUseCase(id);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) {
        loadUsuarios();
      },
    );
  }
}

final usuarioViewModelProvider = NotifierProvider<UsuarioViewModel, UsuarioState>(() {
  return UsuarioViewModel();
});
