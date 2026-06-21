import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/proveedor.dart';
import '../../domain/repositories/proveedor_repository.dart';
import '../datasources/proveedor_remote_data_source.dart';
import '../models/proveedor_model.dart';

class ProveedorRepositoryImpl implements ProveedorRepository {
  final ProveedorRemoteDataSource remoteDataSource;

  ProveedorRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<Proveedor>>> getProveedores() async {
    try {
      final list = await remoteDataSource.getProveedores();
      return Right(list);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createProveedor(Proveedor proveedor) async {
    try {
      final model = ProveedorModel.fromEntity(proveedor);
      await remoteDataSource.createProveedor(model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateProveedor(Proveedor proveedor) async {
    try {
      final model = ProveedorModel.fromEntity(proveedor);
      await remoteDataSource.updateProveedor(model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProveedor(String id) async {
    try {
      await remoteDataSource.deleteProveedor(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
