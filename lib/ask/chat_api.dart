import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;

/// Backend base URL: the team's GBV backend on Render. Override at
/// build/run time, e.g. for a backend on this computer:
///   flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000
/// (Android emulator: use http://10.0.2.2:3000 to reach the host machine.)
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://bruh-backend-y06t.onrender.com',
);

class Citation {
  final String law;
  final String article;
  Citation(this.law, this.article);

  factory Citation.fromJson(Map<String, dynamic> j) =>
      Citation('${j['law'] ?? ''}', '${j['article'] ?? ''}');
}

class ChatReply {
  final String sessionId;
  final String language;
  final String answer;
  final String? transcript;
  final List<Citation> citations;
  final bool isEmergency;

  ChatReply({
    required this.sessionId,
    required this.language,
    required this.answer,
    required this.citations,
    required this.isEmergency,
    this.transcript,
  });

  factory ChatReply.fromJson(Map<String, dynamic> j) => ChatReply(
    sessionId: '${j['sessionId']}',
    language: '${j['language'] ?? 'en'}',
    answer: '${j['answer'] ?? ''}',
    transcript: j['transcript'] as String?,
    citations: ((j['citations'] as List?) ?? const [])
        .map((c) => Citation.fromJson(Map<String, dynamic>.from(c as Map)))
        .toList(),
    isEmergency: j['isEmergency'] == true,
  );
}

class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final int? retryAfterSeconds;
  ApiException(this.message, {this.statusCode, this.retryAfterSeconds});

  bool get isRateLimited => statusCode == 429;

  @override
  String toString() => message;
}

/// Client for the NestJS GBV legal chatbot backend.
class ChatApi {
  ChatApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 90);

  /// Kept between calls so follow-up questions keep their context.
  String? sessionId;

  /// [language]: null = reply in the language of the question; or 'am', 'ti', 'om', 'en'.
  Future<ChatReply> sendText(String message, {String? language}) async {
    final body = <String, dynamic>{'message': message};
    if (sessionId != null) body['sessionId'] = sessionId;
    if (language != null) body['language'] = language;
    final res = await _guard(
      () => _client
          .post(
            Uri.parse('$apiBaseUrl/api/chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(_timeout),
    );
    return _handle(res);
  }

  Future<ChatReply> sendVoice(
    Uint8List audio, {
    required String filename,
    required String mimeType,
    String? language,
  }) async {
    final req = http.MultipartRequest(
      'POST',
      Uri.parse('$apiBaseUrl/api/chat/voice'),
    );
    final parts = mimeType.split('/');
    req.files.add(
      http.MultipartFile.fromBytes(
        'audio',
        audio,
        filename: filename,
        contentType: MediaType(parts[0], parts[1]),
      ),
    );
    if (sessionId != null) req.fields['sessionId'] = sessionId!;
    if (language != null) req.fields['language'] = language;
    final res = await _guard(
      () async =>
          http.Response.fromStream(await _client.send(req).timeout(_timeout)),
    );
    return _handle(res);
  }

  /// Starts a fresh conversation (also clears it on the server).
  Future<void> reset() async {
    final id = sessionId;
    sessionId = null;
    if (id != null) {
      try {
        await _client
            .delete(Uri.parse('$apiBaseUrl/api/chat/$id'))
            .timeout(const Duration(seconds: 10));
      } catch (_) {
        /* not important */
      }
    }
  }

  Future<http.Response> _guard(Future<http.Response> Function() call) async {
    try {
      return await call();
    } on TimeoutException {
      throw ApiException(
        'The server took too long to answer. Please try again.',
      );
    } catch (_) {
      throw ApiException(
        'Cannot reach the server. Check your internet connection.',
      );
    }
  }

  ChatReply _handle(http.Response res) {
    Map<String, dynamic>? json;
    try {
      json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {}

    if (res.statusCode >= 200 && res.statusCode < 300 && json != null) {
      final reply = ChatReply.fromJson(json);
      sessionId = reply.sessionId;
      return reply;
    }
    final msg = json?['message'];
    throw ApiException(
      msg is List
          ? msg.join('\n')
          : (msg as String?) ?? 'Something went wrong (${res.statusCode}).',
      statusCode: res.statusCode,
      retryAfterSeconds: (json?['retryAfterSeconds'] as num?)?.toInt(),
    );
  }
}
