import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../content/models.dart';
import '../../content/pictures.dart';
import '../../l10n/strings.dart';
import '../../state/session.dart';
import '../../state/session_scope.dart';
import '../flow.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/language_switcher.dart';
import 'comic_panel.dart';
import 'story_parts.dart';
import 'voice_player.dart';

/// The Kids story player: the Adult player's structure, made bigger,
/// louder and simpler for a child reading with a grown-up.
///
///   (⌂)  The hug
///        ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━  ★
///   ┌──────────────────────────────────────┐
///   │ ▌AT HOME                              │  ← comic panel
///   └──────────────────────────────────────┘
///   ┌──────────────────────────────────────┐
///   │ ● AUNTIE                              │
///   │ Come here, Liya! Give me a big hug!   │  ← the words light up
///   └──────────────────────────────────────┘     as they are read
///   (↺)                               ( → )   ← 84 px, pulses once read
///
/// Narration is always on: every page is read as it opens (its recording
/// when there is one, else the words light up at a reading pace), and the
/// big → waits for the child. There is no back button: ↺ reads the page
/// again. A story runs: its lines → "Which words felt wrong?" → "How did
/// Liya feel?" → the picture choice → what happened → "Let's say it out
/// loud!" → brave stars, with "Talk together" questions for the grown-up.
class KidsStoryScreen extends StatefulWidget {
  const KidsStoryScreen({super.key, required this.chapterIndex});

  final int chapterIndex;

  @override
  State<KidsStoryScreen> createState() => _KidsStoryScreenState();
}

// ------------------------------------------------------------------ pages

sealed class _Page {
  const _Page(this.step);

  /// Index of the beat this page comes from.
  final int step;
}

/// One line of the story.
class _LinePage extends _Page {
  const _LinePage(
    super.step, {
    required this.lines,
    required this.index,
    required this.place,
    this.image,
    this.caption,
  });
  final List<Line> lines;
  final int index;
  final Place place;
  final String? image;

  /// The tag on the picture (else the place).
  final Tx? caption;
  Line get line => lines[index];
}

/// "What we learn": a picture and a few sentences, read aloud.
class _LearnPage extends _Page {
  const _LearnPage(super.step, this.beat);
  final LearnBeat beat;
}

/// "Which words felt wrong?": tap the unkind words.
class _SpotPage extends _Page {
  const _SpotPage(super.step, this.beat);
  final NoticeBeat beat;
}

/// "How did Liya feel?": four big feeling cards.
class _FeelPage extends _Page {
  const _FeelPage(super.step, this.beat);
  final NoticeBeat beat;
}

/// The picture choice.
class _ChoicePage extends _Page {
  const _ChoicePage(super.step, this.beat);
  final ChoiceBeat beat;
}

/// What happened after the choice.
class _OutcomePage extends _Page {
  const _OutcomePage(super.step, this.beat, this.option);
  final ChoiceBeat beat;
  final ReplyOption option;
}

/// "Let's say it out loud!"
class _PracticePage extends _Page {
  const _PracticePage(super.step, this.phrase);
  final Tx phrase;
}

/// Brave stars and "Talk together".
class _StarsPage extends _Page {
  const _StarsPage(super.step);
}

// ------------------------------------------------------------------ state

class _KidsStoryScreenState extends State<KidsStoryScreen>
    with SingleTickerProviderStateMixin {
  /// Reading pace without a recording (a little slower than Adult).
  static const _leadMs = 350;
  static const _perWordMs = 400;
  static const _tailMs = 450;

  late final AnimationController _clock = AnimationController(vsync: this)
    ..addListener(() => setState(() {}))
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _doneReading();
    });

  late final VoicePlayer _voice = VoicePlayer(
    onProgress: () {
      if (mounted) setState(() {});
    },
  );

  /// The page is read by a recording (not the estimate).
  bool _voicing = false;

  /// The page (or the reply being heard) has been read to the end.
  bool _read = false;

  /// The reply whose 🔊 is playing.
  int? _hearing;

  int _page = 0;
  final Map<int, int> _selected = {};
  final Map<int, int> _chosen = {};
  final Map<int, Set<int>> _tapped = {};
  final Map<int, int> _lastTapped = {};
  final Map<int, Feeling> _felt = {};
  bool _saidIt = false;
  bool _marked = false;

  /// The last move was forward (pages slide in from the right).
  bool _forward = true;

  /// The reading is paused (⏸).
  bool _paused = false;
  Lang? _lang;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _readPage());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = context.session.lang;
    if (_lang != null && lang != _lang) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _readPage());
    }
    _lang = lang;
  }

  @override
  void dispose() {
    _voice.dispose();
    _clock.dispose();
    super.dispose();
  }

  List<_Page> _pages(StoryRun run) {
    final chapter = run.story.chapters[widget.chapterIndex];
    final pages = <_Page>[];
    int? lastTrust;
    for (final (b, beat) in chapter.beats.indexed) {
      switch (beat) {
        case NarrationBeat(
          :final lines,
          :final scene,
          :final image,
          :final caption,
        ):
          for (var i = 0; i < lines.length; i++) {
            pages.add(
              _LinePage(
                b,
                lines: lines,
                index: i,
                place: scene.place,
                image: image,
                caption: caption,
              ),
            );
          }
        case LearnBeat():
          pages.add(_LearnPage(b, beat));
        case NoticeBeat():
          pages
            ..add(_SpotPage(b, beat))
            ..add(_FeelPage(b, beat));
        case ChoiceBeat(:final options):
          pages.add(_ChoicePage(b, beat));
          final i = _chosen[b];
          lastTrust = i == null ? null : options[i].trust;
          if (i != null) pages.add(_OutcomePage(b, beat, options[i]));
        // The happy ending shows after a reply kind enough to earn it (the
        // reply chosen now, so trying another way can still get there).
        case UnlockBeat(
              :final lines,
              :final scene,
              :final minTrust,
              :final image,
              :final caption,
            )
            when lastTrust != null && lastTrust >= minTrust:
          for (var i = 0; i < lines.length; i++) {
            pages.add(
              _LinePage(
                b,
                lines: lines,
                index: i,
                place: scene.place,
                image: image,
                caption: caption,
              ),
            );
          }
        // "Not okay / Okay" overlaps with the picture choice; locked
        // extras and lessons (Adult) don't show.
        default:
          break;
      }
    }
    final end = chapter.beats.length;
    if (chapter.practice != null) {
      pages.add(_PracticePage(end, chapter.practice!));
    }
    pages.add(_StarsPage(end + 1));
    return pages;
  }

  // ---------------------------------------------------------- reading

  int _ms(String text) => _leadMs + _wordCount(text) * _perWordMs + _tailMs;

  static int _wordCount(String text) =>
      text.trim().split(RegExp(r'\s+')).length;

  String _feelQuestion(NoticeBeat beat, Story story, Lang lang, S s) {
    final own = beat.feelPrompt;
    if (own != null) return own.of(lang);
    final who = story.member(beat.feeler ?? story.protagonist);
    return s.fmt(K.kidsHowFeel, {'name': who?.name.of(lang) ?? ''});
  }

  String _spotPrompt(NoticeBeat beat, S s, Lang lang) =>
      beat.prompt?.of(lang) ?? s[K.kidsWhichWords];

  /// What a tapped item says back: the app's praise and the reason, or
  /// the story's own words when it has them.
  String _spotExplanation(NoticeBeat beat, NoticeItem item, S s, Lang lang) =>
      beat.praise
      ? '${s[item.isOff ? K.kidsSpotted : K.kidsWordsOkay]} ${item.why.of(lang)}'
      : item.why.of(lang);

  String _practicePrompt(Chapter chapter, S s, Lang lang) =>
      chapter.practicePrompt?.of(lang) ?? s[K.kidsSayIt];

  String _starsTitle(Chapter chapter, S s, Lang lang) =>
      chapter.braveTitle?.of(lang) ?? s[K.kidsBraveStars];

  String _outcomeNote(ReplyOption option, S s) =>
      s[option.isKind ? K.kidsKind : K.kidsNotHelp];

  /// What the voice reads on [page].
  String _readText(_Page page, Story story, Lang lang, S s) {
    switch (page) {
      case _LinePage(:final line):
        return line.text.of(lang);
      case _SpotPage(:final step, :final beat):
        final i = _lastTapped[step];
        return i == null
            ? _spotPrompt(beat, s, lang)
            : _spotExplanation(beat, beat.items[i], s, lang);
      case _FeelPage(:final step, :final beat):
        return _felt[step] == null
            ? _feelQuestion(beat, story, lang, s)
            : beat.feelingWhy.of(lang);
      case _ChoicePage(:final beat):
        final i = _hearing;
        return i == null ? beat.prompt.of(lang) : beat.options[i].text.of(lang);
      case _OutcomePage(:final option):
        return '${option.reaction.text.of(lang)} ${_outcomeNote(option, s)}';
      case _LearnPage(:final beat):
        return beat.text.of(lang);
      case _PracticePage(:final phrase):
        final chapter = story.chapters[widget.chapterIndex];
        return '${_practicePrompt(chapter, s, lang)} ${phrase.of(lang)}';
      case _StarsPage():
        final chapter = story.chapters[widget.chapterIndex];
        return [
          _starsTitle(chapter, s, lang),
          for (final star in chapter.braveStars ?? const <BraveStar>[])
            star.text.of(lang),
        ].join(' ');
    }
  }

  /// The page's recordings (none until the story is recorded in [lang]).
  List<String> _clips(_Page page, Story story, Lang lang) {
    final chapter = story.chapters[widget.chapterIndex];
    final names = switch (page) {
      _LinePage(:final line) => [?line.audio],
      _LearnPage(:final beat) => [?beat.audio],
      _SpotPage() => const <String>[],
      _FeelPage(:final step, :final beat) => [
        ?(_felt[step] == null ? beat.feelAudio : beat.feelWhyAudio),
      ],
      // The question, then each reply in turn (or just the one being
      // heard with its 🔊).
      _ChoicePage(:final beat) =>
        _hearing == null
            ? [?beat.promptAudio, for (final o in beat.options) ?o.audio]
            : [?beat.options[_hearing!].audio],
      _OutcomePage(:final option) => [?option.reaction.audio],
      _PracticePage() => [?chapter.practiceAudio],
      _StarsPage() => [?chapter.starsAudio],
    };
    return [
      for (final name in names)
        ?story.voice(name, lang, inLangs: chapter.voiced),
    ];
  }

  /// Reads the current page from the start ([hear]: one reply instead).
  void _readPage({int? hear}) {
    if (!mounted) return;
    final session = SessionScope.read(context);
    final run = session.run;
    if (run == null) return;
    _voice.stop();
    _voicing = false;
    final pages = _pages(run);
    final page = pages[_page.clamp(0, pages.length - 1)];
    final lang = session.lang;
    setState(() {
      _hearing = hear;
      _paused = false;
      _read = false;
    });
    final text = _readText(page, run.story, lang, S(lang));
    final clips = _clips(page, run.story, lang);
    if (clips.isNotEmpty) {
      _clock
        ..stop()
        ..value = 0;
      _voicing = true;
      final here = _page;
      _voice.play(clips, onDone: _doneReading).then((ok) {
        if (!ok && mounted && _page == here) {
          _voicing = false;
          _estimate(text);
        }
      });
      return;
    }
    _estimate(text);
  }

  void _estimate(String text) {
    _clock
      ..duration = Duration(milliseconds: _ms(text))
      ..forward(from: 0);
  }

  void _doneReading() {
    if (!mounted) return;
    setState(() {
      _read = true;
      _hearing = null;
      _voicing = false;
    });
  }

  /// Words of [text] read so far: 0 = none yet, null = all (or not being
  /// read).
  int? _spoken(String text) {
    if (_read) return null;
    final words = _wordCount(text);
    if (_voicing) {
      // The words on screen are the first recording (e.g. the question,
      // before the replies are read).
      if (_voice.clipIndex > 0) return null;
      final p = _voice.progress;
      if (p <= 0) return 0;
      if (p >= 1) return null;
      return (p * words).floor() + 1;
    }
    final elapsed = _clock.value * _ms(text);
    if (elapsed < _leadMs) return 0;
    final n = ((elapsed - _leadMs) / _perWordMs).floor() + 1;
    return n >= words ? null : n;
  }

  /// The part of [spoken] that falls on a piece of the read text which
  /// starts [offset] words in and is [count] words long.
  static int? _part(int? spoken, int offset, int count) {
    if (spoken == null) return null;
    final local = spoken - offset;
    if (local <= 0) return 0;
    if (local > count) return null;
    return local;
  }

  /// ⏸ / ▶: pause the reading, carry on, or (once read) hear it again.
  void _playPause() {
    if (_read) {
      _readPage();
      return;
    }
    HapticFeedback.selectionClick();
    final pause = !_paused;
    setState(() => _paused = pause);
    if (_voicing) {
      pause ? _voice.pause() : _voice.resume();
    } else {
      pause ? _clock.stop() : _clock.forward();
    }
  }

  /// The story's own pages ("Page 1 · …", "Page 2 · …"), from its
  /// captions: for each beat, which page it is on, and each page's title.
  /// A story without captions has a page per place, titled by the place.
  ({List<int> ofBeat, List<String> titles}) _sections(
    Chapter chapter,
    Lang lang,
    S s,
  ) {
    Tx? captionOf(Beat beat) => switch (beat) {
      NarrationBeat(:final caption) => caption,
      LearnBeat(:final caption) => caption,
      ChoiceBeat(:final caption) => caption,
      UnlockBeat(:final caption) => caption,
      _ => null,
    };
    Place? placeOf(Beat beat) => switch (beat) {
      NarrationBeat(:final scene) => scene.place,
      LearnBeat(:final scene) => scene.place,
      NoticeBeat(:final scene) => scene.place,
      ChoiceBeat(:final scene) => scene.place,
      UnlockBeat(:final scene) => scene.place,
      _ => null,
    };
    final captioned = chapter.beats.any((b) => captionOf(b) != null);
    final ofBeat = <int>[];
    final titles = <String>[];
    for (final beat in chapter.beats) {
      final caption = captionOf(beat)?.of(lang);
      final place = placeOf(beat);
      final next = captioned
          ? caption
          : (place == null ? null : s[placeKey(place)]);
      if (next != null && (titles.isEmpty || titles.last != next)) {
        titles.add(next);
      } else if (titles.isEmpty) {
        titles.add(place == null ? chapter.title.of(lang) : s[placeKey(place)]);
      }
      ofBeat.add(titles.length - 1);
    }
    if (titles.isEmpty) titles.add(chapter.title.of(lang));
    return (ofBeat: ofBeat, titles: titles);
  }

  // ------------------------------------------------------- navigation

  void _go(int to, StoryRun run) {
    final pages = _pages(run);
    if (to < 0 || to >= pages.length) return;
    HapticFeedback.selectionClick();
    setState(() {
      _forward = to >= _page;
      _page = to;
    });
    if (pages[to] is _StarsPage && !_marked) {
      _marked = true;
      final chapter = run.story.chapters[widget.chapterIndex];
      SessionScope.read(context)
        ..markDone(run.story.id, widget.chapterIndex)
        ..setStars(
          run.story.id,
          widget.chapterIndex,
          _stars(chapter).where((star) => _earned(star.$1, chapter)).length,
        );
    }
    _readPage();
  }

  void _next(_Page page, StoryRun run) {
    switch (page) {
      case _ChoicePage(:final step, :final beat):
        final i = _selected[step];
        if (i == null) return;
        HapticFeedback.lightImpact();
        run.choose(widget.chapterIndex, step, beat.options[i], i);
        setState(() => _chosen[step] = i);
        _go(_page + 1, run);
      // An unkind reply doesn't move the story on: back to the pictures,
      // to find a kinder way. Nothing is blamed.
      case final _OutcomePage outcome when !outcome.option.isKind:
        _tryAnother(outcome, run);
      case _StarsPage():
        _voice.stop();
        StoryFlow.backToShelf(context);
      default:
        _go(_page + 1, run);
    }
  }

  /// From what happened back to the picture choice.
  void _tryAnother(_OutcomePage page, StoryRun run) {
    setState(() {
      _chosen.remove(page.step);
      _selected.remove(page.step);
    });
    final at = _pages(run)
        .indexWhere((p) => p is _ChoicePage && p.step == page.step);
    if (at >= 0) _go(at, run);
  }

  /// The story's brave stars, as (what earns it, its words): its own
  /// (e.g. "Meron's brave stars"), else the app's three.
  List<(StarFor, String)> _stars(Chapter chapter) {
    final lang = SessionScope.read(context).lang;
    final own = chapter.braveStars;
    if (own != null) {
      return [for (final star in own) (star.earnedBy, star.text.of(lang))];
    }
    final s = S(lang);
    return [
      (StarFor.spotted, s[K.kidsStarSpotted]),
      (StarFor.kind, s[K.kidsStarKind]),
      (StarFor.said, s[K.kidsStarSaid]),
    ];
  }

  bool _earned(StarFor what, Chapter chapter) {
    switch (what) {
      case StarFor.spotted:
        return [
          for (final (b, beat) in chapter.beats.indexed)
            if (beat is NoticeBeat) _found(b, beat),
        ].any((found) => found);
      case StarFor.kind:
        // The reply chosen last (trying another way can still earn it).
        final chosen = [
          for (final (b, beat) in chapter.beats.indexed)
            if (beat is ChoiceBeat && _chosen.containsKey(b))
              beat.options[_chosen[b]!],
        ];
        return chosen.isNotEmpty && chosen.last.isKind;
      case StarFor.said:
        return _saidIt;
      case StarFor.finished:
        return true;
    }
  }

  bool _found(int step, NoticeBeat beat) =>
      (_tapped[step] ?? const {}).any((i) => beat.items[i].isOff);

  /// The big → is ready: it pulses.
  bool _ready(_Page page) => switch (page) {
    _LinePage() || _LearnPage() || _OutcomePage() || _StarsPage() => _read,
    _SpotPage(:final step, :final beat) => _found(step, beat),
    _FeelPage(:final step) => _felt.containsKey(step),
    _ChoicePage(:final step) => _selected.containsKey(step),
    _PracticePage() => _saidIt,
  };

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
    final canGo = page is! _ChoicePage || _selected.containsKey(page.step);
    final sections = _sections(chapter, lang, s);
    final section = page.step < sections.ofBeat.length
        ? sections.ofBeat[page.step]
        : sections.titles.length - 1;

    return Scaffold(
      backgroundColor: EchoColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
              child: _KidsTopBar(
                title: chapter.title.of(lang),
                section: section,
                sections: sections.titles.length,
                onBack: () {
                  _voice.stop();
                  StoryFlow.backToShelf(context);
                },
              ),
            ),
            Expanded(
              // Swipe like a book: left for the next page (reading pages
              // only; activities wait for their →), right to go back.
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragEnd: (details) {
                  final v = details.primaryVelocity ?? 0;
                  if (v < -350 &&
                      canGo &&
                      (page is _LinePage || page is _LearnPage)) {
                    _next(page, run);
                  } else if (v > 350 && _page > 0) {
                    _go(_page - 1, run);
                  }
                },
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  // Pages slide the way the reader moves: forward from the
                  // right, back from the left.
                  transitionBuilder: (child, animation) {
                    final leaving = animation.status == AnimationStatus.reverse;
                    final dx = (_forward ? 0.06 : -0.06) * (leaving ? -1 : 1);
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween(
                          begin: Offset(dx, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey(_page),
                    child: _body(
                      page,
                      run,
                      story,
                      chapter,
                      lang,
                      s,
                      sections.titles[section],
                    ),
                  ),
                ),
              ),
            ),
            _KidsControls(
              onReplay: () => _readPage(),
              onPlayPause: _playPause,
              playing: !_read && !_paused,
              paused: !_read && _paused,
              // Sound bars dance only while a recording plays (a language
              // with no recordings is read on screen only).
              sounding: _voicing,
              onNext: canGo ? () => _next(page, run) : null,
              pulse: _ready(page),
              last: page is _StarsPage,
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(
    _Page page,
    StoryRun run,
    Story story,
    Chapter chapter,
    Lang lang,
    S s,
    String pageTitle,
  ) {
    // Only on the first page: this story isn't in the reader's language.
    final fallback = _page == 0 && !chapter.availableIn(lang)
        ? InfoBanner(s[K.languageFallback], icon: Icons.translate_rounded)
        : null;

    // The picture, in the comic frame with nothing drawn over it. It shows
    // whole at its own shape; activity pages show it as a wide strip framed
    // where the story says (e.g. on a face).
    Widget picture(
      Place place,
      String? image, {
      double aspectRatio = 1.15,
      Widget? art,
      bool strip = false,
    }) {
      final where = s[placeKey(place)];
      final focus = image == null ? null : pictureStripFocus[image];
      return ComicPanel(
        image: image,
        label: pageTitle,
        icon: Icons.image_outlined,
        placeholderLabel: '${s[K.illustration]}: $where',
        aspectRatio: image == null
            ? aspectRatio
            : strip && focus != null
            ? 1.8
            : (pictureAspects[image] ?? 1.15),
        imageAlignment: strip && focus != null
            ? Alignment(0, focus)
            : Alignment.topCenter,
        art: art,
      );
    }

    // Activity pages: the page's title, then its picture.
    Widget panel(
      Place place,
      String? image, {
      double aspectRatio = 1.15,
      bool strip = false,
    }) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _PageTitle(pageTitle),
        const SizedBox(height: 10),
        picture(place, image, aspectRatio: aspectRatio, strip: strip),
      ],
    );

    Widget list(List<Widget> children) => ListView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
      children: [
        if (fallback != null) ...[fallback, const SizedBox(height: 12)],
        ...children,
      ],
    );

    // A story page (line and learn pages): the title, the picture, then
    // the words: a card under the picture, or a comic bubble that overlaps
    // its bottom edge with the tail up in the picture. The words always
    // stay on screen: when they need the room, the picture gets smaller
    // (keeping its shape, centred) rather than pushing them off the page.
    Widget pictureAndWords(
      Widget picture,
      Widget words, {
      bool bubble = false,
    }) {
      // How far a bubble reaches up over the picture (its tail and a strip
      // of the box).
      const overlap = _ComicBubble.tail + 16;
      return LayoutBuilder(
        builder: (context, box) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (fallback != null) ...[fallback, const SizedBox(height: 12)],
              _PageTitle(pageTitle),
              const SizedBox(height: 10),
              Flexible(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: 1,
                  child: picture,
                ),
              ),
              SizedBox(height: bubble ? 0 : 18),
              Transform.translate(
                offset: Offset(0, bubble ? -overlap : 0),
                child: ConstrainedBox(
                  // Very long words (or very large text) scroll in place,
                  // so the picture always keeps some room.
                  constraints: BoxConstraints(maxHeight: box.maxHeight * 0.6),
                  child: SingleChildScrollView(
                    clipBehavior: Clip.none,
                    child: Padding(
                      // Room for the bubble's 🔊, which sits on its corner.
                      padding: EdgeInsetsDirectional.only(end: bubble ? 6 : 0),
                      child: words,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // The words of a line (or of what happened after a choice): the
    // narrator's in a card, a character's in a comic bubble pointing at
    // them in [image].
    Widget wordsFor(
      String? speakerId,
      LineStyle style,
      String? image,
      Widget text, {
      Widget? footer,
    }) {
      final who = story.member(speakerId);
      if (who == null && style == LineStyle.plain) {
        return _NarratorCard(footer: footer, child: text);
      }
      return _ComicBubble(
        speaker: who,
        lang: lang,
        style: style,
        tailAt: pictureSpeakers[image]?[speakerId] ?? 0.22,
        onHear: () => _readPage(),
        footer: footer,
        child: text,
      );
    }

    final readText = _readText(page, story, lang, s);
    final spoken = _spoken(readText);

    switch (page) {
      case _LinePage(:final line, :final place, :final image):
        final style = line.style;
        final shown = line.image ?? image;
        final bubble = line.speaker != null || style != LineStyle.plain;
        return pictureAndWords(
          picture(
            place,
            shown,
            art: style == LineStyle.echo
                ? _EchoWhispers(line.text.of(lang))
                : null,
          ),
          wordsFor(
            line.speaker,
            style,
            shown,
            _ReadingText(
              line.text.of(lang),
              lang: lang,
              spoken: spoken,
              size: bubble ? 20 : 22,
            ),
          ),
          bubble: bubble,
        );

      case _LearnPage(:final beat):
        return pictureAndWords(
          picture(beat.scene.place, beat.image, aspectRatio: 1.6),
          _LearnCard(
            child: _ReadingText(
              beat.text.of(lang),
              lang: lang,
              spoken: spoken,
              size: 20,
              color: StoryColors.careText,
            ),
          ),
        );

      case _SpotPage(:final step, :final beat):
        final tapped = _tapped[step] ?? const <int>{};
        final last = _lastTapped[step];
        void tap(int i) {
          HapticFeedback.lightImpact();
          setState(() {
            _tapped.putIfAbsent(step, () => {}).add(i);
            _lastTapped[step] = i;
          });
          _readPage();
        }

        // A few short words ("Come alone", "Don't tell"…) are big chips,
        // two by two; whole sentences are speech bubbles.
        final words = beat.items.every(
          (item) => _wordCount(item.text.of(lang)) <= 3,
        );
        return list([
          panel(beat.scene.place, beat.image, aspectRatio: 2.1, strip: true),
          const SizedBox(height: 18),
          _ReadingText(
            _spotPrompt(beat, s, lang),
            lang: lang,
            spoken: last == null ? spoken : null,
            strong: true,
          ),
          const SizedBox(height: 14),
          if (words) ...[
            _WordChips(
              items: beat.items,
              lang: lang,
              tapped: tapped,
              onTap: tap,
            ),
            if (last != null) ...[
              const SizedBox(height: 14),
              _SpotFeedback(
                off: beat.items[last].isOff,
                child: _ReadingText(
                  _spotExplanation(beat, beat.items[last], s, lang),
                  lang: lang,
                  spoken: spoken,
                  size: 17,
                  strong: true,
                  color: beat.items[last].isOff
                      ? StoryColors.warnText
                      : StoryColors.careText,
                ),
              ),
            ],
          ] else
            for (var i = 0; i < beat.items.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              _SpotBubble(
                item: beat.items[i],
                speaker: story.member(beat.items[i].speaker),
                lang: lang,
                tapped: tapped.contains(i),
                explanation: _spotExplanation(beat, beat.items[i], s, lang),
                spoken: last == i ? spoken : null,
                onTap: () => tap(i),
              ),
            ],
        ]);

      case _FeelPage(:final step, :final beat):
        final felt = _felt[step];
        return list([
          panel(beat.scene.place, beat.image, aspectRatio: 2.1, strip: true),
          const SizedBox(height: 18),
          _ReadingText(
            _feelQuestion(beat, story, lang, s),
            lang: lang,
            spoken: felt == null ? spoken : null,
            strong: true,
          ),
          const SizedBox(height: 14),
          _FeelingGrid(
            feelings: _feelingsFor(beat),
            selected: felt,
            onSelect: (f) {
              HapticFeedback.lightImpact();
              setState(() => _felt[step] = f);
              _readPage();
            },
          ),
          if (felt != null) ...[
            const SizedBox(height: 14),
            _WhyNote(
              child: _ReadingText(
                beat.feelingWhy.of(lang),
                lang: lang,
                spoken: spoken,
                size: 17,
                color: StoryColors.careText,
              ),
            ),
          ],
        ]);

      case _ChoicePage(:final step, :final beat):
        // When every choice has its own picture, those are the pictures:
        // no scene strip above, so all the choices fit on screen at once.
        final ownPictures =
            beat.image == null && beat.options.every((o) => o.image != null);
        return list([
          if (!ownPictures) ...[
            panel(beat.scene.place, beat.image, aspectRatio: 2.1),
            const SizedBox(height: 18),
          ] else
            const SizedBox(height: 8),
          _ReadingText(
            beat.prompt.of(lang),
            lang: lang,
            spoken: _hearing == null ? spoken : null,
            strong: true,
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < beat.options.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _PictureChoice(
              option: beat.options[i],
              index: i,
              lang: lang,
              selected: _selected[step] == i,
              hearing: _hearing == i,
              spoken: _hearing == i ? spoken : null,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selected[step] = i);
              },
              onHear: () => _readPage(hear: i),
            ),
          ],
        ]);

      case _OutcomePage(:final beat, :final option):
        final reaction = option.reaction.text.of(lang);
        final note = _outcomeNote(option, s);
        final words = _wordCount(reaction);
        final shown = option.image ?? beat.image;
        final bubble =
            option.reaction.speaker != null ||
            option.reaction.style != LineStyle.plain;
        return list([
          panel(beat.scene.place, shown),
          SizedBox(height: bubble ? 0 : 20),
          Transform.translate(
            // A bubble reaches up over the picture, like on story pages.
            offset: Offset(0, bubble ? -(_ComicBubble.tail + 16) : 0),
            child: wordsFor(
              option.reaction.speaker,
              option.reaction.style,
              shown,
              footer: _OutcomeNote(
                kind: option.isKind,
                onTryAnother: option.isKind
                    ? null
                    : () => _tryAnother(page, run),
                child: _ReadingText(
                  note,
                  lang: lang,
                  spoken: _part(spoken, words, _wordCount(note)),
                  size: 17,
                  strong: true,
                  color: option.isKind
                      ? StoryColors.careText
                      : StoryColors.warnText,
                ),
              ),
              _ReadingText(
                reaction,
                lang: lang,
                spoken: _part(spoken, 0, words),
                size: bubble ? 20 : 22,
              ),
            ),
          ),
        ]);

      case _PracticePage(:final phrase):
        // Read as one: the prompt, then the sentence to say.
        final prompt = _practicePrompt(chapter, s, lang);
        final promptWords = _wordCount(prompt);
        return list([
          const SizedBox(height: 8),
          _PracticeCard(
            said: _saidIt,
            onSaid: () {
              HapticFeedback.mediumImpact();
              setState(() => _saidIt = true);
            },
            prompt: _ReadingText(
              prompt,
              lang: lang,
              spoken: _part(spoken, 0, promptWords),
              size: 17,
              strong: true,
              center: true,
              color: EchoColors.inkSoft,
            ),
            child: _ReadingText(
              phrase.of(lang),
              lang: lang,
              spoken: _part(spoken, promptWords, _wordCount(phrase.of(lang))),
              size: _wordCount(phrase.of(lang)) > 5 ? 22 : 27,
              strong: true,
              center: true,
            ),
          ),
        ]);

      case _StarsPage():
        final stars = [
          for (final (what, text) in _stars(chapter))
            (_earned(what, chapter), text),
        ];
        return list([
          const SizedBox(height: 6),
          Center(
            child: _ReadingText(
              _starsTitle(chapter, s, lang),
              lang: lang,
              spoken: _part(
                spoken,
                0,
                _wordCount(_starsTitle(chapter, s, lang)),
              ),
              size: 30,
              serif: true,
              center: true,
            ),
          ),
          const SizedBox(height: 20),
          // The story's own stars are sentences: one per row.
          if (chapter.braveStars == null)
            _BraveStars(stars: stars)
          else
            _BraveStarList(stars: stars),
          if (chapter.discussion.isNotEmpty) ...[
            const SizedBox(height: 26),
            _TalkTogether(questions: chapter.discussion, lang: lang),
          ],
        ]);
    }
  }

  /// Four feelings: the ones that fit the moment (up to three), and one
  /// that doesn't, in a steady order. Every answer is accepted.
  static List<Feeling> _feelingsFor(NoticeBeat beat) {
    final fits = Feeling.values.where(beat.feelings.contains).take(3).toSet();
    final other = [
      Feeling.happy,
      Feeling.safe,
      Feeling.sad,
      Feeling.scared,
    ].firstWhere((f) => !fits.contains(f));
    final shown = {...fits, other};
    for (final f in Feeling.values) {
      if (shown.length >= 4) break;
      shown.add(f);
    }
    return Feeling.values.where(shown.contains).toList();
  }
}

// ---------------------------------------------------------------- top bar

/// ‹ (back to the stories), the story's pages as a pill with the page
/// number and dots, and the language.
///
///   (‹)        ( ② ▬ ▬ • • )        ( 🌐 አማ ⌄ )
class _KidsTopBar extends StatelessWidget {
  const _KidsTopBar({
    required this.title,
    required this.section,
    required this.sections,
    required this.onBack,
  });

  /// The story's name (for screen readers).
  final String title;

  /// The story's own page now (0 is the first) and how many it has.
  final int section;
  final int sections;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            tooltip: context.s[K.back],
            icon: const Icon(Icons.chevron_left_rounded, size: 28),
            style: IconButton.styleFrom(
              foregroundColor: EchoColors.brand,
              backgroundColor: Colors.white,
              fixedSize: const Size.square(48),
              side: const BorderSide(color: EchoColors.line, width: 1.5),
            ),
          ),
          Expanded(
            child: Center(
              child: Semantics(
                label: '$title, ${section + 1} / $sections',
                excludeSemantics: true,
                child: _PageDots(section: section, sections: sections),
              ),
            ),
          ),
          const LanguagePill(compact: true),
        ],
      ),
    );
  }
}

/// ( ② ▬ ▬ • • ): the page number in a plum circle, then a dash for each
/// page read so far and a dot for each still to come. Stories with many
/// pages get a short progress track instead of dots.
class _PageDots extends StatelessWidget {
  const _PageDots({required this.section, required this.sections});

  final int section;
  final int sections;

  @override
  Widget build(BuildContext context) {
    final many = sections > 8;
    return Container(
      padding: const EdgeInsets.fromLTRB(5, 5, 12, 5),
      decoration: const ShapeDecoration(
        color: EchoColors.tint,
        shape: StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: EchoColors.brand,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${section + 1}',
              style: const TextStyle(
                fontSize: 13,
                height: 1,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (many)
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                width: 64,
                height: 7,
                child: LinearProgressIndicator(
                  value: (section + 1) / sections,
                  color: EchoColors.brand,
                  backgroundColor: EchoColors.brand.withValues(alpha: 0.18),
                ),
              ),
            )
          else
            for (var i = 0; i < sections; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                width: i <= section ? 15 : 7,
                height: 7,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: i <= section
                      ? EchoColors.brand
                      : EchoColors.brand.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- controls

/// The page's buttons: ↺ (from the start) on the left, ⏸ / ▶ with sound
/// bars in the middle, and the big round → on the right.
class _KidsControls extends StatelessWidget {
  const _KidsControls({
    required this.onReplay,
    required this.onPlayPause,
    required this.playing,
    required this.paused,
    required this.sounding,
    required this.onNext,
    required this.pulse,
    required this.last,
  });

  final VoidCallback onReplay;
  final VoidCallback onPlayPause;

  /// Being read now (not paused, not finished).
  final bool playing;

  /// Paused part-way (▶ carries on).
  final bool paused;

  /// A recording is what's reading (a language with no recordings is read
  /// on screen only, so its bars stay still).
  final bool sounding;
  final VoidCallback? onNext;
  final bool pulse;
  final bool last;

  /// The → button with room for its ring; ↺ gets the same width so the
  /// middle pill sits in the middle of the screen.
  static const _side = _BigNext.size + 24;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Row(
        children: [
          SizedBox(
            width: _side,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: IconButton(
                  onPressed: onReplay,
                  tooltip: s[K.replay],
                  icon: const Icon(Icons.replay_rounded, size: 28),
                  style: IconButton.styleFrom(
                    foregroundColor: EchoColors.brand,
                    backgroundColor: Colors.white,
                    fixedSize: const Size.square(58),
                    side: const BorderSide(color: EchoColors.line, width: 2),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: _PlayPill(
                playing: playing,
                sounding: sounding,
                tooltip: playing
                    ? s[K.pause]
                    : paused
                    ? s[K.resume]
                    : s[K.play],
                onPressed: onPlayPause,
              ),
            ),
          ),
          _BigNext(
            onPressed: onNext,
            pulse: pulse,
            icon: last ? Icons.check_rounded : Icons.arrow_forward_rounded,
            tooltip: s[K.next],
          ),
        ],
      ),
    );
  }
}

/// ( ⏸ ıllı ): pause while the page is read, ▶ to carry on (or to hear it
/// again once finished). The bars dance while a recording plays.
class _PlayPill extends StatefulWidget {
  const _PlayPill({
    required this.playing,
    required this.sounding,
    required this.tooltip,
    required this.onPressed,
  });

  final bool playing;
  final bool sounding;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  State<_PlayPill> createState() => _PlayPillState();
}

class _PlayPillState extends State<_PlayPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bars = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// Resting bar heights (a little sound wave).
  static const _rest = [0.45, 0.85, 0.6, 1.0, 0.55];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_PlayPill old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final on =
        widget.playing &&
        widget.sounding &&
        !MediaQuery.disableAnimationsOf(context);
    if (on && !_bars.isAnimating) {
      _bars.repeat();
    } else if (!on && _bars.isAnimating) {
      _bars
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _bars.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: Material(
        color: EchoColors.tint,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: widget.onPressed,
          child: SizedBox(
            width: 116,
            height: 58,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  widget.playing
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  size: 28,
                  color: EchoColors.brand,
                ),
                const SizedBox(width: 10),
                AnimatedBuilder(
                  animation: _bars,
                  builder: (context, _) => Row(
                    children: [
                      for (var i = 0; i < _rest.length; i++)
                        Container(
                          width: 4,
                          height:
                              6 +
                              16 *
                                  (_bars.isAnimating
                                      ? 0.5 +
                                            0.5 *
                                                math.sin(
                                                  (_bars.value + i * 0.21) *
                                                      2 *
                                                      math.pi,
                                                )
                                      : _rest[i]),
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          decoration: BoxDecoration(
                            color: EchoColors.brand.withValues(
                              alpha: widget.playing ? 1 : 0.55,
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 84 px round button. When [pulse] is on it breathes three times, with a
/// soft ring, to say "tap me" (never forever, and not with reduced motion).
class _BigNext extends StatefulWidget {
  const _BigNext({
    required this.onPressed,
    required this.pulse,
    required this.icon,
    required this.tooltip,
  });

  final VoidCallback? onPressed;
  final bool pulse;
  final IconData icon;
  final String tooltip;

  static const size = 84.0;

  @override
  State<_BigNext> createState() => _BigNextState();
}

class _BigNextState extends State<_BigNext>
    with SingleTickerProviderStateMixin {
  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync(false);
  }

  @override
  void didUpdateWidget(_BigNext old) {
    super.didUpdateWidget(old);
    _sync(old.pulse && old.onPressed != null);
  }

  void _sync(bool was) {
    final on =
        widget.pulse &&
        widget.onPressed != null &&
        !MediaQuery.disableAnimationsOf(context);
    if (on && !was) {
      _beat.repeat(count: 3);
    } else if (!on) {
      _beat
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    const size = _BigNext.size;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.tooltip,
      excludeSemantics: true,
      child: SizedBox(
        width: size + 24,
        height: size + 24,
        child: AnimatedBuilder(
          animation: _beat,
          builder: (context, child) {
            final t = _beat.value;
            final wave = math.sin(t * math.pi);
            return Stack(
              alignment: Alignment.center,
              children: [
                // The ring grows and fades out with each beat.
                if (_beat.isAnimating)
                  Container(
                    width: size + 24 * t,
                    height: size + 24 * t,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: EchoColors.brand.withValues(alpha: 0.22 * (1 - t)),
                    ),
                  ),
                Transform.scale(scale: 1 + 0.06 * wave, child: child),
              ],
            );
          },
          child: Tooltip(
            message: widget.tooltip,
            child: Material(
              color: enabled ? EchoColors.brand : EchoColors.tint,
              shape: const CircleBorder(),
              elevation: enabled ? 3 : 0,
              shadowColor: EchoColors.brand.withValues(alpha: 0.4),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: widget.onPressed,
                child: SizedBox.square(
                  dimension: size,
                  child: Icon(
                    widget.icon,
                    size: 40,
                    color: enabled
                        ? Colors.white
                        : EchoColors.brand.withValues(alpha: 0.35),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------- text

/// Text that lights up sentence by sentence as it is read: the sentence
/// being read sits on a soft yellow marker, the ones already read are
/// dark, the rest are faint.
class _ReadingText extends StatelessWidget {
  const _ReadingText(
    this.text, {
    required this.lang,
    required this.spoken,
    this.size = 22,
    this.strong = false,
    this.serif = false,
    this.center = false,
    this.color = EchoColors.ink,
  });

  final String text;
  final Lang lang;

  /// Words read so far (0: none yet; null: all of it).
  final int? spoken;
  final double size;
  final bool strong;
  final bool serif;
  final bool center;
  final Color color;

  /// The highlighter behind the sentence being read (a light version of
  /// the yellow place tag).
  static const _marker = Color(0xFFFBE3A6);

  /// A word that ends a sentence: . ! ? (not an ellipsis, which is a
  /// pause) or the Ethiopic full stop and question mark, maybe followed by
  /// closing quotes or brackets.
  static final _sentenceEnd = RegExp(
    r'(?<![.…])[.!?።፧！？]["'
    "'"
    r'”’»)\]]*$',
  );

  /// The words of [text] grouped into sentences.
  static List<List<String>> sentences(String text) {
    final out = <List<String>>[[]];
    for (final word in text.trim().split(RegExp(r'\s+'))) {
      out.last.add(word);
      if (_sentenceEnd.hasMatch(word)) out.add([]);
    }
    if (out.last.isEmpty && out.length > 1) out.removeLast();
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final groups = sentences(text);
    final ethiopic = lang == Lang.am || lang == Lang.ti;
    final n = spoken;
    // The sentence holding the word being read (-1: none yet; null: all
    // read).
    int? current;
    if (n != null) {
      current = -1;
      var seen = 0;
      for (final (i, words) in groups.indexed) {
        seen += words.length;
        if (n > 0 && n <= seen) {
          current = i;
          break;
        }
      }
      if (n > seen) current = groups.length - 1;
    }
    final faint = TextStyle(color: color.withValues(alpha: 0.26));
    final base = serif
        ? storySerif(size, color: color)
        : TextStyle(
            fontSize: ethiopic ? size - 1 : size,
            height: 1.42,
            // Ethiopic has regular and bold only: keep it regular-weight
            // unless strong, so long lines stay easy to read.
            fontWeight: strong
                ? (ethiopic ? FontWeight.w700 : FontWeight.w800)
                : (ethiopic ? FontWeight.w500 : FontWeight.w700),
            color: color,
          );
    return Semantics(
      liveRegion: true,
      label: text,
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            for (final (i, words) in groups.indexed) ...[
              TextSpan(
                text: words.join(' '),
                style: current == null || i < current
                    ? null
                    : i == current
                    ? const TextStyle(
                        color: EchoColors.ink,
                        backgroundColor: _marker,
                      )
                    : faint,
              ),
              // The space between sentences stays off the marker.
              if (i < groups.length - 1)
                TextSpan(
                  text: ' ',
                  style: current == null || i < current ? null : faint,
                ),
            ],
          ],
        ),
        style: base,
        textAlign: center ? TextAlign.center : TextAlign.start,
      ),
    );
  }
}

/// The story's page title above the picture, e.g. "Page 1 · Meron's
/// trusted people".
class _PageTitle extends StatelessWidget {
  const _PageTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 14,
        letterSpacing: 0.2,
        fontWeight: FontWeight.w800,
        color: EchoColors.brand,
      ),
    );
  }
}

/// The narrator's words: a white card under the picture.
class _NarratorCard extends StatelessWidget {
  const _NarratorCard({required this.child, this.footer});

  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 17, 20, 19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: EchoColors.line, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          if (footer != null) ...[const SizedBox(height: 16), footer!],
        ],
      ),
    );
  }
}

/// A character's words in the comic's own speech bubble (paper fill, ink
/// outline), with its tail pointing up at them in the picture. The words
/// are in the normal font, as in the Adult story, under a small name label. A whisper (or words echoing in someone's head) has a dashed
/// outline; a thought has two little circles instead of a tail. The
/// speaker's name is on top, and 🔊 in the corner hears it again.
class _ComicBubble extends StatelessWidget {
  const _ComicBubble({
    required this.speaker,
    required this.lang,
    required this.style,
    required this.tailAt,
    required this.child,
    required this.onHear,
    this.footer,
  });

  final CastMember? speaker;
  final Lang lang;
  final LineStyle style;

  /// Where the tail starts, across the bubble (0 left, 1 right).
  final double tailAt;
  final Widget child;
  final Widget? footer;
  final VoidCallback onHear;

  /// Room above the bubble for its tail.
  static const tail = 18.0;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final who = speaker;
    final how = switch (style) {
      LineStyle.whisper => s[K.kidsWhispering],
      LineStyle.thought => s[K.kidsThinking],
      _ => null,
    };
    final dark = who == null
        ? EchoColors.inkSoft
        : Color.lerp(who.color, Colors.black, 0.35)!;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CustomPaint(
          painter: _BubblePainter(
            style: style,
            tailAt: who == null ? null : tailAt,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, tail + 13, 22, 17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (who != null) ...[
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 22),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: who.name.of(lang).toUpperCase(),
                            style: TextStyle(color: dark),
                          ),
                          if (how != null)
                            TextSpan(
                              text: ' · $how',
                              style: const TextStyle(
                                color: EchoColors.inkSoft,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                child,
                if (footer != null) ...[const SizedBox(height: 14), footer!],
              ],
            ),
          ),
        ),
        // 🔊 on the top corner: hear it again.
        PositionedDirectional(
          top: tail - 11,
          end: -6,
          child: Tooltip(
            message: s[K.replay],
            child: Material(
              color: EchoColors.brand,
              shape: const CircleBorder(
                side: BorderSide(color: Colors.white, width: 2.5),
              ),
              elevation: 2,
              shadowColor: EchoColors.brand.withValues(alpha: 0.4),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onHear,
                child: const SizedBox.square(
                  dimension: 34,
                  child: Icon(
                    Icons.volume_up_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The comic bubble's shape: a rounded box in paper colour with an ink
/// outline (dashed for quiet words) and a tail up to the speaker, or, for a
/// thought, two small circles.
class _BubblePainter extends CustomPainter {
  const _BubblePainter({required this.style, required this.tailAt});

  final LineStyle style;

  /// Null: no tail (words with no speaker, e.g. an echo).
  final double? tailAt;

  static const paper = Color(0xFFF4EFE6);

  @override
  void paint(Canvas canvas, Size size) {
    const top = _ComicBubble.tail;
    const r = 24.0;
    final body = Rect.fromLTRB(1.5, top, size.width - 1.5, size.height - 1.5);
    final fill = Paint()..color = paper;
    final ink = Paint()
      ..color = ComicPanel.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round;

    final thought = style == LineStyle.thought;
    final quiet = style == LineStyle.whisper || style == LineStyle.echo;
    final at = tailAt;
    final x = at == null
        ? 0.0
        : (body.left + at * body.width).clamp(
            body.left + r + 12,
            body.right - r - 34,
          );

    final path = Path();
    if (at != null && !thought) {
      // The box with a tail rising from its top edge, leaning toward the
      // speaker.
      path
        ..moveTo(body.left + r, body.top)
        ..lineTo(x - 11, body.top)
        ..lineTo(x + 4, 1)
        ..lineTo(x + 11, body.top)
        ..lineTo(body.right - r, body.top)
        ..arcToPoint(
          Offset(body.right, body.top + r),
          radius: const Radius.circular(r),
        )
        ..lineTo(body.right, body.bottom - r)
        ..arcToPoint(
          Offset(body.right - r, body.bottom),
          radius: const Radius.circular(r),
        )
        ..lineTo(body.left + r, body.bottom)
        ..arcToPoint(
          Offset(body.left, body.bottom - r),
          radius: const Radius.circular(r),
        )
        ..lineTo(body.left, body.top + r)
        ..arcToPoint(
          Offset(body.left + r, body.top),
          radius: const Radius.circular(r),
        )
        ..close();
    } else {
      path.addRRect(
        RRect.fromRectAndRadius(body, Radius.circular(thought ? 30 : r)),
      );
    }

    if (thought && at != null) {
      // Two little circles leading up to the thinker.
      for (final (c, radius) in [
        (Offset(x, top - 6), 5.5),
        (Offset(x + 8, 4), 3.2),
      ]) {
        canvas.drawCircle(c, radius, fill);
        canvas.drawCircle(c, radius, ink);
      }
    }

    canvas.drawPath(path, fill);
    if (quiet) {
      for (final metric in path.computeMetrics()) {
        for (var d = 0.0; d < metric.length; d += 13) {
          canvas.drawPath(metric.extractPath(d, d + 7), ink);
        }
      }
    } else {
      canvas.drawPath(path, ink);
    }
  }

  @override
  bool shouldRepaint(_BubblePainter old) =>
      old.style != style || old.tailAt != tailAt;
}

/// Who is speaking: their initial in a circle of their colour, then their
/// name (with a small sign for a thought or a whisper).
class _SpeakerName extends StatelessWidget {
  const _SpeakerName({required this.member, required this.lang});

  final CastMember member;
  final Lang lang;

  @override
  Widget build(BuildContext context) {
    final name = member.name.of(lang);
    final dark = Color.lerp(member.color, Colors.black, 0.3)!;
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: member.color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: member.color.withValues(alpha: 0.3),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            name.characters.isEmpty ? '' : name.characters.first,
            style: const TextStyle(
              fontSize: 13,
              height: 1,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: dark,
            ),
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------- tap what's wrong

/// One thing someone said, as a big speech bubble to tap. Unkind words
/// turn warm orange with praise; kind ones turn green ("Those words are
/// okay."). Nothing is ever marked wrong.
class _SpotBubble extends StatelessWidget {
  const _SpotBubble({
    required this.item,
    required this.speaker,
    required this.lang,
    required this.tapped,
    required this.explanation,
    required this.spoken,
    required this.onTap,
  });

  final NoticeItem item;
  final CastMember? speaker;
  final Lang lang;
  final bool tapped;
  final String explanation;
  final int? spoken;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final off = item.isOff;
    final fill = !tapped
        ? Colors.white
        : off
        ? StoryColors.warnFill
        : StoryColors.careFill;
    final edge = !tapped
        ? EchoColors.line
        : off
        ? StoryColors.warnBorder
        : StoryColors.careBorder;
    final ink = off ? StoryColors.warnText : StoryColors.careText;
    final who = speaker;
    return Semantics(
      button: true,
      selected: tapped,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: edge, width: tapped ? 2 : 1.5),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (who != null)
                        Expanded(
                          child: _SpeakerName(member: who, lang: lang),
                        )
                      else
                        const Spacer(),
                      Icon(
                        !tapped
                            ? Icons.touch_app_rounded
                            : off
                            ? Icons.check_circle_rounded
                            : Icons.thumb_up_alt_rounded,
                        size: 24,
                        color: tapped
                            ? ink
                            : EchoColors.brand.withValues(alpha: 0.45),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '“${item.text.of(lang)}”',
                    style: const TextStyle(
                      fontSize: 19,
                      height: 1.35,
                      fontWeight: FontWeight.w800,
                      color: EchoColors.ink,
                    ),
                  ),
                  if (tapped) ...[
                    const SizedBox(height: 10),
                    _ReadingText(
                      explanation,
                      lang: lang,
                      spoken: spoken,
                      size: 16,
                      color: ink,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- feelings

/// Four big feeling cards, two by two.
class _FeelingGrid extends StatelessWidget {
  const _FeelingGrid({
    required this.feelings,
    required this.selected,
    required this.onSelect,
  });

  final List<Feeling> feelings;
  final Feeling? selected;
  final ValueChanged<Feeling> onSelect;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < feelings.length; i += 2) {
      rows.add(
        Row(
          children: [
            for (var j = i; j < i + 2; j++) ...[
              if (j > i) const SizedBox(width: 12),
              Expanded(
                child: j < feelings.length
                    ? _FeelingCard(
                        feeling: feelings[j],
                        selected: selected == feelings[j],
                        onTap: () => onSelect(feelings[j]),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          rows[i],
        ],
      ],
    );
  }
}

class _FeelingCard extends StatelessWidget {
  const _FeelingCard({
    required this.feeling,
    required this.selected,
    required this.onTap,
  });

  final Feeling feeling;
  final bool selected;
  final VoidCallback onTap;

  static K labelOf(Feeling f) => switch (f) {
    Feeling.worried => K.feelingWorried,
    Feeling.scared => K.feelingScared,
    Feeling.confused => K.feelingConfused,
    Feeling.happy => K.feelingHappy,
    Feeling.safe => K.feelingSafe,
    Feeling.sad => K.feelingSad,
  };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: context.s[labelOf(feeling)],
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: selected ? EchoColors.tint : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? EchoColors.brand : EchoColors.line,
            width: selected ? 2.5 : 1.5,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
              child: Column(
                children: [
                  AnimatedScale(
                    scale: selected ? 1.08 : 1,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    child: CustomPaint(
                      size: const Size.square(60),
                      painter: _FacePainter(feeling),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.s[labelOf(feeling)],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: EchoColors.ink,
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

/// A simple round face for each feeling, drawn in code.
class _FacePainter extends CustomPainter {
  const _FacePainter(this.feeling);

  final Feeling feeling;

  static Color colorOf(Feeling f) => switch (f) {
    Feeling.happy => const Color(0xFFFFD45C),
    Feeling.safe => const Color(0xFF9ED9B5),
    Feeling.worried => const Color(0xFFFFC27A),
    Feeling.scared => const Color(0xFFA9CCF5),
    Feeling.confused => const Color(0xFFCDB9F2),
    Feeling.sad => const Color(0xFF9DB8EC),
  };

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    const ink = Color(0xFF3A2A33);
    canvas.drawCircle(c, r, Paint()..color = colorOf(feeling));
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.11
      ..strokeCap = StrokeCap.round;
    final dot = Paint()..color = ink;
    Offset p(double x, double y) => c + Offset(x * r, y * r);

    void eyes({double size = 0.1}) {
      canvas
        ..drawCircle(p(-0.34, -0.12), r * size, dot)
        ..drawCircle(p(0.34, -0.12), r * size, dot);
    }

    switch (feeling) {
      case Feeling.happy:
        eyes();
        canvas.drawArc(
          Rect.fromCircle(center: p(0, 0.02), radius: r * 0.5),
          0.18 * math.pi,
          0.64 * math.pi,
          false,
          line,
        );
      case Feeling.safe:
        // Calm, closed eyes and a soft smile.
        for (final x in [-0.34, 0.34]) {
          canvas.drawArc(
            Rect.fromCircle(center: p(x, -0.08), radius: r * 0.14),
            1.1 * math.pi,
            0.8 * math.pi,
            false,
            line,
          );
        }
        canvas.drawArc(
          Rect.fromCircle(center: p(0, 0.12), radius: r * 0.36),
          0.22 * math.pi,
          0.56 * math.pi,
          false,
          line,
        );
      case Feeling.worried:
        eyes();
        canvas
          ..drawLine(p(-0.52, -0.36), p(-0.2, -0.46), line)
          ..drawLine(p(0.52, -0.36), p(0.2, -0.46), line);
        canvas.drawPath(
          Path()
            ..moveTo(p(-0.32, 0.42).dx, p(-0.32, 0.42).dy)
            ..quadraticBezierTo(
              p(-0.16, 0.3).dx,
              p(-0.16, 0.3).dy,
              p(0, 0.42).dx,
              p(0, 0.42).dy,
            )
            ..quadraticBezierTo(
              p(0.16, 0.54).dx,
              p(0.16, 0.54).dy,
              p(0.32, 0.42).dx,
              p(0.32, 0.42).dy,
            ),
          line,
        );
      case Feeling.scared:
        final white = Paint()..color = Colors.white;
        for (final x in [-0.34, 0.34]) {
          canvas
            ..drawCircle(p(x, -0.14), r * 0.17, white)
            ..drawCircle(p(x, -0.14), r * 0.08, dot);
        }
        canvas.drawOval(
          Rect.fromCenter(center: p(0, 0.44), width: r * 0.3, height: r * 0.36),
          line,
        );
      case Feeling.confused:
        eyes();
        canvas.drawLine(p(0.18, -0.5), p(0.5, -0.4), line);
        canvas.drawPath(
          Path()
            ..moveTo(p(-0.3, 0.44).dx, p(-0.3, 0.44).dy)
            ..quadraticBezierTo(
              p(0, 0.3).dx,
              p(0, 0.3).dy,
              p(0.3, 0.34).dx,
              p(0.3, 0.34).dy,
            ),
          line,
        );
      case Feeling.sad:
        eyes();
        canvas.drawArc(
          Rect.fromCircle(center: p(0, 0.72), radius: r * 0.4),
          1.22 * math.pi,
          0.56 * math.pi,
          false,
          line,
        );
        // A tear under one eye.
        canvas.drawPath(
          Path()
            ..moveTo(p(0.36, 0.02).dx, p(0.36, 0.02).dy)
            ..quadraticBezierTo(
              p(0.48, 0.2).dx,
              p(0.48, 0.2).dy,
              p(0.36, 0.26).dx,
              p(0.36, 0.26).dy,
            )
            ..quadraticBezierTo(
              p(0.24, 0.2).dx,
              p(0.24, 0.2).dy,
              p(0.36, 0.02).dx,
              p(0.36, 0.02).dy,
            ),
          Paint()..color = const Color(0xFF4F86D9),
        );
    }
  }

  @override
  bool shouldRepaint(_FacePainter old) => old.feeling != feeling;
}

/// A soft green note with a heart: the answer to the feelings question.
class _WhyNote extends StatelessWidget {
  const _WhyNote({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: StoryColors.careFill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: StoryColors.careBorder, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.favorite_rounded,
              size: 22,
              color: StoryColors.careText,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: child),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------- choice

/// A big rounded tile: the reply's picture, its words and its own 🔊.
class _PictureChoice extends StatelessWidget {
  const _PictureChoice({
    required this.option,
    required this.index,
    required this.lang,
    required this.selected,
    required this.hearing,
    required this.spoken,
    required this.onTap,
    required this.onHear,
  });

  final ReplyOption option;
  final int index;
  final Lang lang;
  final bool selected;
  final bool hearing;
  final int? spoken;
  final VoidCallback onTap;
  final VoidCallback onHear;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: selected ? EchoColors.tint : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? EchoColors.brand : EchoColors.line,
            width: selected ? 2 : 1.5,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(9, 9, 10, 9),
              child: Row(
                children: [
                  _ChoiceArt(option: option, index: index),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ReadingText(
                      option.text.of(lang),
                      lang: lang,
                      spoken: spoken,
                      size: 16,
                      strong: true,
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: onHear,
                    tooltip: context.s[K.listen],
                    icon: Icon(
                      hearing
                          ? Icons.graphic_eq_rounded
                          : Icons.volume_up_rounded,
                      size: 18,
                    ),
                    style: IconButton.styleFrom(
                      foregroundColor: hearing
                          ? Colors.white
                          : EchoColors.brand,
                      backgroundColor: hearing
                          ? EchoColors.brand
                          : EchoColors.tint,
                      fixedSize: const Size.square(36),
                      minimumSize: const Size.square(36),
                      padding: EdgeInsets.zero,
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

/// The reply's picture, or a soft stand-in drawing (a colour per tile and
/// an icon for what the reply does) until the artwork exists.
class _ChoiceArt extends StatelessWidget {
  const _ChoiceArt({required this.option, required this.index});

  final ReplyOption option;
  final int index;

  /// Small, like the team's reference cards.
  static const size = 84.0;

  static const _tones = [
    (Color(0xFFFFE7D1), Color(0xFFD9733A)),
    (Color(0xFFDDF3E6), Color(0xFF2E9E6B)),
    (Color(0xFFE9E2FB), Color(0xFF6E56CF)),
    (Color(0xFFFFF1C2), Color(0xFFB07D12)),
  ];

  static IconData iconOf(ChoicePicture? p) => switch (p) {
    ChoicePicture.wave => Icons.waving_hand_rounded,
    ChoicePicture.highFive => Icons.back_hand_rounded,
    ChoicePicture.stayClose => Icons.family_restroom_rounded,
    ChoicePicture.hush => Icons.voice_over_off_rounded,
    ChoicePicture.tell => Icons.record_voice_over_rounded,
    ChoicePicture.sweets => Icons.cookie_rounded,
    ChoicePicture.together => Icons.handshake_rounded,
    ChoicePicture.unkind => Icons.sentiment_very_dissatisfied_rounded,
    ChoicePicture.leaveOut => Icons.person_off_rounded,
    ChoicePicture.include => Icons.diversity_3_rounded,
    ChoicePicture.watch => Icons.visibility_rounded,
    ChoicePicture.sayNo => Icons.front_hand_rounded,
    null => Icons.image_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final (fill, ink) = _tones[index % _tones.length];
    final stand = ColoredBox(
      color: fill,
      child: Center(child: Icon(iconOf(option.picture), size: 42, color: ink)),
    );
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: option.image == null
                  ? stand
                  : Image.asset(
                      option.image!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => stand,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- outcome

/// Under what someone said back: a green star note for a brave, kind
/// choice; otherwise a warm note and "Try another way". It never blames.
class _OutcomeNote extends StatelessWidget {
  const _OutcomeNote({
    required this.kind,
    required this.child,
    required this.onTryAnother,
  });

  final bool kind;
  final Widget child;
  final VoidCallback? onTryAnother;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: kind ? StoryColors.careFill : StoryColors.warnFill,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: kind ? StoryColors.careBorder : StoryColors.warnBorder,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                kind ? Icons.star_rounded : Icons.lightbulb_rounded,
                size: 26,
                color: kind ? EchoColors.orange : StoryColors.warnText,
              ),
              const SizedBox(width: 10),
              Expanded(child: child),
            ],
          ),
          if (onTryAnother != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onTryAnother,
              icon: const Icon(Icons.swap_horiz_rounded, size: 22),
              label: Text(context.s[K.kidsTryAnother]),
              style: OutlinedButton.styleFrom(
                foregroundColor: StoryColors.warnText,
                backgroundColor: Colors.white,
                side: const BorderSide(
                  color: StoryColors.warnBorder,
                  width: 1.5,
                ),
                minimumSize: const Size(0, 48),
                textStyle: buttonText(16, FontWeight.w800),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- practice

/// "Let's say it out loud!": the sentence, big, and "I said it!".
class _PracticeCard extends StatelessWidget {
  const _PracticeCard({
    required this.said,
    required this.onSaid,
    required this.prompt,
    required this.child,
  });

  final bool said;
  final VoidCallback onSaid;

  /// "Let's say it out loud!" (or the story's own words).
  final Widget prompt;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: EchoColors.line, width: 1.5),
      ),
      child: Column(
        children: [
          Container(
            width: 116,
            height: 116,
            decoration: const BoxDecoration(
              color: EchoColors.tint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.record_voice_over_rounded,
              size: 56,
              color: EchoColors.brand,
            ),
          ),
          const SizedBox(height: 18),
          prompt,
          const SizedBox(height: 12),
          child,
          const SizedBox(height: 24),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutBack,
              ),
              child: child,
            ),
            child: said
                ? Container(
                    key: const ValueKey('said'),
                    padding: const EdgeInsets.fromLTRB(16, 12, 20, 12),
                    decoration: const ShapeDecoration(
                      color: EchoColors.peach,
                      shape: StadiumBorder(),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 28,
                          color: EchoColors.orange,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          s[K.kidsStarEarned],
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF9A4B12),
                          ),
                        ),
                      ],
                    ),
                  )
                : FilledButton.icon(
                    key: const ValueKey('say'),
                    onPressed: onSaid,
                    icon: const Icon(Icons.mic_rounded, size: 24),
                    label: Text(s[K.kidsISaidIt]),
                    style: FilledButton.styleFrom(
                      backgroundColor: EchoColors.tint,
                      foregroundColor: EchoColors.brand,
                      minimumSize: const Size(0, 56),
                      padding: const EdgeInsets.symmetric(horizontal: 26),
                      textStyle: buttonText(18, FontWeight.w900),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ stars

/// Three big stars, one for each brave thing: they pop in, one after the
/// other. A star not earned is just a soft outline, never a cross.
class _BraveStars extends StatelessWidget {
  const _BraveStars({required this.stars});

  final List<(bool, String)> stars;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, (earned, label)) in stars.indexed) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _StarBadge(earned: earned, label: label, delay: i),
          ),
        ],
      ],
    );
  }
}

class _StarBadge extends StatefulWidget {
  const _StarBadge({
    required this.earned,
    required this.label,
    required this.delay,
  });

  final bool earned;
  final String label;
  final int delay;

  @override
  State<_StarBadge> createState() => _StarBadgeState();
}

class _StarBadgeState extends State<_StarBadge>
    with SingleTickerProviderStateMixin {
  /// Each star waits its turn, then pops (the wait is part of the run, so
  /// there is no separate timer).
  static const _waitMs = 250;
  static const _stepMs = 220;
  static const _popMs = 560;

  late final int _startMs = _waitMs + _stepMs * widget.delay;
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _startMs + _popMs),
  )..forward();
  late final Animation<double> _scale = CurvedAnimation(
    parent: _pop,
    curve: Interval(_startMs / (_startMs + _popMs), 1),
  );

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final earned = widget.earned;
    return Semantics(
      label: '${widget.label}${earned ? ' ★' : ''}',
      excludeSemantics: true,
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _scale,
            builder: (context, child) => Transform.scale(
              scale: earned
                  ? Curves.elasticOut.transform(_scale.value).clamp(0.0, 1.3)
                  : 1,
              child: child,
            ),
            child: Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: earned ? EchoColors.peach : EchoColors.mist,
                shape: BoxShape.circle,
                border: Border.all(
                  color: earned
                      ? EchoColors.orange.withValues(alpha: 0.35)
                      : EchoColors.line,
                  width: 2,
                ),
              ),
              child: Icon(
                earned ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 60,
                color: earned ? EchoColors.orange : EchoColors.line,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            widget.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.25,
              fontWeight: FontWeight.w800,
              color: earned ? EchoColors.ink : EchoColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

/// "Talk together": questions for the grown-up to ask the child.
class _TalkTogether extends StatelessWidget {
  const _TalkTogether({required this.questions, required this.lang});

  final List<Tx> questions;
  final Lang lang;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        color: EchoColors.mist,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: EchoColors.line, width: 1.5),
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
                  color: EchoColors.tint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.forum_rounded,
                  size: 21,
                  color: EchoColors.brand,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(s[K.discussionTitle], style: storySerif(21)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            s[K.discussionIntro],
            style: const TextStyle(
              fontSize: 14.5,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: EchoColors.inkSoft,
            ),
          ),
          for (final (i, q) in questions.indexed) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: EchoColors.brand,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    q.of(lang),
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: EchoColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ------------------------------------------------- Meron's story pieces

/// Words echoing in a child's head: each phrase a soft whisper over the
/// picture, fading in one after another.
class _EchoWhispers extends StatefulWidget {
  const _EchoWhispers(this.text);

  final String text;

  @override
  State<_EchoWhispers> createState() => _EchoWhispersState();
}

class _EchoWhispersState extends State<_EchoWhispers>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..forward();

  static const _spots = [
    Alignment(-0.55, -0.62),
    Alignment(0.6, -0.05),
    Alignment(-0.3, 0.6),
    Alignment(0.45, 0.72),
  ];

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phrases = widget.text
        .split(RegExp(r'…|\.\.\.'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .take(_spots.length)
        .toList();
    return ExcludeSemantics(
      child: SizedBox.expand(
        child: Stack(
          children: [
            for (final (i, phrase) in phrases.indexed)
              Align(
                alignment: _spots[i],
                child: FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _fade,
                    curve: Interval(
                      i * 0.25,
                      (i * 0.25 + 0.4).clamp(0, 1),
                      curve: Curves.easeOut,
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 9),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      '$phrase…',
                      style: bubbleTextStyle(17).copyWith(
                        fontStyle: FontStyle.italic,
                        color: EchoColors.inkSoft,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "What we learn": a soft green card with a light bulb.
class _LearnCard extends StatelessWidget {
  const _LearnCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 18, 18),
      decoration: BoxDecoration(
        color: StoryColors.careFill,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: StoryColors.careBorder, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              size: 24,
              color: Color(0xFFE0A800),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Short words to tap, as big chips two by two. A worrying word turns
/// warm orange with a check; a kind word turns green. Nothing is marked
/// wrong.
class _WordChips extends StatelessWidget {
  const _WordChips({
    required this.items,
    required this.lang,
    required this.tapped,
    required this.onTap,
  });

  final List<NoticeItem> items;
  final Lang lang;
  final Set<int> tapped;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    Widget chip(int i) {
      final item = items[i];
      final on = tapped.contains(i);
      final fill = !on
          ? Colors.white
          : item.isOff
          ? StoryColors.warnFill
          : StoryColors.careFill;
      final edge = !on
          ? EchoColors.line
          : item.isOff
          ? StoryColors.warnBorder
          : StoryColors.careBorder;
      final ink = item.isOff ? StoryColors.warnText : StoryColors.careText;
      return Semantics(
        button: true,
        selected: on,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: edge, width: on ? 2 : 1.5),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => onTap(i),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 84),
                child: Stack(
                  children: [
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                        child: Text(
                          '“${item.text.of(lang)}”',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 19,
                            height: 1.25,
                            fontWeight: FontWeight.w800,
                            color: on ? ink : EchoColors.ink,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Icon(
                        !on
                            ? Icons.touch_app_rounded
                            : item.isOff
                            ? Icons.check_circle_rounded
                            : Icons.thumb_up_alt_rounded,
                        size: 20,
                        color: on
                            ? ink
                            : EchoColors.brand.withValues(alpha: 0.35),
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

    return Column(
      children: [
        for (var i = 0; i < items.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: chip(i)),
                const SizedBox(width: 12),
                Expanded(
                  child: i + 1 < items.length
                      ? chip(i + 1)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// What the last tapped word says back, under the chips.
class _SpotFeedback extends StatelessWidget {
  const _SpotFeedback({required this.off, required this.child});

  final bool off;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 16, 14),
      decoration: BoxDecoration(
        color: off ? StoryColors.warnFill : StoryColors.careFill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: off ? StoryColors.warnBorder : StoryColors.careBorder,
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            off ? Icons.check_circle_rounded : Icons.thumb_up_alt_rounded,
            size: 24,
            color: off ? StoryColors.warnText : StoryColors.careText,
          ),
          const SizedBox(width: 10),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// A story's own brave stars, one sentence per row ("I can say no
/// politely, even to a grown-up."). A star not earned yet is a soft
/// outline.
class _BraveStarList extends StatelessWidget {
  const _BraveStarList({required this.stars});

  final List<(bool, String)> stars;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (i, (earned, text)) in stars.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          Semantics(
            label: '$text${earned ? ' ★' : ''}',
            excludeSemantics: true,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
              decoration: BoxDecoration(
                color: earned ? const Color(0xFFFFF8EE) : EchoColors.mist,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: earned
                      ? EchoColors.orange.withValues(alpha: 0.35)
                      : EchoColors.line,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: earned ? EchoColors.peach : Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      earned ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: 38,
                      color: earned ? EchoColors.orange : EchoColors.line,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.35,
                        fontWeight: FontWeight.w800,
                        color: earned ? EchoColors.ink : EchoColors.inkSoft,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
