import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/mantenimiento.dart';
import '../viewmodels/mantenimiento_viewmodel.dart';

class MantenimientoAlerta {
  final Mantenimiento job;
  final String titulo;
  final String mensaje;
  final bool esHoy;

  const MantenimientoAlerta({
    required this.job,
    required this.titulo,
    required this.mensaje,
    required this.esHoy,
  });
}

final mantenimientoAlertasProvider = Provider<List<MantenimientoAlerta>>((ref) {
  final maintenanceState = ref.watch(mantenimientoViewModelProvider);
  final now = DateTime.now();
  final todayStart = DateTime(now.year, now.month, now.day);
  
  final alerts = <MantenimientoAlerta>[];

  for (final job in maintenanceState.todosMantenimientos) {
    if (job.tipoMantenimiento == 'Preventivo' && job.estado != 'Finalizado') {
      final scheduled = job.fechaProgramada;
      final scheduledDateOnly = DateTime(scheduled.year, scheduled.month, scheduled.day);
      
      final differenceInDays = scheduledDateOnly.difference(todayStart).inDays;

      if (differenceInDays == 0) {
        alerts.add(
          MantenimientoAlerta(
            job: job,
            titulo: '¡Mantenimiento Hoy!',
            mensaje: 'El mantenimiento preventivo para el activo (ID: ${job.idActivo}) está programado para HOY.',
            esHoy: true,
          ),
        );
      } else if (differenceInDays > 0 && differenceInDays <= 3) {
        alerts.add(
          MantenimientoAlerta(
            job: job,
            titulo: 'Mantenimiento Próximo ($differenceInDays días)',
            mensaje: 'Mantenimiento preventivo programado para el activo (ID: ${job.idActivo}) vence en $differenceInDays días (${scheduled.toLocal().toString().split(' ')[0]}).',
            esHoy: false,
          ),
        );
      }
    }
  }

  return alerts;
});
