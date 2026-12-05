import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:echo/ask/chat_api.dart';
import 'package:echo/content/law_questions.dart';
import 'package:echo/l10n/lang.dart';
import 'package:echo/l10n/strings.dart';
import 'package:echo/state/session.dart';
import 'package:echo/state/session_scope.dart';
import 'package:echo/ui/screens/ask_screen.dart';
import 'package:echo/ui/theme.dart';

import 'widget_test.dart';

/// Ask tab: the legal assistant (AI) part, with a fake backend.
void main() {
  setUpAll(loadAppFonts);

  Future<List<http.Request>> pumpAsk(
    WidgetTester tester,
    Map<String, dynamic> reply,
  ) async {
    final requests = <http.Request>[];
    final client = MockClient((req) async {
      requests.add(req);
      if (req.method == 'DELETE') return http.Response('', 204);
      return http.Response.bytes(
        utf8.encode(jsonEncode(reply)),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final session = Session()..setLang(Lang.en);
    await tester.pumpWidget(
      SessionScope(
        session: session,
        child: MaterialApp(
          theme: echoTheme(),
          home: AskScreen(api: ChatApi(client: client)),
        ),
      ),
    );
    return requests;
  }

  testWidgets('a prevention question gets a cited AI answer', (tester) async {
    final requests = await pumpAsk(tester, {
      'sessionId': 'abc12345',
      'language': 'en',
      'answer': 'Yes. Marriage below 18 is prohibited.',
      'citations': [
        {'law': 'Revised Family Code', 'article': '7'},
      ],
      'isEmergency': false,
    });

    // Common questions show first; the prevention questions are one tap away.
    expect(find.text(lawQuestions.first.en), findsNothing);
    await tester.tap(find.text(en[K.askTabLaw]));
    await tester.pumpAndSettle();

    final q = find.text(lawQuestions.first.en);
    await tester.scrollUntilVisible(
      q,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(q);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(jsonDecode(requests.single.body)['message'], lawQuestions.first.en);
    expect(find.text('Yes. Marriage below 18 is prohibited.'), findsOneWidget);
    expect(find.text('Revised Family Code · 7'), findsOneWidget);
    expect(find.text(en[K.askAiBadge]), findsOneWidget);
    // Asked once: it leaves the list of suggestions.
    expect(find.text(lawQuestions.first.en), findsOneWidget);
  });

  testWidgets('more questions in a sheet; delete the chat', (tester) async {
    await pumpAsk(tester, {
      'sessionId': 'abc12345',
      'language': 'en',
      'answer': 'Yes.',
      'citations': [],
      'isEmergency': false,
    });
    const first = 'Is it normal for a partner to check my phone?';
    const second = 'How do I know if my relationship is healthy?';

    await tester.tap(find.text(first));
    await tester.pumpAndSettle();
    // Once asked: only the conversation; the cards and greeting are gone.
    expect(find.text(en[K.askHello]), findsNothing);
    expect(find.text(second), findsNothing);

    await tester.tap(find.text(en[K.askMore]));
    await tester.pumpAndSettle();
    expect(find.text(first), findsOneWidget); // only in the conversation
    await tester.tap(find.text(second));
    await tester.pumpAndSettle();
    expect(find.text(second), findsOneWidget); // sheet closed, now asked
    expect(find.text(en[K.askTeamBadge]), findsNWidgets(2));

    final delete = find.text(en[K.askClear]);
    await tester.ensureVisible(delete);
    await tester.pumpAndSettle();
    await tester.tap(delete);
    await tester.pumpAndSettle();
    expect(find.text(en[K.askHello]), findsOneWidget);
    expect(find.text(en[K.askTeamBadge]), findsNothing);
    expect(find.text(first), findsOneWidget); // a card again
  });

  testWidgets('typed question; an urgent answer shows the safety box', (
    tester,
  ) async {
    await pumpAsk(tester, {
      'sessionId': 'abc12345',
      'language': 'en',
      'answer': 'Domestic violence is a crime.',
      'citations': [],
      'isEmergency': true,
    });

    await tester.enterText(
      find.byType(TextField),
      'My husband is hitting me right now',
    );
    await tester.pump();
    await tester.tap(find.byTooltip(en[K.askSend]));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('My husband is hitting me right now'), findsOneWidget);
    expect(find.text(en[K.askSafety]), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
