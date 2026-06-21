class Transferencia {
  final String id;
  final String idActivo;
  final String idSucursalOrigen;
  final String idSucursalDestino;
  final String nombreActivo;
  final String nombreSucursalOrigen;
  final String nombreSucursalDestino;
  final DateTime fechaTransferencia;
  final String idUsuario;
  final String? observaciones;

  const Transferencia({
    required this.id,
    required this.idActivo,
    required this.idSucursalOrigen,
    required this.idSucursalDestino,
    required this.nombreActivo,
    required this.nombreSucursalOrigen,
    required this.nombreSucursalDestino,
    required this.fechaTransferencia,
    required this.idUsuario,
    this.observaciones,
  });

  Transferencia copyWith({
    String? id,
    String? idActivo,
    String? idSucursalOrigen,
    String? idSucursalDestino,
    String? nombreActivo,
    String? nombreSucursalOrigen,
    String? nombreSucursalDestino,
    DateTime? fechaTransferencia,
    String? idUsuario,
    String? observaciones,
  }) {
    return Transferencia(
      id: id ?? this.id,
      idActivo: idActivo ?? this.idActivo,
      idSucursalOrigen: idSucursalOrigen ?? this.idSucursalOrigen,
      idSucursalDestino: idSucursalDestino ?? this.idSucursalDestino,
      nombreActivo: nombreActivo ?? this.nombreActivo,
      nombreSucursalOrigen: nombreSucursalOrigen ?? this.nombreSucursalOrigen,
      nombreSucursalDestino: nombreSucursalDestino ?? this.nombreSucursalDestino,
      fechaTransferencia: fechaTransferencia ?? this.fechaTransferencia,
      idUsuario: idUsuario ?? this.idUsuario,
      observaciones: observaciones ?? this.observaciones,
    );
  }
}
