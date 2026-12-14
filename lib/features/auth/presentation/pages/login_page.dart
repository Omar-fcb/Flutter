import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../domain/validators/auth_validators.dart';
import '../cubit/login_cubit.dart';
import '../cubit/login_state.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_submit_button.dart';
import '../widgets/auth_text_field.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LoginCubit>(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();

  // Filled by onSaved only.
  String _email = '';
  String _password = '';

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return; // invalid: no request
    form.save();
    context.read<LoginCubit>().signIn(email: _email, password: _password);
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
              child: BlocConsumer<LoginCubit, LoginState>(
                listenWhen: (previous, current) =>
                    previous.status != current.status &&
                    current.status == LoginStatus.success,
                listener: (context, state) => context.go(AppRoutes.subjects),
                builder: (context, state) => Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'StudyBuddy',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 32),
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
                        hint: '••••••••',
                        prefixIcon: Icons.lock,
                        isPassword: true,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        validator: AuthValidators.loginPassword,
                        onSaved: (value) => _password = value ?? '',
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      if (state.status == LoginStatus.failure &&
                          state.errorMessage != null) ...[
                        const SizedBox(height: 16),
                        AuthErrorBanner(message: state.errorMessage!),
                      ],
                      const SizedBox(height: 24),
                      AuthSubmitButton(
                        label: 'Sign in',
                        isLoading: state.isLoading,
                        onPressed: _submit,
                      ),
                      TextButton(
                        onPressed: state.isLoading
                            ? null
                            : () => context.go(AppRoutes.register),
                        child: const Text('No account yet? Create one'),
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
