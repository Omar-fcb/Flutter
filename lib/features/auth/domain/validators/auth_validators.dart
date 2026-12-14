/// Pure-Dart validation rules shared by the forms and the use cases.
/// Each method returns a French error message, or `null` when valid.
abstract final class AuthValidators {
  static const int minNameLength = 2;
  static const int maxNameLength = 40;
  static const int minPasswordLength = 8;

  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? fullName(String? value) {
    final name = (value ?? '').trim();
    if (name.isEmpty) return 'Veuillez saisir votre nom complet.';
    if (name.length < minNameLength || name.length > maxNameLength) {
      return 'Le nom doit contenir entre $minNameLength et $maxNameLength '
          'caractères.';
    }
    return null;
  }

  static String? email(String? value) {
    final email = (value ?? '').trim().toLowerCase();
    if (email.isEmpty) return 'Veuillez saisir votre adresse e-mail.';
    if (!_emailPattern.hasMatch(email)) {
      return 'Veuillez saisir une adresse e-mail valide.';
    }
    return null;
  }

  static String? signupPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Veuillez saisir un mot de passe.';
    if (password.length < minPasswordLength) {
      return 'Le mot de passe doit contenir au moins $minPasswordLength '
          'caractères.';
    }
    return null;
  }

  static String? loginPassword(String? value) {
    if ((value ?? '').isEmpty) return 'Veuillez saisir votre mot de passe.';
    return null;
  }
}
