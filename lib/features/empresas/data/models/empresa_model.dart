import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/empresa.dart';

class EmpresaModel extends Empresa {
  const EmpresaModel({
    required super.id,
    required super.nombre,
  });

  factory EmpresaModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EmpresaModel(
      id: doc.id,
      nombre: data['nombre'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
    };
  }

  factory EmpresaModel.fromEntity(Empresa empresa) {
    return EmpresaModel(
      id: empresa.id,
      nombre: empresa.nombre,
    );
  }
}
