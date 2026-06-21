import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/configuracion_alerta.dart';

class AlertaConfigModel extends AlertaConfig {
  const AlertaConfigModel({
    required super.id,
    required super.activado,
    required super.intervaloValor,
    required super.intervaloUnidad,
    required super.diasAnticipacion,
    required super.horaInicio,
    required super.horaFin,
    super.ultimaEjecucion,
    required super.updatedAt,
  });

  factory AlertaConfigModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AlertaConfigModel(
      id: doc.id,
      activado: data['activado'] ?? false,
      intervaloValor: data['intervaloValor'] ?? 15,
      intervaloUnidad: data['intervaloUnidad'] ?? 'minutos',
      diasAnticipacion: data['diasAnticipacion'] ?? 2,
      horaInicio: data['horaInicio'] ?? 8,
      horaFin: data['horaFin'] ?? 20,
      ultimaEjecucion: (data['ultimaEjecucion'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'activado': activado,
      'intervaloValor': intervaloValor,
      'intervaloUnidad': intervaloUnidad,
      'diasAnticipacion': diasAnticipacion,
      'horaInicio': horaInicio,
      'horaFin': horaFin,
      'ultimaEjecucion': ultimaEjecucion != null ? Timestamp.fromDate(ultimaEjecucion!) : null,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory AlertaConfigModel.fromEntity(AlertaConfig entity) {
    return AlertaConfigModel(
      id: entity.id,
      activado: entity.activado,
      intervaloValor: entity.intervaloValor,
      intervaloUnidad: entity.intervaloUnidad,
      diasAnticipacion: entity.diasAnticipacion,
      horaInicio: entity.horaInicio,
      horaFin: entity.horaFin,
      ultimaEjecucion: entity.ultimaEjecucion,
      updatedAt: entity.updatedAt,
    );
  }
}
