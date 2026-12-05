import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../content/little_ones.dart';
import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../flow.dart';
import '../story/comic_panel.dart';
import '../story/voice_player.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/grown_ups.dart';
import '../widgets/language_switcher.dart';

/// MVP 2 (Kids): Liya greets the child ("Hi! Which story today?", read
/// aloud as the shelf opens), then her four stories as postage stamps.
/// Each stamp says its name with 🔊 and shows the brave stars earned in
/// it.
///
/// Back (top left) returns to "Choose a Mode"; Adult mode stays
/// behind its PIN. The language switcher is top right. The quiet "For
/// grown-ups" door at the bottom (behind a sum) holds the language too,
/// talk-together questions, help and the way out.
class KidsShelfScreen extends StatefulWidget {
  const KidsShelfScreen({super.key});

  /// One colour for every stamp (violet tab, mark and star; lavender edge).
  static const _accent = EchoColors.brand;
  static const _edge = Color(0xFFDCC3D1); // soft plum perforation

  /// Per-stamp look, in shelf order: only the playful tilt and the
  /// placeholder icon differ.
  static const _looks = [
    _StampLook(
      accent: _accent,
      edge: _edge,
      tilt: -0.012,
      imageTilt: -0.025,
      icon: Icons.card_giftcard_rounded,
    ),
    _StampLook(
      accent: _accent,
      edge: _edge,
      tilt: 0.016,
      imageTilt: 0.02,
      icon: Icons.volunteer_activism_rounded,
    ),
    _StampLook(
      accent: _accent,
      edge: _edge,
      tilt: 0.004,
      imageTilt: 0.018,
      icon: Icons.record_voice_over_rounded,
    ),
    _StampLook(
      accent: _accent,
      edge: _edge,
      tilt: -0.01,
      imageTilt: -0.02,
      icon: Icons.sports_soccer_rounded,
    ),
  ];

  @override
  State<KidsShelfScreen> createState() => _KidsShelfScreenState();
}

class _KidsShelfScreenState extends State<KidsShelfScreen> {
  late final VoicePlayer _voice = VoicePlayer(onProgress: () {});

  /// Who is talking: -1 Liya's hello, 0… a story's name, null nobody.
  int? _saying;

  static const _hello = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _say(_hello));
  }

  @override
  void dispose() {
    _voice.dispose();
    super.dispose();
  }

  /// Plays Liya's hello or a story's name, if recorded in this language.
  void _say(int who) {
    if (!mounted) return;
    final clip = who == _hello ? 'shelf_hello' : 'title_${who + 1}';
    final file = littleOnesStory.voice(clip, context.session.lang);
    if (file == null) return;
    setState(() => _saying = who);
    void quiet() {
      if (mounted && _saying == who) setState(() => _saying = null);
    }

    _voice.play([file], onDone: quiet).then((played) {
      if (!played) quiet();
    });
  }

  void _open(int chapter) {
    _voice.stop();
    setState(() => _saying = null);
    StoryFlow.open(context, littleOnesStory, chapter: chapter);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final session = context.session;
    final story = littleOnesStory;
    final chapters = story.chapters;
    final voiced = story.voiced.contains(session.lang);

    Widget stamp(int i) => _StampCard(
      number: i + 1,
      title: chapters[i].title.of(session.lang),
      image: chapters[i].image,
      look: KidsShelfScreen._looks[i % KidsShelfScreen._looks.length],
      stars: session.starsFor(story.id, i),
      done: session.isDone(story.id, i),
      saying: _saying == i,
      onHear: voiced ? () => _say(i) : null,
      onTap: () => _open(i),
    );

    return Scaffold(
      backgroundColor: EchoColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          children: [
            // Back to "Choose a Mode" (Adult stays behind its
            // PIN), and the language.
            Row(
              children: [
                CircleIconButton(
                  icon: Icons.chevron_left_rounded,
                  tooltip: s[K.back],
                  onPressed: () => Navigator.maybePop(context),
                ),
                const Spacer(),
                const LanguagePill(),
              ],
            ),
            const SizedBox(height: 18),
            _LiyaGuide(
              text: s[K.kidsShelfHello],
              speaking: _saying == _hello,
              onTap: voiced ? () => _say(_hello) : null,
            ),
            const SizedBox(height: 30),
            for (var i = 0; i < chapters.length; i += 2) ...[
              if (i > 0) const SizedBox(height: 30),
              // Equal-height stamps per row, whatever the title length.
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: stamp(i)),
                    const SizedBox(width: 18),
                    Expanded(
                      child: i + 1 < chapters.length
                          ? stamp(i + 1)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 34),
            Center(
              child: TextButton.icon(
                onPressed: () => openGrownUps(context),
                icon: const Icon(Icons.lock_outline_rounded, size: 17),
                label: Text(s[K.grownUps]),
                style: TextButton.styleFrom(
                  foregroundColor: EchoColors.inkSoft,
                  textStyle: buttonText(14.5, FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StampLook {
  const _StampLook({
    required this.accent,
    required this.edge,
    required this.tilt,
    required this.imageTilt,
    required this.icon,
  });

  /// Number and star.
  final Color accent;

  /// Pastel perforated edge.
  final Color edge;

  /// Slight rotation of the whole stamp, and extra rotation of the picture
  /// on it, in radians.
  final double tilt;
  final double imageTilt;

  /// Placeholder icon until the artwork is added.
  final IconData icon;
}

/// Liya, the Kids guide: her face in a circle and a speech bubble with
/// her words in the hand-lettered bubble font. Tap the bubble to hear
/// her again.
class _LiyaGuide extends StatelessWidget {
  const _LiyaGuide({
    required this.text,
    required this.speaking,
    required this.onTap,
  });

  final String text;
  final bool speaking;

  /// Null when there is no recording in this language.
  final VoidCallback? onTap;

  static const face = 'assets/images/liya_face.jpg';

  @override
  Widget build(BuildContext context) {
    const bubbleShape = BorderRadius.only(
      topLeft: Radius.circular(26),
      topRight: Radius.circular(26),
      bottomRight: Radius.circular(26),
      bottomLeft: Radius.circular(6),
    );
    return Semantics(
      header: true,
      label: text,
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: EchoColors.brand.withValues(alpha: 0.18),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                face,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: EchoColors.tint,
                  child: Icon(Icons.face_rounded, color: EchoColors.brand),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Material(
              color: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: bubbleShape,
                side: BorderSide(color: EchoColors.line, width: 1.5),
              ),
              child: InkWell(
                customBorder: const RoundedRectangleBorder(
                  borderRadius: bubbleShape,
                ),
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
                  child: Row(
                    children: [
                      Expanded(child: Text(text, style: bubbleTextStyle(23))),
                      if (onTap != null) ...[
                        const SizedBox(width: 8),
                        Icon(
                          speaking
                              ? Icons.graphic_eq_rounded
                              : Icons.volume_up_rounded,
                          size: 24,
                          color: EchoColors.brand,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A story as a postage stamp: perforated edge, picture with a number tab,
/// title, and the safety star in the corner.
class _StampCard extends StatelessWidget {
  const _StampCard({
    required this.number,
    required this.title,
    required this.image,
    required this.look,
    required this.stars,
    required this.done,
    required this.saying,
    required this.onHear,
    required this.onTap,
  });

  final int number;
  final String title;
  final String? image;
  final _StampLook look;

  /// Brave stars earned in this story (0 to 3), and whether it's finished.
  final int stars;
  final bool done;

  /// The story's name is being read.
  final bool saying;

  /// Says the story's name (null without a recording in this language).
  final VoidCallback? onHear;
  final VoidCallback onTap;

  static const _paper = Color(0xFFFFFDF8);

  @override
  Widget build(BuildContext context) {
    final placeholder = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [look.edge, _paper],
        ),
      ),
      child: Center(
        child: Icon(
          look.icon,
          size: 52,
          color: look.accent.withValues(alpha: 0.35),
        ),
      ),
    );

    final card = CustomPaint(
      painter: _StampPainter(paper: _paper, edge: look.edge),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Transform.rotate(
                  angle: look.imageTilt,
                  child: Stack(
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.10),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: AspectRatio(
                            aspectRatio: 0.72,
                            child: image == null
                                ? placeholder
                                : Image.asset(
                                    image!,
                                    fit: BoxFit.cover,
                                    excludeFromSemantics: true,
                                    errorBuilder: (_, _, _) => placeholder,
                                  ),
                          ),
                        ),
                      ),
                      // Sized relative to the picture, so on any screen it
                      // fully covers the corner of the artwork (the
                      // current stand-in art has a tab drawn in there).
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: FractionallySizedBox(
                            widthFactor: 0.28,
                            child: AspectRatio(
                              aspectRatio: 36 / 38,
                              child: _NumberTab(number, color: look.accent),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: EchoFonts.display,
                          fontFamilyFallback: EchoFonts.fallback,
                          fontSize: 18,
                          height: 1.15,
                          fontWeight: FontWeight.w600,
                          color: EchoColors.ink,
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    if (onHear != null)
                      IconButton(
                        onPressed: onHear,
                        tooltip: context.s[K.listen],
                        icon: Icon(
                          saying
                              ? Icons.graphic_eq_rounded
                              : Icons.volume_up_rounded,
                          size: 20,
                        ),
                        style: IconButton.styleFrom(
                          foregroundColor: saying ? Colors.white : look.accent,
                          backgroundColor: saying
                              ? look.accent
                              : EchoColors.tint,
                          fixedSize: const Size.square(38),
                          minimumSize: const Size.square(38),
                        ),
                      ),
                    const Spacer(),
                    _BraveStarRow(stars: stars, done: done),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Transform.rotate(angle: look.tilt, child: card);
  }
}

/// Three small stars: the brave stars earned in a story (filled orange),
/// the rest soft outlines, so the goal is clear before it's played.
class _BraveStarRow extends StatelessWidget {
  const _BraveStarRow({required this.stars, required this.done});

  final int stars;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Semantics(
      label: done ? '${s[K.starEarned]}: $stars / 3' : s[K.starNotYet],
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Icon(
              i < stars ? Icons.star_rounded : Icons.star_border_rounded,
              size: 21,
              color: i < stars
                  ? EchoColors.orange
                  : EchoColors.brand.withValues(alpha: 0.28),
            ),
        ],
      ),
    );
  }
}

/// White square tab with the story number in the brand colour, on the
/// picture's corner.
class _NumberTab extends StatelessWidget {
  const _NumberTab(this.number, {required this.color});

  final int number;

  /// Colour of the number.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(4),
            bottomRight: Radius.circular(12),
          ),
          // Lifts the white tab off pale corners of the picture.
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: 4,
              offset: const Offset(1, 1),
            ),
          ],
        ),
        // The number scales with the tab.
        child: FractionallySizedBox(
          widthFactor: 0.55,
          heightFactor: 0.55,
          child: FittedBox(
            child: Text(
              '$number',
              style: TextStyle(
                fontFamily: EchoFonts.display,
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stamp paper with a wavy, dashed "perforated" edge.
class _StampPainter extends CustomPainter {
  const _StampPainter({required this.paper, required this.edge});

  final Color paper;
  final Color edge;

  static const _amplitude = 2.2;
  static const _wavelength = 11.0;
  static const _dash = 8.0;
  static const _gap = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = _wavyRect((Offset.zero & size).deflate(4));
    canvas.drawPath(outline, Paint()..color = paper);

    final stroke = Paint()
      ..color = edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    for (final metric in outline.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += _dash + _gap) {
        canvas.drawPath(
          metric.extractPath(d, math.min(d + _dash, metric.length)),
          stroke,
        );
      }
    }
  }

  /// Rectangle whose edges ripple outwards and inwards like perforations.
  Path _wavyRect(Rect r) {
    final path = Path();
    void edgeTo(Offset from, Offset to, Offset outward, {bool start = false}) {
      final length = (to - from).distance;
      final dir = (to - from) / length;
      final steps = (length / 2).ceil();
      for (var i = 0; i <= steps; i++) {
        final s = length * i / steps;
        final p =
            from +
            dir * s +
            outward * (_amplitude * math.sin(2 * math.pi * s / _wavelength));
        if (start && i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
    }

    edgeTo(r.topLeft, r.topRight, const Offset(0, -1), start: true);
    edgeTo(r.topRight, r.bottomRight, const Offset(1, 0));
    edgeTo(r.bottomRight, r.bottomLeft, const Offset(0, 1));
    edgeTo(r.bottomLeft, r.topLeft, const Offset(-1, 0));
    return path..close();
  }

  @override
  bool shouldRepaint(_StampPainter old) =>
      old.paper != paper || old.edge != edge;
}
