import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';

const String genericAuthErrorMessage =
    'Une erreur est survenue. Veuillez réessayer.';

const String displayNameFailureMessage =
    'Votre compte a été créé, mais votre nom n’a pas pu être enregistré. '
    'Veuillez vous connecter.';

/// Translates a [FirebaseAuthException] into a [Failure] whose message is
/// safe to show to the user (French, no raw error text).
AuthFailure mapFirebaseAuthException(FirebaseAuthException exception) {
  return AuthFailure(switch (exception.code) {
    'email-already-in-use' => 'Cette adresse e-mail est déjà utilisée.',
    'invalid-email' => 'Veuillez saisir une adresse e-mail valide.',
    'weak-password' => 'Le mot de passe doit contenir au moins 8 caractères.',
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'Adresse e-mail ou mot de passe incorrect.',
    'user-disabled' => 'Ce compte est désactivé. Contactez l’assistance.',
    'network-request-failed' =>
      'Connexion impossible. Vérifiez votre connexion Internet.',
    'too-many-requests' => 'Trop de tentatives. Veuillez réessayer plus tard.',
    'operation-not-allowed' =>
      'Cette méthode d’authentification n’est pas disponible pour le moment.',
    _ => genericAuthErrorMessage,
  });
}
