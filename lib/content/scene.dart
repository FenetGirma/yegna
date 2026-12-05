import 'dart:ui' show Color, Offset;

/// Scene descriptions for the illustrated story.
///
/// Scenes are drawn in code (see ui/art/scene_painter.dart) instead of
/// shipped as images: this keeps the download tiny and lets a character's
/// expression change live when they react to your reply.

enum Place { cafe, home, street, park, school, yard, night }

enum Mood { happy, neutral, worried, sad, angry, scared, relieved, confused }

enum Hair { braids, short, scarf, puffs, bun }

enum Prop { phone, phoneAlert, money, candy, gift, ball, jebena, book }

/// Skin tones used across the cast.
abstract final class Skin {
  static const deep = Color(0xFF6B4226);
  static const brown = Color(0xFF8D5524);
  static const warm = Color(0xFFA0673C);
  static const light = Color(0xFFC68642);
}

class Figure {
  const Figure({
    required this.id,
    required this.x,
    this.child = false,
    this.skin = Skin.brown,
    this.outfit = const Color(0xFF7E57C2),
    this.hair = Hair.short,
    this.mood = Mood.neutral,
    this.holding,
    this.dress = false,
  });

  /// Stable id used by lines (speaker) and reactions (mood change).
  final String id;

  /// Horizontal centre, 0 (left) to 1 (right).
  final double x;
  final bool child;
  final Color skin;
  final Color outfit;
  final Hair hair;
  final Mood mood;
  final Prop? holding;
  final bool dress;

  Figure withMood(Mood m) => Figure(
    id: id,
    x: x,
    child: child,
    skin: skin,
    outfit: outfit,
    hair: hair,
    mood: m,
    holding: holding,
    dress: dress,
  );
}

/// A prop placed freely in the scene (not held by a figure).
class PlacedProp {
  const PlacedProp(this.prop, this.at, {this.size = 0.12, this.badge});

  final Prop prop;

  /// Centre in normalised scene coordinates.
  final Offset at;

  /// Width as a fraction of scene width.
  final double size;

  /// Optional badge text, e.g. a missed-call count.
  final String? badge;
}

class Scene {
  const Scene(this.place, {this.figures = const [], this.props = const []});

  final Place place;
  final List<Figure> figures;
  final List<PlacedProp> props;

  Scene withMoods(Map<String, Mood> moods) => Scene(
    place,
    figures: [
      for (final f in figures)
        moods.containsKey(f.id) ? f.withMood(moods[f.id]!) : f,
    ],
    props: props,
  );
}
