import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/firestore_provider.dart';
import '../../data/datasources/alerta_config_remote_datasource.dart';
import '../../data/repositories/alerta_config_repository_impl.dart';
import '../../domain/repositories/alerta_config_repository.dart';
import '../../domain/usecases/alerta_config_usecases.dart';

final alertaConfigRemoteDataSourceProvider = Provider<AlertaConfigRemoteDataSource>((ref) {
  return AlertaConfigRemoteDataSourceImpl(ref.watch(firestoreProvider));
});

final alertaConfigRepositoryProvider = Provider<AlertaConfigRepository>((ref) {
  return AlertaConfigRepositoryImpl(ref.watch(alertaConfigRemoteDataSourceProvider));
});

final getAlertaConfigUseCaseProvider = Provider<GetAlertaConfigUseCase>((ref) {
  return GetAlertaConfigUseCase(ref.watch(alertaConfigRepositoryProvider));
});

final updateAlertaConfigUseCaseProvider = Provider<UpdateAlertaConfigUseCase>((ref) {
  return UpdateAlertaConfigUseCase(ref.watch(alertaConfigRepositoryProvider));
});
