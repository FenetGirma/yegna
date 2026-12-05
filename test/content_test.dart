import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:echo/content/little_ones.dart';
import 'package:echo/content/meron.dart';
import 'package:echo/content/models.dart';
import 'package:echo/content/selam.dart';
import 'package:echo/content/young_women.dart';
import 'package:echo/l10n/strings.dart';

Iterable<Tx> textsOf(Chapter chapter) sync* {
  yield chapter.title;
  if (chapter.contentNote != null) yield chapter.contentNote!;
  if (chapter.practice != null) yield chapter.practice!;
  if (chapter.practicePrompt != null) yield chapter.practicePrompt!;
  if (chapter.braveTitle != null) yield chapter.braveTitle!;
  yield* [
    for (final star in chapter.braveStars ?? const <BraveStar>[]) star.text,
  ];
  yield* chapter.discussion;
  for (final beat in chapter.beats) {
    switch (beat) {
      case NarrationBeat(:final lines):
        yield* lines.map((l) => l.text);
      case NoticeBeat(
        :final items,
        :final feelingWhy,
        :final prompt,
        :final feelPrompt,
      ):
        if (prompt != null) yield prompt;
        if (feelPrompt != null) yield feelPrompt;
        for (final item in items) {
          yield item.text;
          yield item.why;
        }
        yield feelingWhy;
      case CareControlBeat(:final control, :final care):
        yield control;
        yield care;
      case ChoiceBeat(:final prompt, :final options, :final caption):
        yield prompt;
        if (caption != null) yield caption;
        for (final option in options) {
          if (option.label != null) yield option.label!;
          yield option.text;
          yield option.reaction.text;
          yield* option.outcome.map((l) => l.text);
          if (option.result != null) yield option.result!;
        }
      case UnlockBeat(:final lines, :final caption):
        if (caption != null) yield caption;
        yield* lines.map((l) => l.text);
      case LearnBeat(:final text, :final caption):
        yield text;
        if (caption != null) yield caption;
      case LessonBeat(
        :final title,
        :final happened,
        :final signs,
        :final protect,
      ):
        yield title;
        yield happened;
        yield* signs;
        yield* protect;
    }
  }
}

void main() {
  test('every UI string exists in every language', () {
    for (final MapEntry(key: lang, value: table) in stringTables.entries) {
      final missing = K.values.where((k) => !table.containsKey(k)).toList();
      expect(missing, isEmpty, reason: 'missing in ${lang.englishName}');
    }
  });

  for (final story in [selamStory, youngWomenStory, littleOnesStory]) {
    group(story.id, () {
      test('chapters marked as translated really are', () {
        for (final chapter in story.chapters) {
          for (final lang in chapter.translated) {
            for (final tx in textsOf(chapter)) {
              expect(tx.has(lang), isTrue, reason: '${lang.name}: ${tx.en}');
            }
          }
        }
      });

      test('words to keep and cast names exist in all languages', () {
        final texts = [...story.wordsToKeep, ...story.cast.map((c) => c.name)];
        for (final tx in texts) {
          expect(tx.has(Lang.om) && tx.has(Lang.ti), isTrue, reason: tx.en);
        }
      });

      test('every choice has two to four replies and a kind one', () {
        for (final chapter in story.chapters) {
          final choices = chapter.beats.whereType<ChoiceBeat>();
          expect(choices, isNotEmpty);
          for (final choice in choices) {
            expect(choice.options.length, inInclusiveRange(2, 4));
            expect(choice.options.where((o) => o.isKind), isNotEmpty);
          }
        }
      });

      test('adult replies have a short name and an icon', () {
        if (story.kind != StoryKind.youngWomen) return;
        for (final chapter in story.chapters) {
          for (final choice in chapter.beats.whereType<ChoiceBeat>()) {
            for (final option in choice.options) {
              expect(option.label, isNotNull, reason: option.text.en);
              expect(option.approach, isNotNull, reason: option.text.en);
            }
          }
        }
      });

      test('adult chapters have content notes', () {
        if (story.kind != StoryKind.youngWomen) return;
        for (final chapter in story.chapters) {
          expect(chapter.contentNote, isNotNull);
        }
      });
    });
  }

  test('every voiceover exists in every recorded language', () {
    for (final story in [selamStory, youngWomenStory, littleOnesStory]) {
      for (final chapter in story.chapters) {
        final clips = <String>[?chapter.practiceAudio, ?chapter.starsAudio];
        for (final beat in chapter.beats) {
          switch (beat) {
            case NarrationBeat(:final lines) || UnlockBeat(:final lines):
              clips.addAll([for (final l in lines) ?l.audio]);
            case ChoiceBeat(:final promptAudio, :final options):
              clips.addAll([?promptAudio]);
              for (final o in options) {
                clips.addAll([?o.audio, ?o.resultAudio, ?o.reaction.audio]);
                clips.addAll([for (final l in o.outcome) ?l.audio]);
              }
            case LessonBeat(:final audio):
              clips.addAll(audio);
            case NoticeBeat(:final feelAudio, :final feelWhyAudio):
              clips.addAll([?feelAudio, ?feelWhyAudio]);
            case LearnBeat(:final audio):
              clips.addAll([?audio]);
            case CareControlBeat():
              break;
          }
        }
        // A chapter can be recorded in its own languages.
        final langs = chapter.voiced ?? story.voiced;
        for (final lang in langs) {
          for (final clip in clips) {
            final file = story.voice(clip, lang, inLangs: chapter.voiced)!;
            expect(File(file).existsSync(), isTrue, reason: file);
          }
        }
        expect(clips.toSet(), hasLength(clips.length), reason: 'one clip each');
        if (story == selamStory) {
          expect(clips, hasLength(32));
          expect(langs, contains(Lang.am));
        }
        if (chapter == meronChapter) {
          // Every line, question, reply and page of Meron's story.
          expect(clips, hasLength(45));
          expect(langs, {Lang.am, Lang.en});
        }
      }
    }
  });

  test('the Kids shelf voice exists in every recorded language', () {
    final story = littleOnesStory;
    final clips = [
      'shelf_hello',
      for (var i = 1; i <= story.chapters.length; i++) 'title_$i',
    ];
    for (final lang in story.voiced) {
      for (final clip in clips) {
        final file = story.voice(clip, lang)!;
        expect(File(file).existsSync(), isTrue, reason: file);
      }
    }
  });
}
