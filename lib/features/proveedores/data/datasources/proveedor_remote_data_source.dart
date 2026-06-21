import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/proveedor_model.dart';

abstract class ProveedorRemoteDataSource {
  Future<List<ProveedorModel>> getProveedores();
  Future<void> createProveedor(ProveedorModel model);
  Future<void> updateProveedor(ProveedorModel model);
  Future<void> deleteProveedor(String id);
}

class ProveedorRemoteDataSourceImpl implements ProveedorRemoteDataSource {
  final FirebaseFirestore firestore;

  ProveedorRemoteDataSourceImpl(this.firestore);

  @override
  Future<List<ProveedorModel>> getProveedores() async {
    final snapshot = await firestore.collection('proveedores').get();
    return snapshot.docs.map((doc) => ProveedorModel.fromFirestore(doc)).toList();
  }

  @override
  Future<void> createProveedor(ProveedorModel model) async {
    await firestore.collection('proveedores').add(model.toJson());
  }

  @override
  Future<void> updateProveedor(ProveedorModel model) async {
    await firestore.collection('proveedores').doc(model.id).update(model.toJson());
  }

  @override
  Future<void> deleteProveedor(String id) async {
    await firestore.collection('proveedores').doc(id).delete();
  }
}
