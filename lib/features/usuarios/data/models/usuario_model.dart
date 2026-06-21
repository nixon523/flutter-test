import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/usuario.dart';

class UsuarioModel extends Usuario {
  const UsuarioModel({
    required super.idUsuario,
    required super.usuario,
    required super.contrasena,
    required super.idEmpresa,
    required super.idSucursal,
    required super.permisos,
  });

  factory UsuarioModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UsuarioModel(
      idUsuario: doc.id,
      usuario: data['usuario'] ?? '',
      contrasena: data['contrasena'] ?? '',
      idEmpresa: List<String>.from(data['idEmpresa'] ?? []),
      idSucursal: List<String>.from(data['idSucursal'] ?? []),
      permisos: List<String>.from(data['permisos'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'usuario': usuario,
      'contrasena': contrasena,
      'idEmpresa': idEmpresa,
      'idSucursal': idSucursal,
      'permisos': permisos,
    };
  }

  static UsuarioModel fromEntity(Usuario entity) {
    return UsuarioModel(
      idUsuario: entity.idUsuario,
      usuario: entity.usuario,
      contrasena: entity.contrasena,
      idEmpresa: entity.idEmpresa,
      idSucursal: entity.idSucursal,
      permisos: entity.permisos,
    );
  }
}
