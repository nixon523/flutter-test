import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/firestore_provider.dart';
import '../../data/datasources/usuario_remote_data_source.dart';
import '../../data/repositories/usuario_repository_impl.dart';
import '../../domain/repositories/usuario_repository.dart';
import '../../domain/usecases/usuario_usecases.dart';

final usuarioRemoteDataSourceProvider = Provider<UsuarioRemoteDataSource>((ref) {
  return UsuarioRemoteDataSourceImpl(ref.watch(firestoreProvider));
});

final usuarioRepositoryProvider = Provider<UsuarioRepository>((ref) {
  return UsuarioRepositoryImpl(ref.watch(usuarioRemoteDataSourceProvider));
});

final getUsuariosUseCaseProvider = Provider<GetUsuariosUseCase>((ref) {
  return GetUsuariosUseCase(ref.watch(usuarioRepositoryProvider));
});

final createUsuarioUseCaseProvider = Provider<CreateUsuarioUseCase>((ref) {
  return CreateUsuarioUseCase(ref.watch(usuarioRepositoryProvider));
});

final updateUsuarioUseCaseProvider = Provider<UpdateUsuarioUseCase>((ref) {
  return UpdateUsuarioUseCase(ref.watch(usuarioRepositoryProvider));
});

final deleteUsuarioUseCaseProvider = Provider<DeleteUsuarioUseCase>((ref) {
  return DeleteUsuarioUseCase(ref.watch(usuarioRepositoryProvider));
});
