import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/transferencia.dart';

class TransferenciaModel extends Transferencia {
  const TransferenciaModel({
    required super.id,
    required super.idActivo,
    required super.idSucursalOrigen,
    required super.idSucursalDestino,
    required super.nombreActivo,
    required super.nombreSucursalOrigen,
    required super.nombreSucursalDestino,
    required super.fechaTransferencia,
    required super.idUsuario,
    super.observaciones,
  });

  factory TransferenciaModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TransferenciaModel(
      id: doc.id,
      idActivo: data['idActivo'] ?? '',
      idSucursalOrigen: data['idSucursalOrigen'] ?? '',
      idSucursalDestino: data['idSucursalDestino'] ?? '',
      nombreActivo: data['nombreActivo'] ?? '',
      nombreSucursalOrigen: data['nombreSucursalOrigen'] ?? '',
      nombreSucursalDestino: data['nombreSucursalDestino'] ?? '',
      fechaTransferencia: (data['fechaTransferencia'] as Timestamp?)?.toDate() ?? DateTime.now(),
      idUsuario: data['idUsuario'] ?? '',
      observaciones: data['observaciones'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idActivo': idActivo,
      'idSucursalOrigen': idSucursalOrigen,
      'idSucursalDestino': idSucursalDestino,
      'nombreActivo': nombreActivo,
      'nombreSucursalOrigen': nombreSucursalOrigen,
      'nombreSucursalDestino': nombreSucursalDestino,
      'fechaTransferencia': Timestamp.fromDate(fechaTransferencia),
      'idUsuario': idUsuario,
      'observaciones': observaciones,
    };
  }

  factory TransferenciaModel.fromEntity(Transferencia entity) {
    return TransferenciaModel(
      id: entity.id,
      idActivo: entity.idActivo,
      idSucursalOrigen: entity.idSucursalOrigen,
      idSucursalDestino: entity.idSucursalDestino,
      nombreActivo: entity.nombreActivo,
      nombreSucursalOrigen: entity.nombreSucursalOrigen,
      nombreSucursalDestino: entity.nombreSucursalDestino,
      fechaTransferencia: entity.fechaTransferencia,
      idUsuario: entity.idUsuario,
      observaciones: entity.observaciones,
    );
  }
}
