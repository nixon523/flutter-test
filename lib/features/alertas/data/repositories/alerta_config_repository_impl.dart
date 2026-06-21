import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/configuracion_alerta.dart';
import '../../domain/repositories/alerta_config_repository.dart';
import '../datasources/alerta_config_remote_datasource.dart';
import '../models/configuracion_alerta_model.dart';

class AlertaConfigRepositoryImpl implements AlertaConfigRepository {
  final AlertaConfigRemoteDataSource remoteDataSource;

  AlertaConfigRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, AlertaConfig>> getConfig() async {
    try {
      final config = await remoteDataSource.getConfig();
      return Right(config);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateConfig(AlertaConfig config) async {
    try {
      final model = AlertaConfigModel.fromEntity(config);
      await remoteDataSource.updateConfig(model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
