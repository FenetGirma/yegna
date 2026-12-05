import 'dart:io' as io;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class VoiceRecording {
  final Uint8List bytes;
  final String filename;
  final String mimeType;
  final Duration duration;
  VoiceRecording(this.bytes, this.filename, this.mimeType, this.duration);
}

/// Records a voice message: WAV in the browser (works in every browser), AAC/m4a on mobile.
class VoiceRecorder {
  final AudioRecorder _recorder = AudioRecorder();
  DateTime? _startedAt;
  bool _wav = true;

  Future<bool> hasPermission() => _recorder.hasPermission();

  Future<void> start() async {
    String path = '';
    RecordConfig config;
    if (kIsWeb) {
      _wav = await _recorder.isEncoderSupported(AudioEncoder.wav);
      config = RecordConfig(
        encoder: _wav ? AudioEncoder.wav : AudioEncoder.opus,
        sampleRate: 16000,
        numChannels: 1,
      );
    } else {
      _wav = false;
      final dir = await getTemporaryDirectory();
      path = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      config = const RecordConfig(
        encoder: AudioEncoder.aacLc,
        sampleRate: 16000,
        numChannels: 1,
        bitRate: 64000,
      );
    }
    await _recorder.start(config, path: path);
    _startedAt = DateTime.now();
  }

  /// Stops and returns the recording, or null if nothing usable was recorded.
  Future<VoiceRecording?> stop() async {
    final path = await _recorder.stop();
    final duration = DateTime.now().difference(_startedAt ?? DateTime.now());
    if (path == null || duration < const Duration(milliseconds: 700)) {
      return null;
    }

    final Uint8List bytes;
    if (kIsWeb) {
      // On web `path` is a blob: URL.
      bytes = (await http.get(Uri.parse(path))).bodyBytes;
    } else {
      final file = io.File(path);
      bytes = await file.readAsBytes();
      await file.delete().catchError((_) => file);
    }
    if (bytes.isEmpty) return null;

    if (kIsWeb) {
      return _wav
          ? VoiceRecording(bytes, 'voice.wav', 'audio/wav', duration)
          : VoiceRecording(bytes, 'voice.webm', 'audio/webm', duration);
    }
    return VoiceRecording(bytes, 'voice.m4a', 'audio/mp4', duration);
  }

  Future<void> cancel() => _recorder.cancel();

  Future<void> dispose() => _recorder.dispose();
}
