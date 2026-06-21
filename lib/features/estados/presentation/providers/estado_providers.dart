import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/firestore_provider.dart';
import '../../data/datasources/estado_tipo_activo_remote_data_source.dart';
import '../../data/repositories/estado_tipo_activo_repository_impl.dart';
import '../../domain/repositories/estado_tipo_activo_repository.dart';
import '../../domain/usecases/estado_tipo_activo_usecases.dart';

final estadoTipoActivoRemoteDataSourceProvider = Provider<EstadoTipoActivoRemoteDataSource>((ref) {
  return EstadoTipoActivoRemoteDataSourceImpl(ref.watch(firestoreProvider));
});

final estadoTipoActivoRepositoryProvider = Provider<EstadoTipoActivoRepository>((ref) {
  return EstadoTipoActivoRepositoryImpl(ref.watch(estadoTipoActivoRemoteDataSourceProvider));
});

final getEstadosUseCaseProvider = Provider<GetEstadosUseCase>((ref) {
  return GetEstadosUseCase(ref.watch(estadoTipoActivoRepositoryProvider));
});

final saveEstadoUseCaseProvider = Provider<SaveEstadoUseCase>((ref) {
  return SaveEstadoUseCase(ref.watch(estadoTipoActivoRepositoryProvider));
});

final getEstadoByActivoUseCaseProvider = Provider<GetEstadoByActivoUseCase>((ref) {
  return GetEstadoByActivoUseCase(ref.watch(estadoTipoActivoRepositoryProvider));
});
