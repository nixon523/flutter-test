import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/configuracion_alerta_model.dart';

abstract class AlertaConfigRemoteDataSource {
  Future<AlertaConfigModel> getConfig();
  Future<void> updateConfig(AlertaConfigModel model);
}

class AlertaConfigRemoteDataSourceImpl implements AlertaConfigRemoteDataSource {
  final FirebaseFirestore firestore;

  AlertaConfigRemoteDataSourceImpl(this.firestore);

  @override
  Future<AlertaConfigModel> getConfig() async {
    final doc = await firestore.collection('configuracion_alertas').doc('config').get();
    if (!doc.exists) {
      final defaultConfig = AlertaConfigModel(
        id: 'config',
        activado: false,
        intervaloValor: 15,
        intervaloUnidad: 'minutos',
        diasAnticipacion: 2,
        horaInicio: 8,
        horaFin: 20,
        updatedAt: DateTime.now(),
      );
      await firestore.collection('configuracion_alertas').doc('config').set(defaultConfig.toJson());
      return defaultConfig;
    }
    return AlertaConfigModel.fromFirestore(doc);
  }

  @override
  Future<void> updateConfig(AlertaConfigModel model) async {
    await firestore.collection('configuracion_alertas').doc('config').update(model.toJson());
  }
}
