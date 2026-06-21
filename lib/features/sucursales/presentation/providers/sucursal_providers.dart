import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/firestore_provider.dart';
import '../../data/datasources/sucursal_remote_data_source.dart';
import '../../data/repositories/sucursal_repository_impl.dart';
import '../../domain/repositories/sucursal_repository.dart';
import '../../domain/usecases/sucursal_usecases.dart';

final sucursalRemoteDataSourceProvider = Provider<SucursalRemoteDataSource>((ref) {
  return SucursalRemoteDataSourceImpl(ref.watch(firestoreProvider));
});

final sucursalRepositoryProvider = Provider<SucursalRepository>((ref) {
  return SucursalRepositoryImpl(ref.watch(sucursalRemoteDataSourceProvider));
});

final getSucursalesByEmpresaUseCaseProvider = Provider<GetSucursalesByEmpresaUseCase>((ref) {
  return GetSucursalesByEmpresaUseCase(ref.watch(sucursalRepositoryProvider));
});

final createSucursalUseCaseProvider = Provider<CreateSucursalUseCase>((ref) {
  return CreateSucursalUseCase(ref.watch(sucursalRepositoryProvider));
});

final updateSucursalUseCaseProvider = Provider<UpdateSucursalUseCase>((ref) {
  return UpdateSucursalUseCase(ref.watch(sucursalRepositoryProvider));
});

final deleteSucursalUseCaseProvider = Provider<DeleteSucursalUseCase>((ref) {
  return DeleteSucursalUseCase(ref.watch(sucursalRepositoryProvider));
});
