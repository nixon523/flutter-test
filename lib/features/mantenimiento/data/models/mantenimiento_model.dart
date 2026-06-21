import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/mantenimiento.dart';

class MantenimientoModel extends Mantenimiento {
  const MantenimientoModel({
    required super.id,
    required super.idActivo,
    required super.idProveedor,
    required super.nombreProveedor,
    required super.tipoMantenimiento,
    required super.estado,
    required super.tiempoEjecucion,
    required super.costoReparacion,
    required super.fechaProgramada,
    super.fechaCierre,
    required super.idEmpresa,
    required super.idSucursal,
  });

  factory MantenimientoModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return MantenimientoModel(
      id: doc.id,
      idActivo: data['idActivo'] ?? '',
      idProveedor: data['idProveedor'] ?? '',
      nombreProveedor: data['nombreProveedor'] ?? '',
      tipoMantenimiento: data['tipoMantenimiento'] ?? 'Preventivo',
      estado: data['estado'] ?? 'Pendiente',
      tiempoEjecucion: (data['tiempoEjecucion'] as num?)?.toDouble() ?? 0.0,
      costoReparacion: (data['costoReparacion'] as num?)?.toDouble() ?? 0.0,
      fechaProgramada: (data['fechaProgramada'] as Timestamp?)?.toDate() ?? DateTime.now(),
      fechaCierre: (data['fechaCierre'] as Timestamp?)?.toDate(),
      idEmpresa: data['idEmpresa'] ?? '',
      idSucursal: data['idSucursal'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idActivo': idActivo,
      'idProveedor': idProveedor,
      'nombreProveedor': nombreProveedor,
      'tipoMantenimiento': tipoMantenimiento,
      'estado': estado,
      'tiempoEjecucion': tiempoEjecucion,
      'costoReparacion': costoReparacion,
      'fechaProgramada': Timestamp.fromDate(fechaProgramada),
      'fechaCierre': fechaCierre != null ? Timestamp.fromDate(fechaCierre!) : null,
      'idEmpresa': idEmpresa,
      'idSucursal': idSucursal,
    };
  }

  factory MantenimientoModel.fromEntity(Mantenimiento entity) {
    return MantenimientoModel(
      id: entity.id,
      idActivo: entity.idActivo,
      idProveedor: entity.idProveedor,
      nombreProveedor: entity.nombreProveedor,
      tipoMantenimiento: entity.tipoMantenimiento,
      estado: entity.estado,
      tiempoEjecucion: entity.tiempoEjecucion,
      costoReparacion: entity.costoReparacion,
      fechaProgramada: entity.fechaProgramada,
      fechaCierre: entity.fechaCierre,
      idEmpresa: entity.idEmpresa,
      idSucursal: entity.idSucursal,
    );
  }
}
