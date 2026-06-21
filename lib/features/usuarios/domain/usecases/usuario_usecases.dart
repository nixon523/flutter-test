import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/usuario.dart';
import '../repositories/usuario_repository.dart';

class GetUsuariosUseCase implements UseCase<List<Usuario>, NoParams> {
  final UsuarioRepository repository;

  GetUsuariosUseCase(this.repository);

  @override
  Future<Either<Failure, List<Usuario>>> call(NoParams params) {
    return repository.getUsuarios();
  }
}

class CreateUsuarioUseCase implements UseCase<void, Usuario> {
  final UsuarioRepository repository;

  CreateUsuarioUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(Usuario params) {
    return repository.createUsuario(params);
  }
}

class UpdateUsuarioUseCase implements UseCase<void, Usuario> {
  final UsuarioRepository repository;

  UpdateUsuarioUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(Usuario params) {
    return repository.updateUsuario(params);
  }
}

class DeleteUsuarioUseCase implements UseCase<void, String> {
  final UsuarioRepository repository;

  DeleteUsuarioUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String params) {
    return repository.deleteUsuario(params);
  }
}
