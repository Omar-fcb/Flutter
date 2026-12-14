import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_application_1/core/di/injection.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/signup_cubit.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/signup_state.dart';
import 'package:flutter_application_1/features/auth/presentation/pages/signup_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockSignupCubit extends MockCubit<SignupState> implements SignupCubit {}

void main() {
  late MockSignupCubit cubit;

  setUp(() {
    cubit = MockSignupCubit();
    when(() => cubit.state).thenReturn(const SignupState());
    when(
      () => cubit.signUp(
        fullName: any(named: 'fullName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
    sl.registerFactory<SignupCubit>(() => cubit);
  });

  tearDown(() async => sl.reset());

  Future<void> pumpPage(WidgetTester tester) =>
      tester.pumpWidget(const MaterialApp(home: SignupPage()));

  Finder submitButton() => find.byType(FilledButton);

  void verifyNoRequest() => verifyNever(
    () => cubit.signUp(
      fullName: any(named: 'fullName'),
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  );

  testWidgets('has exactly three TextFormFields inside a Form', (tester) async {
    await pumpPage(tester);

    expect(find.byType(Form), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(3));
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('empty form shows French errors and makes no request', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(submitButton());
    await tester.pump();

    expect(find.text('Veuillez saisir votre nom complet.'), findsOneWidget);
    expect(find.text('Veuillez saisir votre adresse e-mail.'), findsOneWidget);
    expect(find.text('Veuillez saisir un mot de passe.'), findsOneWidget);
    verifyNoRequest();
  });

  testWidgets('short password is rejected', (tester) async {
    await pumpPage(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'Ada Lovelace');
    await tester.enterText(find.byType(TextFormField).at(1), 'ada@mail.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'short');
    await tester.tap(submitButton());
    await tester.pump();

    expect(
      find.text('Le mot de passe doit contenir au moins 8 caractères.'),
      findsOneWidget,
    );
    verifyNoRequest();
  });

  testWidgets('valid form sends the values saved by onSaved', (tester) async {
    await pumpPage(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'Ada Lovelace');
    await tester.enterText(find.byType(TextFormField).at(1), 'ada@mail.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'password1');
    await tester.tap(submitButton());
    await tester.pump();

    verify(
      () => cubit.signUp(
        fullName: 'Ada Lovelace',
        email: 'ada@mail.com',
        password: 'password1',
      ),
    ).called(1);
  });

  testWidgets('loading state disables the button and shows a spinner', (
    tester,
  ) async {
    when(() => cubit.state)
        .thenReturn(const SignupState(status: SignupStatus.loading));

    await pumpPage(tester);

    expect(tester.widget<FilledButton>(submitButton()).onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('failure state shows the French error message', (tester) async {
    when(() => cubit.state).thenReturn(
      const SignupState(
        status: SignupStatus.failure,
        errorMessage: 'Cette adresse e-mail est déjà utilisée.',
      ),
    );

    await pumpPage(tester);

    expect(
      find.text('Cette adresse e-mail est déjà utilisée.'),
      findsOneWidget,
    );
  });

  testWidgets('password visibility toggles without changing the value', (
    tester,
  ) async {
    await pumpPage(tester);
    await tester.enterText(find.byType(TextFormField).at(2), 'password1');

    EditableText passwordField() =>
        tester.widget<EditableText>(find.byType(EditableText).last);

    expect(passwordField().obscureText, isTrue);

    await tester.tap(find.byIcon(Icons.visibility));
    await tester.pump();

    expect(passwordField().obscureText, isFalse);
    expect(passwordField().controller.text, 'password1');
  });
}
