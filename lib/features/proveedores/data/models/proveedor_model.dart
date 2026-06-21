import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/proveedor.dart';

class ProveedorModel extends Proveedor {
  const ProveedorModel({
    required super.id,
    required super.nombre,
    required super.contacto,
    required super.idTipoProveedor,
    required super.idEmpresa,
    required super.idSucursal,
  });

  factory ProveedorModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ProveedorModel(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      contacto: data['contacto'] ?? '',
      idTipoProveedor: data['idTipoProveedor'] ?? '',
      idEmpresa: data['idEmpresa'] ?? '',
      idSucursal: List<String>.from(data['idSucursal'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'contacto': contacto,
      'idTipoProveedor': idTipoProveedor,
      'idEmpresa': idEmpresa,
      'idSucursal': idSucursal,
    };
  }

  factory ProveedorModel.fromEntity(Proveedor entity) {
    return ProveedorModel(
      id: entity.id,
      nombre: entity.nombre,
      contacto: entity.contacto,
      idTipoProveedor: entity.idTipoProveedor,
      idEmpresa: entity.idEmpresa,
      idSucursal: entity.idSucursal,
    );
  }
}
