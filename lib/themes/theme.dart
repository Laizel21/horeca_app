import 'package:flutter/material.dart';

const lightColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF006874),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFF97F0FF),
  onPrimaryContainer: Color(0xFF001F24),
  secondary: Color(0xFF4A6366),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFCDE7E9),
  onSecondaryContainer: Color(0xFF051F21),
  tertiary: Color(0xFF526370),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFD3E5F8),
  onTertiaryContainer: Color(0xFF0D1E2E),
  error: Color(0xFFBA1A1A),
  errorContainer: Color(0xFFFFDAD6),  
  onError: Color(0xFFFFFFFF),
  onErrorContainer: Color(0xFF410002),
  surface: Color(0xFFFBFCFD),
  onSurface: Color(0xFF191C1D),
  surfaceContainerHighest: Color(0xFFDCE4E5),
  onSurfaceVariant: Color(0xFF3F4849),
  outline: Color(0xFF6F797A),
  onInverseSurface: Color(0xFFEFF1F2),
  inverseSurface: Color(0xFF2E3132),
  inversePrimary: Color(0xFF4DD9E5),
  shadow: Color(0xFF000000),
  surfaceTint: Color(0xFF006874),
); 

const darkColorScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF4DD9E5),
  onPrimary: Color(0xFF00363B),
  primaryContainer: Color(0xFF004F55),
  onPrimaryContainer: Color(0xFF97F0FF),
  secondary: Color(0xFFB1CCCE),
  onSecondary: Color(0xFF1C3436),
  secondaryContainer: Color(0xFF334B4D),
  onSecondaryContainer: Color(0xFFCDE7E9),
  tertiary: Color(0xFFB7C8DB),
  onTertiary: Color(0xFF243240),
  tertiaryContainer: Color(0xFF3A4A5E),
  onTertiaryContainer: Color(0xFFD3E5F8),
  error: Color(0xFFFFB4AB),
  errorContainer: Color(0xFF93000A),
  onError: Color(0xFF690005),
  onErrorContainer: Color(0xFFFFDAD6),
  surface: Color(0xFF191C1D),
  onSurface: Color(0xFFE1E3E4),
  surfaceContainerHighest: Color(0xFF3F4849),
  onSurfaceVariant: Color(0xFFC1C9CA),
  outline: Color(0xFF899394),
  onInverseSurface: Color(0xFF191C1D),
  inverseSurface: Color(0xFFE1E3E4),
  inversePrimary: Color(0xFF006874),
  shadow: Color(0xFF000000),
  surfaceTint: Color(0xFF4DD9E5),
);

ThemeData lightMode = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: lightColorScheme,
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.all<Color>(Color(0xFF51AE33)),
      elevation: WidgetStateProperty.all<double>(5.0),
      padding: WidgetStateProperty.all<EdgeInsets>(
        const EdgeInsets.symmetric(vertical: 18.0, horizontal: 20.0)),
      shape: WidgetStateProperty.all<RoundedRectangleBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30.0),
        ),
      ),
    ),
  ),
);

ThemeData darkMode = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: darkColorScheme,
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.all<Color>(Colors.white),
      elevation: WidgetStateProperty.all<double>(5.0),
      padding: WidgetStateProperty.all<EdgeInsets>(
        const EdgeInsets.symmetric(vertical: 18.0, horizontal: 20.0)),
      shape: WidgetStateProperty.all<RoundedRectangleBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30.0),
        ),
      ),
    ),
  ),
);