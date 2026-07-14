import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import 'sse_client.dart';

const String _baseUrl = 'https://adp-plus-review.vercel.app';
const _uuid = Uuid();

class ChatService {
  final SseClient _sseClient = SseClient();

  String generateChatId() => _uuid.v4();

  String generateSessionId() {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final rand = _uuid.v4().substring(0, 8).toLowerCase();
    return 'sid-$ts-$rand';
  }

  Stream<SseEvent> sendMessage({
    required String chatId,
    required String sessionId,
    required List<Map<String, String>> messages,
  }) {
    return _sseClient.stream(
      uri: Uri.parse('$_baseUrl/api/chat'),
      headers: {'X-Platform': 'ios'},
      body: jsonEncode({
        'chatId': chatId,
        'sid': sessionId,
        'messages': messages,
      }),
    );
  }

  Future<String> generateTitle({
    required String userMessage,
    required String noaResponse,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/title'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userMessage': userMessage,
          'noaResponse': noaResponse,
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['title'] ?? 'New Chat';
      }
    } catch (_) {}
    return userMessage.length > 30
        ? '${userMessage.substring(0, 30)}...'
        : userMessage;
  }

  Future<List<Map<String, dynamic>>> loadChats(String sessionId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/chats?sid=$sessionId'),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['chats'] ?? []);
      }
    } catch (_) {}
    return [];
  }

  Future<void> saveChat({
    required String chatId,
    required String sessionId,
    required String title,
    required List<Map<String, String>> messages,
  }) async {
    try {
      await http.post(
        Uri.parse('$_baseUrl/api/chats'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id': chatId,
          'sid': sessionId,
          'title': title,
          'messages': messages,
        }),
      );
    } catch (_) {}
  }

  Future<void> sendFeedback({
    required String chatId,
    required String messageId,
    required String type,
  }) async {
    try {
      await http.post(
        Uri.parse('$_baseUrl/api/feedback'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'chatId': chatId,
          'messageId': messageId,
          'type': type,
        }),
      );
    } catch (_) {}
  }

  Future<void> deleteChat({
    required String chatId,
    required String sessionId,
  }) async {
    try {
      await http.delete(
        Uri.parse('$_baseUrl/api/chats?id=$chatId&sid=$sessionId'),
      );
    } catch (_) {}
  }

  Future<void> deleteAllChats(String sessionId) async {
    try {
      final chats = await loadChats(sessionId);
      await Future.wait(
        chats.map((chat) => deleteChat(
              chatId: chat['id'] ?? '',
              sessionId: sessionId,
            )),
      );
    } catch (_) {}
  }

  void dispose() => _sseClient.close();
}
