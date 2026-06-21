class EstadoTipoActivo {
  final String idActivo;
  final String estado; // HABILITADO, INABILITADO, MANTENIMIENTO, DAÑADO, NO DISPONIBLE
  final String descripcion;

  const EstadoTipoActivo({
    required this.idActivo,
    required this.estado,
    required this.descripcion,
  });

  EstadoTipoActivo copyWith({
    String? idActivo,
    String? estado,
    String? descripcion,
  }) {
    return EstadoTipoActivo(
      idActivo: idActivo ?? this.idActivo,
      estado: estado ?? this.estado,
      descripcion: descripcion ?? this.descripcion,
    );
  }
}
