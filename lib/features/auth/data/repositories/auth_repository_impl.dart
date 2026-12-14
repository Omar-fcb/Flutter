import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_error_mapper.dart';

/// Uses [FirebaseAuth] only. No Firestore access, by spec (TP-AUTH).
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._auth);

  final FirebaseAuth _auth;

  @override
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final user = await _createUser(email: email, password: password);

    try {
      await user.updateDisplayName(fullName);
    } catch (_) {
      // The account exists but has no name: sign out, keep the account.
      await _trySignOut();
      throw const AuthFailure(displayNameFailureMessage);
    }

    return _toAppUser(user, fallbackName: fullName);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _toAppUser(_requireUser(credential));
    } on FirebaseAuthException catch (e) {
      throw mapFirebaseAuthException(e);
    }
  }

  Future<User> _createUser({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _requireUser(credential);
    } on FirebaseAuthException catch (e) {
      throw mapFirebaseAuthException(e);
    }
  }

  User _requireUser(UserCredential credential) =>
      credential.user ?? (throw const AuthFailure(genericAuthErrorMessage));

  Future<void> _trySignOut() async {
    try {
      await _auth.signOut();
    } catch (_) {
      // Best effort only: the original failure is the one to report.
    }
  }

  AppUser _toAppUser(User user, {String fallbackName = ''}) => AppUser(
    id: user.uid,
    email: user.email ?? '',
    displayName: user.displayName ?? fallbackName,
  );
}
