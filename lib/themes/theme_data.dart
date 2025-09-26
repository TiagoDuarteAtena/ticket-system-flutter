import 'package:flutter/material.dart';

final myTheme = ThemeData(
  fontFamily: 'Poppins',

  colorScheme: const ColorScheme.light(
    primary: Color.fromARGB(255, 1, 49, 138),          // azul forte
    primaryContainer: Color.fromARGB(255, 183, 224, 243), // azul claro / lavanda
    secondary: Color(0xFFE6F4F1),                      // verde muito claro
    surface: Color(0xFFF7F8FF),                        // igual ao background
    onPrimary: Colors.white,                           // texto em primary (branco)
    onSecondary: Colors.black87,                       // texto em secondary (escuro)
    onSurface: Colors.black87,                         // texto em surface
  ),

  appBarTheme: const AppBarTheme(
    backgroundColor: Color.fromARGB(255, 1, 49, 138),
    foregroundColor: Colors.white,
    titleTextStyle: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
      fontFamily: 'Poppins',
    ),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: Color.fromARGB(255, 1, 49, 138),  // cor de fundo dos botões
      foregroundColor: Colors.white,              // texto branco
      textStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w600,
      ),
    ),
  ),

  textTheme: const TextTheme(
    bodyLarge: TextStyle(
      fontFamily: 'Poppins',
      color: Color.fromARGB(255, 31, 32, 32),    // texto escuro
    ),
    bodyMedium: TextStyle(
      fontFamily: 'Poppins',
      color: Color(0xFFE6F4F1),                   // texto claro (verde muito claro)
    ),
    // podes definir outros estilos se quiseres
  ),
);
