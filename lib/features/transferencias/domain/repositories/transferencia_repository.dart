import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/transferencia.dart';

abstract class TransferenciaRepository {
  Future<Either<Failure, List<Transferencia>>> getTransferencias();
  Future<Either<Failure, void>> createTransferencia(Transferencia transferencia);
}
