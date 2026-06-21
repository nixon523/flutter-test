import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/configuracion_alerta.dart';
import '../repositories/alerta_config_repository.dart';

class GetAlertaConfigUseCase implements UseCase<AlertaConfig, NoParams> {
  final AlertaConfigRepository repository;
  GetAlertaConfigUseCase(this.repository);

  @override
  Future<Either<Failure, AlertaConfig>> call(NoParams params) {
    return repository.getConfig();
  }
}

class UpdateAlertaConfigUseCase implements UseCase<void, AlertaConfig> {
  final AlertaConfigRepository repository;
  UpdateAlertaConfigUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(AlertaConfig params) {
    return repository.updateConfig(params);
  }
}
