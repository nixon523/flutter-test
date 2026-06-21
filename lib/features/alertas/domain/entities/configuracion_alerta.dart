class AlertaConfig {
  final String id;
  final bool activado;
  final int intervaloValor;
  final String intervaloUnidad;
  final int diasAnticipacion;
  final int horaInicio;
  final int horaFin;
  final DateTime? ultimaEjecucion;
  final DateTime updatedAt;

  const AlertaConfig({
    required this.id,
    this.activado = false,
    this.intervaloValor = 15,
    this.intervaloUnidad = 'minutos',
    this.diasAnticipacion = 2,
    this.horaInicio = 8,
    this.horaFin = 20,
    this.ultimaEjecucion,
    required this.updatedAt,
  });

  AlertaConfig copyWith({
    String? id,
    bool? activado,
    int? intervaloValor,
    String? intervaloUnidad,
    int? diasAnticipacion,
    int? horaInicio,
    int? horaFin,
    DateTime? ultimaEjecucion,
    DateTime? updatedAt,
  }) {
    return AlertaConfig(
      id: id ?? this.id,
      activado: activado ?? this.activado,
      intervaloValor: intervaloValor ?? this.intervaloValor,
      intervaloUnidad: intervaloUnidad ?? this.intervaloUnidad,
      diasAnticipacion: diasAnticipacion ?? this.diasAnticipacion,
      horaInicio: horaInicio ?? this.horaInicio,
      horaFin: horaFin ?? this.horaFin,
      ultimaEjecucion: ultimaEjecucion ?? this.ultimaEjecucion,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
