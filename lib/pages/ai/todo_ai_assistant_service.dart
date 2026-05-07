import 'dart:convert';

import 'package:schedule/pages/ai/groq_chat_service.dart';
import 'package:schedule/pages/ai/todo_ai_repository.dart';

class TodoAiAssistantService {
  TodoAiAssistantService({
    GroqChatService? groqChatService,
    TodoAiRepository? repository,
  })  : _groqChatService = groqChatService ?? GroqChatService(),
        _repository = repository ?? TodoAiRepository();

  final GroqChatService _groqChatService;
  final TodoAiRepository _repository;

  Future<TodoAiResponse> send({
    required String userMessage,
    required List<TodoChatMessage> history,
  }) async {
    final context = _repository.buildContextForAi();
    final messages = [
      {'role': 'system', 'content': _systemPrompt(context)},
      ...history.take(8).map((message) => {
            'role': message.isUser ? 'user' : 'assistant',
            'content': message.text,
          }),
      {'role': 'user', 'content': userMessage},
    ];

    try {
      final raw =
          await _groqChatService.createChatCompletion(messages: messages);
      final decoded = _decodeAssistantJson(raw);
      final actions = _actionsFromDecoded(decoded);
      final actionResults = await _repository.applyActions(actions);
      final reply = _stringValue(decoded['reply'], fallback: raw);
      final recommendations = _stringList(decoded['recommendations']);

      return TodoAiResponse(
        reply: _composeReply(reply, actionResults, recommendations),
        actionResults: actionResults,
        recommendations: recommendations,
      );
    } on GroqChatException catch (error) {
      return TodoAiResponse(
        reply: '${error.message}\n\nRekomendasi lokal:\n'
            '${_repository.localRecommendations().map((item) => '- $item').join('\n')}',
        actionResults: const [],
        recommendations: _repository.localRecommendations(),
      );
    } catch (error) {
      return TodoAiResponse(
        reply: 'AI belum bisa memproses pesan itu: $error',
        actionResults: const [],
        recommendations: _repository.localRecommendations(),
      );
    }
  }

  String _systemPrompt(String context) {
    return '''
You are an AI productivity assistant inside a Flutter app.
You can read the Hive database context below and return JSON only.

Hive database context:
$context

Rules:
- Reply in Indonesian.
- Use todo, lucky box, and level progress context when answering or recommending.
- You may recommend priorities based on todo time, days, open/done status, title, description, notes, lucky reward/spin status, and level progress.
- For CRUD requests, return todo actions that the app can execute.
- Use existing todo ids from context for update/delete/complete/reopen.
- Lucky box and level progress are read-only for now, so do not return actions that change them.
- For time, use 24-hour HH:mm format or null.
- Valid days: Monday, Tuesday, Wedenesday, Thursday, Friday, Saturday, Sunday.
- Return valid JSON only, with this schema:
{
  "reply": "short user-facing response",
  "actions": [
    {
      "type": "create|update|delete|complete|reopen",
      "id": 1,
      "title": "optional",
      "description": "optional",
      "notes": "optional",
      "days": ["Monday"],
      "time": "09:00",
      "done": false
    }
  ],
  "recommendations": ["optional priority item"]
}
''';
  }

  Map<String, dynamic> _decodeAssistantJson(String raw) {
    final trimmed = raw.trim();
    final fenced = RegExp(r'```(?:json)?\s*([\s\S]*?)```').firstMatch(trimmed);
    final jsonText = fenced?.group(1)?.trim() ?? trimmed;
    final decoded = jsonDecode(jsonText);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return {'reply': raw, 'actions': [], 'recommendations': []};
  }

  List<Map<String, dynamic>> _actionsFromDecoded(Map<String, dynamic> decoded) {
    final actions = decoded['actions'];
    if (actions is! List) {
      return const [];
    }

    return actions
        .whereType<Map>()
        .map((action) => action.cast<String, dynamic>())
        .toList();
  }

  List<String> _stringList(dynamic value) {
    if (value is! List) {
      return const [];
    }
    return value.map((item) => item.toString()).toList();
  }

  String _stringValue(dynamic value, {String fallback = ''}) {
    if (value == null) {
      return fallback;
    }
    return value.toString();
  }

  String _composeReply(
    String reply,
    List<String> actionResults,
    List<String> recommendations,
  ) {
    final buffer = StringBuffer(reply.trim());

    if (actionResults.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln()
        ..writeln('Aksi yang dilakukan:');
      for (final result in actionResults) {
        buffer.writeln('- $result');
      }
    }

    if (recommendations.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('Prioritas rekomendasi:');
      for (final item in recommendations) {
        buffer.writeln('- $item');
      }
    }

    return buffer.toString().trim();
  }
}

class TodoChatMessage {
  const TodoChatMessage({
    required this.text,
    required this.isUser,
  });

  final String text;
  final bool isUser;
}

class TodoAiResponse {
  const TodoAiResponse({
    required this.reply,
    required this.actionResults,
    required this.recommendations,
  });

  final String reply;
  final List<String> actionResults;
  final List<String> recommendations;
}
