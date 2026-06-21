import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/proveedor.dart';

abstract class ProveedorRepository {
  Future<Either<Failure, List<Proveedor>>> getProveedores();
  Future<Either<Failure, void>> createProveedor(Proveedor proveedor);
  Future<Either<Failure, void>> updateProveedor(Proveedor proveedor);
  Future<Either<Failure, void>> deleteProveedor(String id);
}
