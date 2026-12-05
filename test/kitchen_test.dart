import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:echo/content/recipes.dart';
import 'package:echo/l10n/strings.dart';
import 'package:echo/state/session.dart';
import 'package:echo/state/session_scope.dart';
import 'package:echo/ui/screens/tarik_kitchen_screen.dart';
import 'package:echo/ui/theme.dart';

import 'widget_test.dart';

/// Tarik Kitchen has to hold up as a real recipe app.
void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpKitchen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SessionScope(
        session: Session(),
        child: MaterialApp(
          theme: echoTheme(),
          home: const TarikKitchenScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('looks like a recipe app, with nothing about Yegna', (
    tester,
  ) async {
    await pumpKitchen(tester);
    expect(tester.takeException(), isNull); // no overflow
    expect(find.text('Tarik Kitchen'), findsOneWidget);
    expect(find.text(en[K.recipeOfDay]), findsOneWidget);
    expect(find.text('Beyaynetu platter'), findsOneWidget);
    expect(find.textContaining('Yegna'), findsNothing);
    expect(find.textContaining('የኛ'), findsNothing);
    expect(find.textContaining('Hiwot'), findsNothing);
  });

  testWidgets('every recipe opens with ingredients and steps', (tester) async {
    await pumpKitchen(tester);
    for (final recipe in kitchenRecipes) {
      final card = find.text(recipe.name.en).first;
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(find.text(en[K.ingredients]), findsOneWidget, reason: recipe.id);
      expect(find.text(recipe.ingredients.first.en), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('ingredients can be ticked off', (tester) async {
    await pumpKitchen(tester);
    final card = find.text('Shiro wat');
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 cup shiro powder'));
    await tester.pumpAndSettle();
    final text = tester.widget<Text>(find.text('1 cup shiro powder'));
    expect(text.style?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('search and categories filter the recipes', (tester) async {
    await pumpKitchen(tester);
    await tester.enterText(find.byType(TextField), 'coffee');
    await tester.pumpAndSettle();
    expect(find.text('Buna (coffee)'), findsOneWidget);
    expect(find.text('Shiro wat'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text(en[K.noRecipes]), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text(en[K.catBreakfast]));
    await tester.pumpAndSettle();
    expect(find.text('Firfir'), findsOneWidget);
    expect(find.text('Doro wat'), findsNothing);
  });
}
