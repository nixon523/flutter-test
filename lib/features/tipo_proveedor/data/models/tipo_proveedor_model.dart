import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/tipo_proveedor.dart';

class TipoProveedorModel extends TipoProveedor {
  const TipoProveedorModel({
    required super.idTipoProveedor,
    required super.nombreTipoProveedor,
  });

  factory TipoProveedorModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return TipoProveedorModel(
      idTipoProveedor: doc.id,
      nombreTipoProveedor: data['nombreTipoProveedor'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombreTipoProveedor': nombreTipoProveedor,
    };
  }

  factory TipoProveedorModel.fromEntity(TipoProveedor entity) {
    return TipoProveedorModel(
      idTipoProveedor: entity.idTipoProveedor,
      nombreTipoProveedor: entity.nombreTipoProveedor,
    );
  }
}
