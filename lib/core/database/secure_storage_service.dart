import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Servicio de almacenamiento seguro cifrado (Android EncryptedSharedPreferences)
class SecureStorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  static const String _keyOpenAiApiKey = 'openai_api_key';
  static const String _keyOllamaEndpoint = 'ollama_endpoint';
  static const String _keySelectedProvider = 'selected_ai_provider';
  static const String _keySelectedModel = 'selected_ai_model';
  static const String _keyBiometricEnabled = 'biometric_enabled';
  static const String _keyLocalPin = 'local_security_pin';

  Future<void> saveOpenAiKey(String key) => _storage.write(key: _keyOpenAiApiKey, value: key);
  Future<String?> getOpenAiKey() => _storage.read(key: _keyOpenAiApiKey);

  Future<void> saveOllamaEndpoint(String url) => _storage.write(key: _keyOllamaEndpoint, value: url);
  Future<String> getOllamaEndpoint() async =>
      (await _storage.read(key: _keyOllamaEndpoint)) ?? 'http://10.0.2.2:11434';

  Future<void> saveSelectedProvider(String provider) => _storage.write(key: _keySelectedProvider, value: provider);
  Future<String> getSelectedProvider() async =>
      (await _storage.read(key: _keySelectedProvider)) ?? 'ollama';

  Future<void> saveSelectedModel(String model) => _storage.write(key: _keySelectedModel, value: model);
  Future<String> getSelectedModel() async =>
      (await _storage.read(key: _keySelectedModel)) ?? 'llama3.1:8b';

  Future<void> setBiometricEnabled(bool enabled) => _storage.write(key: _keyBiometricEnabled, value: enabled.toString());
  Future<bool> isBiometricEnabled() async => (await _storage.read(key: _keyBiometricEnabled)) == 'true';

  Future<void> saveLocalPin(String pin) => _storage.write(key: _keyLocalPin, value: pin);
  Future<String?> getLocalPin() => _storage.read(key: _keyLocalPin);
}
