class TipoActivo {
  final String idTipoActivo;
  final String nombreTipoActivo;
  final String descripcion;
  final String idEmpresa;
  final List<String> idSucursal;

  const TipoActivo({
    required this.idTipoActivo,
    required this.nombreTipoActivo,
    required this.descripcion,
    required this.idEmpresa,
    required this.idSucursal,
  });

  TipoActivo copyWith({
    String? idTipoActivo,
    String? nombreTipoActivo,
    String? descripcion,
    String? idEmpresa,
    List<String>? idSucursal,
  }) {
    return TipoActivo(
      idTipoActivo: idTipoActivo ?? this.idTipoActivo,
      nombreTipoActivo: nombreTipoActivo ?? this.nombreTipoActivo,
      descripcion: descripcion ?? this.descripcion,
      idEmpresa: idEmpresa ?? this.idEmpresa,
      idSucursal: idSucursal ?? this.idSucursal,
    );
  }
}
