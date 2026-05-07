class GroqTransportResponse {
  const GroqTransportResponse({
    required this.statusCode,
    required this.body,
  });

  final int statusCode;
  final String body;
}

Future<GroqTransportResponse> postGroqChatCompletion({
  required String url,
  required String apiKey,
  required Map<String, dynamic> payload,
}) {
  throw UnsupportedError('Groq transport is not supported on this platform.');
}
