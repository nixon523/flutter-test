import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/configuracion_alerta.dart';

abstract class AlertaConfigRepository {
  Future<Either<Failure, AlertaConfig>> getConfig();
  Future<Either<Failure, void>> updateConfig(AlertaConfig config);
}
