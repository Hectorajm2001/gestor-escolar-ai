import 'package:flutter/material.dart';

/// Paleta de colores "Neo-Academic Maximalism" especificada en Stitch
class AppColors {
  // Fondos base
  static const Color deepVoid = Color(0xFF0A0A0F);
  static const Color background = Color(0xFF131318);
  static const Color surface = Color(0xFF131318);
  static const Color surfaceContainerLowest = Color(0xFF0E0E13);
  static const Color surfaceContainerLow = Color(0xFF1B1B20);
  static const Color surfaceContainer = Color(0xFF1F1F25);
  static const Color surfaceContainerHigh = Color(0xFF2A292F);
  static const Color surfaceContainerHighest = Color(0xFF35343A);

  // Acentos principales
  static const Color electricBlue = Color(0xFF1E3FE8);
  static const Color electricBlueLight = Color(0xFF2948EF);
  static const Color electricBlueTint = Color(0xFFBBC3FF);

  static const Color magentaPink = Color(0xFFFF2E9A);
  static const Color magentaPinkTint = Color(0xFFFEB0CC);

  static const Color cyberPurple = Color(0xFF7B1FA2);
  static const Color cyberPurpleTint = Color(0xFFEBB2FF);

  // Grid y decoraciones
  static const Color gridPink = Color(0x33FF2E9A); // 20% opacity
  static const Color gridBlue = Color(0x331E3FE8);
  static const Color metallicHighlight = Color(0x2AFFFFFF);

  // Textos y estados
  static const Color onSurface = Color(0xFFE4E1E9);
  static const Color onSurfaceVariant = Color(0xFFC5C5D9);
  static const Color borderBlack = Color(0xFF000000);
  static const Color borderSubtle = Color(0xFF444656);

  // Alertas académicas (Sistema Mexicano)
  static const Color gradeSafe = Color(0xFF00E676); // Aprobado seguro (8.0 - 10.0)
  static const Color gradeWarning = Color(0xFFFFD600); // Regular / Exigente (6.0 - 7.9)
  static const Color gradeDanger = Color(0xFFFF2E9A); // Riesgo de Extraordinario (< 6.0)

  // Gradientes característicos
  static const LinearGradient dynamicBlobGradient = LinearGradient(
    colors: [electricBlue, cyberPurple, magentaPink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient metallicGradient = LinearGradient(
    colors: [
      Color(0xFF2E5BFF),
      Color(0xFF8A3FFC),
      Color(0xFFFF2E9A),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [
      Color(0xFF1B1B22),
      Color(0xFF121217),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
