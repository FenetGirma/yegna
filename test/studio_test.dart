import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:echo/l10n/lang.dart';
import 'package:echo/l10n/strings.dart';
import 'package:echo/studio/studio_data.dart';
import 'package:echo/ui/widgets/quick_exit_button.dart';

import 'widget_test.dart';

/// Home tab "Studio": organisations that pay for educational stories.
void main() {
  setUpAll(loadAppFonts);

  Future<void> openStudio(WidgetTester tester) async {
    await pumpPhone(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(en[K.tabStudio]),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Scrolls the page (not the chip row) until [finder] is built.
  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .last,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lists the calls, with Exit and how it works', (tester) async {
    await openStudio(tester);
    expect(tester.takeException(), isNull); // no overflow
    expect(find.text(StudioText.subtitle.en), findsOneWidget);
    expect(find.byType(QuickExitButton), findsOneWidget);
    expect(find.text(StudioText.step1.en), findsOneWidget);
    expect(find.text(StudioText.step3.en), findsOneWidget);
    await scrollTo(tester, find.text('Enat Bank'));
    expect(find.text('Enat Bank'), findsOneWidget);
  });

  testWidgets('the format filter hides calls that do not take it', (
    tester,
  ) async {
    await openStudio(tester);
    final voice = find.text(StoryFormat.voice.label.en);
    await scrollTo(tester, voice);
    await tester.tap(voice);
    await tester.pumpAndSettle();
    expect(find.text('Enat Bank'), findsNothing); // text and pictures only
    await scrollTo(tester, find.text('Tsehay Microfinance'));
    expect(find.text('Tsehay Microfinance'), findsOneWidget);
  });

  testWidgets('a call page, then step 1 of applying needs a file', (
    tester,
  ) async {
    await openStudio(tester);
    await scrollTo(tester, find.text('Enat Bank'));
    await tester.tap(find.text('Enat Bank'));
    await tester.pumpAndSettle();
    expect(find.text(StudioText.lookingFor.en.toUpperCase()), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);

    // Apply is fixed at the bottom: no scrolling needed.
    await tester.tap(find.text(StudioText.apply.en));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('${StudioText.stepOf(1, 3, Lang.en)} · '),
      findsOneWidget,
    );
    // Only the formats Enat Bank accepts.
    expect(find.text(StoryFormat.text.label.en), findsOneWidget);
    expect(find.text(StoryFormat.illustration.label.en), findsOneWidget);
    expect(find.text(StoryFormat.voice.label.en), findsNothing);

    // Next without a file: told what's missing, still on step 1.
    await tester.tap(find.text(en[K.next]));
    await tester.pumpAndSettle();
    expect(find.text(StudioText.required.en), findsOneWidget);
    expect(
      find.textContaining('${StudioText.stepOf(1, 3, Lang.en)} · '),
      findsOneWidget,
    );

    // Back returns to the call.
    await tester.tap(find.widgetWithText(OutlinedButton, en[K.back]));
    await tester.pumpAndSettle();
    expect(find.text(StudioText.apply.en), findsOneWidget);
  });
}
