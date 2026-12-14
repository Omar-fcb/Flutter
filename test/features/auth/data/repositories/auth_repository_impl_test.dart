import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/data/repositories/auth_error_mapper.dart';
import 'package:flutter_application_1/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUserCredential extends Mock implements UserCredential {}

class MockUser extends Mock implements User {}

void main() {
  late MockFirebaseAuth auth;
  late MockUserCredential credential;
  late MockUser user;
  late AuthRepositoryImpl repository;

  setUp(() {
    auth = MockFirebaseAuth();
    credential = MockUserCredential();
    user = MockUser();
    repository = AuthRepositoryImpl(auth);

    when(() => credential.user).thenReturn(user);
    when(() => user.uid).thenReturn('uid');
    when(() => user.email).thenReturn('ada@mail.com');
    when(() => user.displayName).thenReturn('Ada Lovelace');
  });

  group('register', () {
    void stubCreateUser() {
      when(
        () => auth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => credential);
    }

    test('creates the user then updates the display name', () async {
      stubCreateUser();
      when(() => user.updateDisplayName(any())).thenAnswer((_) async {});

      final result = await repository.register(
        fullName: 'Ada Lovelace',
        email: 'ada@mail.com',
        password: 'password1',
      );

      expect(result.id, 'uid');
      expect(result.email, 'ada@mail.com');
      expect(result.displayName, 'Ada Lovelace');
      verify(
        () => auth.createUserWithEmailAndPassword(
          email: 'ada@mail.com',
          password: 'password1',
        ),
      ).called(1);
      verify(() => user.updateDisplayName('Ada Lovelace')).called(1);
    });

    test(
      'signs out and throws a French failure if the name update fails',
      () async {
        stubCreateUser();
        when(() => user.updateDisplayName(any())).thenThrow(Exception('boom'));
        when(() => auth.signOut()).thenAnswer((_) async {});

        await expectLater(
          repository.register(
            fullName: 'Ada Lovelace',
            email: 'ada@mail.com',
            password: 'password1',
          ),
          throwsA(
            isA<AuthFailure>().having(
              (f) => f.message,
              'message',
              displayNameFailureMessage,
            ),
          ),
        );

        verify(() => auth.signOut()).called(1);
        verifyNever(() => user.delete());
      },
    );

    test('maps email-already-in-use to a French message', () {
      when(
        () => auth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'email-already-in-use'));

      expect(
        repository.register(
          fullName: 'Ada Lovelace',
          email: 'ada@mail.com',
          password: 'password1',
        ),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            'Cette adresse e-mail est déjà utilisée.',
          ),
        ),
      );
    });
  });

  group('signIn', () {
    test('signs in with the given credentials', () async {
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => credential);

      final result = await repository.signIn(
        email: 'ada@mail.com',
        password: 'password1',
      );

      expect(result.id, 'uid');
      verify(
        () => auth.signInWithEmailAndPassword(
          email: 'ada@mail.com',
          password: 'password1',
        ),
      ).called(1);
    });

    test('maps wrong credentials to a French message', () {
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'invalid-credential'));

      expect(
        repository.signIn(email: 'ada@mail.com', password: 'bad'),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            'Adresse e-mail ou mot de passe incorrect.',
          ),
        ),
      );
    });
  });

  group('mapFirebaseAuthException', () {
    const expected = {
      'email-already-in-use': 'Cette adresse e-mail est déjà utilisée.',
      'invalid-email': 'Veuillez saisir une adresse e-mail valide.',
      'weak-password': 'Le mot de passe doit contenir au moins 8 caractères.',
      'invalid-credential': 'Adresse e-mail ou mot de passe incorrect.',
      'wrong-password': 'Adresse e-mail ou mot de passe incorrect.',
      'user-not-found': 'Adresse e-mail ou mot de passe incorrect.',
      'user-disabled': 'Ce compte est désactivé. Contactez l’assistance.',
      'network-request-failed':
          'Connexion impossible. Vérifiez votre connexion Internet.',
      'too-many-requests': 'Trop de tentatives. Veuillez réessayer plus tard.',
      'operation-not-allowed':
          'Cette méthode d’authentification n’est pas disponible pour le '
          'moment.',
      'something-unknown': 'Une erreur est survenue. Veuillez réessayer.',
    };

    for (final entry in expected.entries) {
      test('${entry.key} -> French message', () {
        final failure = mapFirebaseAuthException(
          FirebaseAuthException(code: entry.key, message: 'raw english text'),
        );

        expect(failure.message, entry.value);
      });
    }
  });
}
