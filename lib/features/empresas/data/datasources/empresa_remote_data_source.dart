import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/empresa_model.dart';

abstract class EmpresaRemoteDataSource {
  Future<List<EmpresaModel>> getEmpresas();
  Future<void> createEmpresa(EmpresaModel empresa);
  Future<void> updateEmpresa(EmpresaModel empresa);
  Future<void> deleteEmpresa(String id);
}

class EmpresaRemoteDataSourceImpl implements EmpresaRemoteDataSource {
  final FirebaseFirestore firestore;

  EmpresaRemoteDataSourceImpl(this.firestore);

  @override
  Future<List<EmpresaModel>> getEmpresas() async {
    final snapshot = await firestore.collection('empresas').get();
    return snapshot.docs.map((doc) => EmpresaModel.fromFirestore(doc)).toList();
  }

  @override
  Future<void> createEmpresa(EmpresaModel empresa) async {
    await firestore.collection('empresas').add(empresa.toJson());
  }

  @override
  Future<void> updateEmpresa(EmpresaModel empresa) async {
    await firestore.collection('empresas').doc(empresa.id).update(empresa.toJson());
  }

  @override
  Future<void> deleteEmpresa(String id) async {
    await firestore.collection('empresas').doc(id).delete();
  }
}
