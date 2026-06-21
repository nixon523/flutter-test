import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/mantenimiento.dart';
import '../repositories/mantenimiento_repository.dart';

class GetMantenimientosPorActivoUseCase implements UseCase<List<Mantenimiento>, String> {
  final MantenimientoRepository repository;

  GetMantenimientosPorActivoUseCase(this.repository);

  @override
  Future<Either<Failure, List<Mantenimiento>>> call(String idActivo) {
    return repository.getMantenimientosPorActivo(idActivo);
  }
}

class GetMantenimientosUseCase implements UseCase<List<Mantenimiento>, NoParams> {
  final MantenimientoRepository repository;

  GetMantenimientosUseCase(this.repository);

  @override
  Future<Either<Failure, List<Mantenimiento>>> call(NoParams params) {
    return repository.getMantenimientos();
  }
}

class CreateMantenimientoUseCase implements UseCase<void, Mantenimiento> {
  final MantenimientoRepository repository;

  CreateMantenimientoUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(Mantenimiento params) {
    return repository.createMantenimiento(params);
  }
}

class UpdateMantenimientoUseCase implements UseCase<void, Mantenimiento> {
  final MantenimientoRepository repository;

  UpdateMantenimientoUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(Mantenimiento params) {
    return repository.updateMantenimiento(params);
  }
}

class DeleteMantenimientoUseCase implements UseCase<void, String> {
  final MantenimientoRepository repository;

  DeleteMantenimientoUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String params) {
    return repository.deleteMantenimiento(params);
  }
}
