import 'dart:ui' show Color, Offset, Rect;

import '../l10n/lang.dart';
import 'scene.dart';

export '../l10n/lang.dart' show Tx, Lang;
export 'scene.dart';

enum StoryKind { youngWomen, littleOnes }

enum Feeling { worried, scared, confused, happy, safe, sad }

class CastMember {
  const CastMember(this.id, this.name, this.color, {this.tint});
  final String id;
  final Tx name;

  /// The character's colour (Adult: the letter on their avatar).
  final Color color;

  /// Adult: the soft background of their avatar, from the app palette.
  final Color? tint;
}

/// How a line is said (Kids: shown, and later recorded, to match).
enum LineStyle {
  plain,

  /// The character thinks it.
  thought,

  /// Said quietly, e.g. a secret.
  whisper,

  /// Words echoing in someone's head: drawn as fading whispers over the
  /// picture.
  echo,
}

/// One spoken or narrated line. [speaker] is a cast id; null = narrator.
class Line {
  const Line(
    this.text, {
    this.speaker,
    this.style = LineStyle.plain,
    this.message = false,
    this.time,
    this.image,
    this.bubble,
    this.audio,
  });
  final Tx text;
  final String? speaker;
  final LineStyle style;

  /// Adult: the clock time on a text message, e.g. "22:00".
  final String? time;

  /// Adult: this line's own picture (instead of its scene's).
  final String? image;

  /// Adult: words to write into a speech or thought bubble drawn in the
  /// picture, so they show in the reader's language.
  final PictureBubble? bubble;

  /// Adult: the name of this line's recording (see [Story.voice]).
  final String? audio;

  /// A text message (Adult: shown as a phone chat in the picture).
  final bool message;
}

/// A speech or thought bubble that is part of an illustration, left empty
/// by the artist. The app writes [text] inside it in the reader's language.
class PictureBubble {
  const PictureBubble(this.area, this.text, {this.thoughtToward});

  /// The inside of the bubble, as fractions of the picture (0 to 1).
  final Rect area;
  final Tx text;

  /// When the picture has no bubble of its own: the app draws a thought
  /// bubble in [area], with small circles trailing toward this point
  /// (the thinker's head, as fractions of the picture).
  final Offset? thoughtToward;
}

sealed class Beat {
  const Beat();

  /// Asset path of this step's illustration (null: placeholder). Steps
  /// without a picture, like care-vs-control, return null.
  String? get image => null;
}

/// Illustrated scene with narration and subtitles.
class NarrationBeat extends Beat {
  const NarrationBeat(this.scene, this.lines, {this.image, this.caption});
  final Scene scene;
  final List<Line> lines;
  @override
  final String? image;

  /// Adult: the tag on the picture (e.g. "Debre Birhan", "10 PM").
  /// Without one, the place is used ("At home").
  final Tx? caption;
}

/// "Tap what feels off, or pick a feeling."
class NoticeBeat extends Beat {
  const NoticeBeat({
    required this.scene,
    required this.items,
    required this.feelings,
    required this.feelingWhy,
    this.image,
    this.feeler,
    this.prompt,
    this.feelPrompt,
    this.praise = true,
    this.feelAudio,
    this.feelWhyAudio,
  });

  /// Kids: names of the recordings of the feelings question, and of
  /// [feelingWhy].
  final String? feelAudio;
  final String? feelWhyAudio;

  /// Kids: the story's own question for tapping the words (else "Which
  /// words felt wrong?").
  final Tx? prompt;

  /// Kids: the story's own feelings question (else "How did … feel?").
  final Tx? feelPrompt;

  /// Kids: start the feedback on a tapped item with the app's praise
  /// ("Yes! Those words felt wrong."). Off when each item's [NoticeItem.why]
  /// is the whole feedback.
  final bool praise;
  final Scene scene;
  @override
  final String? image;
  final List<NoticeItem> items;

  /// Kids: whose feelings "How did … feel?" asks about (a cast id).
  /// Defaults to the story's main character.
  final String? feeler;

  /// Feelings that fit the moment. Picking one counts as noticing.
  final Set<Feeling> feelings;
  final Tx feelingWhy;
}

class NoticeItem {
  const NoticeItem({
    required this.text,
    required this.isOff,
    required this.why,
    this.speaker,
    this.spotAt,
  });
  final Tx text;
  final String? speaker;
  final bool isOff;
  final Tx why;

  /// When set, a tappable hotspot is also drawn over the picture here.
  final Offset? spotAt;
}

/// Shows a warning sign next to its healthy version.
class CareControlBeat extends Beat {
  const CareControlBeat({required this.control, required this.care});
  final Tx control;
  final Tx care;
}

/// Pick a reply; the character reacts and trust changes.
class ChoiceBeat extends Beat {
  const ChoiceBeat({
    required this.scene,
    required this.prompt,
    required this.options,
    this.image,
    this.caption,
    this.promptAudio,
  });
  final Scene scene;
  final Tx prompt;

  /// Adult: the name of the question's recording.
  final String? promptAudio;
  final List<ReplyOption> options;
  @override
  final String? image;

  /// Adult: the tag on the picture's corner, e.g. "She's leaving early".
  final Tx? caption;
}

/// Kids: what a reply's picture shows (until its artwork exists).
enum ChoicePicture {
  wave,
  highFive,
  stayClose,
  hush,
  tell,
  sweets,
  together,
  unkind,
  leaveOut,
  include,
  watch,
  sayNo,
}

/// What a reply does. Sets the small icon on an Adult reply card.
enum ReplyApproach {
  confront,
  gentle,
  listen,
  support,
  letPass,
  normalise,
  callFamily,
  apologise,
  boundary,
}

class ReplyOption {
  const ReplyOption({
    required this.text,
    required this.trust,
    required this.reaction,
    this.moods = const {},
    this.image,
    this.label,
    this.approach,
    this.spoken = true,
    this.outcome = const [],
    this.result,
    this.audio,
    this.resultAudio,
    this.picture,
  });

  /// Kids: what the reply's picture shows, for a stand-in drawing until
  /// [image] exists.
  final ChoicePicture? picture;

  /// Adult: the name of the reply's recording, in the voice of the
  /// reader's character (it is shown as their sent message before the
  /// reaction).
  final String? audio;

  /// Adult: the name of [result]'s recording.
  final String? resultAudio;

  /// Adult: what happens next on this path, after [reaction] (one page
  /// per line).
  final List<Line> outcome;

  /// Adult: the outcome in one sentence, shown on its own card.
  final Tx? result;

  /// What you say, or (when not [spoken]) what you do.
  final Tx text;

  /// Adult: a short name for the reply, e.g. "Notice gently".
  final Tx? label;
  final ReplyApproach? approach;

  /// False when [text] describes an action rather than words said aloud;
  /// it is then shown without quote marks.
  final bool spoken;

  /// Optional small picture for the reply tile.
  final String? image;

  /// Change in trust (kind replies are positive). Positive also means a
  /// safe choice, which earns a safety star in Little Ones.
  final int trust;
  final Line reaction;
  final Map<String, Mood> moods;

  bool get isKind => trust > 0;
}

/// Adult: the closing lesson of a chapter: what happened, the warning signs,
/// and how to protect yourself.
class LessonBeat extends Beat {
  const LessonBeat({
    required this.title,
    required this.happened,
    required this.signs,
    required this.protect,
    this.audio = const [],
  });
  final Tx title;
  final Tx happened;

  /// Names of the lesson's recordings, played one after another.
  final List<String> audio;
  final List<Tx> signs;
  final List<Tx> protect;
}

/// Kids: a short "what we learn" page: a picture and a few sentences,
/// read aloud.
class LearnBeat extends Beat {
  const LearnBeat(
    this.text, {
    required this.scene,
    this.image,
    this.caption,
    this.audio,
  });
  final Tx text;

  /// The name of the page's recording.
  final String? audio;
  final Scene scene;
  @override
  final String? image;
  final Tx? caption;
}

/// Extra story that only opens when trust is high enough.
class UnlockBeat extends Beat {
  const UnlockBeat({
    required this.minTrust,
    required this.scene,
    required this.lines,
    this.image,
    this.caption,
  });
  final int minTrust;

  /// The tag on the picture (else the place).
  final Tx? caption;
  final Scene scene;
  final List<Line> lines;
  @override
  final String? image;
}

/// What earns a Kids brave star.
enum StarFor {
  /// Tapped an unkind or worrying word.
  spotted,

  /// The reply chosen last was a kind, safe one.
  kind,

  /// Said the practice sentence out loud.
  said,

  /// Reached the end of the story.
  finished,
}

/// A Kids brave star: what it says, and what earns it.
class BraveStar {
  const BraveStar(this.text, this.earnedBy);
  final Tx text;
  final StarFor earnedBy;
}

class Chapter {
  const Chapter({
    required this.title,
    required this.beats,
    this.image,
    this.contentNote,
    this.discussion = const [],
    this.translated = const {},
    this.practice,
    this.practicePrompt,
    this.braveTitle,
    this.braveStars,
    this.voiced,
    this.practiceAudio,
    this.starsAudio,
  });

  /// Languages this chapter is recorded in, when not the story's (e.g. one
  /// Kids story recorded in Amharic while the shelf is in English).
  final Set<Lang>? voiced;

  /// Kids: names of the recordings for the "say it out loud" page and the
  /// brave stars page.
  final String? practiceAudio;
  final String? starsAudio;

  /// Kids: the words before [practice] (else "Let's say it out loud!").
  final Tx? practicePrompt;

  /// Kids: the story's own brave stars, e.g. "Meron's brave stars" with
  /// a sentence for each (else the app's three: spotted the words, brave
  /// choice, said it out loud).
  final Tx? braveTitle;
  final List<BraveStar>? braveStars;
  final Tx title;
  final List<Beat> beats;

  /// Kids: a sentence to say out loud together near the end, e.g.
  /// "My body belongs to me."
  final Tx? practice;

  /// Asset path of the shelf card illustration. If the file is missing, a
  /// placeholder is shown.
  final String? image;

  /// Adult mode: shown before the chapter with Continue / Skip.
  final Tx? contentNote;

  /// Kids mode: questions for the grown-up to ask after the chapter.
  final List<Tx> discussion;

  /// Languages besides Amharic/English this chapter is fully translated to.
  final Set<Lang> translated;

  bool availableIn(Lang lang) =>
      lang == Lang.am || lang == Lang.en || translated.contains(lang);
}

class Story {
  const Story({
    required this.id,
    required this.kind,
    required this.cast,
    required this.chapters,
    required this.wordsToKeep,
    this.coverImage,
    this.shelf,
    this.protagonist,
    this.voiceFolder,
    this.voiced = const {},
  });

  /// Adult: where the story's recordings are, e.g. `assets/audio/selam`.
  /// Each language has its own folder inside (`am`, `en`), and the same
  /// file names.
  final String? voiceFolder;

  /// Languages the story is recorded in.
  final Set<Lang> voiced;

  /// The file of the recording named [clip] in [lang], or null when it
  /// isn't recorded in [lang] ([inLangs]: a chapter's own languages).
  String? voice(String? clip, Lang lang, {Set<Lang>? inLangs}) {
    final langs = inLangs ?? voiced;
    if (clip == null || voiceFolder == null || !langs.contains(lang)) {
      return null;
    }
    return '$voiceFolder/${lang.name}/$clip.mp3';
  }

  /// Adult: the cast id of the character the reader plays (their messages
  /// show as sent, on the right of a phone chat).
  final String? protagonist;
  final String id;
  final StoryKind kind;

  /// Asset path of the shelf cover illustration. Null shows a placeholder.
  final String? coverImage;

  /// How the story is presented on the Adult shelf.
  final ShelfInfo? shelf;
  final List<CastMember> cast;
  final List<Chapter> chapters;
  final List<Tx> wordsToKeep;

  CastMember? member(String? id) {
    if (id == null) return null;
    for (final c in cast) {
      if (c.id == id) return c;
    }
    return null;
  }
}

/// Text for a story card on the Adult shelf.
class ShelfInfo {
  const ShelfInfo({
    required this.eyebrow,
    required this.title,
    required this.blurb,
    this.minutes = 0,
    this.role,
    this.intro,
    this.note,
    this.startImage,
    this.coverZoom = 1.75,
    this.coverFocus = const Offset(-1, 0.25),
  });

  /// Shelf card: how far the cover picture is zoomed in, and which part
  /// of it fills the card (-1 to 1 across and down; 0, 0 is the middle).
  final double coverZoom;
  final Offset coverFocus;

  /// Story start screen: the big picture (falls back to the cover).
  final String? startImage;

  /// Story start screen: who you play, e.g. "You are Hiwot's best friend."
  final Tx? role;

  /// Story start screen: what happens and what you'll do.
  final Tx? intro;

  /// Story start screen: what the whole story covers, e.g. "This story is
  /// about control in a relationship…".
  final Tx? note;

  /// Setting and who you play, e.g. "Dating · Her friend".
  final Tx eyebrow;
  final Tx title;

  /// One-line hook.
  final Tx blurb;

  /// Rough reading time for the whole story.
  final int minutes;
}
