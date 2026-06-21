import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/firestore_provider.dart';
import '../../data/datasources/tipo_proveedor_remote_data_source.dart';
import '../../data/repositories/tipo_proveedor_repository_impl.dart';
import '../../domain/repositories/tipo_proveedor_repository.dart';
import '../../domain/usecases/tipo_proveedor_usecases.dart';

final tipoProveedorRemoteDataSourceProvider = Provider<TipoProveedorRemoteDataSource>((ref) {
  return TipoProveedorRemoteDataSourceImpl(ref.watch(firestoreProvider));
});

final tipoProveedorRepositoryProvider = Provider<TipoProveedorRepository>((ref) {
  return TipoProveedorRepositoryImpl(ref.watch(tipoProveedorRemoteDataSourceProvider));
});

final getTiposProveedorUseCaseProvider = Provider<GetTiposProveedorUseCase>((ref) {
  return GetTiposProveedorUseCase(ref.watch(tipoProveedorRepositoryProvider));
});

final createTipoProveedorUseCaseProvider = Provider<CreateTipoProveedorUseCase>((ref) {
  return CreateTipoProveedorUseCase(ref.watch(tipoProveedorRepositoryProvider));
});

final updateTipoProveedorUseCaseProvider = Provider<UpdateTipoProveedorUseCase>((ref) {
  return UpdateTipoProveedorUseCase(ref.watch(tipoProveedorRepositoryProvider));
});

final deleteTipoProveedorUseCaseProvider = Provider<DeleteTipoProveedorUseCase>((ref) {
  return DeleteTipoProveedorUseCase(ref.watch(tipoProveedorRepositoryProvider));
});
