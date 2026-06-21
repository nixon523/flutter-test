import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/providers/firestore_provider.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/transferencia.dart';
import '../../../activos/presentation/viewmodels/activo_viewmodel.dart';
import '../providers/transferencia_providers.dart';

class TransferenciaState {
  final bool isLoading;
  final List<Transferencia> transferencias;
  final String? errorMessage;

  const TransferenciaState({
    this.isLoading = false,
    this.transferencias = const [],
    this.errorMessage,
  });

  TransferenciaState copyWith({
    bool? isLoading,
    List<Transferencia>? transferencias,
    String? errorMessage,
  }) {
    return TransferenciaState(
      isLoading: isLoading ?? this.isLoading,
      transferencias: transferencias ?? this.transferencias,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class TransferenciaViewModel extends Notifier<TransferenciaState> {
  @override
  TransferenciaState build() {
    Future.microtask(() => loadTransferencias());
    return const TransferenciaState();
  }

  Future<void> loadTransferencias() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final getUseCase = ref.read(getTransferenciasUseCaseProvider);
    final result = await getUseCase(NoParams());

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (list) => state = state.copyWith(isLoading: false, transferencias: list),
    );
  }

  Future<void> createTransferencia({
    required String idActivo,
    required String idSucursalOrigen,
    required String idSucursalDestino,
    required String nombreActivo,
    required String nombreSucursalOrigen,
    required String nombreSucursalDestino,
    required String idUsuario,
    String? observaciones,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final firestore = ref.read(firestoreProvider);

      // 1. READ: get current activo data
      final activoRef = firestore.collection('activos').doc(idActivo);
      final activoSnapshot = await activoRef.get();
      if (!activoSnapshot.exists) {
        throw Exception('El activo no existe');
      }

      final activoData = activoSnapshot.data()!;
      final currentSucursales = List<String>.from(activoData['idSucursal'] ?? []);

      final updatedSucursales = currentSucursales
          .where((s) => s != idSucursalOrigen)
          .toList();
      if (!updatedSucursales.contains(idSucursalDestino)) {
        updatedSucursales.add(idSucursalDestino);
      }

      // 2. Atomic batch: update activo + create transferencia
      final batch = firestore.batch();
      final transferenciaRef = firestore.collection('transferencias').doc();
      final now = DateTime.now();

      batch.update(activoRef, {'idSucursal': updatedSucursales});
      batch.set(transferenciaRef, {
        'idActivo': idActivo,
        'idSucursalOrigen': idSucursalOrigen,
        'idSucursalDestino': idSucursalDestino,
        'nombreActivo': nombreActivo,
        'nombreSucursalOrigen': nombreSucursalOrigen,
        'nombreSucursalDestino': nombreSucursalDestino,
        'fechaTransferencia': Timestamp.fromDate(now),
        'idUsuario': idUsuario,
        'observaciones': observaciones,
      });

      await batch.commit();

      ref.read(activoViewModelProvider.notifier).loadActivos();
      loadTransferencias();
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

final transferenciaViewModelProvider =
    NotifierProvider<TransferenciaViewModel, TransferenciaState>(() {
  return TransferenciaViewModel();
});
