import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;

import '../ask/chat_api.dart' show apiBaseUrl;
import 'studio_data.dart';

/// The story file attached to an application.
class StoryFile {
  const StoryFile({
    required this.bytes,
    required this.filename,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String filename;
  final String mimeType;

  String get sizeLabel {
    final kb = bytes.length / 1024;
    return kb < 1024
        ? '${kb.toStringAsFixed(0)} KB'
        : '${(kb / 1024).toStringAsFixed(1)} MB';
  }
}

/// One application to an organisation's call.
class StudioApplication {
  StudioApplication({
    required this.callId,
    required this.format,
    required this.title,
    required this.summary,
    required this.file,
    required this.name,
    required this.phone,
    required this.payout,
    required this.account,
  }) : submittedAt = DateTime.now();

  final String callId;
  final StoryFormat format;
  final String title;
  final String summary;
  final StoryFile file;
  final String name;
  final String phone;
  final PayoutMethod payout;

  /// Bank account details; empty for telebirr (paid to [phone]).
  final String account;
  final DateTime submittedAt;
}

/// Guesses a MIME type from a file name.
String mimeTypeFor(String filename) {
  final ext = filename.split('.').last.toLowerCase();
  return switch (ext) {
    'pdf' => 'application/pdf',
    'doc' => 'application/msword',
    'docx' =>
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'txt' => 'text/plain',
    'jpg' || 'jpeg' => 'image/jpeg',
    'png' => 'image/png',
    'mp3' => 'audio/mpeg',
    'm4a' || 'aac' => 'audio/mp4',
    'wav' => 'audio/wav',
    'ogg' => 'audio/ogg',
    'webm' => 'audio/webm',
    _ => 'application/octet-stream',
  };
}

/// Sends an application to the backend.
///
/// In demo mode ([kStudioDemo]) nothing leaves the phone. Otherwise the
/// application is posted as multipart form data to
/// `$apiBaseUrl/api/studio/applications`, an endpoint the backend still
/// needs to provide.
abstract final class StudioApi {
  static Future<void> submit(StudioApplication a) async {
    if (kStudioDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return;
    }
    final request =
        http.MultipartRequest(
            'POST',
            Uri.parse('$apiBaseUrl/api/studio/applications'),
          )
          ..fields.addAll({
            'callId': a.callId,
            'format': a.format.name,
            'title': a.title,
            'summary': a.summary,
            'name': a.name,
            'phone': a.phone,
            'payout': a.payout.name,
            'account': a.account,
          })
          ..files.add(
            http.MultipartFile.fromBytes(
              'story',
              a.file.bytes,
              filename: a.file.filename,
              contentType: MediaType.parse(a.file.mimeType),
            ),
          );
    final response = await request.send().timeout(const Duration(minutes: 2));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Studio upload failed (${response.statusCode})');
    }
  }
}
