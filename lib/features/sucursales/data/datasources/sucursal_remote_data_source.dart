import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/sucursal_model.dart';

abstract class SucursalRemoteDataSource {
  Future<List<SucursalModel>> getSucursalesByEmpresa(String idEmpresa);
  Future<void> createSucursal(SucursalModel sucursal);
  Future<void> updateSucursal(SucursalModel sucursal);
  Future<void> deleteSucursal(String id);
}

class SucursalRemoteDataSourceImpl implements SucursalRemoteDataSource {
  final FirebaseFirestore firestore;

  SucursalRemoteDataSourceImpl(this.firestore);

  @override
  Future<List<SucursalModel>> getSucursalesByEmpresa(String idEmpresa) async {
    final snapshot = await firestore
        .collection('sucursales')
        .where('idEmpresa', isEqualTo: idEmpresa)
        .get();
    return snapshot.docs.map((doc) => SucursalModel.fromFirestore(doc)).toList();
  }

  @override
  Future<void> createSucursal(SucursalModel sucursal) async {
    await firestore.collection('sucursales').add(sucursal.toJson());
  }

  @override
  Future<void> updateSucursal(SucursalModel sucursal) async {
    await firestore.collection('sucursales').doc(sucursal.id).update(sucursal.toJson());
  }

  @override
  Future<void> deleteSucursal(String id) async {
    await firestore.collection('sucursales').doc(id).delete();
  }
}
