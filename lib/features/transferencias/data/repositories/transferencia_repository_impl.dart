import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/transferencia.dart';
import '../../domain/repositories/transferencia_repository.dart';
import '../datasources/transferencia_remote_data_source.dart';
import '../models/transferencia_model.dart';

class TransferenciaRepositoryImpl implements TransferenciaRepository {
  final TransferenciaRemoteDataSource remoteDataSource;

  TransferenciaRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<Transferencia>>> getTransferencias() async {
    try {
      final list = await remoteDataSource.getTransferencias();
      return Right(list);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createTransferencia(Transferencia transferencia) async {
    try {
      final model = TransferenciaModel.fromEntity(transferencia);
      await remoteDataSource.createTransferencia(model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
