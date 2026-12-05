import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Plays a page's recorded voiceover (one clip, or several in a row) and
/// reports how far through it is, so the words can be marked as they are
/// spoken.
///
/// The player is only created the first time something is played, so
/// screens that never use Listen (and widget tests) never touch the audio
/// plugin. Any playback failure returns false, and the caller falls back to
/// the estimated reading pace.
class VoicePlayer {
  VoicePlayer({required this.onProgress});

  /// Off in widget tests, which have no audio plugin: [play] then returns
  /// false at once and callers use their reading-pace estimate.
  static bool enabled = true;

  /// Called as playback moves (for repainting the word marker).
  final VoidCallback onProgress;

  AudioPlayer? _player;
  final List<StreamSubscription<Object?>> _subs = [];
  Completer<void>? _clipDone;
  int _run = 0;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  int _clip = 0;

  /// Which clip of the playlist is playing (0 is the first).
  int get clipIndex => _clip;

  /// How far through the current clip, 0 to 1.
  double get progress {
    final total = _duration.inMilliseconds;
    if (total == 0) return 0;
    return (_position.inMilliseconds / total).clamp(0.0, 1.0);
  }

  AudioPlayer _ensure() {
    final existing = _player;
    if (existing != null) return existing;
    final p = AudioPlayer();
    _subs
      ..add(
        p.onPositionChanged.listen((d) {
          _position = d;
          onProgress();
        }),
      )
      ..add(p.onDurationChanged.listen((d) => _duration = d))
      ..add(
        p.onPlayerComplete.listen((_) {
          _position = _duration;
          onProgress();
          final done = _clipDone;
          if (done != null && !done.isCompleted) done.complete();
        }),
      );
    return _player = p;
  }

  /// Plays [clips] (asset paths) one after another, then calls [onDone].
  /// Returns false if audio can't play here.
  Future<bool> play(List<String> clips, {required VoidCallback onDone}) async {
    final run = ++_run;
    _cancelClip();
    if (!enabled) return false;
    try {
      final p = _ensure();
      await p.stop();
      for (final (i, clip) in clips.indexed) {
        if (run != _run) return true;
        _clip = i;
        _position = Duration.zero;
        _duration = Duration.zero;
        final done = _clipDone = Completer<void>();
        await p.setSource(AssetSource(clip.replaceFirst('assets/', '')));
        _duration = await p.getDuration() ?? Duration.zero;
        if (run != _run) return true;
        await p.resume();
        await done.future;
      }
      if (run == _run) onDone();
      return true;
    } catch (e) {
      debugPrint('Voiceover could not play: $e');
      return false;
    }
  }

  /// Pauses the clip playing now; [resume] carries on from there.
  Future<void> pause() async {
    try {
      await _player?.pause();
    } catch (_) {}
  }

  /// Carries on after [pause].
  Future<void> resume() async {
    try {
      await _player?.resume();
    } catch (_) {}
  }

  /// Stops whatever is playing (no [onDone]).
  Future<void> stop() async {
    _run++;
    _cancelClip();
    _position = Duration.zero;
    try {
      await _player?.stop();
    } catch (_) {}
  }

  void _cancelClip() {
    final done = _clipDone;
    if (done != null && !done.isCompleted) done.complete();
  }

  void dispose() {
    _run++;
    _cancelClip();
    for (final s in _subs) {
      s.cancel();
    }
    _player?.dispose();
  }
}
