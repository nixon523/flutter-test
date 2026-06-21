import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/firestore_provider.dart';
import '../../data/datasources/empresa_remote_data_source.dart';
import '../../data/repositories/empresa_repository_impl.dart';
import '../../domain/repositories/empresa_repository.dart';
import '../../domain/usecases/empresa_usecases.dart';

final empresaRemoteDataSourceProvider = Provider<EmpresaRemoteDataSource>((ref) {
  return EmpresaRemoteDataSourceImpl(ref.watch(firestoreProvider));
});

final empresaRepositoryProvider = Provider<EmpresaRepository>((ref) {
  return EmpresaRepositoryImpl(ref.watch(empresaRemoteDataSourceProvider));
});

final getEmpresasUseCaseProvider = Provider<GetEmpresasUseCase>((ref) {
  return GetEmpresasUseCase(ref.watch(empresaRepositoryProvider));
});

final createEmpresaUseCaseProvider = Provider<CreateEmpresaUseCase>((ref) {
  return CreateEmpresaUseCase(ref.watch(empresaRepositoryProvider));
});

final updateEmpresaUseCaseProvider = Provider<UpdateEmpresaUseCase>((ref) {
  return UpdateEmpresaUseCase(ref.watch(empresaRepositoryProvider));
});

final deleteEmpresaUseCaseProvider = Provider<DeleteEmpresaUseCase>((ref) {
  return DeleteEmpresaUseCase(ref.watch(empresaRepositoryProvider));
});
