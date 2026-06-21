import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/activo.dart';

class ActivoModel extends Activo {
  const ActivoModel({
    required super.idActivo,
    required super.idEmpresa,
    required super.idSucursal,
    required super.nombreDelActivo,
    required super.idTipoActivo,
    required super.modelo,
    required super.marca,
    required super.descripcion,
    required super.idEstadoActivo,
  });

  factory ActivoModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ActivoModel(
      idActivo: doc.id,
      idEmpresa: data['idEmpresa'] ?? '',
      idSucursal: List<String>.from(data['idSucursal'] ?? []),
      nombreDelActivo: data['nombreDelActivo'] ?? '',
      idTipoActivo: data['idTipoActivo'] ?? '',
      modelo: data['modelo'] ?? '',
      marca: data['marca'] ?? '',
      descripcion: data['descripcion'] ?? '',
      idEstadoActivo: data['idEstadoActivo'] ?? 'HABILITADO',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idEmpresa': idEmpresa,
      'idSucursal': idSucursal,
      'nombreDelActivo': nombreDelActivo,
      'idTipoActivo': idTipoActivo,
      'modelo': modelo,
      'marca': marca,
      'descripcion': descripcion,
      'idEstadoActivo': idEstadoActivo,
    };
  }

  factory ActivoModel.fromEntity(Activo entity) {
    return ActivoModel(
      idActivo: entity.idActivo,
      idEmpresa: entity.idEmpresa,
      idSucursal: entity.idSucursal,
      nombreDelActivo: entity.nombreDelActivo,
      idTipoActivo: entity.idTipoActivo,
      modelo: entity.modelo,
      marca: entity.marca,
      descripcion: entity.descripcion,
      idEstadoActivo: entity.idEstadoActivo,
    );
  }
}
