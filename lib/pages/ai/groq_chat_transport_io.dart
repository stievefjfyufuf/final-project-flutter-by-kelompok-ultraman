import 'dart:convert';
import 'dart:io';

import 'package:schedule/pages/ai/groq_chat_transport_stub.dart';

Future<GroqTransportResponse> postGroqChatCompletion({
  required String url,
  required String apiKey,
  required Map<String, dynamic> payload,
}) async {
  final client = HttpClient();
  try {
    final request = await client.postUrl(Uri.parse(url));
    request.headers.contentType = ContentType.json;
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $apiKey');
    request.write(jsonEncode(payload));

    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();

    return GroqTransportResponse(
      statusCode: response.statusCode,
      body: body,
    );
  } finally {
    client.close();
  }
}
