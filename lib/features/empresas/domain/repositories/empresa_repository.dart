import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/empresa.dart';

abstract class EmpresaRepository {
  Future<Either<Failure, List<Empresa>>> getEmpresas();
  Future<Either<Failure, void>> createEmpresa(Empresa empresa);
  Future<Either<Failure, void>> updateEmpresa(Empresa empresa);
  Future<Either<Failure, void>> deleteEmpresa(String id);
}
