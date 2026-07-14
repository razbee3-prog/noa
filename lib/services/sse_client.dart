import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class SseEvent {
  final String? event;
  final String data;
  const SseEvent({this.event, required this.data});
}

class SseClient {
  final http.Client _client;

  SseClient({http.Client? client}) : _client = client ?? http.Client();

  Stream<SseEvent> stream({
    required Uri uri,
    required Map<String, String> headers,
    required String body,
  }) async* {
    final request = http.Request('POST', uri)
      ..headers.addAll({
        'Content-Type': 'application/json',
        'Accept': 'text/event-stream',
        ...headers,
      })
      ..body = body;

    final response = await _client.send(request);

    if (response.statusCode != 200) {
      final errorBody = await response.stream.bytesToString();
      throw Exception('SSE failed (${response.statusCode}): $errorBody');
    }

    String buffer = '';

    await for (final chunk in response.stream.transform(utf8.decoder)) {
      buffer += chunk;

      while (buffer.contains('\n\n')) {
        final eventEnd = buffer.indexOf('\n\n');
        final rawEvent = buffer.substring(0, eventEnd);
        buffer = buffer.substring(eventEnd + 2);

        final event = _parseEvent(rawEvent);
        if (event != null) {
          yield event;
        }
      }
    }
  }

  SseEvent? _parseEvent(String raw) {
    String? eventType;
    String data = '';

    for (final line in raw.split('\n')) {
      if (line.startsWith('event:')) {
        eventType = line.substring(6).trim();
      } else if (line.startsWith('data:')) {
        data += line.substring(5).trim();
      }
    }

    if (data.isEmpty) return null;
    return SseEvent(event: eventType, data: data);
  }

  void close() => _client.close();
}
