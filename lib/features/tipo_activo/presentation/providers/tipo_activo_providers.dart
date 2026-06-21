import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/firestore_provider.dart';
import '../../data/datasources/tipo_activo_remote_data_source.dart';
import '../../data/repositories/tipo_activo_repository_impl.dart';
import '../../domain/repositories/tipo_activo_repository.dart';
import '../../domain/usecases/tipo_activo_usecases.dart';

final tipoActivoRemoteDataSourceProvider = Provider<TipoActivoRemoteDataSource>((ref) {
  return TipoActivoRemoteDataSourceImpl(ref.watch(firestoreProvider));
});

final tipoActivoRepositoryProvider = Provider<TipoActivoRepository>((ref) {
  return TipoActivoRepositoryImpl(ref.watch(tipoActivoRemoteDataSourceProvider));
});

final getTiposActivosUseCaseProvider = Provider<GetTiposActivosUseCase>((ref) {
  return GetTiposActivosUseCase(ref.watch(tipoActivoRepositoryProvider));
});

final createTipoActivoUseCaseProvider = Provider<CreateTipoActivoUseCase>((ref) {
  return CreateTipoActivoUseCase(ref.watch(tipoActivoRepositoryProvider));
});

final updateTipoActivoUseCaseProvider = Provider<UpdateTipoActivoUseCase>((ref) {
  return UpdateTipoActivoUseCase(ref.watch(tipoActivoRepositoryProvider));
});

final deleteTipoActivoUseCaseProvider = Provider<DeleteTipoActivoUseCase>((ref) {
  return DeleteTipoActivoUseCase(ref.watch(tipoActivoRepositoryProvider));
});
