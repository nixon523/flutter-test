import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/usuario.dart';

abstract class UsuarioRepository {
  Future<Either<Failure, List<Usuario>>> getUsuarios();
  Future<Either<Failure, void>> createUsuario(Usuario usuario);
  Future<Either<Failure, void>> updateUsuario(Usuario usuario);
  Future<Either<Failure, void>> deleteUsuario(String id);
}
