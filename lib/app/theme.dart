import 'package:flutter/material.dart';

class AppTheme {
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.white,
      brightness: Brightness.dark,
      primary: Colors.white,
      onPrimary: Colors.black,
      secondary: const Color(0xFFCCCCCC),
      onSecondary: Colors.black,
      error: Colors.red,
      onError: Colors.white,
      surface: const Color(0xFF0A0A0A),
      onSurface: Colors.white,
    ),
    scaffoldBackgroundColor: const Color(0xFF0A0A0A),
    cardColor: const Color(0xFF2A2A2A),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        color: Colors.white,
        fontSize: 32,
        fontWeight: FontWeight.bold,
      ),
      headlineMedium: TextStyle(
        color: Colors.white,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
      headlineSmall: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      titleLarge: TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
      bodyLarge: TextStyle(
        color: Colors.white,
        fontSize: 16,
      ),
      bodyMedium: TextStyle(
        // color: Colors.grey[300],
        fontSize: 14,
      ),
      bodySmall: TextStyle(
        // color: Colors.grey[400],
        fontSize: 14,
      ),
      labelSmall: TextStyle(
        // color: Colors.grey[500],
        fontSize: 12,
      ),
    ),
    iconTheme: const IconThemeData(
      color: Colors.white,
    ),
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: TextStyle(color: Colors.grey[500]),
      labelStyle: TextStyle(color: Colors.grey[300]),
      border: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey[700]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey[700]!),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: const Color(0xFF1A1A1A),
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.grey[500],
      selectedLabelStyle: const TextStyle(
        fontSize: 12,
      ),
      unselectedLabelStyle: const TextStyle(
        fontSize: 12,
      ),
    ),
    bottomAppBarTheme: const BottomAppBarThemeData(
      color: Color(0xFF1A1A1A),
    ),
  );

  static const Color primaryColor = Colors.white;
  static const Color secondaryColor = Color(0xFFCCCCCC);
  static const Color accentColor = Color(0xFF999999);
  static const Color darkColor = Color(0xFF0A0A0A);
  static const Color darkLightColor = Color(0xFF1A1A1A);
  static const Color darkLighterColor = Color(0xFF2A2A2A);

  static const LinearGradient textGradient = LinearGradient(
    colors: [Colors.white, Color(0xFFCCCCCC)],
  );

  static const BoxDecoration glassEffect = BoxDecoration(
    color: Color.fromRGBO(255, 255, 255, 0.05),
    borderRadius: BorderRadius.all(Radius.circular(16)),
    border: Border.fromBorderSide(
      BorderSide(
        color: Color.fromRGBO(255, 255, 255, 0.1),
      ),
    ),
  );

  static const BoxDecoration metalButtonDecoration = BoxDecoration(
    // gradient: LinearGradient(
    //   Alignment.bottomRight,
    //   [Color.fromRGBO(255, 255, 255, 0.2), Color.fromRGBO(0, 0, 0, 0.2)],
    // ),
    borderRadius: BorderRadius.all(Radius.circular(8)),
  );

  static const BoxDecoration metalButtonContentDecoration = BoxDecoration(
    color: Color.fromRGBO(10, 10, 10, 0.7),
    borderRadius: BorderRadius.all(Radius.circular(6)),
    border: Border.fromBorderSide(
      BorderSide(
        color: Color.fromRGBO(255, 255, 255, 0.1),
      ),
    ),
  );
}
