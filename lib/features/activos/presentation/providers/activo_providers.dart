import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/firestore_provider.dart';
import '../../data/datasources/activo_remote_data_source.dart';
import '../../data/repositories/activo_repository_impl.dart';
import '../../domain/repositories/activo_repository.dart';
import '../../domain/usecases/activo_usecases.dart';

final activoRemoteDataSourceProvider = Provider<ActivoRemoteDataSource>((ref) {
  return ActivoRemoteDataSourceImpl(ref.watch(firestoreProvider));
});

final activoRepositoryProvider = Provider<ActivoRepository>((ref) {
  return ActivoRepositoryImpl(ref.watch(activoRemoteDataSourceProvider));
});

final getActivosUseCaseProvider = Provider<GetActivosUseCase>((ref) {
  return GetActivosUseCase(ref.watch(activoRepositoryProvider));
});

final createActivoUseCaseProvider = Provider<CreateActivoUseCase>((ref) {
  return CreateActivoUseCase(ref.watch(activoRepositoryProvider));
});

final updateActivoUseCaseProvider = Provider<UpdateActivoUseCase>((ref) {
  return UpdateActivoUseCase(ref.watch(activoRepositoryProvider));
});

final deleteActivoUseCaseProvider = Provider<DeleteActivoUseCase>((ref) {
  return DeleteActivoUseCase(ref.watch(activoRepositoryProvider));
});
