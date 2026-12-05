import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../state/session.dart';
import '../../state/session_scope.dart';
import '../story/comic_panel.dart';
import '../theme.dart';
import '../widgets/language_switcher.dart';
import 'adult_shelf_screen.dart';
import 'adult_pin_screen.dart';
import 'kids_shelf_screen.dart';

/// MVP 1: "Choose a Mode" Kids or Adult, asked every time the app
/// opens. The language switch (MVP 4) sits in the header.
class ModePickerScreen extends StatelessWidget {
  const ModePickerScreen({super.key});

  /// Card illustrations. If a file is missing, a soft placeholder is shown.
  static const kidsImage = 'assets/images/mode_kids.jpg';
  static const adultImage = 'assets/images/mode_adult.jpg';

  /// Both pictures are square (1200 × 1200), like the cards: an empty
  /// speech bubble across the top right, her face in the middle, and only
  /// her shirt in the bottom quarter (under the caption).
  static const imageSize = Size(1200, 1200);

  /// The inside of each bubble (fractions of the picture), where the app
  /// writes the words in the reader's language.
  static const kidsBubble = Rect.fromLTRB(0.424, 0.058, 0.946, 0.243);
  static const adultBubble = Rect.fromLTRB(0.441, 0.053, 0.948, 0.228);

  Future<void> _choose(BuildContext context, AppMode mode) async {
    final session = SessionScope.read(context);
    session.setMode(mode);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => mode == AppMode.kids
            ? const KidsShelfScreen()
            // Adult opens behind a PIN (a demo PIN for the pitch).
            : const AdultPinGate(child: AdultShelfScreen()),
      ),
    );
    // Coming back here means choosing again: nothing is remembered.
    session.setMode(null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EchoColors.background,
      body: SafeArea(
        // Fits the viewport: the two cards share the height left over after
        // the header and heading. Each card needs enough height to show its
        // speech bubble and face above the caption; if the screen is too
        // short for that (small phone, very large text), it scrolls instead.
        // The pictures are square like the cards, so they fill the card
        // with almost nothing cut.
        child: LayoutBuilder(
          builder: (context, viewport) {
            const sidePadding = 20.0;
            final cardWidth = viewport.maxWidth - 2 * sidePadding;
            final cardMinHeight = _ModeCard.minHeightFor(
              cardWidth: cardWidth,
              textScale: MediaQuery.textScalerOf(context).scale(1),
            );
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: viewport.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      sidePadding,
                      18,
                      sidePadding,
                      12,
                    ),
                    child: _content(context, cardMinHeight),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _content(BuildContext context, double cardMinHeight) {
    final s = context.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header: the ECHO logo and name on the left, the language on the
        // right.
        const Row(children: [_BrandMark(), Spacer(), LanguagePill()]),
        // Room between the brand row and the question.
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Text(
            s[K.modeQuestion],
            style: const TextStyle(
              fontFamily: EchoFonts.display,
              fontFamilyFallback: EchoFonts.fallback,
              fontSize: 27,
              height: 1.12,
              fontWeight: FontWeight.w600,
              color: EchoColors.ink,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: _ModeCard(
            image: kidsImage,
            bubble: s[K.modeKidsBubble],
            bubbleArea: kidsBubble,
            minHeight: cardMinHeight,
            placeholderColors: const [Color(0xFFFFE9C7), Color(0xFFDDEFD9)],
            placeholderIcon: Icons.child_care_rounded,
            title: s[K.modeKids],
            subtitle: s[K.modeKidsSub],
            accent: EchoColors.brand,
            onTap: () => _choose(context, AppMode.kids),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: _ModeCard(
            image: adultImage,
            bubble: s[K.modeAdultBubble],
            bubbleArea: adultBubble,
            minHeight: cardMinHeight,
            placeholderColors: const [Color(0xFFF1E4DA), Color(0xFFE2CCD3)],
            placeholderIcon: Icons.face_3_rounded,
            title: s[K.modeAdult],
            subtitle: s[K.modeAdultSub],
            accent: EchoColors.brand,
            onTap: () => _choose(context, AppMode.adult),
          ),
        ),
      ],
    );
  }
}

/// The ECHO logo (a woman behind her netela) and the name, in the logo's
/// plum.
class _BrandMark extends StatelessWidget {
  const _BrandMark();

  static const logo = 'assets/images/echo_logo.png';

  /// The app's name, hand-lettered in Ethiopic (the team's wordmark).
  static const wordmark = 'assets/images/app_wordmark.png';

  @override
  Widget build(BuildContext context) {
    final name = context.s[K.appName];
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            logo,
            height: 44,
            width: 44,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => const SizedBox(width: 44, height: 44),
          ),
          const SizedBox(width: 10),
          Image.asset(
            wordmark,
            height: 44,
            filterQuality: FilterQuality.medium,
            // Without the picture, the name in letters.
            errorBuilder: (_, _, _) => Text(
              name,
              style: const TextStyle(
                fontFamily: EchoFonts.display,
                fontSize: 24,
                height: 1,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w700,
                color: EchoColors.logo,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Big illustrated card with a white caption bar and a round arrow button.
class _ModeCard extends StatefulWidget {
  const _ModeCard({
    required this.image,
    required this.bubble,
    required this.bubbleArea,
    required this.minHeight,
    required this.placeholderColors,
    required this.placeholderIcon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  /// Square artwork: an empty speech bubble top right, the face below it.
  /// Pinned to the top, so the bubble is never cut.
  final String image;

  /// Words for the bubble, and where its inside is in the picture.
  final String bubble;
  final Rect bubbleArea;

  /// From [minHeightFor]: tall enough to show the bubble and the face.
  final double minHeight;

  final List<Color> placeholderColors;
  final IconData placeholderIcon;
  final String title;
  final String subtitle;

  /// Title and arrow colour.
  final Color accent;
  final VoidCallback onTap;

  /// How far down the artwork must always stay clear of the caption, as a
  /// fraction of the card's width (the square picture is that tall): the
  /// whole bubble and the face down to her smile.
  static const clearLine = 0.62;

  /// Caption inset from the card edges.
  static const captionInset = 12.0;

  /// Approximate caption height at normal text size.
  static const captionHeight = 68.0;

  /// Smallest height that keeps [clearLine] above the caption, for a card
  /// [cardWidth] wide.
  static double minHeightFor({
    required double cardWidth,
    required double textScale,
  }) {
    final caption = captionHeight * textScale + captionInset;
    return cardWidth * clearLine + caption;
  }

  @override
  State<_ModeCard> createState() => _ModeCardState();
}

class _ModeCardState extends State<_ModeCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final placeholder = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: widget.placeholderColors,
        ),
      ),
      child: Align(
        alignment: const Alignment(0, -0.35),
        child: Icon(
          widget.placeholderIcon,
          size: 80,
          color: widget.accent.withValues(alpha: 0.28),
        ),
      ),
    );

    // Height comes from the parent (cards share the screen). Every child is
    // positioned, so the picture never pushes the card taller; minHeight
    // keeps bubble and face visible when the screen has to scroll instead.
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: widget.minHeight),
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1,
        duration: const Duration(milliseconds: 120),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: MergeSemantics(
            child: Stack(
              children: [
                Positioned.fill(
                  child: _BubblePicture(
                    image: widget.image,
                    bubble: widget.bubble,
                    area: widget.bubbleArea,
                    placeholder: placeholder,
                  ),
                ),
                Positioned(
                  left: _ModeCard.captionInset,
                  right: _ModeCard.captionInset,
                  bottom: _ModeCard.captionInset,
                  child: _Caption(
                    title: widget.title,
                    subtitle: widget.subtitle,
                    accent: widget.accent,
                  ),
                ),
                Positioned.fill(
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: widget.onTap,
                      onHighlightChanged: (v) => setState(() => _pressed = v),
                    ),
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

/// The picture filling the card from the top, with the bubble's words
/// written into its bubble in the reader's language.
class _BubblePicture extends StatefulWidget {
  const _BubblePicture({
    required this.image,
    required this.bubble,
    required this.area,
    required this.placeholder,
  });

  final String image;
  final String bubble;
  final Rect area;
  final Widget placeholder;

  static const alignment = Alignment.topCenter;

  @override
  State<_BubblePicture> createState() => _BubblePictureState();
}

class _BubblePictureState extends State<_BubblePicture> {
  /// The picture failed to load: show the placeholder, without words.
  bool _missing = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        // Where the picture lands once cropped to cover the card (as
        // BoxFit.cover with [alignment] does), so the words follow it.
        const pic = ModePickerScreen.imageSize;
        final scale = math.max(
          box.maxWidth / pic.width,
          box.maxHeight / pic.height,
        );
        final w = pic.width * scale;
        final h = pic.height * scale;
        const a = _BubblePicture.alignment;
        final left = (box.maxWidth - w) * (a.x + 1) / 2;
        final top = (box.maxHeight - h) * (a.y + 1) / 2;
        final area = widget.area;
        final bubbleHeight = area.height * h;
        return Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                widget.image,
                fit: BoxFit.cover,
                alignment: _BubblePicture.alignment,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) {
                  if (!_missing) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) setState(() => _missing = true);
                    });
                  }
                  return widget.placeholder;
                },
              ),
            ),
            if (!_missing)
              Positioned(
                left: left + area.left * w,
                top: top + area.top * h,
                width: area.width * w,
                height: bubbleHeight,
                child: ExcludeSemantics(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: area.width * w,
                        child: Text(
                          widget.bubble,
                          textAlign: TextAlign.center,
                          style: bubbleTextStyle(
                            (bubbleHeight * 0.34).clamp(13.0, 30.0),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({
    required this.title,
    required this.subtitle,
    required this.accent,
  });

  final String title;
  final String subtitle;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: EchoFonts.display,
                    fontFamilyFallback: EchoFonts.fallback,
                    fontSize: 24,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: EchoColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            child: const Icon(
              Icons.arrow_forward_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}
