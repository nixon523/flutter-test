class Proveedor {
  final String id;
  final String nombre;
  final String contacto;
  final String idTipoProveedor;
  final String idEmpresa;
  final List<String> idSucursal;

  const Proveedor({
    required this.id,
    required this.nombre,
    required this.contacto,
    required this.idTipoProveedor,
    required this.idEmpresa,
    required this.idSucursal,
  });

  Proveedor copyWith({
    String? id,
    String? nombre,
    String? contacto,
    String? idTipoProveedor,
    String? idEmpresa,
    List<String>? idSucursal,
  }) {
    return Proveedor(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      contacto: contacto ?? this.contacto,
      idTipoProveedor: idTipoProveedor ?? this.idTipoProveedor,
      idEmpresa: idEmpresa ?? this.idEmpresa,
      idSucursal: idSucursal ?? this.idSucursal,
    );
  }
}
