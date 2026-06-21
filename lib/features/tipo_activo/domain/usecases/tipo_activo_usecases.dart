import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/tipo_activo.dart';
import '../repositories/tipo_activo_repository.dart';

class GetTiposActivosUseCase implements UseCase<List<TipoActivo>, NoParams> {
  final TipoActivoRepository repository;

  GetTiposActivosUseCase(this.repository);

  @override
  Future<Either<Failure, List<TipoActivo>>> call(NoParams params) {
    return repository.getTiposActivos();
  }
}

class CreateTipoActivoUseCase implements UseCase<void, TipoActivo> {
  final TipoActivoRepository repository;

  CreateTipoActivoUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(TipoActivo params) {
    return repository.createTipoActivo(params);
  }
}

class UpdateTipoActivoUseCase implements UseCase<void, TipoActivo> {
  final TipoActivoRepository repository;

  UpdateTipoActivoUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(TipoActivo params) {
    return repository.updateTipoActivo(params);
  }
}

class DeleteTipoActivoUseCase implements UseCase<void, String> {
  final TipoActivoRepository repository;

  DeleteTipoActivoUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String params) {
    return repository.deleteTipoActivo(params);
  }
}
