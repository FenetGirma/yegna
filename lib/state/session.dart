import 'package:flutter/foundation.dart';

import '../content/models.dart';
import '../studio/studio_api.dart';

enum AppMode { kids, adult }

/// One pass through a story. Lives in memory only.
class StoryRun {
  StoryRun(this.story);

  final Story story;

  int chapter = 0;

  /// How much the main character trusts you. Kind replies raise it and
  /// unlock extra scenes; it carries across chapters in one run.
  int trust = 0;

  /// First reply chosen at each choice step ("chapter:step" → option).
  /// Trying a different reply afterwards is exploration and doesn't count.
  final Map<String, int> _firstChoice = {};

  /// Records a reply. Returns true if it was the first one at this step
  /// (and so changed trust).
  bool choose(int chapter, int step, ReplyOption option, int index) {
    final key = '$chapter:$step';
    if (_firstChoice.containsKey(key)) return false;
    _firstChoice[key] = index;
    trust += option.trust;
    return true;
  }
}

/// Everything ECHO knows about the current session.
///
/// Nothing here is ever written to disk: closing the app or calling [wipe]
/// forgets it all. That is the whole privacy model, so keep it that way.
class Session extends ChangeNotifier {
  /// Language the app starts in (and returns to after a wipe): Amharic.
  /// Widget tests set English, the language they are written in.
  static Lang defaultLang = Lang.am;

  Lang _lang = defaultLang;
  AppMode? _mode;
  StoryRun? _run;
  bool _listen = false;
  double _textScale = 1;
  final Map<String, Set<int>> _done = {};
  final Map<String, int> _stars = {};
  final List<StudioApplication> _applications = [];

  Lang get lang => _lang;

  /// Studio: applications made in this session, newest first (kept in
  /// memory only, like everything else here).
  List<StudioApplication> get applications => List.unmodifiable(_applications);

  bool hasApplied(String callId) =>
      _applications.any((a) => a.callId == callId);

  void addApplication(StudioApplication application) {
    _applications.insert(0, application);
    notifyListeners();
  }

  AppMode? get mode => _mode;
  StoryRun? get run => _run;

  /// Adult: whether the voice reads each page (off until tapped, so a
  /// voice never starts out loud by surprise).
  bool get listen => _listen;

  void toggleListen() {
    _listen = !_listen;
    notifyListeners();
  }

  /// Adult: story text size, cycled with the "Aa" button.
  double get textScale => _textScale;

  static const textScales = [1.0, 1.15, 1.3];

  void cycleTextScale() {
    final i = textScales.indexOf(_textScale);
    _textScale = textScales[(i + 1) % textScales.length];
    notifyListeners();
  }

  /// Whether a chapter was finished in this session. Kids see it as the
  /// story's safety star; Adult as progress on the story card.
  bool isDone(String storyId, int chapter) =>
      _done[storyId]?.contains(chapter) ?? false;

  /// How many chapters of a story were finished in this session.
  int doneCount(String storyId) => _done[storyId]?.length ?? 0;

  void markDone(String storyId, int chapter) {
    if ((_done[storyId] ??= {}).add(chapter)) notifyListeners();
  }

  /// Kids: the most brave stars (0 to 3) earned in a story this session.
  int starsFor(String storyId, int chapter) => _stars['$storyId:$chapter'] ?? 0;

  /// Kids: keeps the best number of brave stars for a story.
  void setStars(String storyId, int chapter, int stars) {
    final key = '$storyId:$chapter';
    if (stars <= (_stars[key] ?? 0)) return;
    _stars[key] = stars;
    notifyListeners();
  }

  void setLang(Lang lang) {
    if (lang == _lang) return;
    _lang = lang;
    notifyListeners();
  }

  void setMode(AppMode? mode) {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
  }

  StoryRun startRun(Story story) {
    _run = StoryRun(story);
    notifyListeners();
    return _run!;
  }

  void endRun() {
    if (_run == null) return;
    _run = null;
    notifyListeners();
  }

  /// Forget everything and return to defaults.
  void wipe() {
    _lang = defaultLang;
    _mode = null;
    _run = null;
    _listen = false;
    _textScale = 1;
    _done.clear();
    _stars.clear();
    _applications.clear();
    notifyListeners();
  }
}
