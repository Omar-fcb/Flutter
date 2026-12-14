import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/entities/app_user.dart';
import 'package:flutter_application_1/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/register_with_email.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late RegisterWithEmail registerWithEmail;

  const user = AppUser(id: 'uid', email: 'ada@mail.com', displayName: 'Ada');

  setUp(() {
    repository = MockAuthRepository();
    registerWithEmail = RegisterWithEmail(repository);
  });

  test('trims the name, normalizes the email and returns the user', () async {
    when(
      () => repository.register(
        fullName: any(named: 'fullName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => user);

    final result = await registerWithEmail(
      fullName: '  Ada  ',
      email: '  Ada@Mail.COM ',
      password: 'password1',
    );

    expect(result, user);
    verify(
      () => repository.register(
        fullName: 'Ada',
        email: 'ada@mail.com',
        password: 'password1',
      ),
    ).called(1);
  });

  test('propagates the repository failure', () {
    when(
      () => repository.register(
        fullName: any(named: 'fullName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AuthFailure('Cette adresse e-mail est déjà utilisée.'));

    expect(
      registerWithEmail(
        fullName: 'Ada',
        email: 'ada@mail.com',
        password: 'password1',
      ),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('throws ValidationFailure and never calls the repository', () async {
    await expectLater(
      registerWithEmail(
        fullName: 'A',
        email: 'ada@mail.com',
        password: 'password1',
      ),
      throwsA(isA<ValidationFailure>()),
    );
    await expectLater(
      registerWithEmail(
        fullName: 'Ada',
        email: 'not-an-email',
        password: 'password1',
      ),
      throwsA(isA<ValidationFailure>()),
    );
    await expectLater(
      registerWithEmail(
        fullName: 'Ada',
        email: 'ada@mail.com',
        password: 'short',
      ),
      throwsA(isA<ValidationFailure>()),
    );

    verifyZeroInteractions(repository);
  });
}
