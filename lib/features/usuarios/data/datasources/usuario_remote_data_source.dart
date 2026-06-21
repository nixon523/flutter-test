import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/usuario_model.dart';

abstract class UsuarioRemoteDataSource {
  Future<List<UsuarioModel>> getUsuarios();
  Future<void> createUsuario(UsuarioModel usuario);
  Future<void> updateUsuario(UsuarioModel usuario);
  Future<void> deleteUsuario(String id);
}

class UsuarioRemoteDataSourceImpl implements UsuarioRemoteDataSource {
  final FirebaseFirestore firestore;

  UsuarioRemoteDataSourceImpl(this.firestore);

  CollectionReference get _collection => firestore.collection('usuarios');

  @override
  Future<List<UsuarioModel>> getUsuarios() async {
    final snapshot = await _collection.get();
    return snapshot.docs.map((doc) => UsuarioModel.fromFirestore(doc)).toList();
  }

  @override
  Future<void> createUsuario(UsuarioModel usuario) async {
    await _collection.add(usuario.toJson());
  }

  @override
  Future<void> updateUsuario(UsuarioModel usuario) async {
    await _collection.doc(usuario.idUsuario).update(usuario.toJson());
  }

  @override
  Future<void> deleteUsuario(String id) async {
    await _collection.doc(id).delete();
  }
}
