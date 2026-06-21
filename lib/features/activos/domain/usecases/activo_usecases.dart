import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/activo.dart';
import '../repositories/activo_repository.dart';

class GetActivosUseCase implements UseCase<List<Activo>, NoParams> {
  final ActivoRepository repository;

  GetActivosUseCase(this.repository);

  @override
  Future<Either<Failure, List<Activo>>> call(NoParams params) {
    return repository.getActivos();
  }
}

class CreateActivoUseCase implements UseCase<void, Activo> {
  final ActivoRepository repository;

  CreateActivoUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(Activo params) {
    return repository.createActivo(params);
  }
}

class UpdateActivoUseCase implements UseCase<void, Activo> {
  final ActivoRepository repository;

  UpdateActivoUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(Activo params) {
    return repository.updateActivo(params);
  }
}

class DeleteActivoUseCase implements UseCase<void, String> {
  final ActivoRepository repository;

  DeleteActivoUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String params) {
    return repository.deleteActivo(params);
  }
}
