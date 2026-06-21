import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/sucursal.dart';

class SucursalModel extends Sucursal {
  const SucursalModel({
    required super.id,
    required super.idEmpresa,
    required super.nombre,
  });

  factory SucursalModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SucursalModel(
      id: doc.id,
      idEmpresa: data['idEmpresa'] ?? '',
      nombre: data['nombre'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idEmpresa': idEmpresa,
      'nombre': nombre,
    };
  }

  factory SucursalModel.fromEntity(Sucursal sucursal) {
    return SucursalModel(
      id: sucursal.id,
      idEmpresa: sucursal.idEmpresa,
      nombre: sucursal.nombre,
    );
  }
}
