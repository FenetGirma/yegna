import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:echo/app.dart';
import 'package:echo/l10n/lang.dart';
import 'package:echo/l10n/strings.dart';
import 'package:echo/state/session.dart';
import 'package:echo/state/session_scope.dart';
import 'package:echo/ui/screens/adult_pin_screen.dart';
import 'package:echo/ui/screens/adult_shelf_screen.dart';
import 'package:echo/ui/story/adult_story.dart';
import 'package:echo/ui/story/voice_player.dart';
import 'package:echo/ui/widgets/language_switcher.dart';
import 'package:echo/ui/widgets/quick_exit_button.dart';

const en = S(Lang.en);

/// The "Stories" page title on the Adult shelf (the tab bar says it too).
Finder shelfTitle([S s = en]) => find.descendant(
  of: find.byType(AdultShelfScreen),
  matching: find.text(s[K.storiesTitle]),
);

/// The Adult story top bar (only on story pages).
final storyBar = find.byType(AdultStoryBar);

/// The question at the choice in Selam's story.
const choicePrompt = 'If you were Selam, what would you say?';

/// Loads the app's real fonts so layout checks (like "fits the screen")
/// measure text as the app does, not with the wide default test font.
/// (Also turns recorded voices off: tests have no audio plugin.)
Future<void> loadAppFonts() async {
  VoicePlayer.enabled = false;
  // The app starts in Amharic; the tests read English.
  Session.defaultLang = Lang.en;
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(
        Future.value(ByteData.sublistView(File(f).readAsBytesSync())),
      );
    }
    await loader.load();
  }

  await load('Nunito', [
    for (final w in [400, 600, 700, 800, 900]) 'assets/fonts/Nunito-$w.ttf',
  ]);
  await load('Fraunces', [
    'assets/fonts/Fraunces-600.ttf',
    'assets/fonts/Fraunces-700.ttf',
  ]);
  await load('NotoSansEthiopic', [
    'assets/fonts/NotoSansEthiopic-Regular.ttf',
    'assets/fonts/NotoSansEthiopic-Bold.ttf',
  ]);
  await load('ShantellSans', ['assets/fonts/ShantellSans-Bubble.ttf']);
}

Future<void> pumpPhone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3; // 360 x 780 logical: a typical phone
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const EchoApp());
}

/// Taps a mode card (the whole card is the button, above its caption text).
/// Taps a card on "Choose a Mode". Adult also enters the demo
/// PIN, as a grown-up would.
Future<void> tapModeCard(WidgetTester tester, K title, {S s = en}) async {
  await tester.tap(
    find.ancestor(of: find.text(s[title]), matching: find.byType(Stack)).first,
  );
  if (title == K.modeAdult) {
    await tester.pumpAndSettle();
    await enterPin(tester, kDemoPin);
  }
}

/// Types [pin] on the Adult PIN pad.
Future<void> enterPin(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    await tester.tap(find.text(digit).last);
    await tester.pump();
  }
}

/// Adult shelf: Start opens the story start screen.
Future<void> openStoryStart(WidgetTester tester) async {
  await tester.tap(find.text(en[K.start]));
  await tester.pumpAndSettle();
  expect(find.text('You are Selam.'), findsOneWidget);
}

/// Story start → "Start the story": the "Before you begin" pop-up.
Future<void> openAgePopUp(WidgetTester tester) async {
  await openStoryStart(tester);
  await tester.tap(find.text(en[K.startStory]));
  await tester.pumpAndSettle();
  expect(find.text(en[K.adultCheckTitle]), findsOneWidget);
}

/// Shelf → story start → pop-up → "I'm 13 or older" → the story.
Future<void> startPartOne(WidgetTester tester) async {
  await openAgePopUp(tester);
  await tester.tap(find.text(en[K.ageConfirm]));
  await tester.pumpAndSettle();
}

/// Adult: taps Next (scene player, or the button after a reply) until
/// [target] is on screen.
Future<void> nextUntil(WidgetTester tester, Finder target) async {
  for (var i = 0; i < 24 && target.evaluate().isEmpty; i++) {
    await tester.tap(find.text(en[K.next]).last);
    await tester.pumpAndSettle();
  }
  expect(target, findsWidgets);
}

/// Adult choice: tap a card (by its short name), then "Do this".
Future<void> doReply(WidgetTester tester, String label) async {
  final card = find.text(label);
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pump();
  await tester.tap(find.widgetWithText(FilledButton, en[K.doThis]));
  await tester.pumpAndSettle();
}

/// From the Kids shelf into a story: a tap on its stamp opens it.
Future<void> openKidsStory(WidgetTester tester, String title) async {
  final card = find.text(title);
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

/// Kids: taps the big → until [target] is on screen.
Future<void> kidsNextUntil(WidgetTester tester, Finder target) async {
  for (var i = 0; i < 32 && target.evaluate().isEmpty; i++) {
    await tester.tap(find.byTooltip(en[K.next]));
    await tester.pumpAndSettle();
  }
  expect(target, findsOneWidget);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('opens on the mode picker, in English', (tester) async {
    await pumpPhone(tester);
    expect(find.text(en[K.modeQuestion]), findsOneWidget);
    expect(find.text(en[K.modeKids]), findsOneWidget);
    expect(find.text(en[K.modeAdult]), findsOneWidget);
  });

  testWidgets('the app itself starts in Amharic', (tester) async {
    Session.defaultLang = Lang.am;
    addTearDown(() => Session.defaultLang = Lang.en);
    await pumpPhone(tester);
    const am = S(Lang.am);
    expect(find.text(am[K.modeQuestion]), findsOneWidget); // ሞድ ይምረጡ
    expect(find.text(am[K.modeKids]), findsOneWidget);
  });

  testWidgets('mode picker fits a phone screen without scrolling', (
    tester,
  ) async {
    await pumpPhone(tester);
    final screenHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(
      tester.getBottomLeft(find.text(en[K.modeAdultSub])).dy,
      lessThanOrEqualTo(screenHeight),
    );
    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(scrollable.position.maxScrollExtent, 0);
  });

  testWidgets('header dropdown on the mode picker switches language', (
    tester,
  ) async {
    await pumpPhone(tester);
    await tester.tap(find.byTooltip(en[K.language]));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Lang.am.nativeName).last);
    await tester.pumpAndSettle();
    expect(find.text(const S(Lang.am)[K.modeQuestion]), findsOneWidget);
  });

  testWidgets('the chosen language carries on to the shelf', (tester) async {
    await pumpPhone(tester);
    await tester.tap(find.byTooltip(en[K.language]));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Lang.am.nativeName).last);
    await tester.pumpAndSettle();
    await tester.tap(
      find
          .ancestor(
            of: find.text(const S(Lang.am)[K.modeAdult]),
            matching: find.byType(Stack),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.text(const S(Lang.am)[K.pinTitle]), findsOneWidget);
    await enterPin(tester, kDemoPin);
    await tester.pumpAndSettle();
    expect(shelfTitle(const S(Lang.am)), findsOneWidget);
  });

  testWidgets('Adult mode opens behind the demo PIN', (tester) async {
    await pumpPhone(tester);
    await tester.tap(
      find
          .ancestor(
            of: find.text(en[K.modeAdult]),
            matching: find.byType(Stack),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull); // no overflow
    expect(find.text(en[K.pinTitle]), findsOneWidget);
    // The demo PIN is shown big under the title.
    expect(find.text(en[K.pinDemoLabel].toUpperCase()), findsOneWidget);
    expect(find.text('1 2 3 4'), findsOneWidget);
    expect(find.byType(QuickExitButton), findsOneWidget);

    // A wrong PIN: the dots shake, "Wrong PIN", and Adult stays closed.
    await enterPin(tester, '1111');
    await tester.pumpAndSettle();
    expect(find.text(en[K.pinWrong]), findsOneWidget);
    expect(shelfTitle(), findsNothing);

    await enterPin(tester, kDemoPin);
    await tester.pumpAndSettle();
    expect(shelfTitle(), findsOneWidget);
  });

  testWidgets('adult shelf: live story, coming soon, help', (tester) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeAdult);
    await tester.pumpAndSettle();
    expect(shelfTitle(), findsOneWidget);
    expect(find.text('Love or surveillance?'), findsOneWidget);
    expect(find.text(en[K.comingSoonShort]), findsWidgets);

    // The list builds lazily, so scroll down until the help bar exists.
    final help = find.text(en[K.needToTalk]);
    await tester.scrollUntilVisible(
      help,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Money talk'), findsOneWidget); // last upcoming story
    await tester.tap(help);
    await tester.pumpAndSettle();
    expect(find.text(en[K.inDanger]), findsOneWidget);
    await tester.tap(find.text(en[K.close]));
    await tester.pumpAndSettle();
    expect(find.text(en[K.inDanger]), findsNothing);
  });

  testWidgets('quick exit wipes everything and lands on Home', (tester) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeAdult);
    await tester.pumpAndSettle();
    expect(shelfTitle(), findsOneWidget);

    await tester.tap(find.text(en[K.quickExit]));
    await tester.pumpAndSettle();
    expect(find.text(en[K.modeQuestion]), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(shelfTitle(), findsNothing);

    // Nothing to go back to.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(shelfTitle(), findsNothing);
  });

  testWidgets('story start screen: who you play, how it works, Back', (
    tester,
  ) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeAdult);
    await tester.pumpAndSettle();
    await openStoryStart(tester);
    expect(tester.takeException(), isNull); // no overflow

    expect(find.text('STORY 1 · 6 MIN'), findsOneWidget);
    expect(find.text(en[K.stepSpot]), findsOneWidget);
    expect(find.text(en[K.stepChoose]), findsOneWidget);
    expect(find.text(en[K.stepReacts]), findsOneWidget);
    expect(find.text(en[K.startStory]), findsOneWidget);
    expect(find.byType(QuickExitButton), findsOneWidget);
    final note = find.textContaining('monitoring and control');
    await tester.scrollUntilVisible(
      note,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(note, findsOneWidget);

    await tester.tap(find.byTooltip(en[K.back]));
    await tester.pumpAndSettle();
    expect(shelfTitle(), findsOneWidget);
  });

  testWidgets('"Before you begin" pop-up: age, content note, Not now', (
    tester,
  ) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeAdult);
    await tester.pumpAndSettle();
    await openAgePopUp(tester);
    expect(tester.takeException(), isNull); // no overflow

    expect(find.text(en[K.adultCheckBody]), findsOneWidget);
    expect(find.textContaining('This story shows too much'), findsOneWidget);
    expect(find.text(en[K.gateNothingSaved]), findsOneWidget);
    expect(find.text(en[K.gateExitAnytime]), findsOneWidget);

    // "Not now" closes it, back on the start screen; nothing has started.
    await tester.tap(find.text(en[K.notNow]));
    await tester.pumpAndSettle();
    expect(find.text(en[K.adultCheckTitle]), findsNothing);
    expect(find.text('You are Selam.'), findsOneWidget);
    expect(storyBar, findsNothing);
  });

  testWidgets('adult: quick exit works straight from the pop-up', (
    tester,
  ) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeAdult);
    await tester.pumpAndSettle();
    await openAgePopUp(tester);
    await tester.tap(find.byTooltip(en[K.quickExit]));
    await tester.pumpAndSettle();
    expect(find.text(en[K.modeQuestion]), findsOneWidget);
    expect(find.text(en[K.adultCheckTitle]), findsNothing);
  });

  testWidgets('adult: the story opens on its first page, then the choice', (
    tester,
  ) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeAdult);
    await tester.pumpAndSettle();
    await startPartOne(tester);
    expect(tester.takeException(), isNull); // no overflow

    // Page 1: the picture (tagged with the scene) and the first line, in
    // full. Listen starts off, and there is no play/pause.
    expect(storyBar, findsOneWidget);
    expect(find.text('DEBRE BIRHAN'), findsOneWidget);
    expect(find.textContaining('Selam is 19'), findsOneWidget);
    expect(find.text(en[K.listen]), findsOneWidget);
    expect(find.byTooltip(en[K.pause]), findsNothing);
    expect(find.text(en[K.quickCheckTitle]), findsNothing);

    // Page 2, then ← back to page 1.
    await tester.tap(find.text(en[K.next]));
    await tester.pumpAndSettle();
    expect(find.textContaining("At her cousin's wedding"), findsOneWidget);
    await tester.tap(find.byTooltip(en[K.back]).last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Selam is 19'), findsOneWidget);

    // Dawit's texts show as a phone chat.
    await nextUntil(
      tester,
      find.textContaining("I've never met anyone like you"),
    );
    expect(find.text(en[K.online]), findsOneWidget);
    expect(find.text('DAWIT · MESSAGE'), findsOneWidget);

    await nextUntil(tester, find.text(choicePrompt));

    // Back (top left) returns to the shelf.
    await tester.tap(find.byTooltip(en[K.back]).first);
    await tester.pumpAndSettle();
    expect(shelfTitle(), findsOneWidget);
    expect(storyBar, findsNothing);
  });

  testWidgets('adult: each reply has its own path, outcome and lesson', (
    tester,
  ) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeAdult);
    await tester.pumpAndSettle();
    await startPartOne(tester);
    await nextUntil(tester, find.text(choicePrompt));

    // Path B: set a boundary.
    await doReply(tester, 'Set a boundary');
    // First Selam's own reply, sent; then Dawit's silence.
    expect(find.textContaining("I was reading"), findsWidgets);
    expect(find.text('SELAM · MESSAGE'), findsOneWidget);
    await nextUntil(
      tester,
      find.textContaining("For a while, Dawit doesn't reply"),
    );
    await nextUntil(tester, find.text(en[K.result].toUpperCase()));
    expect(
      find.textContaining('Selam kept her time and her peace'),
      findsOneWidget,
    );

    // Try the other reply: back to the choice, then path A.
    await tester.tap(find.text(en[K.tryAgain]));
    await tester.pumpAndSettle();
    expect(find.text(choicePrompt), findsOneWidget);
    await doReply(tester, 'Say sorry');
    expect(find.textContaining("I'm so sorry"), findsWidgets);
    await nextUntil(
      tester,
      find.textContaining('This is how I know you love me'),
    );
    // Selam's thought, written into the picture's bubble.
    await nextUntil(tester, find.text('What will he say?'));
    await nextUntil(tester, find.textContaining('Selam lost her peace'));

    // The lesson closes the part; one part only, so back to the stories.
    await nextUntil(tester, find.text(en[K.lesson].toUpperCase()));
    expect(find.text(en[K.warningSigns]), findsOneWidget);
    await tester.tap(find.text(en[K.next]));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en[K.backToStories]).last);
    await tester.pumpAndSettle();
    expect(shelfTitle(), findsOneWidget);
  });

  testWidgets('adult: quick exit is one tap away at every step', (
    tester,
  ) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeAdult);
    await tester.pumpAndSettle();
    final exit = find.byType(QuickExitButton);

    await openStoryStart(tester);
    expect(exit, findsOneWidget, reason: 'start screen');
    await tester.tap(find.text(en[K.startStory]));
    await tester.pumpAndSettle();
    expect(find.byTooltip(en[K.quickExit]), findsOneWidget, reason: 'pop-up');
    await tester.tap(find.text(en[K.ageConfirm]));
    await tester.pumpAndSettle();
    expect(storyBar, findsOneWidget);
    expect(exit, findsOneWidget, reason: 'story');

    await tester.tap(exit);
    await tester.pumpAndSettle();
    expect(find.text(en[K.modeQuestion]), findsOneWidget);
    expect(storyBar, findsNothing);
  });

  testWidgets('adult choice: "Do this" waits for a card', (tester) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeAdult);
    await tester.pumpAndSettle();
    await startPartOne(tester);
    await nextUntil(tester, find.text(choicePrompt));

    expect(find.text('10 PM'), findsOneWidget); // caption tag
    expect(find.text('Say sorry'), findsOneWidget);
    expect(find.text('Set a boundary'), findsOneWidget);
    expect(find.text(en[K.noScore]), findsOneWidget);

    final doThis = find.widgetWithText(FilledButton, en[K.doThis]);
    expect(tester.widget<FilledButton>(doThis).onPressed, isNull);
    final card = find.text('Set a boundary');
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pump();
    expect(tester.widget<FilledButton>(doThis).onPressed, isNotNull);
  });

  testWidgets('kids: Home instead of quick exit; the page waits for →', (
    tester,
  ) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeKids);
    await tester.pumpAndSettle();
    await openKidsStory(tester, 'The hug');
    expect(tester.takeException(), isNull); // no overflow
    expect(find.byTooltip(en[K.quickExit]), findsNothing);
    expect(find.text('Aa'), findsNothing); // a grown-up set the language
    expect(find.text(en[K.listen]), findsNothing); // narration always on
    expect(find.byTooltip(en[K.replay]), findsOneWidget);

    // The line is read, then it waits for the child.
    const first = 'Auntie Almaz comes to visit';
    expect(find.textContaining(first), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.textContaining(first), findsOneWidget);

    await tester.tap(find.byTooltip(en[K.back]));
    await tester.pumpAndSettle();
    expect(
      find.text(en[K.kidsShelfHello], skipOffstage: false),
      findsOneWidget,
    ); // back on the shelf (scrolled where it was)
  });

  testWidgets('kids: swipe right goes back a page; the page dots follow', (
    tester,
  ) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeKids);
    await tester.pumpAndSettle();
    await openKidsStory(tester, 'Meron and the sweet secret');
    const first = 'Meron is six';
    expect(find.textContaining(first), findsOneWidget);
    expect(find.text("Page 1 · Meron's trusted people"), findsOneWidget);

    await tester.tap(find.byTooltip(en[K.next]));
    await tester.pumpAndSettle();
    expect(find.textContaining(first), findsNothing);

    await tester.flingFrom(const Offset(120, 420), const Offset(260, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.textContaining(first), findsOneWidget);

    // ⏸ pauses the reading, ▶ carries on.
    await tester.tap(find.byTooltip(en[K.replay]).first);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.byTooltip(en[K.pause]));
    await tester.pump();
    expect(find.byTooltip(en[K.resume]), findsOneWidget);
    await tester.tap(find.byTooltip(en[K.resume]));
    await tester.pumpAndSettle();
  });

  testWidgets('kids: a story opens straight from the shelf', (tester) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeKids);
    await tester.pumpAndSettle();
    expect(find.text(en[K.kidsShelfHello]), findsOneWidget);

    // No "For the grown-up" step and no quiz: the story itself.
    await tester.tap(find.text('The hug'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Auntie Almaz comes to visit'), findsOneWidget);
  });

  testWidgets('kids shelf: Liya, Back, language, stars, grown-ups door', (
    tester,
  ) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeKids);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull); // no overflow

    expect(find.text(en[K.kidsShelfHello]), findsOneWidget); // Liya
    expect(find.byTooltip(en[K.back]), findsOneWidget);
    expect(find.byType(LanguagePill), findsOneWidget);
    expect(find.byTooltip(en[K.listen]), findsNWidgets(4)); // 🔊 each
    expect(find.byIcon(Icons.star_border_rounded), findsNWidgets(12));

    // The grown-ups door: a sum first. A wrong answer gets a new one.
    await tester.scrollUntilVisible(
      find.text(en[K.grownUps]),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(en[K.grownUps]));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '0');
    await tester.tap(find.text(en[K.continueLabel]));
    await tester.pumpAndSettle();
    expect(find.text(en[K.grownUpsWrong]), findsOneWidget);

    final sum = tester.widget<Text>(find.textContaining('×')).data!;
    final m = RegExp(r'(\d+) × (\d+)').firstMatch(sum)!;
    final answer = int.parse(m[1]!) * int.parse(m[2]!);
    await tester.enterText(find.byType(TextField), '$answer');
    await tester.tap(find.text(en[K.continueLabel]));
    await tester.pumpAndSettle();

    // Inside: language, help, talk-together questions, and the way out.
    expect(find.text(en[K.language]), findsOneWidget);
    expect(find.text(en[K.helpTitle]), findsOneWidget);
    expect(
      find.text('What would you do if a grown-up said "don\'t tell your mum"?'),
      findsOneWidget,
    );
    await tester.tap(find.text(en[K.leaveKids]));
    await tester.pumpAndSettle();
    expect(find.text(en[K.modeQuestion]), findsOneWidget);
  });

  testWidgets('kids shelf in Amharic: Amharic titles, no silent 🔊', (
    tester,
  ) async {
    await pumpPhone(tester);
    final ctx = tester.element(find.byType(MaterialApp));
    SessionScope.read(ctx).setLang(Lang.am);
    await tester.pumpAndSettle();
    await tapModeCard(tester, K.modeKids, s: const S(Lang.am));
    await tester.pumpAndSettle();
    expect(find.text(const S(Lang.am)[K.kidsShelfHello]), findsOneWidget);
    expect(find.text('እቅፉ'), findsOneWidget); // "The hug"
    // No Amharic recordings yet, so no 🔊 that would stay silent.
    expect(find.byTooltip(const S(Lang.am)[K.listen]), findsNothing);
  });

  testWidgets("kids: Meron's story, from the yard to Mum's hug", (
    tester,
  ) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeKids);
    await tester.pumpAndSettle();
    await openKidsStory(tester, 'Meron and the sweet secret');
    expect(find.textContaining('Meron is six'), findsOneWidget);

    // That night, the neighbour's words echo as whispers over the picture.
    await kidsNextUntil(tester, find.textContaining('kept echoing'));
    await tester.tap(find.byTooltip(en[K.next]));
    await tester.pumpAndSettle();
    expect(find.text('Come alone…'), findsOneWidget);

    // Tap the worrying words: the story's own feedback, never "wrong".
    await kidsNextUntil(
      tester,
      find.text('Which words made Meron worried? Tap them.'),
    );
    await tester.tap(find.text('“Come alone”'));
    await tester.pumpAndSettle();
    expect(find.text('Yes! That is a worrying word.'), findsOneWidget);
    await tester.tap(find.text('“Hello”'));
    await tester.pumpAndSettle();
    expect(
      find.text('"Hello" is a kind word. Find the others.'),
      findsOneWidget,
    );

    await kidsNextUntil(tester, find.text('How did Meron feel?'));
    await tester.tap(find.text(en[K.feelingWorried]));
    await tester.pumpAndSettle();
    expect(find.textContaining('All feelings are okay'), findsOneWidget);

    // Keeping the secret: gently back to the pictures to try another way.
    await kidsNextUntil(tester, find.text('What should Meron do?'));
    await tester.tap(find.text('A. She should keep the secret'));
    await tester.pump();
    await tester.tap(find.byTooltip(en[K.next]));
    await tester.pumpAndSettle();
    expect(find.textContaining("Meron didn't tell anyone"), findsOneWidget);
    await tester.tap(find.byTooltip(en[K.next]));
    await tester.pumpAndSettle();
    expect(find.text('What should Meron do?'), findsOneWidget);

    // Telling Mum: Page 4, where Mum says it is not her fault.
    await tester.tap(find.text('B. She should tell her mum'));
    await tester.pump();
    await tester.tap(find.byTooltip(en[K.next]));
    await tester.pumpAndSettle();
    expect(find.textContaining(en[K.kidsKind]), findsOneWidget);
    await kidsNextUntil(
      tester,
      find.textContaining('None of this is your fault'),
    );

    await kidsNextUntil(
      tester,
      find.textContaining("Let's say it out loud with Meron:"),
    );
    expect(find.textContaining('No, thank you.'), findsOneWidget);
    await tester.tap(find.text(en[K.kidsISaidIt]));
    await tester.pumpAndSettle();

    // Meron's brave stars: the team's three sentences, all earned.
    await kidsNextUntil(tester, find.textContaining("Meron's brave stars"));
    expect(
      find.text('I can say "no" politely, even to a grown-up.'),
      findsOneWidget,
    );
    expect(find.text('If a secret worries me, I tell.'), findsOneWidget);
    expect(find.text('I know my trusted grown-ups.'), findsOneWidget);
    expect(find.byIcon(Icons.star_outline_rounded), findsNothing);
  });

  testWidgets('kids can start any story from the shelf', (tester) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeKids);
    await tester.pumpAndSettle();

    await openKidsStory(tester, 'Everyone can play');
    expect(find.byTooltip(en[K.back]), findsOneWidget); // ‹ to the shelf
    expect(
      find.textContaining('the boys are playing football'),
      findsOneWidget,
    );
  });

  testWidgets('kids play a whole story and earn brave stars', (tester) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeKids);
    await tester.pumpAndSettle();
    await openKidsStory(tester, 'The hug');

    // The story's lines, then "Which words felt wrong?": tapping the
    // unkind words praises the child and says why.
    await kidsNextUntil(tester, find.text(en[K.kidsWhichWords]));
    await tester.tap(find.textContaining("Don't be shy"));
    await tester.pumpAndSettle();
    expect(find.textContaining(en[K.kidsSpotted]), findsOneWidget);
    expect(find.textContaining('not okay, even in the family'), findsOneWidget);

    // "How did Liya feel?": every feeling is accepted, kindly.
    await kidsNextUntil(tester, find.text('How did Liya feel?'));
    await tester.tap(find.text(en[K.feelingWorried]));
    await tester.pumpAndSettle();
    expect(find.textContaining('Your feelings matter'), findsOneWidget);

    // The picture choice: → waits for a picture.
    await kidsNextUntil(tester, find.text('What could Liya do?'));
    await tester.tap(find.byTooltip(en[K.next]));
    await tester.pumpAndSettle();
    expect(find.text('What could Liya do?'), findsOneWidget);
    expect(find.byTooltip(en[K.listen]), findsNWidgets(3)); // a 🔊 each
    await tester.tap(find.text('High-five instead'));
    await tester.pump();
    await tester.tap(find.byTooltip(en[K.next]));
    await tester.pumpAndSettle();
    expect(find.textContaining('A high-five? I love it!'), findsOneWidget);
    expect(find.textContaining(en[K.kidsKind]), findsOneWidget);

    // The kind reply leads to the happy ending, then saying it out loud.
    await kidsNextUntil(tester, find.textContaining('You choose who hugs you'));
    await kidsNextUntil(tester, find.text(en[K.kidsSayIt]));
    expect(find.textContaining('My body belongs to me.'), findsOneWidget);
    await tester.tap(find.text(en[K.kidsISaidIt]));
    await tester.pumpAndSettle();
    expect(find.text(en[K.kidsStarEarned]), findsOneWidget);

    // Brave stars (all three), and questions for the grown-up.
    await kidsNextUntil(tester, find.textContaining(en[K.kidsBraveStars]));
    expect(find.byIcon(Icons.star_outline_rounded), findsNothing);
    expect(find.text(en[K.kidsStarSpotted]), findsOneWidget);
    expect(find.text(en[K.kidsStarKind]), findsOneWidget);
    expect(find.text(en[K.kidsStarSaid]), findsOneWidget);
    expect(find.text(en[K.discussionTitle]), findsOneWidget);

    // ✓ goes back to the shelf, with the story's star.
    await tester.tap(find.byTooltip(en[K.next]));
    await tester.pumpAndSettle();
    expect(
      find.text(en[K.kidsShelfHello], skipOffstage: false),
      findsOneWidget,
    ); // back on the shelf (scrolled where it was)
    // Story 1 shows its three brave stars; the others are still to earn.
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
    expect(find.byIcon(Icons.star_border_rounded), findsNWidgets(9));
  });

  testWidgets('kids: an unkind reply offers another way', (tester) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeKids);
    await tester.pumpAndSettle();
    await openKidsStory(tester, 'Tell a grown-⁠up');

    await kidsNextUntil(tester, find.text(en[K.kidsWhichWords]));
    await kidsNextUntil(tester, find.text('How did Abel feel?'));
    await kidsNextUntil(tester, find.text('What can Liya say to Abel?'));
    await tester.tap(find.textContaining("That's silly"));
    await tester.pump();
    await tester.tap(find.byTooltip(en[K.next]));
    await tester.pumpAndSettle();
    expect(find.textContaining(en[K.kidsNotHelp]), findsOneWidget);

    // Back to the pictures, nothing picked; the kind way ends happily.
    await tester.tap(find.text(en[K.kidsTryAnother]));
    await tester.pumpAndSettle();
    expect(find.text('What can Liya say to Abel?'), findsOneWidget);
    await tester.tap(find.textContaining("Let's tell Teacher together"));
    await tester.pump();
    await tester.tap(find.byTooltip(en[K.next]));
    await tester.pumpAndSettle();
    expect(find.textContaining(en[K.kidsKind]), findsOneWidget);
    await kidsNextUntil(
      tester,
      find.textContaining('Thank you for telling me'),
    );
  });
}
