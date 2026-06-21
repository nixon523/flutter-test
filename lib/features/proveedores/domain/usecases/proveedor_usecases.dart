import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/proveedor.dart';
import '../repositories/proveedor_repository.dart';

class GetProveedoresUseCase implements UseCase<List<Proveedor>, NoParams> {
  final ProveedorRepository repository;

  GetProveedoresUseCase(this.repository);

  @override
  Future<Either<Failure, List<Proveedor>>> call(NoParams params) {
    return repository.getProveedores();
  }
}

class CreateProveedorUseCase implements UseCase<void, Proveedor> {
  final ProveedorRepository repository;

  CreateProveedorUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(Proveedor params) {
    return repository.createProveedor(params);
  }
}

class UpdateProveedorUseCase implements UseCase<void, Proveedor> {
  final ProveedorRepository repository;

  UpdateProveedorUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(Proveedor params) {
    return repository.updateProveedor(params);
  }
}

class DeleteProveedorUseCase implements UseCase<void, String> {
  final ProveedorRepository repository;

  DeleteProveedorUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String params) {
    return repository.deleteProveedor(params);
  }
}
