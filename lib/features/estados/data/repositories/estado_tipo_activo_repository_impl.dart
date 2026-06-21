import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/estado_tipo_activo.dart';
import '../../domain/repositories/estado_tipo_activo_repository.dart';
import '../datasources/estado_tipo_activo_remote_data_source.dart';
import '../models/estado_tipo_activo_model.dart';

class EstadoTipoActivoRepositoryImpl implements EstadoTipoActivoRepository {
  final EstadoTipoActivoRemoteDataSource remoteDataSource;

  EstadoTipoActivoRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<EstadoTipoActivo>>> getEstados() async {
    try {
      final remoteList = await remoteDataSource.getEstados();
      return Right(remoteList);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveEstado(EstadoTipoActivo estado) async {
    try {
      final model = EstadoTipoActivoModel.fromEntity(estado);
      await remoteDataSource.saveEstado(model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, EstadoTipoActivo?>> getEstadoByActivo(String idActivo) async {
    try {
      final remoteResult = await remoteDataSource.getEstadoByActivo(idActivo);
      return Right(remoteResult);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
