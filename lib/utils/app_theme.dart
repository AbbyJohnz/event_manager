
import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF5B4BDB);
  static const Color backgroundColor = Color(0xFFF7F7FC);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
    ),
    scaffoldBackgroundColor: backgroundColor,
    appBarTheme: const AppBarTheme(
      backgroundColor: backgroundColor,
      foregroundColor: Colors.black87,
      elevation: 0,
      centerTitle: false,
    ),
  );
}
