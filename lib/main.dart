import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_typography.dart';
import 'features/auth/biometric_lock_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: GestorEscolarApp()));
}

class GestorEscolarApp extends StatelessWidget {
  const GestorEscolarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nexus Academic // Gestor Escolar',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.deepVoid,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.electricBlue,
          secondary: AppColors.magentaPink,
          tertiary: AppColors.cyberPurple,
          surface: AppColors.surface,
          background: AppColors.deepVoid,
          onSurface: AppColors.onSurface,
        ),
        textTheme: TextTheme(
          displayLarge: AppTypography.displayXl,
          headlineLarge: AppTypography.headlineLg,
          headlineMedium: AppTypography.headlineMd,
          headlineSmall: AppTypography.headlineSm,
          bodyLarge: AppTypography.bodyLg,
          bodyMedium: AppTypography.bodyMd,
          bodySmall: AppTypography.bodySm,
          labelSmall: AppTypography.labelCaps,
        ),
        cardTheme: const CardTheme(
          color: AppColors.surfaceContainer,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.zero, // 0px radius brutalista
            side: BorderSide(color: Colors.black, width: 2.0),
          ),
        ),
      ),
      home: const BiometricLockScreen(),
    );
  }
}
