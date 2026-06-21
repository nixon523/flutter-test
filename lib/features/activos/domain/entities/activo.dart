class Activo {
  final String idActivo;
  final String idEmpresa;
  final List<String> idSucursal;
  final String nombreDelActivo;
  final String idTipoActivo;
  final String modelo;
  final String marca;
  final String descripcion;
  final String idEstadoActivo; // HABILITADO, INABILITADO, MANTENIMIENTO, DAÑADO, NO DISPONIBLE

  const Activo({
    required this.idActivo,
    required this.idEmpresa,
    required this.idSucursal,
    required this.nombreDelActivo,
    required this.idTipoActivo,
    required this.modelo,
    required this.marca,
    required this.descripcion,
    required this.idEstadoActivo,
  });

  Activo copyWith({
    String? idActivo,
    String? idEmpresa,
    List<String>? idSucursal,
    String? nombreDelActivo,
    String? idTipoActivo,
    String? modelo,
    String? marca,
    String? descripcion,
    String? idEstadoActivo,
  }) {
    return Activo(
      idActivo: idActivo ?? this.idActivo,
      idEmpresa: idEmpresa ?? this.idEmpresa,
      idSucursal: idSucursal ?? this.idSucursal,
      nombreDelActivo: nombreDelActivo ?? this.nombreDelActivo,
      idTipoActivo: idTipoActivo ?? this.idTipoActivo,
      modelo: modelo ?? this.modelo,
      marca: marca ?? this.marca,
      descripcion: descripcion ?? this.descripcion,
      idEstadoActivo: idEstadoActivo ?? this.idEstadoActivo,
    );
  }
}
