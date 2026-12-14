import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../domain/validators/auth_validators.dart';
import '../cubit/signup_cubit.dart';
import '../cubit/signup_state.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_submit_button.dart';
import '../widgets/auth_text_field.dart';

class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SignupCubit>(),
      child: const _SignupView(),
    );
  }
}

class _SignupView extends StatefulWidget {
  const _SignupView();

  @override
  State<_SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<_SignupView> {
  final _formKey = GlobalKey<FormState>();

  // Filled by onSaved only.
  String _fullName = '';
  String _email = '';
  String _password = '';

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return; // invalid: no request
    form.save();
    context.read<SignupCubit>().signUp(
      fullName: _fullName,
      email: _email,
      password: _password,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: BlocConsumer<SignupCubit, SignupState>(
                listenWhen: (previous, current) =>
                    previous.status != current.status &&
                    current.status == SignupStatus.success,
                listener: (context, state) => context.go(AppRoutes.subjects),
                builder: (context, state) => Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Create your account',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 32),
                      AuthTextField(
                        label: 'Full Name',
                        hint: 'Ada Lovelace',
                        prefixIcon: Icons.person,
                        keyboardType: TextInputType.name,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        validator: AuthValidators.fullName,
                        onSaved: (value) => _fullName = value ?? '',
                      ),
                      const SizedBox(height: 16),
                      AuthTextField(
                        label: 'Email',
                        hint: 'nom@exemple.com',
                        prefixIcon: Icons.email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        validator: AuthValidators.email,
                        onSaved: (value) => _email = value ?? '',
                      ),
                      const SizedBox(height: 16),
                      AuthTextField(
                        label: 'Password',
                        hint: '8 caractères minimum',
                        prefixIcon: Icons.lock,
                        isPassword: true,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.newPassword],
                        validator: AuthValidators.signupPassword,
                        onSaved: (value) => _password = value ?? '',
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      if (state.status == SignupStatus.failure &&
                          state.errorMessage != null) ...[
                        const SizedBox(height: 16),
                        AuthErrorBanner(message: state.errorMessage!),
                      ],
                      const SizedBox(height: 24),
                      AuthSubmitButton(
                        label: 'Create account',
                        isLoading: state.isLoading,
                        onPressed: _submit,
                      ),
                      TextButton(
                        onPressed: state.isLoading
                            ? null
                            : () => context.go(AppRoutes.login),
                        child: const Text('Already registered? Sign in'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
