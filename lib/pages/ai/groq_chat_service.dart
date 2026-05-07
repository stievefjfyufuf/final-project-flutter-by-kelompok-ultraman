import 'dart:convert';

import 'package:schedule/pages/ai/groq_chat_transport_stub.dart'
    if (dart.library.io) 'package:schedule/pages/ai/groq_chat_transport_io.dart'
    if (dart.library.html) 'package:schedule/pages/ai/groq_chat_transport_web.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String groqApiKeyPreferenceKey = 'groq_api_key';
const String groqModelPreferenceKey = 'groq_model';

class GroqChatService {
  static const String defaultModel = 'llama-3.3-70b-versatile';
  static const String _baseUrl =
      'https://api.groq.com/openai/v1/chat/completions';
  static const String _envApiKey = String.fromEnvironment('GROQ_API_KEY');

  Future<String> createChatCompletion({
    required List<Map<String, String>> messages,
    double temperature = 0.2,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final savedApiKey = prefs.getString(groqApiKeyPreferenceKey)?.trim() ?? '';
    final apiKey = savedApiKey.isNotEmpty ? savedApiKey : _envApiKey.trim();
    final model = prefs.getString(groqModelPreferenceKey) ?? defaultModel;

    if (apiKey.isEmpty) {
      throw const GroqChatException(
        'Groq API key belum diatur. Isi API key di Settings > AI Chatbot.',
      );
    }

    final response = await postGroqChatCompletion(
      url: _baseUrl,
      apiKey: apiKey,
      payload: {
        'model': model,
        'temperature': temperature,
        'messages': messages,
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw GroqChatException(
        'Groq error ${response.statusCode}: ${_readErrorMessage(response.body)}',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = decoded['choices'] as List<dynamic>? ?? [];
    if (choices.isEmpty) {
      throw const GroqChatException('Groq tidak mengirim jawaban.');
    }

    final message = choices.first['message'] as Map<String, dynamic>?;
    return (message?['content'] as String?)?.trim() ?? '';
  }

  String _readErrorMessage(String body) {
    try {
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final error = decoded['error'];
      if (error is Map<String, dynamic>) {
        return error['message']?.toString() ?? body;
      }
    } catch (_) {
      return body;
    }
    return body;
  }
}

class GroqChatException implements Exception {
  const GroqChatException(this.message);

  final String message;

  @override
  String toString() => message;
}
