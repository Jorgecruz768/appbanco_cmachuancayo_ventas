import 'package:flutter/material.dart';

class AppTheme {
  static const Color rojo = Color(0xFFE30613);
  static const Color blanco = Color(0xFFFFFFFF);
  static const Color grisOscuro = Color(0xFF1C1C1E);
  static const Color grisMedio = Color(0xFF2C2C2E);
  static const Color grisTexto = Color(0xFF8E8E93);

  static ThemeData get theme => ThemeData(
    brightness: Brightness.dark,
    primaryColor: rojo,
    scaffoldBackgroundColor: grisOscuro,
    colorScheme: ColorScheme.dark(
      primary: rojo,
      surface: grisMedio,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: grisOscuro,
      foregroundColor: blanco,
      centerTitle: true,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: rojo,
        foregroundColor: blanco,
      ),
    ),
  );
}