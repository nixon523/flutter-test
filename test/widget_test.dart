import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:crud_firebase/main.dart';
import 'package:crud_firebase/core/error/failures.dart';

// Import entities and repositories to implement fakes
import 'package:crud_firebase/features/mantenimiento/domain/entities/mantenimiento.dart';
import 'package:crud_firebase/features/mantenimiento/domain/repositories/mantenimiento_repository.dart';
import 'package:crud_firebase/features/mantenimiento/presentation/providers/mantenimiento_providers.dart';

import 'package:crud_firebase/features/activos/domain/entities/activo.dart';
import 'package:crud_firebase/features/activos/domain/repositories/activo_repository.dart';
import 'package:crud_firebase/features/activos/presentation/providers/activo_providers.dart';

import 'package:crud_firebase/features/tipo_activo/domain/entities/tipo_activo.dart';
import 'package:crud_firebase/features/tipo_activo/domain/repositories/tipo_activo_repository.dart';
import 'package:crud_firebase/features/tipo_activo/presentation/providers/tipo_activo_providers.dart';

import 'package:crud_firebase/features/proveedores/domain/entities/proveedor.dart';
import 'package:crud_firebase/features/proveedores/domain/repositories/proveedor_repository.dart';
import 'package:crud_firebase/features/proveedores/presentation/providers/proveedor_providers.dart';

import 'package:crud_firebase/features/empresas/domain/entities/empresa.dart';
import 'package:crud_firebase/features/empresas/domain/repositories/empresa_repository.dart';
import 'package:crud_firebase/features/empresas/presentation/providers/empresa_providers.dart';

import 'package:crud_firebase/features/sucursales/domain/entities/sucursal.dart';
import 'package:crud_firebase/features/sucursales/domain/repositories/sucursal_repository.dart';
import 'package:crud_firebase/features/sucursales/presentation/providers/sucursal_providers.dart';

import 'package:crud_firebase/features/estados/domain/entities/estado_tipo_activo.dart';
import 'package:crud_firebase/features/estados/domain/repositories/estado_tipo_activo_repository.dart';
import 'package:crud_firebase/features/estados/presentation/providers/estado_providers.dart';

import 'package:crud_firebase/features/usuarios/domain/entities/usuario.dart';
import 'package:crud_firebase/features/usuarios/domain/repositories/usuario_repository.dart';
import 'package:crud_firebase/features/usuarios/presentation/providers/usuario_providers.dart';
import 'package:crud_firebase/features/usuarios/presentation/providers/auth_provider.dart';

class FakeMantenimientoRepository implements MantenimientoRepository {
  @override
  Future<Either<Failure, void>> createMantenimiento(Mantenimiento mant) async => right(null);
  @override
  Future<Either<Failure, void>> deleteMantenimiento(String id) async => right(null);
  @override
  Future<Either<Failure, List<Mantenimiento>>> getMantenimientos() async => right([]);
  @override
  Future<Either<Failure, List<Mantenimiento>>> getMantenimientosPorActivo(String idActivo) async => right([]);
  @override
  Future<Either<Failure, void>> updateMantenimiento(Mantenimiento mant) async => right(null);
}

class FakeActivoRepository implements ActivoRepository {
  @override
  Future<Either<Failure, void>> createActivo(Activo activo) async => right(null);
  @override
  Future<Either<Failure, void>> deleteActivo(String id) async => right(null);
  @override
  Future<Either<Failure, List<Activo>>> getActivos() async => right([]);
  @override
  Future<Either<Failure, void>> updateActivo(Activo activo) async => right(null);
}

class FakeTipoActivoRepository implements TipoActivoRepository {
  @override
  Future<Either<Failure, void>> createTipoActivo(TipoActivo tipoActivo) async => right(null);
  @override
  Future<Either<Failure, void>> deleteTipoActivo(String id) async => right(null);
  @override
  Future<Either<Failure, List<TipoActivo>>> getTiposActivos() async => right([]);
  @override
  Future<Either<Failure, void>> updateTipoActivo(TipoActivo tipoActivo) async => right(null);
}

class FakeProveedorRepository implements ProveedorRepository {
  @override
  Future<Either<Failure, void>> createProveedor(Proveedor proveedor) async => right(null);
  @override
  Future<Either<Failure, void>> deleteProveedor(String id) async => right(null);
  @override
  Future<Either<Failure, List<Proveedor>>> getProveedores() async => right([]);
  @override
  Future<Either<Failure, void>> updateProveedor(Proveedor proveedor) async => right(null);
}

class FakeEmpresaRepository implements EmpresaRepository {
  @override
  Future<Either<Failure, void>> createEmpresa(Empresa empresa) async => right(null);
  @override
  Future<Either<Failure, void>> deleteEmpresa(String id) async => right(null);
  @override
  Future<Either<Failure, List<Empresa>>> getEmpresas() async => right([]);
  @override
  Future<Either<Failure, void>> updateEmpresa(Empresa empresa) async => right(null);
}

class FakeSucursalRepository implements SucursalRepository {
  @override
  Future<Either<Failure, void>> createSucursal(Sucursal sucursal) async => right(null);
  @override
  Future<Either<Failure, void>> deleteSucursal(String id) async => right(null);
  @override
  Future<Either<Failure, List<Sucursal>>> getSucursalesByEmpresa(String idEmpresa) async => right([]);
  @override
  Future<Either<Failure, void>> updateSucursal(Sucursal sucursal) async => right(null);
}

class FakeEstadoTipoActivoRepository implements EstadoTipoActivoRepository {
  @override
  Future<Either<Failure, List<EstadoTipoActivo>>> getEstados() async => right([]);
  @override
  Future<Either<Failure, void>> saveEstado(EstadoTipoActivo estado) async => right(null);
  @override
  Future<Either<Failure, EstadoTipoActivo?>> getEstadoByActivo(String idActivo) async => right(null);
}

class FakeUsuarioRepository implements UsuarioRepository {
  @override
  Future<Either<Failure, void>> createUsuario(Usuario usuario) async => right(null);
  @override
  Future<Either<Failure, void>> deleteUsuario(String id) async => right(null);
  @override
  Future<Either<Failure, List<Usuario>>> getUsuarios() async => right([]);
  @override
  Future<Either<Failure, void>> updateUsuario(Usuario usuario) async => right(null);
}

void main() {
  testWidgets('App runs and renders menu smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mantenimientoRepositoryProvider.overrideWithValue(FakeMantenimientoRepository()),
          activoRepositoryProvider.overrideWithValue(FakeActivoRepository()),
          tipoActivoRepositoryProvider.overrideWithValue(FakeTipoActivoRepository()),
          proveedorRepositoryProvider.overrideWithValue(FakeProveedorRepository()),
          empresaRepositoryProvider.overrideWithValue(FakeEmpresaRepository()),
          sucursalRepositoryProvider.overrideWithValue(FakeSucursalRepository()),
          estadoTipoActivoRepositoryProvider.overrideWithValue(FakeEstadoTipoActivoRepository()),
          usuarioRepositoryProvider.overrideWithValue(FakeUsuarioRepository()),
          currentUserProvider.overrideWith((ref) => const Usuario(
            idUsuario: 'admin_mock',
            usuario: 'admin',
            contrasena: '1234',
            idEmpresa: [],
            idSucursal: [],
            permisos: ['ADMIN'],
          )),
        ],
        child: const CMMSApp(),
      ),
    );

    expect(find.text('CMMS Grupo Grec'), findsOneWidget);
  });
}
