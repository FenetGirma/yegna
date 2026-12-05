import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:echo/content/young_women.dart';
import 'package:echo/state/session.dart';
import 'package:echo/state/session_scope.dart';
import 'package:echo/ui/screens/adult_shelf_screen.dart';
import 'package:echo/ui/theme.dart';

import 'widget_test.dart' show loadAppFonts;

/// The live shelf has one playable story today; these check the swipeable
/// layout that kicks in once there are more.
void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpFeatured(WidgetTester tester, int count) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SessionScope(
        session: Session(),
        child: MaterialApp(
          theme: echoTheme(),
          home: Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                FeaturedStories(
                  stories: [for (var i = 0; i < count; i++) youngWomenStory],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('one story is a single card: nothing to swipe', (tester) async {
    await pumpFeatured(tester, 1);
    expect(find.byType(PageView), findsNothing);
    expect(find.text("Hiwot's new love"), findsOneWidget);
  });

  testWidgets('several stories swipe, with a peek of the next card', (
    tester,
  ) async {
    await pumpFeatured(tester, 3);
    expect(tester.takeException(), isNull); // no overflow
    final pageView = find.byType(PageView);
    expect(pageView, findsOneWidget);

    // Each card takes 88% of the row, so the next one peeks in.
    final controller = tester.widget<PageView>(pageView).controller!;
    expect(controller.viewportFraction, closeTo(0.88, 0.001));

    await tester.drag(pageView, const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(controller.page, closeTo(1, 0.01));
  });
}
