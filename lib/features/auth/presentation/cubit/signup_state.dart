import 'package:equatable/equatable.dart';

import '../../domain/entities/app_user.dart';

enum SignupStatus { initial, loading, success, failure }

class SignupState extends Equatable {
  const SignupState({
    this.status = SignupStatus.initial,
    this.user,
    this.errorMessage,
  });

  final SignupStatus status;
  final AppUser? user;
  final String? errorMessage;

  bool get isLoading => status == SignupStatus.loading;

  @override
  List<Object?> get props => [status, user, errorMessage];
}
