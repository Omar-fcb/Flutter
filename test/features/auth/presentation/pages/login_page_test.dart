import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_application_1/core/di/injection.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/login_cubit.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/login_state.dart';
import 'package:flutter_application_1/features/auth/presentation/pages/login_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

void main() {
  late MockLoginCubit cubit;

  setUp(() {
    cubit = MockLoginCubit();
    when(() => cubit.state).thenReturn(const LoginState());
    when(
      () => cubit.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
    sl.registerFactory<LoginCubit>(() => cubit);
  });

  tearDown(() async => sl.reset());

  Future<void> pumpPage(WidgetTester tester) =>
      tester.pumpWidget(const MaterialApp(home: LoginPage()));

  Finder submitButton() => find.byType(FilledButton);

  testWidgets('has exactly two TextFormFields inside a Form', (tester) async {
    await pumpPage(tester);

    expect(find.byType(Form), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('invalid form shows French errors and makes no request', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(submitButton());
    await tester.pump();

    expect(find.text('Veuillez saisir votre adresse e-mail.'), findsOneWidget);
    expect(find.text('Veuillez saisir votre mot de passe.'), findsOneWidget);
    verifyNever(
      () => cubit.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('malformed email is rejected', (tester) async {
    await pumpPage(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'not-an-email');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret');
    await tester.tap(submitButton());
    await tester.pump();

    expect(
      find.text('Veuillez saisir une adresse e-mail valide.'),
      findsOneWidget,
    );
    verifyNever(
      () => cubit.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('valid form sends the values saved by onSaved', (tester) async {
    await pumpPage(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'ada@mail.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret');
    await tester.tap(submitButton());
    await tester.pump();

    verify(() => cubit.signIn(email: 'ada@mail.com', password: 'secret'))
        .called(1);
  });

  testWidgets('loading state disables the button and shows a spinner', (
    tester,
  ) async {
    when(() => cubit.state)
        .thenReturn(const LoginState(status: LoginStatus.loading));

    await pumpPage(tester);

    expect(tester.widget<FilledButton>(submitButton()).onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('failure state shows the French error message', (tester) async {
    when(() => cubit.state).thenReturn(
      const LoginState(
        status: LoginStatus.failure,
        errorMessage: 'Adresse e-mail ou mot de passe incorrect.',
      ),
    );

    await pumpPage(tester);

    expect(
      find.text('Adresse e-mail ou mot de passe incorrect.'),
      findsOneWidget,
    );
  });

  testWidgets('password visibility toggles without changing the value', (
    tester,
  ) async {
    await pumpPage(tester);
    await tester.enterText(find.byType(TextFormField).at(1), 'secret');

    EditableText passwordField() =>
        tester.widget<EditableText>(find.byType(EditableText).last);

    expect(passwordField().obscureText, isTrue);

    await tester.tap(find.byIcon(Icons.visibility));
    await tester.pump();

    expect(passwordField().obscureText, isFalse);
    expect(passwordField().controller.text, 'secret');

    await tester.tap(find.byIcon(Icons.visibility_off));
    await tester.pump();

    expect(passwordField().obscureText, isTrue);
    expect(passwordField().controller.text, 'secret');
  });

  testWidgets('navigates to /subjects on success', (tester) async {
    whenListen(
      cubit,
      Stream.fromIterable(const [LoginState(status: LoginStatus.success)]),
      initialState: const LoginState(),
    );
    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
        GoRoute(
          path: '/subjects',
          builder: (_, _) => const Scaffold(body: Text('subjects screen')),
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('subjects screen'), findsOneWidget);
  });
}
