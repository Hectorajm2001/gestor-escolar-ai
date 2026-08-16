import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_components.dart';
import '../../../core/theme/blob_painter.dart';
import '../../../core/database/secure_storage_service.dart';
import '../navigation/main_scaffold.dart';

class BiometricLockScreen extends StatefulWidget {
  const BiometricLockScreen({super.key});

  @override
  State<BiometricLockScreen> createState() => _BiometricLockScreenState();
}

class _BiometricLockScreenState extends State<BiometricLockScreen> {
  final LocalAuthentication _auth = LocalAuthentication();
  final SecureStorageService _storage = SecureStorageService();
  bool _isChecking = true;
  String _statusMessage = 'VERIFICANDO CREDENCIALES...';

  @override
  void initState() {
    super.initState();
    _checkBiometricsAndAuthenticate();
  }

  Future<void> _checkBiometricsAndAuthenticate() async {
    final enabled = await _storage.isBiometricEnabled();

    if (!enabled) {
      _navigateToMain();
      return;
    }

    try {
      final canAuth = await _auth.canCheckBiometrics || await _auth.isDeviceSupported();

      if (!canAuth) {
        _navigateToMain();
        return;
      }

      setState(() => _statusMessage = 'TOCA EL SENSOR BIOMÉTRICO...');

      final didAuth = await _auth.authenticate(
        localizedReason: 'Autenticación requerida para acceder al Gestor Escolar',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );

      if (didAuth) {
        _navigateToMain();
      } else {
        setState(() {
          _isChecking = false;
          _statusMessage = 'AUTENTICACIÓN FALLIDA';
        });
      }
    } catch (e) {
      setState(() {
        _isChecking = false;
        _statusMessage = 'ERROR BIOMÉTRICO: $e';
      });
    }
  }

  void _navigateToMain() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const MainScaffold()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepVoid,
      body: RetroGridBackground(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const MetallicBlobWidget(size: 160, animate: true),
                const SizedBox(height: 24),
                const NeoStar8(size: 32, color: AppColors.magentaPink),
                const SizedBox(height: 12),
                Text('NEXUS ACADEMIC // SECURE', style: AppTypography.headlineLg),
                Text('ACCESO PRIVADO 100% LOCAL', style: AppTypography.labelCaps),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    border: Border.all(color: AppColors.electricBlue, width: 2.0),
                  ),
                  child: Text(
                    _statusMessage,
                    style: AppTypography.labelCaps.copyWith(color: AppColors.electricBlueTint),
                  ),
                ),
                if (!_isChecking) ...[
                  const SizedBox(height: 20),
                  NeoButton(
                    label: 'REINTENTAR AUTENTICACIÓN',
                    icon: Icons.fingerprint,
                    onPressed: _checkBiometricsAndAuthenticate,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
