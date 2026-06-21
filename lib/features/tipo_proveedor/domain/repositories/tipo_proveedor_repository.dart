import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/tipo_proveedor.dart';

abstract class TipoProveedorRepository {
  Future<Either<Failure, List<TipoProveedor>>> getTiposProveedor();
  Future<Either<Failure, void>> createTipoProveedor(TipoProveedor tipo);
  Future<Either<Failure, void>> updateTipoProveedor(TipoProveedor tipo);
  Future<Either<Failure, void>> deleteTipoProveedor(String id);
}
