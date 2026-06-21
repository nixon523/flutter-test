import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/activo.dart';

abstract class ActivoRepository {
  Future<Either<Failure, List<Activo>>> getActivos();
  Future<Either<Failure, void>> createActivo(Activo activo);
  Future<Either<Failure, void>> updateActivo(Activo activo);
  Future<Either<Failure, void>> deleteActivo(String id);
}
