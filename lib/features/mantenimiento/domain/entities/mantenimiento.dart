class Mantenimiento {
  final String id;
  final String idActivo;
  final String idProveedor;
  final String nombreProveedor;
  final String tipoMantenimiento; // 'Preventivo' o 'Correctivo'
  final String estado; // 'Pendiente', 'En Proceso', 'Finalizado'
  final double tiempoEjecucion; // horas
  final double costoReparacion;
  final DateTime fechaProgramada;
  final DateTime? fechaCierre;
  final String idEmpresa;
  final String idSucursal;

  const Mantenimiento({
    required this.id,
    required this.idActivo,
    required this.idProveedor,
    required this.nombreProveedor,
    required this.tipoMantenimiento,
    required this.estado,
    required this.tiempoEjecucion,
    required this.costoReparacion,
    required this.fechaProgramada,
    this.fechaCierre,
    required this.idEmpresa,
    required this.idSucursal,
  });

  Mantenimiento copyWith({
    String? id,
    String? idActivo,
    String? idProveedor,
    String? nombreProveedor,
    String? tipoMantenimiento,
    String? estado,
    double? tiempoEjecucion,
    double? costoReparacion,
    DateTime? fechaProgramada,
    DateTime? fechaCierre,
    String? idEmpresa,
    String? idSucursal,
  }) {
    return Mantenimiento(
      id: id ?? this.id,
      idActivo: idActivo ?? this.idActivo,
      idProveedor: idProveedor ?? this.idProveedor,
      nombreProveedor: nombreProveedor ?? this.nombreProveedor,
      tipoMantenimiento: tipoMantenimiento ?? this.tipoMantenimiento,
      estado: estado ?? this.estado,
      tiempoEjecucion: tiempoEjecucion ?? this.tiempoEjecucion,
      costoReparacion: costoReparacion ?? this.costoReparacion,
      fechaProgramada: fechaProgramada ?? this.fechaProgramada,
      fechaCierre: fechaCierre ?? this.fechaCierre,
      idEmpresa: idEmpresa ?? this.idEmpresa,
      idSucursal: idSucursal ?? this.idSucursal,
    );
  }
}
