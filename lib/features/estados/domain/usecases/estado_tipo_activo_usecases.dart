import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/estado_tipo_activo.dart';
import '../repositories/estado_tipo_activo_repository.dart';

class GetEstadosUseCase implements UseCase<List<EstadoTipoActivo>, NoParams> {
  final EstadoTipoActivoRepository repository;

  GetEstadosUseCase(this.repository);

  @override
  Future<Either<Failure, List<EstadoTipoActivo>>> call(NoParams params) {
    return repository.getEstados();
  }
}

class SaveEstadoUseCase implements UseCase<void, EstadoTipoActivo> {
  final EstadoTipoActivoRepository repository;

  SaveEstadoUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(EstadoTipoActivo params) {
    return repository.saveEstado(params);
  }
}

class GetEstadoByActivoUseCase implements UseCase<EstadoTipoActivo?, String> {
  final EstadoTipoActivoRepository repository;

  GetEstadoByActivoUseCase(this.repository);

  @override
  Future<Either<Failure, EstadoTipoActivo?>> call(String idActivo) {
    return repository.getEstadoByActivo(idActivo);
  }
}
