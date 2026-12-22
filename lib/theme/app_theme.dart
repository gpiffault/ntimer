import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const Color backgroundTop = Color(0xFF0F172A);
  static const Color backgroundBottom = Color(0xFF020617);
  static const Color surface = Color(0xFF1E293B);
  static const Color success = Color(0xFF10B981);
  static const Color prepareAmber = Color(0xFFF59E0B);

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [backgroundTop, backgroundBottom],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const List<Color> segmentPresetColors = [
    Color(0xFFFF5252), // Red
    Color(0xFF69F0AE), // Green
    Color(0xFF40C4FF), // Blue
    Color(0xFFFFAB40), // Orange
    Color(0xFFE040FB), // Purple
    Color(0xFFFFD740), // Yellow
    Color(0xFFFF4081), // Pink
    Color(0xFF18FFFF), // Cyan
  ];
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.backgroundBottom,
        useMaterial3: true,
        textTheme: ThemeData.dark().textTheme.apply(
              fontFamily: 'Roboto',
            ),
        colorScheme: const ColorScheme.dark(
          primary: Colors.blueAccent,
          secondary: Colors.cyanAccent,
          surface: AppColors.surface,
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: AppColors.surface,
          contentTextStyle: TextStyle(color: Colors.white),
        ),
      );
}
