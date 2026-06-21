import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/activo.dart';
import '../../domain/repositories/activo_repository.dart';
import '../datasources/activo_remote_data_source.dart';
import '../models/activo_model.dart';

class ActivoRepositoryImpl implements ActivoRepository {
  final ActivoRemoteDataSource remoteDataSource;

  ActivoRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<Activo>>> getActivos() async {
    try {
      final list = await remoteDataSource.getActivos();
      return Right(list);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createActivo(Activo activo) async {
    try {
      final model = ActivoModel.fromEntity(activo);
      await remoteDataSource.createActivo(model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateActivo(Activo activo) async {
    try {
      final model = ActivoModel.fromEntity(activo);
      await remoteDataSource.updateActivo(model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteActivo(String id) async {
    try {
      await remoteDataSource.deleteActivo(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
