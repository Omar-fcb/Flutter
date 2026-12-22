import '../../../../core/error/failure.dart';

abstract final class NoteValidators {
  static void validateTitle(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty || trimmed.length > 80) {
      throw const ValidationFailure('Title must contain 1 to 80 characters.');
    }
  }

  static void validateContent(String content) {
    if (content.length > 20000) {
      throw const ValidationFailure('Content cannot exceed 20,000 characters.');
    }
  }
}
