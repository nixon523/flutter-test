import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/activo_model.dart';

abstract class ActivoRemoteDataSource {
  Future<List<ActivoModel>> getActivos();
  Future<void> createActivo(ActivoModel model);
  Future<void> updateActivo(ActivoModel model);
  Future<void> deleteActivo(String id);
}

class ActivoRemoteDataSourceImpl implements ActivoRemoteDataSource {
  final FirebaseFirestore firestore;

  ActivoRemoteDataSourceImpl(this.firestore);

  @override
  Future<List<ActivoModel>> getActivos() async {
    final snapshot = await firestore.collection('activos').get();
    return snapshot.docs.map((doc) => ActivoModel.fromFirestore(doc)).toList();
  }

  @override
  Future<void> createActivo(ActivoModel model) async {
    await firestore.collection('activos').add(model.toJson());
  }

  @override
  Future<void> updateActivo(ActivoModel model) async {
    await firestore.collection('activos').doc(model.idActivo).update(model.toJson());
  }

  @override
  Future<void> deleteActivo(String id) async {
    await firestore.collection('activos').doc(id).delete();
  }
}
