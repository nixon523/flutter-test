import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/transferencia.dart';
import '../repositories/transferencia_repository.dart';

class GetTransferenciasUseCase implements UseCase<List<Transferencia>, NoParams> {
  final TransferenciaRepository repository;

  GetTransferenciasUseCase(this.repository);

  @override
  Future<Either<Failure, List<Transferencia>>> call(NoParams params) {
    return repository.getTransferencias();
  }
}

class CreateTransferenciaUseCase implements UseCase<void, Transferencia> {
  final TransferenciaRepository repository;

  CreateTransferenciaUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(Transferencia params) {
    return repository.createTransferencia(params);
  }
}
