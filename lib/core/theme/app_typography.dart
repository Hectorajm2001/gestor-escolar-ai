import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Sistema tipográfico Neo-Academic Maximalism (Anton + Hanken Grotesk + JetBrains Mono)
class AppTypography {
  // Display & Títulos de Alto Impacto (Anton)
  static TextStyle displayXl = GoogleFonts.anton(
    fontSize: 54,
    fontWeight: FontWeight.w400,
    letterSpacing: 1.0,
    color: AppColors.onSurface,
  );

  static TextStyle headlineLg = GoogleFonts.anton(
    fontSize: 32,
    fontWeight: FontWeight.w400,
    letterSpacing: 1.2,
    color: AppColors.onSurface,
  );

  static TextStyle headlineMd = GoogleFonts.anton(
    fontSize: 24,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.8,
    color: AppColors.onSurface,
  );

  static TextStyle headlineSm = GoogleFonts.anton(
    fontSize: 18,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.5,
    color: AppColors.onSurface,
  );

  // Cuerpo y Textos de Lectura (Hanken Grotesk)
  static TextStyle bodyLg = GoogleFonts.hankenGrotesk(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurface,
  );

  static TextStyle bodyMd = GoogleFonts.hankenGrotesk(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurface,
    height: 1.4,
  );

  static TextStyle bodySm = GoogleFonts.hankenGrotesk(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurfaceVariant,
    height: 1.3,
  );

  // Utilidad, Monospaced & Tool Calling Logs (JetBrains Mono)
  static TextStyle labelCaps = GoogleFonts.jetBrainsMono(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2,
    color: AppColors.onSurfaceVariant,
  );

  static TextStyle codeMono = GoogleFonts.jetBrainsMono(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.electricBlueTint,
  );

  static TextStyle buttonText = GoogleFonts.anton(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 1.0,
    color: AppColors.deepVoid,
  );
}
