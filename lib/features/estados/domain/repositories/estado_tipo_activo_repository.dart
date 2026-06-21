import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/estado_tipo_activo.dart';

abstract class EstadoTipoActivoRepository {
  Future<Either<Failure, List<EstadoTipoActivo>>> getEstados();
  Future<Either<Failure, void>> saveEstado(EstadoTipoActivo estado);
  Future<Either<Failure, EstadoTipoActivo?>> getEstadoByActivo(String idActivo);
}
