import '../../../../core/error/failure.dart';

abstract final class SubjectValidators {
  static const palette = <int>[
    0xFFE57373,
    0xFFFFB74D,
    0xFFFFF176,
    0xFF81C784,
    0xFF64B5F6,
    0xFF9575CD,
    0xFFF06292,
    0xFF4DB6AC,
  ];

  static void validateName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > 40) {
      throw const ValidationFailure(
        'Subject name must contain 1 to 40 characters.',
      );
    }
  }

  static void validateColor(int colorValue) {
    if (!palette.contains(colorValue)) {
      throw const ValidationFailure('Choose a color from the palette.');
    }
  }
}
