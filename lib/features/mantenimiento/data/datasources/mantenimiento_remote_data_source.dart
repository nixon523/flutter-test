import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/mantenimiento_model.dart';

abstract class MantenimientoRemoteDataSource {
  Future<List<MantenimientoModel>> getMantenimientosPorActivo(String idActivo);
  Future<List<MantenimientoModel>> getMantenimientos();
  Future<void> createMantenimiento(MantenimientoModel model);
  Future<void> updateMantenimiento(MantenimientoModel model);
  Future<void> deleteMantenimiento(String id);
}

class MantenimientoRemoteDataSourceImpl implements MantenimientoRemoteDataSource {
  final FirebaseFirestore firestore;

  MantenimientoRemoteDataSourceImpl(this.firestore);

  @override
  Future<List<MantenimientoModel>> getMantenimientosPorActivo(String idActivo) async {
    final snapshot = await firestore
        .collection('mantenimientos')
        .where('idActivo', isEqualTo: idActivo)
        .get();
    return snapshot.docs.map((doc) => MantenimientoModel.fromFirestore(doc)).toList();
  }

  @override
  Future<List<MantenimientoModel>> getMantenimientos() async {
    final snapshot = await firestore.collection('mantenimientos').get();
    return snapshot.docs.map((doc) => MantenimientoModel.fromFirestore(doc)).toList();
  }

  @override
  Future<void> createMantenimiento(MantenimientoModel model) async {
    final batch = firestore.batch();
    
    // Create maintenance record
    final newRef = firestore.collection('mantenimientos').doc();
    batch.set(newRef, model.toJson());
    
    // Update asset status
    final assetRef = firestore.collection('activos').doc(model.idActivo);
    batch.update(assetRef, {'idEstadoActivo': 'MANTENIMIENTO'});
    
    await batch.commit();
  }

  @override
  Future<void> updateMantenimiento(MantenimientoModel model) async {
    await firestore.collection('mantenimientos').doc(model.id).update(model.toJson());
  }

  @override
  Future<void> deleteMantenimiento(String id) async {
    await firestore.collection('mantenimientos').doc(id).delete();
  }
}
