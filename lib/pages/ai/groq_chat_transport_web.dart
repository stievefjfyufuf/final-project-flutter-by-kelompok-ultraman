// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:convert';
import 'dart:html';

import 'package:schedule/pages/ai/groq_chat_transport_stub.dart';

Future<GroqTransportResponse> postGroqChatCompletion({
  required String url,
  required String apiKey,
  required Map<String, dynamic> payload,
}) async {
  final request = HttpRequest();

  request
    ..open('POST', url)
    ..setRequestHeader('Content-Type', 'application/json')
    ..setRequestHeader('Authorization', 'Bearer $apiKey');

  final completer = request.onLoadEnd.first.then((_) {
    return GroqTransportResponse(
      statusCode: request.status ?? 0,
      body: request.responseText ?? '',
    );
  });

  request.send(jsonEncode(payload));
  return completer;
}
