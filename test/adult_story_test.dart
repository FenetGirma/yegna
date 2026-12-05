import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:echo/content/models.dart';
import 'package:echo/content/selam.dart';
import 'package:echo/content/young_women.dart';
import 'package:echo/l10n/strings.dart';
import 'package:echo/state/session.dart';
import 'package:echo/state/session_scope.dart';
import 'package:echo/ui/screens/story_screen.dart';
import 'package:echo/ui/theme.dart';

import 'widget_test.dart';

/// The Adult story pages: one line per page, Listen, Aa, phone chats.
void main() {
  setUpAll(loadAppFonts);

  Future<Session> pumpPart(
    WidgetTester tester, {
    int chapter = 0,
    Lang lang = Lang.en,
    Story? story,
  }) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final session = Session()..setLang(lang);
    session.startRun(story ?? youngWomenStory).chapter = chapter;
    await tester.pumpWidget(
      SessionScope(
        session: session,
        child: MaterialApp(
          theme: echoTheme(),
          home: StoryScreen(chapterIndex: chapter),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return session;
  }

  double fontSizeOf(WidgetTester tester, String text) {
    final widget = tester.widget<Text>(find.textContaining(text));
    return (widget.textSpan! as TextSpan).style!.fontSize!;
  }

  testWidgets('Listen plays the story by itself and stops at the choice', (
    tester,
  ) async {
    await pumpPart(tester);
    expect(find.textContaining('You look beautiful today'), findsNothing);

    await tester.tap(find.text(en[K.listen]));
    await tester.pumpAndSettle(); // the first line is read…
    await tester.pump(const Duration(milliseconds: 500)); // …a short pause…
    await tester.pumpAndSettle();
    // …and, same scene, the next line comes up without tapping Next.
    expect(find.textContaining('You look beautiful today'), findsOneWidget);

    // End of the scene: a longer pause, then the next scene by itself.
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();
    expect(find.textContaining("Hiwot's phone buzzes"), findsOneWidget);

    // On it goes, page after page, until the choice…
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pumpAndSettle();
    }
    expect(find.text('What do you say to Hiwot?'), findsOneWidget);
    // …which waits for the reader.
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.text('What do you say to Hiwot?'), findsOneWidget);
  });

  testWidgets('Listen stops at the outcome: the reader taps Next', (
    tester,
  ) async {
    // Afaan Oromoo has no recording yet, so Listen keeps the estimated
    // pace (no audio in tests).
    const om = S(Lang.om);
    await pumpPart(tester, story: selamStory, lang: Lang.om);
    Future<void> listenOn() async {
      for (var i = 0; i < 16; i++) {
        await tester.pump(const Duration(milliseconds: 1100));
        await tester.pumpAndSettle();
      }
    }

    await tester.tap(find.text(om[K.listen]));
    await listenOn(); // plays by itself up to the choice
    final boundary = find.text('ድንበር ማስቀመጥ');
    await tester.ensureVisible(boundary);
    await tester.pumpAndSettle();
    await tester.tap(boundary);
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, om[K.doThis]));
    await tester.pumpAndSettle();

    await listenOn(); // the path plays by itself…
    final outcome = find.text(om[K.result].toUpperCase());
    expect(outcome, findsOneWidget);
    // …and the outcome waits for Next.
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(outcome, findsOneWidget);
    expect(find.text(om[K.lesson].toUpperCase()), findsNothing);
  });

  testWidgets('"Aa" makes the story text bigger, then back', (tester) async {
    await pumpPart(tester);
    const line = 'Hiwot and Dawit have been together';
    final normal = fontSizeOf(tester, line);
    await tester.tap(find.text('Aa'));
    await tester.pumpAndSettle();
    expect(fontSizeOf(tester, line), greaterThan(normal));
    await tester.tap(find.text('Aa'));
    await tester.tap(find.text('Aa'));
    await tester.pumpAndSettle();
    expect(fontSizeOf(tester, line), normal);
  });

  testWidgets('a text message is drawn as a phone chat', (tester) async {
    await pumpPart(tester, chapter: 1);
    await tester.tap(find.text(en[K.next]));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull); // no overflow
    expect(find.text(en[K.online]), findsOneWidget);
    expect(find.text('DAWIT · MESSAGE'), findsOneWidget); // name label
    // The message shows in the phone and as the page's line.
    expect(find.textContaining("You don't need them"), findsNWidgets(2));
  });

  testWidgets('in Amharic, only Amharic shows (no English underneath)', (
    tester,
  ) async {
    await pumpPart(tester, lang: Lang.am);
    expect(find.textContaining('ሕይወት እና ዳዊት'), findsOneWidget);
    expect(find.textContaining('Hiwot and Dawit'), findsNothing);
  });
}
