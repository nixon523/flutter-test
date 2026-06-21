import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/sucursal.dart';
import '../repositories/sucursal_repository.dart';

class GetSucursalesByEmpresaUseCase implements UseCase<List<Sucursal>, String> {
  final SucursalRepository repository;

  GetSucursalesByEmpresaUseCase(this.repository);

  @override
  Future<Either<Failure, List<Sucursal>>> call(String idEmpresa) {
    return repository.getSucursalesByEmpresa(idEmpresa);
  }
}

class CreateSucursalUseCase implements UseCase<void, Sucursal> {
  final SucursalRepository repository;

  CreateSucursalUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(Sucursal params) {
    return repository.createSucursal(params);
  }
}

class UpdateSucursalUseCase implements UseCase<void, Sucursal> {
  final SucursalRepository repository;

  UpdateSucursalUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(Sucursal params) {
    return repository.updateSucursal(params);
  }
}

class DeleteSucursalUseCase implements UseCase<void, String> {
  final SucursalRepository repository;

  DeleteSucursalUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String params) {
    return repository.deleteSucursal(params);
  }
}
