class Empresa {
  final String id;
  final String nombre;

  const Empresa({
    required this.id,
    required this.nombre,
  });

  Empresa copyWith({
    String? id,
    String? nombre,
  }) {
    return Empresa(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
    );
  }
}
