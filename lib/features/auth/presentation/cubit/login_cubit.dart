import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/sign_in_with_email.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._signInWithEmail) : super(const LoginState());

  final SignInWithEmail _signInWithEmail;

  Future<void> signIn({required String email, required String password}) async {
    if (state.isLoading) return;
    emit(const LoginState(status: LoginStatus.loading));

    try {
      final user = await _signInWithEmail(email: email, password: password);
      if (isClosed) return;
      emit(LoginState(status: LoginStatus.success, user: user));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(LoginState(status: LoginStatus.failure, errorMessage: f.message));
    } catch (_) {
      if (isClosed) return;
      emit(
        const LoginState(
          status: LoginStatus.failure,
          errorMessage: 'Une erreur est survenue. Veuillez réessayer.',
        ),
      );
    }
  }
}
