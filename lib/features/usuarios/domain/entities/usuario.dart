class Usuario {
  final String idUsuario;
  final String usuario;
  final String contrasena;
  final List<String> idEmpresa;
  final List<String> idSucursal;
  final List<String> permisos;

  const Usuario({
    required this.idUsuario,
    required this.usuario,
    required this.contrasena,
    required this.idEmpresa,
    required this.idSucursal,
    required this.permisos,
  });

  bool hasPermission(String permiso) {
    return permisos.contains('ADMIN') || permisos.contains(permiso);
  }

  Usuario copyWith({
    String? idUsuario,
    String? usuario,
    String? contrasena,
    List<String>? idEmpresa,
    List<String>? idSucursal,
    List<String>? permisos,
  }) {
    return Usuario(
      idUsuario: idUsuario ?? this.idUsuario,
      usuario: usuario ?? this.usuario,
      contrasena: contrasena ?? this.contrasena,
      idEmpresa: idEmpresa ?? this.idEmpresa,
      idSucursal: idSucursal ?? this.idSucursal,
      permisos: permisos ?? this.permisos,
    );
  }
}

