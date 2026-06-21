import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/firestore_provider.dart';
import '../../data/datasources/mantenimiento_remote_data_source.dart';
import '../../data/repositories/mantenimiento_repository_impl.dart';
import '../../domain/repositories/mantenimiento_repository.dart';
import '../../domain/usecases/mantenimiento_usecases.dart';

final mantenimientoRemoteDataSourceProvider = Provider<MantenimientoRemoteDataSource>((ref) {
  return MantenimientoRemoteDataSourceImpl(ref.watch(firestoreProvider));
});

final mantenimientoRepositoryProvider = Provider<MantenimientoRepository>((ref) {
  return MantenimientoRepositoryImpl(ref.watch(mantenimientoRemoteDataSourceProvider));
});

final getMantenimientosPorActivoUseCaseProvider = Provider<GetMantenimientosPorActivoUseCase>((ref) {
  return GetMantenimientosPorActivoUseCase(ref.watch(mantenimientoRepositoryProvider));
});

final getMantenimientosUseCaseProvider = Provider<GetMantenimientosUseCase>((ref) {
  return GetMantenimientosUseCase(ref.watch(mantenimientoRepositoryProvider));
});

final createMantenimientoUseCaseProvider = Provider<CreateMantenimientoUseCase>((ref) {
  return CreateMantenimientoUseCase(ref.watch(mantenimientoRepositoryProvider));
});

final updateMantenimientoUseCaseProvider = Provider<UpdateMantenimientoUseCase>((ref) {
  return UpdateMantenimientoUseCase(ref.watch(mantenimientoRepositoryProvider));
});

final deleteMantenimientoUseCaseProvider = Provider<DeleteMantenimientoUseCase>((ref) {
  return DeleteMantenimientoUseCase(ref.watch(mantenimientoRepositoryProvider));
});
