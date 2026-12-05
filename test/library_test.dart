import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:echo/ask/library_api.dart';
import 'package:echo/l10n/lang.dart';
import 'package:echo/l10n/strings.dart';
import 'package:echo/state/session.dart';
import 'package:echo/state/session_scope.dart';
import 'package:echo/ui/screens/library_screen.dart';
import 'package:echo/ui/theme.dart';

import 'widget_test.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpLibrary(
    WidgetTester tester,
    http.Client client, {
    Lang lang = Lang.en,
  }) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SessionScope(
        session: Session()..setLang(lang),
        child: MaterialApp(
          theme: echoTheme(),
          home: LibraryScreen(api: LibraryApi(client: client)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final docs = [
    {
      'id': 'a1',
      'kind': 'law',
      'year': 2004,
      'pages': 282,
      'sizeBytes': 1142301,
      'source': 'Proclamation No. 414/2004',
      'url': '/api/library/a1/file',
      'title': {'en': 'Criminal Code of Ethiopia', 'am': 'የኢትዮጵያ የወንጀል ሕግ'},
      'description': {'en': 'The full Criminal Code.'},
    },
    {
      'id': 'b2',
      'kind': 'report',
      'year': 2025,
      'pages': 17,
      'sizeBytes': 888160,
      'source': 'ACAPS',
      'url': '/api/library/b2/file',
      'title': {'en': 'GBV in Ethiopia (2024 review)'},
      'description': {'en': 'Drivers and forms of GBV.'},
    },
  ];

  testWidgets('laws and reports are listed in sections', (tester) async {
    await pumpLibrary(
      tester,
      MockClient(
        (_) async => http.Response.bytes(
          utf8.encode(jsonEncode(docs)),
          200,
          headers: {'content-type': 'application/json'},
        ),
      ),
    );
    expect(find.text(en[K.libraryLaws]), findsOneWidget);
    expect(find.text(en[K.libraryReports]), findsOneWidget);
    expect(find.text('Criminal Code of Ethiopia'), findsOneWidget);
    expect(find.text('282 pages · 1.1 MB'), findsOneWidget);
    expect(find.text('GBV in Ethiopia (2024 review)'), findsOneWidget);
    expect(tester.takeException(), isNull); // no overflow
  });

  testWidgets('titles follow the app language, falling back to English', (
    tester,
  ) async {
    await pumpLibrary(
      tester,
      MockClient(
        (_) async => http.Response.bytes(
          utf8.encode(jsonEncode(docs)),
          200,
          headers: {'content-type': 'application/json'},
        ),
      ),
      lang: Lang.am,
    );
    expect(find.text('የኢትዮጵያ የወንጀል ሕግ'), findsOneWidget);
    expect(find.text('GBV in Ethiopia (2024 review)'), findsOneWidget);
  });

  testWidgets('server down: error box, then retry works', (tester) async {
    var calls = 0;
    await pumpLibrary(
      tester,
      MockClient((_) async {
        calls++;
        return calls == 1
            ? http.Response('', 500)
            : http.Response.bytes(
                utf8.encode(jsonEncode(docs)),
                200,
                headers: {'content-type': 'application/json'},
              );
      }),
    );
    expect(find.text(en[K.libraryError]), findsOneWidget);
    await tester.tap(find.text(en[K.libraryRetry]));
    await tester.pumpAndSettle();
    expect(find.text('Criminal Code of Ethiopia'), findsOneWidget);
  });
}
