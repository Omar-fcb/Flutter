import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6537B4)),
    useMaterial3: true,
  );
}
