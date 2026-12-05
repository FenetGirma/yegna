import 'package:flutter/material.dart';

import '../../content/models.dart';
import '../../l10n/strings.dart';
import '../theme.dart';

/// Serif display style used for story titles and card headings.
TextStyle storySerif(double size, {Color color = EchoColors.ink}) => TextStyle(
  fontFamily: EchoFonts.display,
  fontFamilyFallback: EchoFonts.fallback,
  fontSize: size,
  height: 1.18,
  fontWeight: FontWeight.w600,
  color: color,
);

/// The name of a story place, e.g. "At home".
K placeKey(Place place) => switch (place) {
  Place.cafe => K.placeCafe,
  Place.home => K.placeHome,
  Place.street => K.placeStreet,
  Place.park => K.placePark,
  Place.school => K.placeSchool,
  Place.yard => K.placeYard,
  Place.night => K.placeNight,
};

/// Shared colours for the story steps.
abstract final class StoryColors {
  /// Warning sign / "feels off" (warm orange family).
  static const warnFill = Color(0xFFFFF3E8);
  static const warnBorder = Color(0xFFF5C9A3);
  static const warnText = Color(0xFF9A4B12);

  /// Healthy version / "this one's okay" (green family).
  static const careFill = Color(0xFFEAF6EF);
  static const careBorder = Color(0xFFAFDBC2);
  static const careText = Color(0xFF1F6B47);

  /// Character speech in reactions.
  static const speechFill = Color(0xFFFAF3F6);
}

/// The white card under the illustration that holds each step's content.
class StoryCard extends StatelessWidget {
  const StoryCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: EchoColors.line, width: 1.5),
      ),
      child: child,
    );
  }
}

/// Small spaced-out label above a heading, e.g. "NOTICE".
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color = EchoColors.orange});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.4,
        color: color,
      ),
    );
  }
}

/// Coloured name tag for whoever is speaking.
class SpeakerTag extends StatelessWidget {
  const SpeakerTag({super.key, required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 3, 10, 3),
      decoration: ShapeDecoration(
        color: color.withValues(alpha: 0.12),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            name,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color.lerp(color, Colors.black, 0.35),
            ),
          ),
        ],
      ),
    );
  }
}

/// One-line status with an icon, e.g. "You noticed it."
class StatusLine extends StatelessWidget {
  const StatusLine({
    super.key,
    required this.text,
    required this.icon,
    required this.color,
  });

  final String text;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
