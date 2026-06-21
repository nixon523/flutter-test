import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/tipo_activo.dart';

class TipoActivoModel extends TipoActivo {
  const TipoActivoModel({
    required super.idTipoActivo,
    required super.nombreTipoActivo,
    required super.descripcion,
    required super.idEmpresa,
    required super.idSucursal,
  });

  factory TipoActivoModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return TipoActivoModel(
      idTipoActivo: doc.id,
      nombreTipoActivo: data['nombreTipoActivo'] ?? '',
      descripcion: data['descripcion'] ?? '',
      idEmpresa: data['idEmpresa'] ?? '',
      idSucursal: List<String>.from(data['idSucursal'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombreTipoActivo': nombreTipoActivo,
      'descripcion': descripcion,
      'idEmpresa': idEmpresa,
      'idSucursal': idSucursal,
    };
  }

  factory TipoActivoModel.fromEntity(TipoActivo entity) {
    return TipoActivoModel(
      idTipoActivo: entity.idTipoActivo,
      nombreTipoActivo: entity.nombreTipoActivo,
      descripcion: entity.descripcion,
      idEmpresa: entity.idEmpresa,
      idSucursal: entity.idSucursal,
    );
  }
}
