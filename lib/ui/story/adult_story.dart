import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../content/models.dart';
import '../../l10n/strings.dart';
import '../../state/session.dart';
import '../../state/session_scope.dart';
import '../flow.dart';
import '../theme.dart';
import '../widgets/language_switcher.dart';
import '../widgets/quick_exit_button.dart';
import '../widgets/common.dart';
import 'choice_panel.dart';
import 'comic_panel.dart';
import 'story_extras.dart';
import 'story_parts.dart';
import 'voice_player.dart';

/// Adult story, read like a comic book: one line per page.
///
///   ‹  Love or surveillance?                     [Exit]
///      ፍቅር ወይስ ክትትል?
///   (🎧 Listen)                              (Aa | አማ ⌄)
///   ┌ 10 PM ───────────────────────────────┐
///   │   picture (or a phone chat, for texts) │
///   └────────────────────────────────────────┘
///   ዳዊት · መልእክት                       ← who speaks
///   “ምንድነው ሚዘጋሽ?…”                   ← the line, in full, in the
///                                         chosen language only
///               ● ● ● ━ ○ ○
///   (←)  [            Next →            ]
///
/// The text is always there in full. With Listen on, the story plays by
/// itself: the voice reads each page (the word being read is marked), then
/// the next page comes up. It stops at a choice and at an outcome (the
/// reader decides when to go on), and at the end. Next and Back still work
/// at any time. Listen starts
/// off, so a voice never starts out loud by surprise.
class AdultStoryScreen extends StatefulWidget {
  const AdultStoryScreen({super.key, required this.chapterIndex});

  final int chapterIndex;

  @override
  State<AdultStoryScreen> createState() => _AdultStoryScreenState();
}

/// One page: a line of a scene, a choice, the outcome of a choice, or the
/// closing lesson.
sealed class _Page {
  const _Page(this.beat);

  /// Groups pages that belong together (pages of one scene share it, so
  /// the picture stays still and Listen turns them by itself).
  final int beat;
}

class _LinePage extends _Page {
  const _LinePage(
    super.beat, {
    required this.lines,
    required this.index,
    required this.image,
    required this.place,
    required this.unlocked,
    this.caption,
  });

  /// Every line of the scene (for earlier messages in a phone chat).
  final List<Line> lines;
  final int index;
  final String? image;
  final Place place;
  final bool unlocked;

  /// Picture tag; the place is used when there is none.
  final Tx? caption;

  Line get line => lines[index];
}

class _ChoicePage extends _Page {
  const _ChoicePage(super.beat, this.choice);
  final ChoiceBeat choice;

  /// The replies lead to their own pages (reaction, what happens next,
  /// outcome) instead of a reaction under the cards.
  bool get branches =>
      choice.options.any((o) => o.outcome.isNotEmpty || o.result != null);
}

class _ResultPage extends _Page {
  const _ResultPage(super.beat, {required this.option, required this.choice});
  final ReplyOption option;

  /// Index of the choice page's beat (to go back and try the other reply).
  final int choice;
}

class _LessonPage extends _Page {
  const _LessonPage(super.beat, this.lesson);
  final LessonBeat lesson;
}

/// Page groups for a choice's own path, kept apart from scene indexes.
const _pathGroup = 10000;
const _resultGroup = 20000;

class _ChoiceState {
  int? selected;
  int? reacted;
  bool counted = false;
}

class _AdultStoryScreenState extends State<AdultStoryScreen>
    with SingleTickerProviderStateMixin {
  // Reading pace estimate, for lines without a recording.
  static const _leadMs = 300;
  static const _perWordMs = 340;
  static const _tailMs = 700;

  /// Pauses before Listen turns the page by itself.
  static const _sameSceneMs = 450;
  static const _newSceneMs = 1000;

  late final AnimationController _clock = AnimationController(vsync: this)
    ..addListener(() => setState(() {}))
    ..addStatusListener(_onRead);

  /// The page's recorded voiceover, when the story is recorded in the
  /// reader's language.
  late final VoicePlayer _voice = VoicePlayer(
    onProgress: () {
      if (mounted) setState(() {});
    },
  );

  /// The current page is being read by a recording (not the estimate).
  bool _voicing = false;

  int _page = 0;
  bool _forward = true;
  bool _complete = false;
  final Map<int, _ChoiceState> _choices = {};
  Lang? _lang;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = context.session.lang;
    if (_lang != null && lang != _lang) {
      // Language changed mid-page: read it again in the new language.
      WidgetsBinding.instance.addPostFrameCallback((_) => _read());
    }
    _lang = lang;
  }

  @override
  void dispose() {
    _voice.dispose();
    _clock.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ pages

  List<_Page> _pages(StoryRun run) {
    final chapter = run.story.chapters[widget.chapterIndex];
    return [
      for (final (b, beat) in chapter.beats.indexed)
        ...switch (beat) {
          NarrationBeat(
            :final lines,
            :final image,
            :final scene,
            :final caption,
          ) =>
            [
              for (var i = 0; i < lines.length; i++)
                _LinePage(
                  b,
                  lines: lines,
                  index: i,
                  image: image,
                  place: scene.place,
                  unlocked: false,
                  caption: caption,
                ),
            ],
          // Extra scenes only once kind replies have earned them.
          UnlockBeat(:final lines, :final image, :final scene, :final minTrust)
              when run.trust >= minTrust =>
            [
              for (var i = 0; i < lines.length; i++)
                _LinePage(
                  b,
                  lines: lines,
                  index: i,
                  image: image,
                  place: scene.place,
                  unlocked: true,
                ),
            ],
          ChoiceBeat() => [_ChoicePage(b, beat), ..._path(b, beat, run.story)],
          LessonBeat() => [_LessonPage(b, beat)],
          // Spot-what-feels-off and care-vs-control wait for their designs.
          _ => const <_Page>[],
        },
    ];
  }

  /// After a reply with its own path: the reply itself (sent as the
  /// reader's character, when the story has one), the reaction and what
  /// happens next (one page per line), then the outcome card.
  List<_Page> _path(int b, ChoiceBeat choice, Story story) {
    final i = _choices[b]?.reacted;
    if (i == null) return const [];
    final option = choice.options[i];
    if (option.outcome.isEmpty && option.result == null) return const [];
    final me = story.protagonist;
    final lines = [
      if (me != null)
        Line(option.text, speaker: me, message: true, audio: option.audio),
      option.reaction,
      ...option.outcome,
    ];
    return [
      for (var k = 0; k < lines.length; k++)
        _LinePage(
          _pathGroup + b,
          lines: lines,
          index: k,
          // A line without its own picture keeps the choice's (e.g. the
          // night scene behind her reply).
          image: choice.image,
          place: choice.scene.place,
          unlocked: false,
          // Tagged with the reply chosen: shows which path this is.
          caption: option.label ?? choice.caption,
        ),
      if (option.result != null)
        _ResultPage(_resultGroup + b, option: option, choice: b),
    ];
  }

  void _go(int delta, List<_Page> pages, StoryRun run) {
    final next = _page + delta;
    if (next < 0) return;
    if (next >= pages.length) {
      _finish(run);
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _forward = delta > 0;
      _page = next;
    });
    _read();
  }

  void _finish(StoryRun run) {
    _clock.stop();
    _voice.stop();
    SessionScope.read(context).markDone(run.story.id, widget.chapterIndex);
    HapticFeedback.mediumImpact();
    setState(() => _complete = true);
  }

  // ---------------------------------------------------------- reading

  int _lineMs(String text) =>
      _leadMs + text.split(RegExp(r'\s+')).length * _perWordMs + _tailMs;

  /// The page's recordings in [lang] (none if the story isn't recorded
  /// in it).
  static List<String> _clips(_Page page, Story story, Lang lang) {
    final names = switch (page) {
      _LinePage(:final line) => [?line.audio],
      _ChoicePage(:final choice) => [?choice.promptAudio],
      _ResultPage(:final option) => [?option.resultAudio],
      _LessonPage(:final lesson) => lesson.audio,
    };
    return [for (final name in names) ?story.voice(name, lang)];
  }

  /// Starts reading the current page if Listen is on: the recording when
  /// there is one, else the estimated pace (story lines only).
  void _read() {
    if (!mounted) return;
    final session = SessionScope.read(context);
    final run = session.run;
    _voice.stop();
    _voicing = false;
    if (run == null || _complete) return;
    final pages = _pages(run);
    final page = pages[_page.clamp(0, pages.length - 1)];
    final clips = _clips(page, run.story, session.lang);
    if (session.listen && clips.isNotEmpty) {
      _clock.stop();
      _clock.value = 0;
      _voicing = true;
      final here = _page;
      _voice.play(clips, onDone: () => _onRead(AnimationStatus.completed)).then(
        (ok) {
          // No audio here (e.g. unsupported device): use the estimate.
          if (!ok && mounted && _page == here) {
            setState(() => _voicing = false);
            _estimate(page, session.lang);
          }
        },
      );
      return;
    }
    if (!session.listen) {
      _clock.stop();
      _clock.value = 0;
      return;
    }
    _estimate(page, session.lang);
  }

  /// Reads a story line at the estimated pace (no recording).
  void _estimate(_Page page, Lang lang) {
    if (page is! _LinePage) {
      _clock.stop();
      _clock.value = 0;
      return;
    }
    _clock
      ..duration = Duration(milliseconds: _lineMs(page.line.text.of(lang)))
      ..forward(from: 0);
  }

  void _onRead(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    final run = SessionScope.read(context).run;
    if (run == null) return;
    final pages = _pages(run);
    final here = _page;
    final page = pages[here];
    // The story plays on by itself, except at a choice and an outcome
    // (the reader decides when to go on) and at the end.
    if (page is _ChoicePage || page is _ResultPage) return;
    if (here + 1 >= pages.length) return;
    // A short breath inside a scene, a longer one into a new scene.
    final pause = pages[here + 1].beat == page.beat
        ? _sameSceneMs
        : _newSceneMs;
    Future<void>.delayed(Duration(milliseconds: pause), () {
      if (mounted &&
          _page == here &&
          !_complete &&
          SessionScope.read(context).listen) {
        _go(1, _pages(SessionScope.read(context).run!), run);
      }
    });
  }

  void _toggleListen() {
    HapticFeedback.selectionClick();
    SessionScope.read(context).toggleListen();
    _read();
  }

  /// The voice (or, without a recording, the estimate) is reading now.
  bool get _speaking {
    if (_voicing) {
      final p = _voice.progress;
      return p > 0 && p < 1;
    }
    return _clock.isAnimating;
  }

  /// Words of the current line spoken so far (null when not reading).
  int? _spoken(String text) {
    if (!SessionScope.read(context).listen) return null;
    if (_voicing) {
      // Following the recording: spread the words over its length.
      final words = text.split(RegExp(r'\s+')).length;
      final p = _voice.progress;
      if (p <= 0 || p >= 1) return null;
      return (p * words).floor() + 1;
    }
    if (!_clock.isAnimating && _clock.value == 0) return null;
    if (_clock.isCompleted) return null;
    final words = text.split(RegExp(r'\s+')).length;
    final elapsed = _clock.value * _lineMs(text);
    if (elapsed < _leadMs) return 0;
    return (((elapsed - _leadMs) / _perWordMs).floor() + 1).clamp(0, words);
  }

  // ------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    final run = session.run;
    if (run == null) {
      return const Scaffold(backgroundColor: EchoColors.background);
    }
    final s = context.s;
    final lang = session.lang;
    final story = run.story;
    final chapter = story.chapters[widget.chapterIndex];
    final pages = _pages(run);
    if (_page >= pages.length) _page = pages.length - 1;
    final page = pages[_page];

    final Widget body;
    final Widget bottom;
    if (_complete) {
      final hasNext = widget.chapterIndex + 1 < story.chapters.length;
      body = ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        children: [ChapterCompleteView(chapter: chapter, lang: lang)],
      );
      bottom = BottomActions(
        secondary: hasNext
            ? OutlinedButton(
                onPressed: () => StoryFlow.backToShelf(context),
                child: Text(s[K.backToStories]),
              )
            : null,
        primary: FilledButton(
          onPressed: hasNext
              ? () => StoryFlow.nextChapter(context, widget.chapterIndex)
              : () => StoryFlow.backToShelf(context),
          child: Text(s[hasNext ? K.nextChapter : K.backToStories]),
        ),
      );
    } else {
      body = _pageBody(page, pages, run, lang, chapter);
      bottom = _controls(page, pages, run, s);
    }

    return Scaffold(
      backgroundColor: EchoColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: AdultStoryBar(
                title: story.shelf?.title.of(lang) ?? chapter.title.of(lang),
                onBack: () => StoryFlow.backToShelf(context),
              ),
            ),
            if (!_complete)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
                child: Row(
                  children: [
                    _ListenPill(
                      on: session.listen,
                      speaking: session.listen && _speaking,
                      onTap: _toggleListen,
                    ),
                    const Spacer(),
                    const _TextAndLanguagePill(),
                  ],
                ),
              ),
            Expanded(
              // A new scene slides in; pages of the same scene keep the
              // picture still and only change the words.
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween(
                      begin: Offset(_forward ? 0.06 : -0.06, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(_complete ? 'done' : 'beat-${page.beat}'),
                  child: body,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: bottom,
    );
  }

  Widget _pageBody(
    _Page page,
    List<_Page> pages,
    StoryRun run,
    Lang lang,
    Chapter chapter,
  ) {
    final s = context.s;
    final fallback = chapter.availableIn(lang)
        ? null
        : InfoBanner(s[K.languageFallback], icon: Icons.translate_rounded);

    switch (page) {
      case _LinePage():
        // The scene's own name (e.g. "Debre Birhan"), else the place.
        final place = page.caption?.of(lang) ?? s[placeKey(page.place)];
        final message = page.line.message;
        // A line can have its own picture (and words for a bubble in it).
        final image = page.line.image ?? page.image;
        final bubble = page.line.bubble;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            if (fallback != null) ...[fallback, const SizedBox(height: 12)],
            ComicPanel(
              image: image,
              caption: page.unlocked ? s[K.unlocked] : place,
              label: place,
              icon: Icons.image_outlined,
              placeholderLabel: '${s[K.illustration]}: $place',
              aspectRatio: image != null ? 1 : 0.95,
              art: message
                  ? _PhoneChat(page: page, story: run.story, lang: lang)
                  : null,
              bubbleText: bubble?.text.of(lang),
              bubbleArea: bubble?.area,
              bubbleThoughtToward: bubble?.thoughtToward,
            ),
            const SizedBox(height: 20),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: _LineText(
                key: ValueKey(_page),
                line: page.line,
                story: run.story,
                lang: lang,
                scale: context.session.textScale,
                spoken: _spoken(page.line.text.of(lang)),
              ),
            ),
          ],
        );
      case _ChoicePage(:final choice, :final beat):
        final state = _choices.putIfAbsent(beat, _ChoiceState.new);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            if (fallback != null) ...[fallback, const SizedBox(height: 12)],
            ComicPanel(
              image: choice.image,
              caption:
                  choice.caption?.of(lang) ?? s[placeKey(choice.scene.place)],
              icon: Icons.image_outlined,
              placeholderLabel:
                  '${s[K.illustration]}: ${choice.caption?.of(lang) ?? s[placeKey(choice.scene.place)]}',
              aspectRatio: choice.image == null ? 1.22 : 1,
            ),
            const SizedBox(height: 22),
            ChoiceCards(
              story: run.story,
              beat: choice,
              lang: lang,
              selected: state.selected,
              // Branching replies show their reaction on the next pages,
              // so the cards stay pickable (pick the other to try it).
              reacted: page.branches ? null : state.reacted,
              counted: state.counted,
              trust: run.trust,
              onSelect: (i) => setState(() => state.selected = i),
            ),
            if (state.reacted != null && !page.branches) ...[
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => setState(() {
                    state.selected = null;
                    state.reacted = null;
                  }),
                  icon: const Icon(Icons.replay_rounded, size: 18),
                  label: Text(s[K.tryAgain]),
                ),
              ),
            ],
          ],
        );
      case _ResultPage():
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          children: [
            _ResultCard(
              option: page.option,
              lang: lang,
              scale: context.session.textScale,
              onTryOther: () {
                final at = pages.indexWhere(
                  (p) => p is _ChoicePage && p.beat == page.choice,
                );
                if (at >= 0) _go(at - _page, pages, run);
              },
            ),
          ],
        );
      case _LessonPage(:final lesson):
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            _LessonView(
              lesson: lesson,
              lang: lang,
              scale: context.session.textScale,
            ),
          ],
        );
    }
  }

  Widget _controls(_Page page, List<_Page> pages, StoryRun run, S s) {
    final Widget primary;
    String? footnote;
    if (page case _ChoicePage(:final choice, :final beat)) {
      final state = _choices.putIfAbsent(beat, _ChoiceState.new);
      if (state.reacted == null || page.branches) {
        primary = _BigButton(
          label: s[K.doThis],
          onPressed: state.selected == null
              ? null
              : () {
                  HapticFeedback.lightImpact();
                  final i = state.selected!;
                  final counted = run.choose(
                    widget.chapterIndex,
                    beat,
                    choice.options[i],
                    i,
                  );
                  setState(() {
                    state.reacted = i;
                    state.counted = counted;
                  });
                  // Branching replies continue on their own pages.
                  if (page.branches) _go(1, _pages(run), run);
                },
        );
        footnote = s[K.noScore];
      } else {
        primary = _BigButton(
          label: s[K.next],
          arrow: true,
          onPressed: () => _go(1, pages, run),
        );
      }
    } else {
      primary = _BigButton(
        label: s[K.next],
        arrow: true,
        onPressed: () => _go(1, pages, run),
      );
    }

    return DecoratedBox(
      decoration: const BoxDecoration(color: EchoColors.background),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Dots(count: pages.length, index: _page),
              const SizedBox(height: 14),
              Row(
                children: [
                  _RoundBack(
                    onTap: _page == 0 ? null : () => _go(-1, pages, run),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: primary),
                ],
              ),
              if (footnote != null) ...[
                const SizedBox(height: 10),
                Text(
                  footnote,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: EchoColors.inkSoft,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ text

/// The line in full, as plain text (speech bubbles live in the
/// illustrations):
///
///   speech      DAWIT                          small name label, then
///               “You look beautiful today…”    the words in quotes
///
///   narration   Hiwot's phone buzzes…           plain text
///
/// Only the chosen language is shown (no English underneath). While Listen
/// is on, the word being read gets a plum marker. Only colours change, so
/// the text never re-wraps.
class _LineText extends StatelessWidget {
  const _LineText({
    super.key,
    required this.line,
    required this.story,
    required this.lang,
    required this.scale,
    required this.spoken,
  });

  final Line line;
  final Story story;
  final Lang lang;
  final double scale;

  /// Words read so far while Listen is on (null: nothing marked).
  final int? spoken;

  @override
  Widget build(BuildContext context) {
    final speaker = story.member(line.speaker);
    final text = line.text.of(lang);
    final speech = speaker != null;
    final shown = text.split(RegExp(r'\s+'));
    if (speech) {
      shown[0] = '“${shown[0]}';
      shown[shown.length - 1] = '${shown.last}”';
    }
    final word = spoken == null || spoken == 0 ? -1 : spoken! - 1;

    final words = Semantics(
      liveRegion: true,
      label: speaker == null ? text : '${speaker.name.of(lang)}: $text',
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          style: TextStyle(
            fontFamily: EchoFonts.body,
            fontFamilyFallback: EchoFonts.fallback,
            fontSize: 19 * scale,
            height: 1.6,
            // Narration in regular weight (w500 picks the regular Ethiopic
            // face); speech bold.
            fontWeight: speech ? FontWeight.w700 : FontWeight.w500,
            color: EchoColors.ink,
          ),
          children: [
            for (var i = 0; i < shown.length; i++) ...[
              TextSpan(
                text: shown[i],
                style: i == word
                    ? const TextStyle(
                        color: EchoColors.brand,
                        backgroundColor: Color(0xFFEBD9E4),
                      )
                    : null,
              ),
              if (i < shown.length - 1) const TextSpan(text: ' '),
            ],
          ],
        ),
      ),
    );

    if (speaker == null) return _CaptionBox(words: words);
    return _SpeechText(
      speaker: speaker,
      lang: lang,
      message: line.message,
      words: words,
    );
  }
}

/// Speech: a small name label, then the words in quotes. The speech
/// bubbles themselves live in the illustrations.
///
///   DAWIT · ዳዊት
///   “You look beautiful today. I'm so lucky.”
class _SpeechText extends StatelessWidget {
  const _SpeechText({
    required this.speaker,
    required this.lang,
    required this.message,
    required this.words,
  });

  final CastMember speaker;
  final Lang lang;
  final bool message;
  final Widget words;

  @override
  Widget build(BuildContext context) {
    final label = [
      speaker.name.of(lang),
      if (message) context.s[K.messageLabel],
    ].join(' · ').toUpperCase();

    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 4, 2, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              color: speaker.color,
            ),
          ),
          const SizedBox(height: 6),
          words,
        ],
      ),
    );
  }
}

/// Narration: plain text, no box.
class _CaptionBox extends StatelessWidget {
  const _CaptionBox({required this.words});

  final Widget words;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 4, 2, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [words],
      ),
    );
  }
}

/// Round avatar with the first letter of a character's name: their soft
/// palette tint behind their darker letter colour.
class _Initial extends StatelessWidget {
  const _Initial({
    required this.member,
    required this.lang,
    required this.size,
  });

  final CastMember member;
  final Lang lang;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: member.tint ?? Color.lerp(member.color, Colors.white, 0.8),
        shape: BoxShape.circle,
      ),
      child: Text(
        member.name.of(lang).characters.first,
        style: TextStyle(
          fontSize: size * 0.48,
          height: 1,
          fontWeight: FontWeight.w900,
          color: member.color,
        ),
      ),
    );
  }
}

// --------------------------------------------------------- phone chat

/// A text message, drawn as a phone chat inside the comic frame: the
/// sender's name, "online", earlier messages from the same scene and the
/// current one outlined in yellow.
class _PhoneChat extends StatelessWidget {
  const _PhoneChat({
    required this.page,
    required this.story,
    required this.lang,
  });

  final _LinePage page;
  final Story story;
  final Lang lang;

  @override
  Widget build(BuildContext context) {
    // Messages from the character the reader plays are "sent" (right);
    // the header shows the other side of the conversation.
    bool sent(Line l) => l.speaker != null && l.speaker == story.protagonist;
    final earlier = [
      for (var i = 0; i < page.index; i++)
        if (page.lines[i].message) page.lines[i],
    ];
    final recent = earlier.length > 2
        ? earlier.sublist(earlier.length - 2)
        : earlier;
    String? partnerId = sent(page.line) ? null : page.line.speaker;
    for (final l in earlier.reversed) {
      if (partnerId != null) break;
      if (!sent(l)) partnerId = l.speaker;
    }
    partnerId ??= story.cast
        .firstWhere(
          (c) => c.id != story.protagonist,
          orElse: () => story.cast.first,
        )
        .id;
    final sender = story.member(partnerId);
    final name = sender?.name.of(lang) ?? '';

    return LayoutBuilder(
      // A long conversation makes the phone tall: it shrinks to fit the
      // frame instead of being cut off.
      builder: (context, box) => Padding(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Transform.rotate(
              angle: -0.06,
              child: Container(
                width: box.maxWidth * 0.72,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: ComicPanel.ink, width: 6),
                  boxShadow: [
                    BoxShadow(
                      color: ComicPanel.ink.withValues(alpha: 0.22),
                      offset: const Offset(8, 10),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                      child: Row(
                        children: [
                          if (sender != null)
                            _Initial(member: sender, lang: lang, size: 30),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: EchoColors.ink,
                                  ),
                                ),
                                Text(
                                  context.s[K.online],
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF2E9E4F),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      color: const Color(0xFFDCE9D6),
                      padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final line in recent) ...[
                            _Bubble(
                              text: line.text.of(lang),
                              time: line.time,
                              current: false,
                              sent: sent(line),
                            ),
                            const SizedBox(height: 8),
                          ],
                          _Bubble(
                            text: page.line.text.of(lang),
                            time: page.line.time,
                            current: true,
                            sent: sent(page.line),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.text,
    this.time,
    required this.current,
    this.sent = false,
  });

  final String text;

  /// Shown only when the story gives one.
  final String? time;
  final bool current;

  /// Sent by the reader's character: right side, light green.
  final bool sent;

  @override
  Widget build(BuildContext context) {
    const r = Radius.circular(14);
    const tail = Radius.circular(4);
    return Container(
      margin: EdgeInsets.only(left: sent ? 26 : 0, right: sent ? 0 : 26),
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 7),
      decoration: BoxDecoration(
        color: sent ? const Color(0xFFEAF7DD) : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: sent ? r : tail,
          topRight: sent ? tail : r,
          bottomLeft: r,
          bottomRight: r,
        ),
        border: current
            ? Border.all(color: ComicPanel.tagYellow, width: 2.5)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            text,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              fontWeight: FontWeight.w600,
              color: EchoColors.ink,
            ),
          ),
          if (time != null) ...[
            const SizedBox(height: 2),
            Text(
              time!,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 10.5, color: EchoColors.inkSoft),
            ),
          ],
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ controls

/// Listen. Off: white with a grey outline and headphones. On: a soft plum
/// tint with a plum outline and plum text (never solid), and a small sound
/// wave that moves while the voice is reading.
class _ListenPill extends StatelessWidget {
  const _ListenPill({
    required this.on,
    required this.speaking,
    required this.onTap,
  });

  final bool on;

  /// The voice is reading right now (the wave moves).
  final bool speaking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = on ? EchoColors.brand : EchoColors.ink;
    return Semantics(
      button: true,
      toggled: on,
      label: context.s[K.listen],
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: ShapeDecoration(
          color: on ? EchoColors.tint : Colors.white,
          shape: StadiumBorder(
            side: BorderSide(
              color: on ? EchoColors.brand : EchoColors.line,
              width: 1.5,
            ),
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 18, 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox.square(
                    dimension: 19,
                    child: on
                        ? _SoundWave(moving: speaking, color: fg)
                        : Icon(Icons.headphones_rounded, size: 19, color: fg),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    context.s[K.listen],
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Four rounded bars. They rise and fall while [moving], and rest as a
/// still wave otherwise (or when the device asks for less motion).
class _SoundWave extends StatefulWidget {
  const _SoundWave({required this.moving, required this.color});

  final bool moving;
  final Color color;

  @override
  State<_SoundWave> createState() => _SoundWaveState();
}

class _SoundWaveState extends State<_SoundWave>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  static const _rest = [0.45, 0.85, 0.6, 0.35];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_SoundWave old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final move = widget.moving && !MediaQuery.disableAnimationsOf(context);
    if (move && !_wave.isAnimating) {
      _wave.repeat();
    } else if (!move && _wave.isAnimating) {
      _wave.stop();
    }
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _wave,
      builder: (context, _) {
        final moving = _wave.isAnimating;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 4; i++) ...[
              if (i > 0) const SizedBox(width: 2.5),
              AnimatedContainer(
                duration: Duration(milliseconds: moving ? 0 : 200),
                width: 2.6,
                height:
                    16 *
                    (moving
                        ? 0.3 +
                              0.7 *
                                  (0.5 +
                                      0.5 *
                                          math.sin(
                                            2 * math.pi * _wave.value + i * 1.7,
                                          ))
                        : _rest[i]),
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// ( Aa | አማ ⌄ ): text size on the left, language on the right.
class _TextAndLanguagePill extends StatelessWidget {
  const _TextAndLanguagePill();

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    final s = context.s;
    return Material(
      color: Colors.white,
      shape: const StadiumBorder(
        side: BorderSide(color: EchoColors.line, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Tooltip(
            message: s[K.textSize],
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                session.cycleTextScale();
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                child: Text(
                  'Aa',
                  style: TextStyle(
                    fontFamily: EchoFonts.display,
                    fontSize:
                        15 +
                        3 *
                            Session.textScales
                                .indexOf(session.textScale)
                                .toDouble(),
                    fontWeight: FontWeight.w700,
                    color: EchoColors.ink,
                  ),
                ),
              ),
            ),
          ),
          Container(width: 1.5, height: 20, color: EchoColors.line),
          Tooltip(
            message: s[K.language],
            child: InkWell(
              onTap: () => showLanguageSheet(context),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      session.lang.short,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: EchoColors.ink,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: EchoColors.inkSoft,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Page dots: done ones plum, the current one a longer plum pill, the rest
/// pale.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              width: i == index ? 22 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: i <= index ? EchoColors.brand : EchoColors.line,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}

class _RoundBack extends StatelessWidget {
  const _RoundBack({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: onTap == null ? 0.4 : 1,
      child: IconButton(
        onPressed: onTap,
        tooltip: context.s[K.back],
        style: IconButton.styleFrom(
          fixedSize: const Size.square(56),
          backgroundColor: Colors.white,
          disabledBackgroundColor: Colors.white,
          side: const BorderSide(color: EchoColors.line, width: 1.5),
        ),
        icon: const Icon(Icons.arrow_back_rounded, color: EchoColors.ink),
      ),
    );
  }
}

/// Big plum pill: "Next →" or "Do this".
class _BigButton extends StatelessWidget {
  const _BigButton({
    required this.label,
    required this.onPressed,
    this.arrow = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool arrow;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          if (arrow) ...[
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_rounded, size: 20),
          ],
        ],
      ),
    );
  }
}

// ------------------------------------------------------------- top bar

/// Adult story top bar:
///
///   (‹)  Love or surveillance?               [⇥ Exit]
///
/// Back, the story's name in dark serif, and Exit on the right.
class AdultStoryBar extends StatelessWidget {
  const AdultStoryBar({super.key, required this.title, required this.onBack});

  /// The story's name, e.g. "Love or surveillance?".
  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          CircleIconButton(
            icon: Icons.chevron_left_rounded,
            tooltip: context.s[K.back],
            onPressed: onBack,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: storySerif(18),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const QuickExitButton(labelled: true),
        ],
      ),
    );
  }
}

// ------------------------------------------------------ outcome, lesson

/// ውጤቱ / OUTCOME: the result of the reply in one sentence. Green for the
/// healthy path, warm orange for the other, with a way back to try the
/// other reply.
class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.option,
    required this.lang,
    required this.scale,
    required this.onTryOther,
  });

  final ReplyOption option;
  final Lang lang;
  final double scale;
  final VoidCallback onTryOther;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final good = option.isKind;
    final fill = good ? StoryColors.careFill : StoryColors.warnFill;
    final edge = good ? StoryColors.careBorder : StoryColors.warnBorder;
    final ink = good ? StoryColors.careText : StoryColors.warnText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: edge, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      good
                          ? Icons.verified_outlined
                          : Icons.error_outline_rounded,
                      color: ink,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    s[K.result].toUpperCase(),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.3,
                      color: ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                option.result!.of(lang),
                style: storySerif(23 * scale).copyWith(height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: onTryOther,
            icon: const Icon(Icons.replay_rounded, size: 18),
            label: Text(s[K.tryAgain]),
          ),
        ),
      ],
    );
  }
}

/// ትምህርት / LESSON: what happened, the warning signs, and how to protect
/// yourself.
class _LessonView extends StatelessWidget {
  const _LessonView({
    required this.lesson,
    required this.lang,
    required this.scale,
  });

  final LessonBeat lesson;
  final Lang lang;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 12),
      child: Text(text, style: storySerif(19 * scale)),
    );

    Widget item(Tx tx, {required bool warning}) {
      final fill = warning ? StoryColors.warnFill : StoryColors.careFill;
      final ink = warning ? StoryColors.warnText : StoryColors.careText;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
              child: Icon(
                warning ? Icons.flag_outlined : Icons.check_rounded,
                size: 17,
                color: ink,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 3),
                  Text(
                    tx.of(lang),
                    style: TextStyle(
                      fontSize: 16 * scale,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                      color: EchoColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: EchoColors.tint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lightbulb_outline_rounded,
                size: 19,
                color: EchoColors.brand,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              s[K.lesson].toUpperCase(),
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.3,
                color: EchoColors.brand,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: Text(lesson.title.of(lang), style: storySerif(27 * scale)),
        ),
        heading(s[K.whatHappened]),
        Text(
          lesson.happened.of(lang),
          style: TextStyle(
            fontSize: 16.5 * scale,
            height: 1.6,
            fontWeight: FontWeight.w500,
            color: EchoColors.ink,
          ),
        ),
        heading(s[K.warningSigns]),
        for (final sign in lesson.signs) item(sign, warning: true),
        heading(s[K.howToProtect]),
        for (final tip in lesson.protect) item(tip, warning: false),
      ],
    );
  }
}
