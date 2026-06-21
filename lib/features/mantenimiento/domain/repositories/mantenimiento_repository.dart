import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/mantenimiento.dart';

abstract class MantenimientoRepository {
  Future<Either<Failure, List<Mantenimiento>>> getMantenimientosPorActivo(String idActivo);
  Future<Either<Failure, List<Mantenimiento>>> getMantenimientos();
  Future<Either<Failure, void>> createMantenimiento(Mantenimiento mantenimiento);
  Future<Either<Failure, void>> updateMantenimiento(Mantenimiento mantenimiento);
  Future<Either<Failure, void>> deleteMantenimiento(String id);
}
