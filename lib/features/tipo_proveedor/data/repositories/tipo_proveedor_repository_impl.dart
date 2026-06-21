import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/tipo_proveedor.dart';
import '../../domain/repositories/tipo_proveedor_repository.dart';
import '../datasources/tipo_proveedor_remote_data_source.dart';
import '../models/tipo_proveedor_model.dart';

class TipoProveedorRepositoryImpl implements TipoProveedorRepository {
  final TipoProveedorRemoteDataSource dataSource;

  TipoProveedorRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, List<TipoProveedor>>> getTiposProveedor() async {
    try {
      final result = await dataSource.getTiposProveedor();
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createTipoProveedor(TipoProveedor tipo) async {
    try {
      await dataSource.createTipoProveedor(TipoProveedorModel.fromEntity(tipo));
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateTipoProveedor(TipoProveedor tipo) async {
    try {
      await dataSource.updateTipoProveedor(TipoProveedorModel.fromEntity(tipo));
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTipoProveedor(String id) async {
    try {
      await dataSource.deleteTipoProveedor(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
