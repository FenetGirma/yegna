import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:echo/l10n/strings.dart';
import 'package:echo/ui/widgets/quick_exit_button.dart';

import 'widget_test.dart';

/// The home tabs (Home · Ask · Resources · Library) on the first screen,
/// and Adult mode's stories behind the PIN.
void main() {
  setUpAll(loadAppFonts);

  final tabBar = find.byType(NavigationBar);

  Future<void> openTab(WidgetTester tester, K label) async {
    await tester.tap(
      find.descendant(of: tabBar, matching: find.text(en[label])),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the first screen has the tabs; help needs no PIN', (
    tester,
  ) async {
    await pumpPhone(tester);
    expect(tabBar, findsOneWidget);
    expect(find.text(en[K.modeQuestion]), findsOneWidget);
    for (final label in [K.home, K.tabAsk, K.tabResources, K.tabLibrary]) {
      expect(
        find.descendant(of: tabBar, matching: find.text(en[label])),
        findsOneWidget,
      );
    }

    // Ask and Resources open straight away (no PIN), with Exit and no Back.
    await openTab(tester, K.tabAsk);
    expect(find.text(en[K.askHello]), findsOneWidget);
    expect(find.byType(QuickExitButton), findsOneWidget);
    expect(find.byTooltip(en[K.back]), findsNothing);
    expect(find.text(en[K.pinTitle]), findsNothing);

    await openTab(tester, K.tabResources);
    expect(find.text(en[K.resourcesSubtitle]), findsOneWidget);
    expect(find.byTooltip(en[K.back]), findsNothing);

    await openTab(tester, K.home);
    expect(find.text(en[K.modeQuestion]), findsOneWidget);

    // Quick exit works from a tab too: back to Home, on the Home tab.
    await openTab(tester, K.tabResources);
    await tester.tap(find.byType(QuickExitButton));
    await tester.pumpAndSettle();
    expect(find.text(en[K.modeQuestion]), findsOneWidget);
    expect(find.text(en[K.resourcesSubtitle]), findsNothing);
  });

  testWidgets('Adult (after the PIN) shows its stories, no tab bar', (
    tester,
  ) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeAdult);
    await tester.pumpAndSettle();
    expect(shelfTitle(), findsOneWidget);
    expect(tabBar, findsNothing);

    // Back returns to the first screen and its tabs.
    await tester.tap(find.byTooltip(en[K.back]));
    await tester.pumpAndSettle();
    expect(find.text(en[K.modeQuestion]), findsOneWidget);
    expect(tabBar, findsOneWidget);
  });

  testWidgets('no tab bar inside a story', (tester) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeAdult);
    await tester.pumpAndSettle();
    await openStoryStart(tester);
    expect(tabBar, findsNothing);
  });

  testWidgets('no tab bar in Kids mode', (tester) async {
    await pumpPhone(tester);
    await tapModeCard(tester, K.modeKids);
    await tester.pumpAndSettle();
    expect(find.text(en[K.kidsShelfHello]), findsOneWidget);
    expect(tabBar, findsNothing);
  });

  testWidgets('Resources: a guide opens full screen, Back returns', (
    tester,
  ) async {
    await pumpPhone(tester);
    await openTab(tester, K.tabResources);
    expect(tester.takeException(), isNull); // no overflow
    expect(find.text('Signs to notice'), findsOneWidget);
    expect(find.text('Helplines'), findsOneWidget);

    await tester.tap(find.text('Keep your chats private'));
    await tester.pumpAndSettle();
    expect(find.text('Lock Telegram with a passcode'), findsOneWidget);
    expect(tabBar, findsNothing);
    expect(find.byType(QuickExitButton), findsOneWidget);

    await tester.tap(find.byTooltip(en[K.back]));
    await tester.pumpAndSettle();
    expect(find.text(en[K.resourcesSubtitle]), findsOneWidget);
    expect(tabBar, findsOneWidget);
  });

  testWidgets('Helplines lists only the police number for now', (tester) async {
    await pumpPhone(tester);
    await openTab(tester, K.tabResources);
    final helplines = find.text('Helplines');
    await tester.ensureVisible(helplines);
    await tester.pumpAndSettle();
    await tester.tap(helplines);
    await tester.pumpAndSettle();
    expect(find.text('Police: 991'), findsOneWidget);
  });

  testWidgets('Ask: pick a question, read the answer, then its guide', (
    tester,
  ) async {
    await pumpPhone(tester);
    await openTab(tester, K.tabAsk);
    expect(find.text(en[K.askHello]), findsOneWidget);
    expect(find.textContaining('Not a crisis service'), findsOneWidget);
    expect(find.byTooltip(en[K.inDanger]), findsOneWidget); // ☎ 991

    const question = 'Is it normal for a partner to check my phone?';
    final row = find.text(question);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();

    // Asked once: it moves from the list into the conversation.
    expect(find.text(question), findsOneWidget);
    expect(
      find.textContaining('Someone who cares about you trusts you'),
      findsOneWidget,
    );

    final link = find.text('${en[K.readGuide]}: Signs to notice');
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(find.text('Checks your phone or messages'), findsOneWidget);
  });

  testWidgets('Ask: the 991 button opens the help sheet, with a call button', (
    tester,
  ) async {
    await pumpPhone(tester);
    await openTab(tester, K.tabAsk);
    await tester.tap(find.byTooltip(en[K.inDanger]));
    await tester.pumpAndSettle();
    expect(find.text(en[K.inDanger]), findsOneWidget);
    expect(find.text('${en[K.call]} 991'), findsOneWidget);
  });

  testWidgets('the phone\'s back on a tab returns to Home', (tester) async {
    await pumpPhone(tester);
    await openTab(tester, K.tabLibrary);
    expect(find.text(en[K.modeQuestion]), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(en[K.modeQuestion]), findsOneWidget);
  });
}
