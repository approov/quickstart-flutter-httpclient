/*
 * Copyright (c) 2026 Approov Ltd.
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated
 * documentation files (the "Software"), to deal in the Software without restriction, including without limitation the
 * rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to
 * permit persons to whom the Software is furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in all copies or substantial portions of the
 * Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE
 * WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
 * COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
 * OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
 */

import 'dart:async';
import 'dart:io';

import 'package:approov_http_client_example/shapes/shapes_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// Named like the service layer's client, so the request treats it as one
class ApproovClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async =>
      throw const HandshakeException('Handshake error in client', OSError('CERTIFICATE_VERIFY_FAILED', 0));
}

ShapesRequest makeRequest(http.Client client, List<String> log, {String shapes = 'https://shapes.approov.io/v5/shapes'}) =>
    ShapesRequest(
      client: client,
      helloUrl: 'https://shapes.approov.io/hello',
      shapesUrl: shapes,
      apiKey: 'key-1',
      quickstartId: 'quickstart-flutter-httpclient',
      log: log.add,
    );

void main() {
  test('hello and shape send the API key and the quickstart header', () async {
    final seen = <http.Request>[];
    final client = MockClient((request) async {
      seen.add(request);
      return request.url.path == '/hello'
          ? http.Response('Hello, World!', 200)
          : http.Response('{"shape":"Square","status":"ok"}', 200, headers: {'x-request-id': 'id-1'});
    });
    final log = <String>[];
    final request = makeRequest(client, log);

    await request.hello();
    expect(request.outcome!.title, 'Connected');
    await request.getShape();
    expect(request.outcome!.title, 'Square');

    expect(seen.map((r) => r.url.toString()),
        ['https://shapes.approov.io/hello', 'https://shapes.approov.io/v5/shapes']);
    for (final r in seen) {
      expect(r.headers['api-key'], 'key-1');
      expect(r.headers['X-Approov-Quickstart'], 'quickstart-flutter-httpclient');
    }
    expect(log, ['Shapes GET /hello 200 - -', 'Shapes GET /v5/shapes 200 - id-1']);
  });

  test('one request at a time: taps while a request is in flight are ignored', () async {
    var calls = 0;
    final reply = Completer<http.Response>();
    final client = MockClient((request) {
      calls++;
      return reply.future;
    });
    final log = <String>[];
    final request = makeRequest(client, log);

    final first = request.getShape();
    expect(request.pending, Pending.shape);
    await request.hello();
    await request.getShape();
    for (var i = 0; i < 10; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(calls, 1);

    reply.complete(http.Response('{"shape":"Circle","status":"ok"}', 200));
    await first;
    expect(request.pending, isNull);
    expect(request.outcome!.title, 'Circle');
    expect(log, hasLength(1));
  });

  testWidgets('a request that does not answer times out after 15 seconds', (tester) async {
    final client = MockClient((request) => Completer<http.Response>().future);
    final log = <String>[];
    final request = makeRequest(client, log, shapes: 'https://shapes.approov.io/v1/shapes');

    unawaited(request.getShape());
    await tester.pump(const Duration(seconds: 14));
    expect(request.pending, Pending.shape);
    await tester.pump(const Duration(seconds: 1));
    expect(request.pending, isNull);
    expect(request.outcome!.pill, 'No response');
    expect(request.outcome!.body, 'The request timed out after 15 seconds.');
    expect(log, ['Shapes GET /v1/shapes no-response - -']);
  });

  test('install signature comes from 2xx shape responses only', () async {
    var reply = http.Response('{"shape":"Circle","status":"ok","message_signature":{"install":"valid"}}', 200);
    final client = MockClient((request) async => reply);
    final request = makeRequest(client, <String>[]);

    await request.getShape();
    expect(request.installSignature, 'valid');

    reply = http.Response('{"error":{"code":"signature_invalid","reason":"bad"}}', 400);
    await request.getShape();
    expect(request.installSignature, 'valid');

    reply = http.Response('Hello', 200);
    await request.hello();
    expect(request.installSignature, 'valid');

    reply = http.Response('{"shape":"Circle","status":"ok","message_signature":{"install":"not_required"}}', 200);
    await request.getShape();
    expect(request.installSignature, 'not_required');
  });

  test('a TLS failure through an Approov client is the pinning card', () async {
    final log = <String>[];
    final request = makeRequest(ApproovClient(), log);
    await request.getShape();
    expect(request.outcome!.title, "The connection failed Approov's pinning check");
    expect(log, ['Shapes GET /v5/shapes not-sent - -']);
  });
}
