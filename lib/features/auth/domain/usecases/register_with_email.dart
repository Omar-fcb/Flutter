import '../../../../core/error/failure.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

class RegisterWithEmail {
  const RegisterWithEmail(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final name = fullName.trim();
    final normalizedEmail = email.trim().toLowerCase();

    final error =
        AuthValidators.fullName(name) ??
        AuthValidators.email(normalizedEmail) ??
        AuthValidators.signupPassword(password);
    if (error != null) throw ValidationFailure(error);

    return _repository.register(
      fullName: name,
      email: normalizedEmail,
      password: password,
    );
  }
}
