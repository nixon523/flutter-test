import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/firestore_provider.dart';
import '../../data/datasources/proveedor_remote_data_source.dart';
import '../../data/repositories/proveedor_repository_impl.dart';
import '../../domain/repositories/proveedor_repository.dart';
import '../../domain/usecases/proveedor_usecases.dart';

final proveedorRemoteDataSourceProvider = Provider<ProveedorRemoteDataSource>((ref) {
  return ProveedorRemoteDataSourceImpl(ref.watch(firestoreProvider));
});

final proveedorRepositoryProvider = Provider<ProveedorRepository>((ref) {
  return ProveedorRepositoryImpl(ref.watch(proveedorRemoteDataSourceProvider));
});

final getProveedoresUseCaseProvider = Provider<GetProveedoresUseCase>((ref) {
  return GetProveedoresUseCase(ref.watch(proveedorRepositoryProvider));
});

final createProveedorUseCaseProvider = Provider<CreateProveedorUseCase>((ref) {
  return CreateProveedorUseCase(ref.watch(proveedorRepositoryProvider));
});

final updateProveedorUseCaseProvider = Provider<UpdateProveedorUseCase>((ref) {
  return UpdateProveedorUseCase(ref.watch(proveedorRepositoryProvider));
});

final deleteProveedorUseCaseProvider = Provider<DeleteProveedorUseCase>((ref) {
  return DeleteProveedorUseCase(ref.watch(proveedorRepositoryProvider));
});
