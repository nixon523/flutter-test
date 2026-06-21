import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/tipo_proveedor_model.dart';

abstract class TipoProveedorRemoteDataSource {
  Future<List<TipoProveedorModel>> getTiposProveedor();
  Future<void> createTipoProveedor(TipoProveedorModel model);
  Future<void> updateTipoProveedor(TipoProveedorModel model);
  Future<void> deleteTipoProveedor(String id);
}

class TipoProveedorRemoteDataSourceImpl implements TipoProveedorRemoteDataSource {
  final FirebaseFirestore firestore;

  TipoProveedorRemoteDataSourceImpl(this.firestore);

  @override
  Future<List<TipoProveedorModel>> getTiposProveedor() async {
    final snapshot = await firestore.collection('tipo_proveedores').get();
    return snapshot.docs.map((doc) => TipoProveedorModel.fromFirestore(doc)).toList();
  }

  @override
  Future<void> createTipoProveedor(TipoProveedorModel model) async {
    await firestore.collection('tipo_proveedores').add(model.toJson());
  }

  @override
  Future<void> updateTipoProveedor(TipoProveedorModel model) async {
    await firestore.collection('tipo_proveedores').doc(model.idTipoProveedor).update(model.toJson());
  }

  @override
  Future<void> deleteTipoProveedor(String id) async {
    await firestore.collection('tipo_proveedores').doc(id).delete();
  }
}
