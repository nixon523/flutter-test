import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/estado_tipo_activo.dart';

class EstadoTipoActivoModel extends EstadoTipoActivo {
  const EstadoTipoActivoModel({
    required super.idActivo,
    required super.estado,
    required super.descripcion,
  });

  factory EstadoTipoActivoModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EstadoTipoActivoModel(
      idActivo: doc.id,
      estado: data['estado'] ?? 'HABILITADO',
      descripcion: data['descripcion'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'estado': estado,
      'descripcion': descripcion,
    };
  }

  factory EstadoTipoActivoModel.fromEntity(EstadoTipoActivo entity) {
    return EstadoTipoActivoModel(
      idActivo: entity.idActivo,
      estado: entity.estado,
      descripcion: entity.descripcion,
    );
  }
}
