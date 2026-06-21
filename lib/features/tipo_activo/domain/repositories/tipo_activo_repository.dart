import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/tipo_activo.dart';

abstract class TipoActivoRepository {
  Future<Either<Failure, List<TipoActivo>>> getTiposActivos();
  Future<Either<Failure, void>> createTipoActivo(TipoActivo tipoActivo);
  Future<Either<Failure, void>> updateTipoActivo(TipoActivo tipoActivo);
  Future<Either<Failure, void>> deleteTipoActivo(String id);
}
