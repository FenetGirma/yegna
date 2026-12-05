import 'package:flutter/material.dart';

import '../../content/models.dart';
import '../../content/upcoming.dart';
import '../../content/selam.dart';
import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../flow.dart';
import '../story/story_parts.dart';
import '../theme.dart';
import '../widgets/adult_page_header.dart';
import '../widgets/help_sheet.dart';
import '../widgets/zoomed_image.dart';

/// MVP 2 (Adult): "Stories".
///
///   1. Featured: a cinematic card for each playable story. One story is a
///      single card; more become a swipeable row with dots.
///   2. Coming soon: the planned stories as a numbered list.
///   3. Help (MVP 19): a clearly tinted bar at the bottom.
///
/// "✕ Quick exit" (MVP 17) is always one tap away in the header.
class AdultShelfScreen extends StatelessWidget {
  const AdultShelfScreen({super.key});

  /// Stories that can be played now.
  static final liveStories = [selamStory];

  /// Soft tile and numeral colours for the upcoming stories, in order.
  static const _tiles = [
    (Color(0xFFEFE7F2), Color(0xFFB9A3C8)),
    (Color(0xFFF6EAE5), Color(0xFFD2A797)),
    (Color(0xFFEAEFE7), Color(0xFFA6BD9F)),
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final live = liveStories;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            AdultPageHeader(
              title: s[K.storiesTitle],
              subtitle: s[K.storiesSubtitle],
            ),
            const SizedBox(height: 22),
            FeaturedStories(stories: live),
            const SizedBox(height: 32),
            Semantics(
              header: true,
              child: Text(s[K.comingSoonShort], style: storySerif(22)),
            ),
            const SizedBox(height: 4),
            for (final (i, upcoming) in upcomingAdultStories.indexed) ...[
              if (i > 0) const Divider(height: 1, thickness: 1),
              _ShelfRow(
                info: upcoming,
                picture: _NumberTile(
                  number: live.length + i + 1,
                  fill: _tiles[i % _tiles.length].$1,
                  ink: _tiles[i % _tiles.length].$2,
                ),
              ),
            ],
            const SizedBox(height: 18),
            const _NeedToTalkBar(),
          ],
        ),
      ),
    );
  }
}

/// The playable stories as cinematic cards.
///
/// One story is a single card. Two or more become a swipeable row: the
/// next card peeks in, cards away from the centre shrink a little, each
/// picture drifts slightly as you swipe (parallax), and dots show where you
/// are. All cards share the height of the tallest one.
class FeaturedStories extends StatefulWidget {
  const FeaturedStories({super.key, required this.stories});

  final List<Story> stories;

  @override
  State<FeaturedStories> createState() => _FeaturedStoriesState();
}

class _FeaturedStoriesState extends State<FeaturedStories> {
  /// Share of the width each card takes, leaving a peek of the next one.
  static const _cardFraction = 0.88;

  final _pages = PageController(viewportFraction: _cardFraction);
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stories = widget.stories;
    if (stories.isEmpty) return const SizedBox.shrink();
    return _EnterOnce(
      child: stories.length == 1
          ? _FeaturedCard(story: stories.single)
          : _carousel(stories),
    );
  }

  Widget _carousel(List<Story> stories) {
    final count = stories.length;
    return Column(
      // Full width, so the page view's card fraction is of the whole row.
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The invisible copies size the row to the tallest card; the page
        // view then fills exactly that height.
        Stack(
          children: [
            for (final story in stories)
              ExcludeSemantics(
                child: Visibility(
                  visible: false,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: FractionallySizedBox(
                    widthFactor: _cardFraction,
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 12),
                      child: _FeaturedCard(story: story),
                    ),
                  ),
                ),
              ),
            Positioned.fill(
              child: PageView.builder(
                controller: _pages,
                padEnds: false,
                itemCount: count,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => AnimatedBuilder(
                  animation: _pages,
                  builder: (context, _) {
                    final page =
                        _pages.hasClients && _pages.position.haveDimensions
                        ? (_pages.page ?? _page.toDouble())
                        : _page.toDouble();
                    // -1 … 1: how far this card is from the active spot.
                    final offset = (i - page).clamp(-1.0, 1.0);
                    return Semantics(
                      label: '${i + 1} / $count',
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 12),
                        child: Transform.scale(
                          scale: 1 - 0.05 * offset.abs(),
                          child: _FeaturedCard(
                            story: stories[i],
                            fill: true,
                            parallax: offset,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < count; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _page ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _page ? EchoColors.brand : EchoColors.line,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Fades and slides its child up into place once, when it first appears.
class _EnterOnce extends StatelessWidget {
  const _EnterOnce({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, (1 - v) * 20),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Cinematic story card: the portrait fills the top and melts into a deep
/// plum card, with white serif text and a bright white play button.
///
/// The face area is kept to about a quarter of a phone screen, so a big,
/// emotional face isn't what a passer-by sees first.
class _FeaturedCard extends StatefulWidget {
  const _FeaturedCard({
    required this.story,
    this.fill = false,
    this.parallax = 0,
  });

  final Story story;

  /// Stretch to a given height (inside the swipeable row), keeping the
  /// text and button at the bottom.
  final bool fill;

  /// -1 … 1: distance from the active spot in the row; pans the picture.
  final double parallax;

  /// Height of the picture, and how much of it shows above the text.
  static const imageHeight = 300.0;
  static const faceSpace = 184.0;

  @override
  State<_FeaturedCard> createState() => _FeaturedCardState();
}

class _FeaturedCardState extends State<_FeaturedCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final session = context.session;
    final lang = session.lang;
    final story = widget.story;
    final info = story.shelf!;
    final total = story.chapters.length;
    final started = session.doneCount(story.id) > 0;
    final next =
        [
          for (var i = 0; i < total; i++)
            if (!session.isDone(story.id, i)) i,
        ].firstOrNull ??
        0;
    void play() => StoryFlow.open(context, story, chapter: next);

    const radius = BorderRadius.all(Radius.circular(32));
    const imageHeight = _FeaturedCard.imageHeight;

    final text = Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            info.eyebrow.of(lang).toUpperCase(),
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.3,
              color: Colors.white.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: 8),
          Text(info.title.of(lang), style: storySerif(30, color: Colors.white)),
          const SizedBox(height: 8),
          Text(
            info.blurb.of(lang),
            style: TextStyle(
              fontSize: 15.5,
              height: 1.4,
              color: Colors.white.withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(height: 20),
          _PlayPill(
            action: s[started ? K.continueLabel : K.start],
            onTap: play,
          ),
        ],
      ),
    );

    final card = Material(
      color: EchoColors.brand,
      // A faint light edge, drawn over the picture, for a crisp finish.
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: play,
        onHighlightChanged: (v) => setState(() => _pressed = v),
        splashColor: Colors.white.withValues(alpha: 0.08),
        highlightColor: Colors.transparent,
        child: Stack(
          children: [
            // The portrait, zoomed to her face as the story sets it.
            // Swiping pans it a little for depth.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: imageHeight,
              child: story.coverImage == null
                  ? const ColoredBox(color: EchoColors.brandDark)
                  : ZoomedImage(
                      asset: story.coverImage!,
                      zoom: info.coverZoom,
                      focus: Alignment(
                        (info.coverFocus.dx + 0.25 * widget.parallax.abs())
                            .clamp(-1.0, 1.0),
                        info.coverFocus.dy,
                      ),
                    ),
            ),
            // The picture melts into the plum card along an eased curve,
            // so there's no visible band where the fade starts or ends.
            Positioned(
              top: imageHeight * 0.25,
              left: 0,
              right: 0,
              height: imageHeight * 0.75 + 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      EchoColors.brand.withValues(alpha: 0),
                      EchoColors.brand.withValues(alpha: 0.35),
                      EchoColors.brand.withValues(alpha: 0.78),
                      EchoColors.brand.withValues(alpha: 0.95),
                      EchoColors.brand,
                    ],
                    stops: const [0, 0.25, 0.5, 0.75, 1],
                  ),
                ),
              ),
            ),
            Column(
              mainAxisSize: widget.fill ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: _FeaturedCard.faceSpace),
                if (widget.fill) const Spacer(),
                text,
              ],
            ),
          ],
        ),
      ),
    );

    return AnimatedScale(
      scale: _pressed ? 0.985 : 1,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: EchoColors.brand.withValues(alpha: 0.18),
              blurRadius: 40,
              spreadRadius: -14,
              offset: const Offset(0, 22),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: card,
      ),
    );
  }
}

/// Bright white button on the plum card: the action and a play circle.
class _PlayPill extends StatelessWidget {
  const _PlayPill({required this.action, required this.onTap});

  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: action,
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    action,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: EchoColors.brand,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: EchoColors.brand,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 26,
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

/// One planned story in the "Coming soon" list: number tile on the left,
/// then eyebrow, title and hook, greyed. Rows are separated by dividers.
class _ShelfRow extends StatelessWidget {
  const _ShelfRow({required this.picture, required this.info});

  final Widget picture;
  final ShelfInfo info;

  @override
  Widget build(BuildContext context) {
    final lang = context.session.lang;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(width: 76, height: 96, child: picture),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 2),
                Text(
                  info.eyebrow.of(lang).toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    color: Color(0xFFAC9EA6),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  info.title.of(lang),
                  style: storySerif(20, color: const Color(0xFF6E5E68)),
                ),
                const SizedBox(height: 4),
                Text(
                  info.blurb.of(lang),
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.4,
                    color: Color(0xFF9C8E96),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Soft tile with a big italic serif number, for stories without art yet.
class _NumberTile extends StatelessWidget {
  const _NumberTile({
    required this.number,
    required this.fill,
    required this.ink,
  });

  final int number;
  final Color fill;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ColoredBox(
        color: fill,
        child: Center(
          child: Text(
            '$number',
            style: TextStyle(
              fontFamily: EchoFonts.display,
              fontSize: 42,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// MVP 19: tinted bar at the bottom that opens the help sheet. Kept
/// visually strong on purpose: it is the most important way out.
class _NeedToTalkBar extends StatelessWidget {
  const _NeedToTalkBar();

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
    );
    return Material(
      color: EchoColors.tint,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: () => showHelpSheet(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: Row(
            children: [
              const Icon(
                Icons.chat_bubble_outline_rounded,
                color: EchoColors.brand,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.s[K.needToTalk],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: EchoColors.brand,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, color: EchoColors.brand),
            ],
          ),
        ),
      ),
    );
  }
}
