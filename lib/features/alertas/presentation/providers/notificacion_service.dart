import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

Future<void> initNotifications() async {
  const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
  const initSettings = InitializationSettings(android: androidSettings);
  await flutterLocalNotificationsPlugin.initialize(initSettings);
}

Future<void> showNotificacion({
  required int id,
  required String titulo,
  required String cuerpo,
}) async {
  const androidDetails = AndroidNotificationDetails(
    'mantenimiento_alertas',
    'Alertas de Mantenimiento',
    channelDescription: 'Notificaciones de mantenimientos programados',
    importance: Importance.high,
    priority: Priority.high,
  );
  const details = NotificationDetails(android: androidDetails);
  await flutterLocalNotificationsPlugin.show(id, titulo, cuerpo, details);
}
