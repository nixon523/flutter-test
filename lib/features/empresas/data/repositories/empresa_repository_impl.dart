import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/empresa.dart';
import '../../domain/repositories/empresa_repository.dart';
import '../datasources/empresa_remote_data_source.dart';
import '../models/empresa_model.dart';

class EmpresaRepositoryImpl implements EmpresaRepository {
  final EmpresaRemoteDataSource remoteDataSource;

  EmpresaRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<Empresa>>> getEmpresas() async {
    try {
      final remoteEmpresas = await remoteDataSource.getEmpresas();
      return Right(remoteEmpresas);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createEmpresa(Empresa empresa) async {
    try {
      final model = EmpresaModel.fromEntity(empresa);
      await remoteDataSource.createEmpresa(model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateEmpresa(Empresa empresa) async {
    try {
      final model = EmpresaModel.fromEntity(empresa);
      await remoteDataSource.updateEmpresa(model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteEmpresa(String id) async {
    try {
      await remoteDataSource.deleteEmpresa(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
