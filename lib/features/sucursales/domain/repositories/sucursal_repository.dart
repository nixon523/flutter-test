import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/sucursal.dart';

abstract class SucursalRepository {
  Future<Either<Failure, List<Sucursal>>> getSucursalesByEmpresa(String idEmpresa);
  Future<Either<Failure, void>> createSucursal(Sucursal sucursal);
  Future<Either<Failure, void>> updateSucursal(Sucursal sucursal);
  Future<Either<Failure, void>> deleteSucursal(String id);
}
