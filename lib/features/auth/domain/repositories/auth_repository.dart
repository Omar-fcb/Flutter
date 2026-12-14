import '../entities/app_user.dart';

abstract interface class AuthRepository {
  /// Creates the account, then stores [fullName] as the user's display name.
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<AppUser> signIn({required String email, required String password});
}
