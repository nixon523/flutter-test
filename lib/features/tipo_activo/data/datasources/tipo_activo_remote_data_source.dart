import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/tipo_activo_model.dart';

abstract class TipoActivoRemoteDataSource {
  Future<List<TipoActivoModel>> getTiposActivos();
  Future<void> createTipoActivo(TipoActivoModel model);
  Future<void> updateTipoActivo(TipoActivoModel model);
  Future<void> deleteTipoActivo(String id);
}

class TipoActivoRemoteDataSourceImpl implements TipoActivoRemoteDataSource {
  final FirebaseFirestore firestore;

  TipoActivoRemoteDataSourceImpl(this.firestore);

  @override
  Future<List<TipoActivoModel>> getTiposActivos() async {
    final snapshot = await firestore.collection('tipoActivo').get();
    return snapshot.docs.map((doc) => TipoActivoModel.fromFirestore(doc)).toList();
  }

  @override
  Future<void> createTipoActivo(TipoActivoModel model) async {
    await firestore.collection('tipoActivo').add(model.toJson());
  }

  @override
  Future<void> updateTipoActivo(TipoActivoModel model) async {
    await firestore.collection('tipoActivo').doc(model.idTipoActivo).update(model.toJson());
  }

  @override
  Future<void> deleteTipoActivo(String id) async {
    await firestore.collection('tipoActivo').doc(id).delete();
  }
}
