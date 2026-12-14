import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/register_with_email.dart';
import 'signup_state.dart';

class SignupCubit extends Cubit<SignupState> {
  SignupCubit(this._registerWithEmail) : super(const SignupState());

  final RegisterWithEmail _registerWithEmail;

  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (state.isLoading) return;
    emit(const SignupState(status: SignupStatus.loading));

    try {
      final user = await _registerWithEmail(
        fullName: fullName,
        email: email,
        password: password,
      );
      if (isClosed) return;
      emit(SignupState(status: SignupStatus.success, user: user));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(SignupState(status: SignupStatus.failure, errorMessage: f.message));
    } catch (_) {
      if (isClosed) return;
      emit(
        const SignupState(
          status: SignupStatus.failure,
          errorMessage: 'Une erreur est survenue. Veuillez réessayer.',
        ),
      );
    }
  }
}
