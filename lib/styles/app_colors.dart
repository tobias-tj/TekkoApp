import 'package:flutter/material.dart';

class AppColors {
  // Roles semánticos Tekko 2.0 (paleta cálida familiar)
  static const Color brandCream = Color(0xFFF9D3A5);
  static const Color brandChocolate = Color(0xFF54290A);
  static const Color brandChocolateSoft = Color(0xFF7E3F12);
  static const Color brandOrange = Color(0xFFFFBF78);
  static const Color brandOrangeStrong = Color(0xFFE58A2F);

  // Superficies y bordes para lectura cómoda
  static const Color surfaceWarm = Color(0xFFFFFAF4);
  static const Color surfaceSecondary = Color(0xFFEFC38E);
  static const Color surfaceMuted = Color(0xFFF5DEBE);
  static const Color borderSoft = Color(0xFFE5BC8A);

  // Texto accesible sobre superficies claras
  static const Color textPrimary = Color(0xFF54290A);
  static const Color textSecondary = Color(0xFF7A4B28);

  // Estados semánticos
  static const Color successGreen = Color(0xFF2E7D32);
  static const Color successBg = Color(0xFFE8F5E9);
  static const Color warningAmber = Color(0xFFD86B00);
  static const Color warningBg = Color(0xFFFFF3E0);
  static const Color dangerRed = Color(0xFFC62828);
  static const Color dangerBg = Color(0xFFFFEBEE);

  // Alias existentes (compatibilidad con pantallas previas y WelcomeScreen)
  static const Color chocolateBg = Color.fromARGB(81, 210, 105, 30);
  static const Color softCream = brandCream;
  static const Color textColor = Colors.white;
  static const Color softCreamDark = brandOrange;
  static const Color yellowButton = Color.fromARGB(255, 231, 196, 23);
  static const Color chocolateDark = brandChocolateSoft;
  static const Color chocolateNewDark = brandChocolate;
  static const Color chocolateCream = Color.fromARGB(32, 129, 52, 10);
  static const Color cardBackgroundSoft = surfaceSecondary;
  static const Color cardMaskSoft = Color(0xFFE7B67C);
}
