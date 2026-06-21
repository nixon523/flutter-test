import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/firestore_provider.dart';
import '../../data/datasources/transferencia_remote_data_source.dart';
import '../../data/repositories/transferencia_repository_impl.dart';
import '../../domain/repositories/transferencia_repository.dart';
import '../../domain/usecases/transferencia_usecases.dart';

final transferenciaRemoteDataSourceProvider = Provider<TransferenciaRemoteDataSource>((ref) {
  return TransferenciaRemoteDataSourceImpl(ref.watch(firestoreProvider));
});

final transferenciaRepositoryProvider = Provider<TransferenciaRepository>((ref) {
  return TransferenciaRepositoryImpl(ref.watch(transferenciaRemoteDataSourceProvider));
});

final getTransferenciasUseCaseProvider = Provider<GetTransferenciasUseCase>((ref) {
  return GetTransferenciasUseCase(ref.watch(transferenciaRepositoryProvider));
});

final createTransferenciaUseCaseProvider = Provider<CreateTransferenciaUseCase>((ref) {
  return CreateTransferenciaUseCase(ref.watch(transferenciaRepositoryProvider));
});
