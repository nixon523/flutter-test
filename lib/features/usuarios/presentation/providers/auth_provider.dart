import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/usuario.dart';
import '../../data/models/usuario_model.dart';
import '../../../../core/providers/firestore_provider.dart';

final currentUserProvider = StateProvider<Usuario?>((ref) => null);

final authServiceProvider = Provider((ref) {
  final firestore = ref.watch(firestoreProvider);
  return AuthService(firestore, ref);
});

class AuthService {
  final FirebaseFirestore _firestore;
  final Ref _ref;

  AuthService(this._firestore, this._ref);

  Future<Either<Failure, Usuario>> login(String username, String password) async {
    try {
      final query = await _firestore
          .collection('usuarios')
          .where('usuario', isEqualTo: username)
          .where('contrasena', isEqualTo: password)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        return Left(ServerFailure('Usuario o contraseña incorrectos'));
      }

      final user = UsuarioModel.fromFirestore(query.docs.first);
      _ref.read(currentUserProvider.notifier).state = user;
      return Right(user);
    } catch (e) {
      return Left(ServerFailure('Error de servidor: ${e.toString()}'));
    }
  }

  void logout() {
    _ref.read(currentUserProvider.notifier).state = null;
  }
}
