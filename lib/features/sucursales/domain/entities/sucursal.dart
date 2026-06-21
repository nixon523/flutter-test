class Sucursal {
  final String id;
  final String idEmpresa;
  final String nombre;

  const Sucursal({
    required this.id,
    required this.idEmpresa,
    required this.nombre,
  });

  Sucursal copyWith({
    String? id,
    String? idEmpresa,
    String? nombre,
  }) {
    return Sucursal(
      id: id ?? this.id,
      idEmpresa: idEmpresa ?? this.idEmpresa,
      nombre: nombre ?? this.nombre,
    );
  }
}
