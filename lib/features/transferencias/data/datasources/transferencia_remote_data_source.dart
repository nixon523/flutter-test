import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transferencia_model.dart';

abstract class TransferenciaRemoteDataSource {
  Future<List<TransferenciaModel>> getTransferencias();
  Future<void> createTransferencia(TransferenciaModel transferencia);
}

class TransferenciaRemoteDataSourceImpl implements TransferenciaRemoteDataSource {
  final FirebaseFirestore firestore;

  TransferenciaRemoteDataSourceImpl(this.firestore);

  @override
  Future<List<TransferenciaModel>> getTransferencias() async {
    final snapshot = await firestore
        .collection('transferencias')
        .orderBy('fechaTransferencia', descending: true)
        .get();
    return snapshot.docs.map((doc) => TransferenciaModel.fromFirestore(doc)).toList();
  }

  @override
  Future<void> createTransferencia(TransferenciaModel transferencia) async {
    await firestore.collection('transferencias').add(transferencia.toJson());
  }
}
