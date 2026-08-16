import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';
import '../tools/academic_tools.dart';

enum AIProviderType {
  openAI,
  ollama,
}

class AIResponse {
  final String content;
  final List<Map<String, dynamic>> toolCalls;
  final bool isSuccess;
  final String? errorMessage;

  AIResponse({
    required this.content,
    this.toolCalls = const [],
    this.isSuccess = true,
    this.errorMessage,
  });
}

abstract class AIProviderAdapter {
  Future<AIResponse> sendMessage({
    required List<ChatMessage> history,
    required String systemPrompt,
    String? model,
  });

  Future<bool> testConnection();
  Future<List<String>> getAvailableModels();
}

/// Adaptador para OpenAI (GPT-4o, GPT-4o-mini)
class OpenAIAdapter implements AIProviderAdapter {
  final String apiKey;
  final String defaultModel;

  OpenAIAdapter({
    required this.apiKey,
    this.defaultModel = 'gpt-4o-mini',
  });

  @override
  Future<AIResponse> sendMessage({
    required List<ChatMessage> history,
    required String systemPrompt,
    String? model,
  }) async {
    try {
      final messages = [
        {'role': 'system', 'content': systemPrompt},
        ...history.map((m) => m.toOpenAIMap()),
      ];

      final body = {
        'model': model ?? defaultModel,
        'messages': messages,
        'tools': AcademicTools.getAllTools(),
        'temperature': 0.3,
      };

      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final choice = data['choices'][0]['message'];
        final textContent = choice['content'] ?? '';
        final List<Map<String, dynamic>> toolCalls = [];

        if (choice['tool_calls'] != null) {
          for (final tc in choice['tool_calls']) {
            toolCalls.add({
              'id': tc['id'],
              'name': tc['function']['name'],
              'arguments': jsonDecode(tc['function']['arguments']),
            });
          }
        }

        return AIResponse(
          content: textContent,
          toolCalls: toolCalls,
          isSuccess: true,
        );
      } else {
        return AIResponse(
          content: '',
          isSuccess: false,
          errorMessage: 'Error ${response.statusCode}: ${response.body}',
        );
      }
    } catch (e) {
      return AIResponse(
        content: '',
        isSuccess: false,
        errorMessage: 'Fallo de conexión OpenAI: ${e.toString()}',
      );
    }
  }

  @override
  Future<bool> testConnection() async {
    try {
      final res = await http.get(
        Uri.parse('https://api.openai.com/v1/models'),
        headers: {'Authorization': 'Bearer $apiKey'},
      );
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<String>> getAvailableModels() async {
    return ['gpt-4o-mini', 'gpt-4o', 'gpt-3.5-turbo'];
  }
}

/// Adaptador para Ollama Local / Red LAN
class OllamaAdapter implements AIProviderAdapter {
  final String endpointUrl; // ej. http://10.0.2.2:11434 o http://192.168.1.100:11434
  final String defaultModel; // ej. llama3.1:8b o qwen2.5:7b

  OllamaAdapter({
    required this.endpointUrl,
    this.defaultModel = 'llama3.1:8b',
  });

  String get _normalizedUrl {
    var url = endpointUrl.trim();
    if (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  @override
  Future<AIResponse> sendMessage({
    required List<ChatMessage> history,
    required String systemPrompt,
    String? model,
  }) async {
    try {
      final messages = [
        {'role': 'system', 'content': systemPrompt},
        ...history.map((m) => m.toOpenAIMap()),
      ];

      final body = {
        'model': model ?? defaultModel,
        'messages': messages,
        'tools': AcademicTools.getAllTools(),
        'stream': false,
      };

      // Ollama endpoint compatible con OpenAI v1 o /api/chat
      final response = await http.post(
        Uri.parse('$_normalizedUrl/v1/chat/completions'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 45));

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final choice = data['choices'][0]['message'];
        final textContent = choice['content'] ?? '';
        final List<Map<String, dynamic>> toolCalls = [];

        if (choice['tool_calls'] != null) {
          for (final tc in choice['tool_calls']) {
            toolCalls.add({
              'id': tc['id'] ?? 'call_${DateTime.now().millisecondsSinceEpoch}',
              'name': tc['function']['name'],
              'arguments': tc['function']['arguments'] is String
                  ? jsonDecode(tc['function']['arguments'])
                  : tc['function']['arguments'],
            });
          }
        }

        return AIResponse(
          content: textContent,
          toolCalls: toolCalls,
          isSuccess: true,
        );
      } else {
        return AIResponse(
          content: '',
          isSuccess: false,
          errorMessage: 'Ollama Error ${response.statusCode}: ${response.body}',
        );
      }
    } catch (e) {
      return AIResponse(
        content: '',
        isSuccess: false,
        errorMessage: 'No se pudo conectar a Ollama en $_normalizedUrl (${e.toString()})',
      );
    }
  }

  @override
  Future<bool> testConnection() async {
    try {
      final res = await http
          .get(Uri.parse('$_normalizedUrl/api/tags'))
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<String>> getAvailableModels() async {
    try {
      final res = await http
          .get(Uri.parse('$_normalizedUrl/api/tags'))
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        final List models = data['models'] ?? [];
        return models.map<String>((m) => m['name'] as String).toList();
      }
    } catch (_) {}
    return [defaultModel];
  }
}
