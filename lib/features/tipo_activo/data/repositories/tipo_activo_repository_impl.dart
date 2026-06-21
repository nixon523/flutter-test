import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/tipo_activo.dart';
import '../../domain/repositories/tipo_activo_repository.dart';
import '../datasources/tipo_activo_remote_data_source.dart';
import '../models/tipo_activo_model.dart';

class TipoActivoRepositoryImpl implements TipoActivoRepository {
  final TipoActivoRemoteDataSource remoteDataSource;

  TipoActivoRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<TipoActivo>>> getTiposActivos() async {
    try {
      final remoteTipos = await remoteDataSource.getTiposActivos();
      return Right(remoteTipos);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createTipoActivo(TipoActivo tipoActivo) async {
    try {
      final model = TipoActivoModel.fromEntity(tipoActivo);
      await remoteDataSource.createTipoActivo(model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateTipoActivo(TipoActivo tipoActivo) async {
    try {
      final model = TipoActivoModel.fromEntity(tipoActivo);
      await remoteDataSource.updateTipoActivo(model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTipoActivo(String id) async {
    try {
      await remoteDataSource.deleteTipoActivo(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
