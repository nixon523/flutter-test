import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/tipo_proveedor.dart';
import '../repositories/tipo_proveedor_repository.dart';

class GetTiposProveedorUseCase implements UseCase<List<TipoProveedor>, NoParams> {
  final TipoProveedorRepository repository;

  GetTiposProveedorUseCase(this.repository);

  @override
  Future<Either<Failure, List<TipoProveedor>>> call(NoParams params) {
    return repository.getTiposProveedor();
  }
}

class CreateTipoProveedorUseCase implements UseCase<void, TipoProveedor> {
  final TipoProveedorRepository repository;

  CreateTipoProveedorUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(TipoProveedor params) {
    return repository.createTipoProveedor(params);
  }
}

class UpdateTipoProveedorUseCase implements UseCase<void, TipoProveedor> {
  final TipoProveedorRepository repository;

  UpdateTipoProveedorUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(TipoProveedor params) {
    return repository.updateTipoProveedor(params);
  }
}

class DeleteTipoProveedorUseCase implements UseCase<void, String> {
  final TipoProveedorRepository repository;

  DeleteTipoProveedorUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String params) {
    return repository.deleteTipoProveedor(params);
  }
}
