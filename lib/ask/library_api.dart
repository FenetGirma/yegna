import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../l10n/lang.dart';
import 'chat_api.dart' show apiBaseUrl;

/// A law or report served by the GBV backend from its uploads folder:
/// the same documents the Ask assistant answers from.
class LibraryDoc {
  const LibraryDoc({
    required this.id,
    required this.isLaw,
    required this.title,
    required this.description,
    required this.source,
    required this.url,
    this.year,
    this.pages,
    this.sizeBytes,
  });

  final String id;
  final bool isLaw;
  final Map<String, String> title;
  final Map<String, String> description;
  final String source;
  final int? year;
  final int? pages;
  final int? sizeBytes;

  /// Absolute link to the PDF (opens in the browser's PDF viewer).
  final Uri url;

  String titleIn(Lang lang) => title[lang.name] ?? title['en'] ?? '';
  String descriptionIn(Lang lang) =>
      description[lang.name] ?? description['en'] ?? '';

  /// "1.1 MB" / "250 KB".
  String? get sizeLabel {
    final b = sizeBytes;
    if (b == null) return null;
    return b >= 1000000
        ? '${(b / 1000000).toStringAsFixed(1)} MB'
        : '${(b / 1000).round()} KB';
  }

  factory LibraryDoc.fromJson(Map<String, dynamic> j) => LibraryDoc(
    id: '${j['id']}',
    isLaw: j['kind'] == 'law',
    title: _texts(j['title']),
    description: _texts(j['description']),
    source: '${j['source'] ?? ''}',
    year: (j['year'] as num?)?.toInt(),
    pages: (j['pages'] as num?)?.toInt(),
    sizeBytes: (j['sizeBytes'] as num?)?.toInt(),
    url: Uri.parse(apiBaseUrl).resolve('${j['url']}'),
  );

  static Map<String, String> _texts(Object? v) => v is Map
      ? {for (final e in v.entries) '${e.key}': '${e.value}'}
      : const {};
}

class LibraryApi {
  LibraryApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<LibraryDoc>> list() async {
    final res = await _client
        .get(Uri.parse('$apiBaseUrl/api/library'))
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
    final data = jsonDecode(utf8.decode(res.bodyBytes)) as List;
    return [
      for (final d in data)
        LibraryDoc.fromJson(Map<String, dynamic>.from(d as Map)),
    ];
  }
}
