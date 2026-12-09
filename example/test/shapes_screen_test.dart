/*
 * MIT License
 *
 * Copyright (c) 2016-present, CriticalBlue Ltd.
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy of this software and
 * associated documentation files (the "Software"), to deal in the Software without restriction,
 * including without limitation the rights to use, copy, modify, merge, publish, distribute,
 * sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in all copies or
 * substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT
 * NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
 * NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,
 * DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT
 * OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
 */

import 'dart:async';

import 'package:approov_http_client_example/shapes/shapes_request.dart';
import 'package:approov_http_client_example/shapes/shapes_screen.dart';
import 'package:approov_http_client_example/shapes/stage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

ShapesRequest makeRequest(http.Client client, {String shapes = 'https://shapes.approov.io/v3/shapes'}) => ShapesRequest(
      client: client,
      helloUrl: 'https://shapes.approov.io/hello',
      shapesUrl: shapes,
      apiKey: 'key-1',
      quickstartId: 'quickstart-flutter-httpclient',
      log: (_) {},
    );

void main() {
  testWidgets('idle screen shows the header, meter, caption and buttons', (tester) async {
    final request = makeRequest(MockClient((r) async => http.Response('', 200)));
    await tester.pumpWidget(ShapesApp(request: request));

    expect(find.text('Shapes'), findsOneWidget);
    expect(find.text('Flutter · HttpClient'), findsOneWidget);
    expect(find.text('Protection'), findsOneWidget);
    expect(find.text('GET /v3/shapes'), findsOneWidget);
    expect(find.text('Only the genuine app on a safe device gets a shape.'), findsOneWidget);
    expect(find.text('Tap Get shape to call the API'), findsOneWidget);
    expect(find.text('Say hello'), findsOneWidget);
    expect(find.text('Get shape'), findsOneWidget);
    expect(find.bySemanticsLabel('Protection: API key on, Approov on, Signature off'), findsOneWidget);
    expect(find.bySemanticsLabel('No shape yet'), findsOneWidget);
  });

  testWidgets('a rejection shows the card with code, hint and request ID', (tester) async {
    final request = makeRequest(MockClient((r) async => http.Response(
        '{"error":{"code":"token_missing","reason":"the request has no Approov-Token header",'
        '"hint":"Add Approov.","request_id":"6e91b433-a320-444d-99fb-31a61410ed39"}}',
        400)));
    await tester.pumpWidget(ShapesApp(request: request));
    await tester.tap(find.text('Get shape'));
    await tester.pumpAndSettle();

    expect(find.text('400'), findsOneWidget);
    expect(find.text('token_missing'), findsOneWidget);
    expect(find.text('The request has no Approov-Token header'), findsOneWidget);
    expect(find.text('What to check'), findsOneWidget);
    expect(find.text('Request 6e91b433'), findsOneWidget);
    expect(find.bySemanticsLabel('Copy request ID'), findsOneWidget);
    expect(find.bySemanticsLabel('Request rejected'), findsOneWidget);
  });

  testWidgets('a result that arrives while the screen is gone shows on the new screen', (tester) async {
    final reply = Completer<http.Response>();
    var calls = 0;
    final request = makeRequest(MockClient((r) {
      calls++;
      return reply.future;
    }));
    await tester.pumpWidget(ShapesApp(request: request));
    await tester.tap(find.text('Get shape'));
    await tester.pump();
    expect(find.text('Calling /v3/shapes…'), findsOneWidget);

    // The screen goes away mid-request, as when the app is recreated, and a new one is built
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(ShapesApp(request: request));
    expect(find.text('Calling /v3/shapes…'), findsOneWidget);
    await tester.tap(find.text('Get shape'));
    await tester.tap(find.text('Say hello'));
    await tester.pump();
    expect(calls, 1);

    reply.complete(http.Response('{"shape":"Square","status":"Square (approoved)"}', 200));
    await tester.pumpAndSettle();
    expect(find.text('Square'), findsOneWidget);
    expect(find.text('Square (approoved)'), findsOneWidget);
  });

  testWidgets('the spinner turns, and stands still with reduce motion on', (tester) async {
    final reply = Completer<http.Response>();
    final request = makeRequest(MockClient((r) => reply.future));
    await tester.pumpWidget(ShapesApp(request: request));
    await tester.tap(find.text('Say hello'));
    await tester.pump();
    expect(find.descendant(of: find.byType(Spinner), matching: find.byType(RotationTransition)), findsOneWidget);

    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: ShapesApp(request: request),
    ));
    await tester.pump();
    expect(find.byType(Spinner), findsOneWidget);
    expect(find.descendant(of: find.byType(Spinner), matching: find.byType(RotationTransition)), findsNothing);

    reply.complete(http.Response('Hello', 200));
    await tester.pumpAndSettle();
    expect(find.text('Connected'), findsOneWidget);
    expect(find.byType(Spinner), findsNothing);
  });

  testWidgets('the spinner stands still with iOS Reduce Motion on', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final reply = Completer<http.Response>();
    final request = makeRequest(MockClient((r) => reply.future));
    await tester.pumpWidget(ShapesApp(request: request));
    await tester.tap(find.text('Get shape'));
    await tester.pump();
    expect(find.byType(Spinner), findsOneWidget);
    expect(find.descendant(of: find.byType(Spinner), matching: find.byType(RotationTransition)), findsNothing);

    reply.complete(http.Response('{"shape":"Circle","status":"ok"}', 200));
    await tester.pumpAndSettle();
    expect(find.text('Circle'), findsOneWidget);
  });
}
