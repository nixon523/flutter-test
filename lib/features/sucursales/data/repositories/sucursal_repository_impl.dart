import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/sucursal.dart';
import '../../domain/repositories/sucursal_repository.dart';
import '../datasources/sucursal_remote_data_source.dart';
import '../models/sucursal_model.dart';

class SucursalRepositoryImpl implements SucursalRepository {
  final SucursalRemoteDataSource remoteDataSource;

  SucursalRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<Sucursal>>> getSucursalesByEmpresa(String idEmpresa) async {
    try {
      final remoteSucursales = await remoteDataSource.getSucursalesByEmpresa(idEmpresa);
      return Right(remoteSucursales);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createSucursal(Sucursal sucursal) async {
    try {
      final model = SucursalModel.fromEntity(sucursal);
      await remoteDataSource.createSucursal(model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateSucursal(Sucursal sucursal) async {
    try {
      final model = SucursalModel.fromEntity(sucursal);
      await remoteDataSource.updateSucursal(model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteSucursal(String id) async {
    try {
      await remoteDataSource.deleteSucursal(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
