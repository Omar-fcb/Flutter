import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/entities/app_user.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/register_with_email.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/signup_cubit.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/signup_state.dart';
import 'package:mocktail/mocktail.dart';

class MockRegisterWithEmail extends Mock implements RegisterWithEmail {}

void main() {
  late MockRegisterWithEmail register;

  const user = AppUser(id: 'uid', email: 'ada@mail.com', displayName: 'Ada');

  setUp(() => register = MockRegisterWithEmail());

  When<Future<AppUser>> stubCall() => when(
    () => register.call(
      fullName: any(named: 'fullName'),
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  );

  test('initial state is initial', () {
    expect(SignupCubit(register).state, const SignupState());
  });

  blocTest<SignupCubit, SignupState>(
    'emits [loading, success] when sign up succeeds',
    setUp: () => stubCall().thenAnswer((_) async => user),
    build: () => SignupCubit(register),
    act: (cubit) => cubit.signUp(
      fullName: 'Ada',
      email: 'ada@mail.com',
      password: 'password1',
    ),
    expect: () => const [
      SignupState(status: SignupStatus.loading),
      SignupState(status: SignupStatus.success, user: user),
    ],
  );

  blocTest<SignupCubit, SignupState>(
    'emits [loading, failure] with the French message on AuthFailure',
    setUp: () => stubCall().thenThrow(
      const AuthFailure('Cette adresse e-mail est déjà utilisée.'),
    ),
    build: () => SignupCubit(register),
    act: (cubit) => cubit.signUp(
      fullName: 'Ada',
      email: 'ada@mail.com',
      password: 'password1',
    ),
    expect: () => const [
      SignupState(status: SignupStatus.loading),
      SignupState(
        status: SignupStatus.failure,
        errorMessage: 'Cette adresse e-mail est déjà utilisée.',
      ),
    ],
  );

  blocTest<SignupCubit, SignupState>(
    'ignores a second submission while loading (one request only)',
    setUp: () => stubCall().thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      return user;
    }),
    build: () => SignupCubit(register),
    act: (cubit) async {
      cubit.signUp(
        fullName: 'Ada',
        email: 'ada@mail.com',
        password: 'password1',
      );
      cubit.signUp(
        fullName: 'Ada',
        email: 'ada@mail.com',
        password: 'password1',
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    expect: () => const [
      SignupState(status: SignupStatus.loading),
      SignupState(status: SignupStatus.success, user: user),
    ],
    verify: (_) {
      verify(
        () => register.call(
          fullName: 'Ada',
          email: 'ada@mail.com',
          password: 'password1',
        ),
      ).called(1);
    },
  );
}
