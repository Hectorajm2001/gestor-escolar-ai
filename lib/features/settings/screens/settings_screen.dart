import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_components.dart';
import '../../../core/database/secure_storage_service.dart';
import '../../ai_hub/providers/ai_chat_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final SecureStorageService _storage = SecureStorageService();
  final TextEditingController _openAiKeyCtrl = TextEditingController();
  final TextEditingController _ollamaEndpointCtrl = TextEditingController();
  final TextEditingController _modelCtrl = TextEditingController();

  String _provider = 'ollama';
  bool _biometrics = false;
  bool _isTesting = false;
  String? _testResult;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final provider = await _storage.getSelectedProvider();
    final openAiKey = await _storage.getOpenAiKey() ?? '';
    final ollamaUrl = await _storage.getOllamaEndpoint();
    final model = await _storage.getSelectedModel();
    final bio = await _storage.isBiometricEnabled();

    setState(() {
      _provider = provider;
      _openAiKeyCtrl.text = openAiKey;
      _ollamaEndpointCtrl.text = ollamaUrl;
      _modelCtrl.text = model;
      _biometrics = bio;
    });
  }

  Future<void> _saveSettings() async {
    await _storage.saveSelectedProvider(_provider);
    await _storage.saveOpenAiKey(_openAiKeyCtrl.text.trim());
    await _storage.saveOllamaEndpoint(_ollamaEndpointCtrl.text.trim());
    await _storage.saveSelectedModel(_modelCtrl.text.trim());
    await _storage.setBiometricEnabled(_biometrics);

    ref.invalidate(aiChatProvider);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Configuraciones guardadas de forma segura en el dispositivo.'),
          backgroundColor: AppColors.gradeSafe,
        ),
      );
      Navigator.pop(context);
    }
  }

  Future<void> _testConnection() async {
    setState(() {
      _isTesting = true;
      _testResult = null;
    });

    await _storage.saveSelectedProvider(_provider);
    await _storage.saveOpenAiKey(_openAiKeyCtrl.text.trim());
    await _storage.saveOllamaEndpoint(_ollamaEndpointCtrl.text.trim());
    await _storage.saveSelectedModel(_modelCtrl.text.trim());

    final isOk = await ref.read(aiChatProvider.notifier).testConnection();

    setState(() {
      _isTesting = false;
      _testResult = isOk ? '✅ Conexión Exitosa con $_provider' : '❌ No se pudo conectar al endpoint.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepVoid,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceContainerLowest,
        title: Text('AJUSTES & SEGURIDAD', style: AppTypography.headlineSm),
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.onSurface),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PROVEEDOR DE INTELIGENCIA ARTIFICIAL (BYOK)', style: AppTypography.labelCaps),
              const SizedBox(height: 10),

              // Selector de Proveedor
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _provider = 'ollama'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _provider == 'ollama' ? AppColors.magentaPink : AppColors.surfaceContainerHigh,
                          border: Border.all(color: Colors.black, width: 2.0),
                        ),
                        child: Center(
                          child: Text(
                            'OLLAMA LOCAL (OFFLINE)',
                            style: AppTypography.labelCaps.copyWith(
                              color: _provider == 'ollama' ? Colors.black : Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _provider = 'openai'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _provider == 'openai' ? AppColors.electricBlue : AppColors.surfaceContainerHigh,
                          border: Border.all(color: Colors.black, width: 2.0),
                        ),
                        child: Center(
                          child: Text(
                            'OPENAI (NUBE)',
                            style: AppTypography.labelCaps.copyWith(
                              color: _provider == 'openai' ? Colors.white : Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (_provider == 'ollama') ...[
                NeoCard(
                  shadowColor: AppColors.magentaPink,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ENDPOINT OLLAMA EN RED LOCAL', style: AppTypography.labelCaps),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _ollamaEndpointCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'http://10.0.2.2:11434 o http://192.168.1.X:11434',
                          hintStyle: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                          filled: true,
                          fillColor: AppColors.surfaceContainerLowest,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => _ollamaEndpointCtrl.text = 'http://10.0.2.2:11434',
                            child: Text('[Emulador: 10.0.2.2]', style: AppTypography.labelCaps.copyWith(color: AppColors.electricBlueTint)),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () => _ollamaEndpointCtrl.text = 'http://127.0.0.1:11434',
                            child: Text('[Localhost]', style: AppTypography.labelCaps.copyWith(color: AppColors.magentaPink)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('MODELO DE OLLAMA', style: AppTypography.labelCaps),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _modelCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'llama3.1:8b o qwen2.5:7b',
                          filled: true,
                          fillColor: AppColors.surfaceContainerLowest,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                NeoCard(
                  shadowColor: AppColors.electricBlue,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('OPENAI API KEY', style: AppTypography.labelCaps),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _openAiKeyCtrl,
                        obscureText: true,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'sk-proj-...',
                          hintStyle: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                          filled: true,
                          fillColor: AppColors.surfaceContainerLowest,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text('MODELO OPENAI', style: AppTypography.labelCaps),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _modelCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'gpt-4o-mini o gpt-4o',
                          filled: true,
                          fillColor: AppColors.surfaceContainerLowest,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),

              // Botón de Prueba de Conexión (Ping)
              Row(
                children: [
                  NeoButton(
                    label: _isTesting ? 'PROBANDO...' : 'PROBAR CONEXIÓN (PING)',
                    icon: Icons.network_ping,
                    isSecondary: true,
                    onPressed: _isTesting ? null : _testConnection,
                  ),
                  if (_testResult != null) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _testResult!,
                        style: AppTypography.bodySm.copyWith(
                          color: _testResult!.contains('✅') ? AppColors.gradeSafe : AppColors.gradeDanger,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 24),

              // Sección Seguridad y Biometría
              Text('PRIVACIDAD & ACCESO LOCAL', style: AppTypography.labelCaps),
              const SizedBox(height: 10),
              NeoCard(
                shadowColor: AppColors.borderBlack,
                child: SwitchListTile(
                  title: Text('Bloqueo Biométrico (Huella / Rostro)', style: AppTypography.bodyLg),
                  subtitle: Text(
                    'Requiere autenticación con sensor biométrico al abrir la app.',
                    style: AppTypography.bodySm,
                  ),
                  value: _biometrics,
                  activeColor: AppColors.magentaPink,
                  onChanged: (val) => setState(() => _biometrics = val),
                ),
              ),
              const SizedBox(height: 30),

              // Botón Guardar
              SizedBox(
                width: double.infinity,
                child: NeoButton(
                  label: 'GUARDAR AJUSTES',
                  height: 48,
                  onPressed: _saveSettings,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
