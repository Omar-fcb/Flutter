import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/entities/app_user.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/login_cubit.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/login_state.dart';
import 'package:mocktail/mocktail.dart';

class MockSignInWithEmail extends Mock implements SignInWithEmail {}

void main() {
  late MockSignInWithEmail signIn;

  const user = AppUser(id: 'uid', email: 'ada@mail.com', displayName: 'Ada');

  setUp(() => signIn = MockSignInWithEmail());

  When<Future<AppUser>> stubCall() => when(
    () => signIn.call(
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  );

  test('initial state is initial', () {
    expect(LoginCubit(signIn).state, const LoginState());
  });

  blocTest<LoginCubit, LoginState>(
    'emits [loading, success] when sign in succeeds',
    setUp: () => stubCall().thenAnswer((_) async => user),
    build: () => LoginCubit(signIn),
    act: (cubit) => cubit.signIn(email: 'ada@mail.com', password: 'password1'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(status: LoginStatus.success, user: user),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'emits [loading, failure] with the French message on AuthFailure',
    setUp: () => stubCall().thenThrow(
      const AuthFailure('Adresse e-mail ou mot de passe incorrect.'),
    ),
    build: () => LoginCubit(signIn),
    act: (cubit) => cubit.signIn(email: 'ada@mail.com', password: 'bad'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(
        status: LoginStatus.failure,
        errorMessage: 'Adresse e-mail ou mot de passe incorrect.',
      ),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'emits a generic French message on an unexpected exception',
    setUp: () => stubCall().thenThrow(Exception('raw trace')),
    build: () => LoginCubit(signIn),
    act: (cubit) => cubit.signIn(email: 'ada@mail.com', password: 'x'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(
        status: LoginStatus.failure,
        errorMessage: 'Une erreur est survenue. Veuillez réessayer.',
      ),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'ignores a second submission while loading (one request only)',
    setUp: () => stubCall().thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      return user;
    }),
    build: () => LoginCubit(signIn),
    act: (cubit) async {
      cubit.signIn(email: 'ada@mail.com', password: 'password1');
      cubit.signIn(email: 'ada@mail.com', password: 'password1');
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(status: LoginStatus.success, user: user),
    ],
    verify: (_) {
      verify(() => signIn.call(email: 'ada@mail.com', password: 'password1'))
          .called(1);
    },
  );
}
