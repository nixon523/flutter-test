import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/estado_tipo_activo_model.dart';

abstract class EstadoTipoActivoRemoteDataSource {
  Future<List<EstadoTipoActivoModel>> getEstados();
  Future<void> saveEstado(EstadoTipoActivoModel model);
  Future<EstadoTipoActivoModel?> getEstadoByActivo(String idActivo);
}

class EstadoTipoActivoRemoteDataSourceImpl implements EstadoTipoActivoRemoteDataSource {
  final FirebaseFirestore firestore;

  EstadoTipoActivoRemoteDataSourceImpl(this.firestore);

  @override
  Future<List<EstadoTipoActivoModel>> getEstados() async {
    final snapshot = await firestore.collection('estadosTipoActivos').get();
    return snapshot.docs.map((doc) => EstadoTipoActivoModel.fromFirestore(doc)).toList();
  }

  @override
  Future<void> saveEstado(EstadoTipoActivoModel model) async {
    await firestore.collection('estadosTipoActivos').doc(model.idActivo).set(model.toJson());
  }

  @override
  Future<EstadoTipoActivoModel?> getEstadoByActivo(String idActivo) async {
    final doc = await firestore.collection('estadosTipoActivos').doc(idActivo).get();
    if (doc.exists) {
      return EstadoTipoActivoModel.fromFirestore(doc);
    }
    return null;
  }
}
