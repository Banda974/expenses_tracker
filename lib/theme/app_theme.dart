import 'package:material_ui/material_ui.dart';

/// Material 3 theme for the app. One seed colour drives the whole palette.
ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4A3AFF)),
  );
}
