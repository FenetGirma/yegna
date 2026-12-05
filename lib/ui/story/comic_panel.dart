import 'package:flutter/material.dart';

import '../theme.dart';
import 'story_parts.dart';

/// Adult story picture, drawn like a comic panel: a dark ink frame with a
/// hard offset shadow, and an optional yellow caption tag in the top-left
/// corner (e.g. "SHE'S LEAVING EARLY"). The story start screen
/// also puts the story title in a white box, bottom left.

class ComicPanel extends StatelessWidget {
  const ComicPanel({
    super.key,
    this.image,
    this.caption,
    this.title,
    this.label,
    this.icon = Icons.image_rounded,
    this.aspectRatio = 1,
    this.imageAlignment = Alignment.topCenter,
    this.placeholderLabel,
    this.art,
    this.bubbleText,
    this.bubbleArea,
    this.bubbleThoughtToward,
  });

  /// Text under the placeholder icon, e.g. "Illustration: At the café".
  final String? placeholderLabel;

  /// Drawn content (e.g. a phone chat for a text message), shown over the
  /// picture, dimmed, or on stripes when there is no picture.
  final Widget? art;

  /// Words written into a bubble drawn in the picture (the inside of the
  /// bubble is [bubbleArea], as fractions of the picture).
  final String? bubbleText;
  final Rect? bubbleArea;

  /// Set when the picture has no bubble: the app draws a thought bubble
  /// whose circles trail toward this point (fractions of the picture).
  final Offset? bubbleThoughtToward;

  final String? image;
  final String? caption;

  /// Large serif title in a white box, bottom left (story start screen).
  final String? title;

  /// Screen-reader description of the picture.
  final String? label;

  /// Shown on the placeholder when there is no picture yet.
  final IconData icon;
  final double aspectRatio;

  /// Which part of the picture shows when the frame crops it (the top,
  /// unless a page frames it elsewhere, e.g. on a face).
  final Alignment imageAlignment;

  static const ink = Color(0xFF2B2533);
  static const tagYellow = Color(0xFFF2C14E);

  @override
  Widget build(BuildContext context) {
    final placeholder = CustomPaint(
      painter: const _Stripes(),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 40, color: _stripeInk),
              if (placeholderLabel != null) ...[
                const SizedBox(height: 8),
                Text(
                  placeholderLabel!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _stripeInk,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return Semantics(
      image: true,
      label: [?caption, ?label].join('. '),
      excludeSemantics: true,
      child: _frame(
        AspectRatio(
          aspectRatio: aspectRatio,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (art != null && image != null)
                // Drawn art over the scene's picture, dimmed (as behind a
                // pop-up) so the art stands out and the mood stays.
                Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      image!,
                      fit: BoxFit.cover,
                      alignment: imageAlignment,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) =>
                          const CustomPaint(painter: _Stripes()),
                    ),
                    ColoredBox(color: Colors.black.withValues(alpha: 0.32)),
                    art!,
                  ],
                )
              else if (art != null)
                CustomPaint(painter: const _Stripes(), child: art)
              else if (image == null)
                placeholder
              else
                Image.asset(
                  image!,
                  fit: BoxFit.cover,
                  alignment: imageAlignment,
                  errorBuilder: (_, _, _) => placeholder,
                ),
              if (bubbleText != null && bubbleArea != null && image != null)
                Positioned.fill(
                  child: _BubbleWords(
                    text: bubbleText!,
                    area: bubbleArea!,
                    thoughtToward: bubbleThoughtToward,
                  ),
                ),
              if (caption != null)
                // On a narrow picture a long tag shrinks to fit rather than
                // being cut off at the edge.
                Positioned(
                  left: 0,
                  top: 0,
                  right: 24,
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.topStart,
                      child: _CaptionTag(caption!),
                    ),
                  ),
                ),
              if (title != null)
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 14,
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: _TitleBox(title!),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The comic ink frame with its hard offset shadow.
  Widget _frame(Widget picture) {
    return Container(
      margin: const EdgeInsets.only(right: 5, bottom: 5),
      decoration: BoxDecoration(
        border: Border.all(color: ink, width: 2.5),
        boxShadow: const [BoxShadow(color: ink, offset: Offset(5, 5))],
      ),
      child: picture,
    );
  }
}

class _CaptionTag extends StatelessWidget {
  const _CaptionTag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 6, 12, 6),
      decoration: const BoxDecoration(
        color: ComicPanel.tagYellow,
        border: Border(
          right: BorderSide(color: ComicPanel.ink, width: 2),
          bottom: BorderSide(color: ComicPanel.ink, width: 2),
        ),
      ),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 12.5,
          height: 1.2,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.9,
          color: ComicPanel.ink,
        ),
      ),
    );
  }
}

class _TitleBox extends StatelessWidget {
  const _TitleBox(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 7, 14, 9),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: ComicPanel.ink, width: 2),
      ),
      child: Text(text, style: storySerif(25, color: ComicPanel.ink)),
    );
  }
}

const _stripeInk = Color(0xFFB9A49B);

/// Soft diagonal stripes behind a placeholder or drawn art.
class _Stripes extends CustomPainter {
  const _Stripes();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFF6EAE5),
    );
    final stripe = Paint()
      ..color = const Color(0xFFEEDCD5)
      ..strokeWidth = 14;
    for (var x = -size.height; x < size.width; x += 34) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        stripe,
      );
    }
  }

  @override
  bool shouldRepaint(_Stripes old) => false;
}

/// Writes words into a bubble that is part of the picture, centred in its
/// inside and shrunk to fit. With [thoughtToward] (the picture has no
/// bubble of its own), it first draws a thought bubble there: a soft cloud
/// with an ink outline and small circles trailing toward the thinker.
/// Hand-lettered words for a speech or thought bubble in a picture
/// (Shantell Sans; Amharic and Tigrinya fall back to Noto Sans Ethiopic).
TextStyle bubbleTextStyle(double size) => TextStyle(
  fontFamily: EchoFonts.bubble,
  fontFamilyFallback: EchoFonts.fallback,
  fontSize: size,
  height: 1.2,
  fontWeight: FontWeight.w600,
  color: ComicPanel.ink,
);

class _BubbleWords extends StatelessWidget {
  const _BubbleWords({
    required this.text,
    required this.area,
    this.thoughtToward,
  });

  final String text;
  final Rect area;
  final Offset? thoughtToward;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final size = Size(box.maxWidth, box.maxHeight);
        final w = area.width * size.width;
        final h = area.height * size.height;
        // Inside a drawn cloud, keep the words clear of its curved edge.
        final inset = thoughtToward == null ? 0.0 : w * 0.1;
        return Stack(
          children: [
            if (thoughtToward != null)
              Positioned.fill(
                child: CustomPaint(
                  painter: _ThoughtPainter(area, thoughtToward!),
                ),
              ),
            Positioned(
              left: area.left * size.width + inset,
              top: area.top * size.height,
              width: w - inset * 2,
              height: h,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: w - inset * 2,
                    child: Text(
                      text,
                      textAlign: TextAlign.center,
                      style: bubbleTextStyle(22),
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

/// A thought bubble in the comic's style: paper-coloured oval, ink
/// outline, and two small circles leading toward [toward].
class _ThoughtPainter extends CustomPainter {
  const _ThoughtPainter(this.area, this.toward);

  final Rect area;
  final Offset toward;

  @override
  void paint(Canvas canvas, Size size) {
    final oval = Rect.fromLTRB(
      area.left * size.width,
      area.top * size.height,
      area.right * size.width,
      area.bottom * size.height,
    );
    final fill = Paint()..color = const Color(0xFFF4EFE6);
    final ink = Paint()
      ..color = ComicPanel.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    // Trail: from the oval's lower edge toward the thinker.
    final target = Offset(toward.dx * size.width, toward.dy * size.height);
    final start = Offset(
      oval.center.dx + (target.dx - oval.center.dx) * 0.55,
      oval.bottom - oval.height * 0.08,
    );
    final r = oval.shortestSide;
    for (final (t, radius) in [(0.35, r * 0.075), (0.72, r * 0.045)]) {
      final c = Offset.lerp(start, target, t)!;
      canvas.drawCircle(c, radius, fill);
      canvas.drawCircle(c, radius, ink);
    }
    canvas.drawOval(oval, fill);
    canvas.drawOval(oval, ink);
  }

  @override
  bool shouldRepaint(_ThoughtPainter old) =>
      old.area != area || old.toward != toward;
}
