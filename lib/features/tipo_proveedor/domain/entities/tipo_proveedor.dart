class TipoProveedor {
  final String idTipoProveedor;
  final String nombreTipoProveedor;

  const TipoProveedor({
    required this.idTipoProveedor,
    required this.nombreTipoProveedor,
  });

  TipoProveedor copyWith({
    String? idTipoProveedor,
    String? nombreTipoProveedor,
  }) {
    return TipoProveedor(
      idTipoProveedor: idTipoProveedor ?? this.idTipoProveedor,
      nombreTipoProveedor: nombreTipoProveedor ?? this.nombreTipoProveedor,
    );
  }
}
