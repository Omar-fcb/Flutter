import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/entities/app_user.dart';
import 'package:flutter_application_1/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignInWithEmail signInWithEmail;

  const user = AppUser(id: 'uid', email: 'ada@mail.com', displayName: 'Ada');

  setUp(() {
    repository = MockAuthRepository();
    signInWithEmail = SignInWithEmail(repository);
  });

  test('normalizes the email and returns the user', () async {
    when(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => user);

    final result = await signInWithEmail(
      email: ' Ada@Mail.com ',
      password: 'x',
    );

    expect(result, user);
    verify(() => repository.signIn(email: 'ada@mail.com', password: 'x'))
        .called(1);
  });

  test('propagates the repository failure', () {
    when(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AuthFailure('Adresse e-mail ou mot de passe incorrect.'));

    expect(
      signInWithEmail(email: 'ada@mail.com', password: 'wrong'),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('throws ValidationFailure for bad input without any request', () async {
    await expectLater(
      signInWithEmail(email: 'nope', password: 'x'),
      throwsA(isA<ValidationFailure>()),
    );
    await expectLater(
      signInWithEmail(email: 'ada@mail.com', password: ''),
      throwsA(isA<ValidationFailure>()),
    );

    verifyZeroInteractions(repository);
  });
}
