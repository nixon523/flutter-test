import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/empresa.dart';
import '../repositories/empresa_repository.dart';

class GetEmpresasUseCase implements UseCase<List<Empresa>, NoParams> {
  final EmpresaRepository repository;

  GetEmpresasUseCase(this.repository);

  @override
  Future<Either<Failure, List<Empresa>>> call(NoParams params) {
    return repository.getEmpresas();
  }
}

class CreateEmpresaUseCase implements UseCase<void, Empresa> {
  final EmpresaRepository repository;

  CreateEmpresaUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(Empresa params) {
    return repository.createEmpresa(params);
  }
}

class UpdateEmpresaUseCase implements UseCase<void, Empresa> {
  final EmpresaRepository repository;

  UpdateEmpresaUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(Empresa params) {
    return repository.updateEmpresa(params);
  }
}

class DeleteEmpresaUseCase implements UseCase<void, String> {
  final EmpresaRepository repository;

  DeleteEmpresaUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String params) {
    return repository.deleteEmpresa(params);
  }
}
