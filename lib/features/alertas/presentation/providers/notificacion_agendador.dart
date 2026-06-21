import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../../firebase_options.dart';

const String periodicTaskName = 'com.codigocorrecto.crud_firebase.check_mantenimiento_alertas';
const String periodicTaskTag = 'checkMantenimientoAlertas';

@pragma('vm:entry-point')
void notificacionCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

      final firestore = FirebaseFirestore.instance;
      final prefs = await SharedPreferences.getInstance();

      final configDoc = await firestore.collection('configuracion_alertas').doc('config').get();
      if (!configDoc.exists) return true;

      final data = configDoc.data()!;
      if (data['activado'] != true) return true;

      final intervaloValor = data['intervaloValor'] as int? ?? 15;
      final intervaloUnidad = data['intervaloUnidad'] as String? ?? 'minutos';
      final diasAnticipacion = data['diasAnticipacion'] as int? ?? 2;
      final horaInicio = data['horaInicio'] as int? ?? 8;
      final horaFin = data['horaFin'] as int? ?? 20;

      final now = DateTime.now();
      if (now.hour < horaInicio || now.hour >= horaFin) return true;

      final lastNotifyStr = prefs.getString('last_notification_time');
      if (lastNotifyStr != null) {
        final lastNotify = DateTime.parse(lastNotifyStr);
        final intervalMinutes = _getIntervalMinutes(intervaloValor, intervaloUnidad);
        if (now.difference(lastNotify).inMinutes < intervalMinutes) return true;
      }

      final snapshot = await firestore
          .collection('mantenimientos')
          .where('estado', whereIn: ['Pendiente', 'En Proceso'])
          .get();

      final todayKey = 'notified_${now.year}-${now.month}-${now.day}';
      final alreadyNotified = prefs.getStringList(todayKey) ?? [];
      bool sentAny = false;

      final fln = FlutterLocalNotificationsPlugin();
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);
      await fln.initialize(initSettings);

      for (final docSnapshot in snapshot.docs) {
        final docData = docSnapshot.data();
        final fechaProgramada = (docData['fechaProgramada'] as Timestamp).toDate();
        final idActivo = docData['idActivo'] as String;

        final diff = fechaProgramada.difference(now).inDays;
        if (diff >= 0 && diff <= diasAnticipacion) {
          final jobKey = docSnapshot.id;
          if (!alreadyNotified.contains(jobKey)) {
            String assetName = 'Activo #$idActivo';
            try {
              final assetDoc = await firestore.collection('activos').doc(idActivo).get();
              if (assetDoc.exists) {
                assetName = assetDoc.data()?['nombreDelActivo'] ?? assetName;
              }
            } catch (_) {}

            final titulo = diff == 0
                ? 'Mantenimiento HOY'
                : 'Mantenimiento en $diff día(s)';
            final cuerpo = '$assetName - Programado: ${fechaProgramada.toLocal().toString().split(' ')[0]}';

            await fln.show(
              docSnapshot.id.hashCode,
              titulo,
              cuerpo,
              const NotificationDetails(
                android: AndroidNotificationDetails(
                  'mantenimiento_alertas',
                  'Alertas de Mantenimiento',
                  channelDescription: 'Notificaciones de mantenimientos programados',
                  importance: Importance.high,
                  priority: Priority.high,
                ),
              ),
            );

            alreadyNotified.add(jobKey);
            sentAny = true;
          }
        }
      }

      if (sentAny) {
        await prefs.setStringList(todayKey, alreadyNotified);
        await prefs.setString('last_notification_time', now.toIso8601String());
      }
    } catch (_) {}

    return true;
  });
}

int _getIntervalMinutes(int valor, String unidad) {
  switch (unidad) {
    case 'minutos':
      return valor;
    case 'horas':
      return valor * 60;
    case 'dias':
      return valor * 24 * 60;
    default:
      return 15;
  }
}

Future<void> registerPeriodicTask() async {
  await Workmanager().registerPeriodicTask(
    periodicTaskName,
    periodicTaskTag,
    frequency: const Duration(minutes: 15),
  );
}

Future<void> cancelPeriodicTask() async {
  await Workmanager().cancelByUniqueName(periodicTaskName);
}
