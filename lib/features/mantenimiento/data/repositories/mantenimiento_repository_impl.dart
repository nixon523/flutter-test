import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/mantenimiento.dart';
import '../../domain/repositories/mantenimiento_repository.dart';
import '../datasources/mantenimiento_remote_data_source.dart';
import '../models/mantenimiento_model.dart';

class MantenimientoRepositoryImpl implements MantenimientoRepository {
  final MantenimientoRemoteDataSource remoteDataSource;

  MantenimientoRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<Mantenimiento>>> getMantenimientosPorActivo(String idActivo) async {
    try {
      final list = await remoteDataSource.getMantenimientosPorActivo(idActivo);
      return Right(list);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Mantenimiento>>> getMantenimientos() async {
    try {
      final list = await remoteDataSource.getMantenimientos();
      return Right(list);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createMantenimiento(Mantenimiento mantenimiento) async {
    try {
      final model = MantenimientoModel.fromEntity(mantenimiento);
      await remoteDataSource.createMantenimiento(model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateMantenimiento(Mantenimiento mantenimiento) async {
    try {
      final model = MantenimientoModel.fromEntity(mantenimiento);
      await remoteDataSource.updateMantenimiento(model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMantenimiento(String id) async {
    try {
      await remoteDataSource.deleteMantenimiento(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
