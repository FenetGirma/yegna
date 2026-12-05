import 'package:flutter/material.dart';

import '../content/models.dart';
import '../state/session.dart';
import '../state/session_scope.dart';
import 'screens/adult_shelf_screen.dart';
import 'screens/home_shell.dart';
import 'screens/story_screen.dart';
import 'screens/story_start_screen.dart';

/// The path from the shelf into a story:
///
///   Adult:  story start screen → "Start Part n" → "Before you begin"
///           pop-up (13+) → that part (its choice) → part complete → "Next chapter" → next part → …
///   Kids:   story → shelf
///
/// Every step after the start screen (Adult) or shelf (Kids) replaces the
/// previous one, so Back (or [backToShelf]) always lands on the shelf.
abstract final class StoryFlow {
  /// Starts [story] at [chapter] (Kids pick any story card on the shelf).
  ///
  /// Adult mode opens the story start screen. Kids mode opens the story
  /// straight away.
  static void open(BuildContext context, Story story, {int chapter = 0}) {
    final session = SessionScope.read(context);
    final Widget first;
    if (session.mode == AppMode.kids) {
      _startRun(session, story, chapter);
      first = StoryScreen(chapterIndex: chapter);
    } else {
      final index = AdultShelfScreen.liveStories.indexOf(story);
      first = StoryStartScreen(
        story: story,
        chapter: chapter,
        number: index < 0 ? 1 : index + 1,
      );
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => first));
  }

  /// Adult mode: "I'm 13 or older" in the pop-up over the story start
  /// screen. The part takes the start screen's place.
  static void startPart(BuildContext context, Story story, int chapter) {
    _startRun(SessionScope.read(context), story, chapter);
    _replace(context, StoryScreen(chapterIndex: chapter));
  }

  static void _startRun(Session session, Story story, int chapter) {
    session.startRun(story).chapter = chapter;
  }

  /// Adult mode: after finishing a part, straight into the next one (or
  /// back to the shelf after the last).
  static void nextChapter(BuildContext context, int finishedIndex) {
    final run = SessionScope.read(context).run!;
    final next = finishedIndex + 1;
    if (next < run.story.chapters.length) {
      run.chapter = next;
      _replace(context, StoryScreen(chapterIndex: next));
    } else {
      backToShelf(context);
    }
  }

  static void backToShelf(BuildContext context) {
    SessionScope.read(context).endRun();
    Navigator.of(context).pop();
  }

  /// MVP 17: Quick exit. Wipes everything (the story, answers, chats,
  /// applications, the language) and instantly shows Home, "Choose a Mode",
  /// with nothing to go back to. (The Tarik Kitchen recipe page it used to
  /// open is kept in tarik_kitchen_screen.dart, for a disguise later.)
  static void quickExit(BuildContext context) {
    SessionScope.read(context).wipe();
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder<void>(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => const HomeShell(),
      ),
      (_) => false,
    );
  }

  /// MVP 16: Stop wipes everything and starts over at the mode picker.
  static void stop(BuildContext context) {
    SessionScope.read(context).wipe();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const HomeShell()),
      (_) => false,
    );
  }

  static void _replace(BuildContext context, Widget screen) {
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute<void>(builder: (_) => screen));
  }
}
