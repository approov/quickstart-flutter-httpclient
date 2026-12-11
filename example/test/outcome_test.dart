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

import 'package:approov_http_client_example/shapes/outcome.dart';
import 'package:flutter_test/flutter_test.dart';

import 'approov_exceptions.dart';

void main() {
  group('response', () {
    test('hello 200 is Connected', () {
      final o = Outcome.fromResponse(hello: true, status: 200, body: 'Hello, World!');
      expect(o.graphic, Graphic.hello);
      expect(o.pill, '200');
      expect(o.tone, Tone.ok);
      expect(o.title, 'Connected');
      expect(o.body, 'The app reached shapes.approov.io.');
      expect(o.logLine('/hello'), 'Shapes GET /hello 200 - -');
    });

    test('shape 200 shows the shape name and the status as sent', () {
      final o = Outcome.fromResponse(
          hello: false, status: 200, body: '{"shape":"Circle","status":"Circle (approoved and api key valid)"}');
      expect(o.graphic, Graphic.circle);
      expect(o.title, 'Circle');
      expect(o.body, 'Circle (approoved and api key valid)');
      expect(o.isShape, isTrue);
      expect(o.installSignature, isNull);
    });

    test('shape 200 reads message_signature.install and the request ID header', () {
      final o = Outcome.fromResponse(
          hello: false,
          status: 200,
          body: '{"shape":"triangle","status":"ok","message_signature":{"install":"valid"}}',
          requestIdHeader: 'abc-123');
      expect(o.graphic, Graphic.triangle);
      expect(o.installSignature, 'valid');
      expect(o.requestId, 'abc-123');
    });

    test('unknown shape shows the value as sent', () {
      final o = Outcome.fromResponse(hello: false, status: 200, body: '{"shape":"Hexagon","status":"x"}');
      expect(o.graphic, Graphic.idle);
      expect(o.title, 'Hexagon');
      expect(o.body, 'Unknown shape');
      expect(o.pill, '200');
    });

    test('4xx with error object uses reason, code, hint and request ID', () {
      final o = Outcome.fromResponse(
          hello: false,
          status: 400,
          body: '{"status":"missing approov token","error":{"stage":"approov_token","code":"token_missing",'
              '"reason":"the request has no Approov-Token header","hint":"Add the Approov service layer.",'
              '"request_id":"6e91b433-a320-444d-99fb-31a61410ed39"}}',
          requestIdHeader: 'ignored');
      expect(o.graphic, Graphic.rejected);
      expect(o.pill, '400');
      expect(o.tone, Tone.error);
      expect(o.title, 'The request has no Approov-Token header');
      expect(o.code, 'token_missing');
      expect(o.hint, 'Add the Approov service layer.');
      expect(o.body, isNull);
      expect(o.requestId, '6e91b433-a320-444d-99fb-31a61410ed39');
      expect(o.logLine('/v3/shapes'),
          'Shapes GET /v3/shapes 400 token_missing 6e91b433-a320-444d-99fb-31a61410ed39');
    });

    test('4xx without error object uses status and the generic hint', () {
      final o = Outcome.fromResponse(hello: false, status: 400, body: '{"status":"missing approov token"}');
      expect(o.title, 'missing approov token');
      expect(o.hint,
          'Check that the URL is https://shapes.approov.io and nothing between the app and the API blocks the request.');
      expect(o.code, isNull);
      expect(o.requestId, isNull);
    });

    test('a body that is not JSON counts as having no error', () {
      final o = Outcome.fromResponse(hello: false, status: 404, body: '<html>Not found</html>', requestIdHeader: 'r-1');
      expect(o.title, 'Request rejected');
      expect(o.pill, '404');
      expect(o.requestId, 'r-1');
    });

    test('5xx is The server failed', () {
      final o = Outcome.fromResponse(hello: false, status: 503, body: '');
      expect(o.title, 'The server failed');
      expect(o.hint, 'Try again. If it keeps failing, send the request ID to Approov support.');
      expect(o.tone, Tone.error);
    });
  });

  group('failure', () {
    test('timeout says 15 seconds', () {
      final o = Outcome.fromFailure(TimeoutException('x'));
      expect(o.pill, 'No response');
      expect(o.tone, Tone.network);
      expect(o.graphic, Graphic.offline);
      expect(o.title, "Couldn't reach the server");
      expect(o.body, 'The request timed out after 15 seconds.');
      expect(o.logLine('/v1/shapes'), 'Shapes GET /v1/shapes no-response - -');
    });

    test('socket error shows the platform message', () {
      final o = Outcome.fromFailure(const SocketException("Failed host lookup: 'shapes.approov.io'",
          osError: OSError('No address associated with hostname', 7)));
      expect(o.body, "Failed host lookup: 'shapes.approov.io': No address associated with hostname");
      expect(o.hint,
          'Check that the device is online and the URL is https://shapes.approov.io. A proxy can also cause this.');
    });

    test('Approov rejection shows the ARC and reasons', () {
      final o = Outcome.fromFailure(ApproovRejectionException('Approov token fetch rejected', '1234ABCD', 'rooted'));
      expect(o.pill, 'Not sent');
      expect(o.tone, Tone.error);
      expect(o.title, "The device failed Approov's checks");
      expect(o.body, 'Approov token fetch rejected');
      expect(o.hint, 'ARC: 1234ABCD. Rejection reasons: rooted. Send the ARC to Approov support to find out why.');
      expect(o.logLine('/v3/shapes'), 'Shapes GET /v3/shapes not-sent - -');
    });

    test('Approov rejection without reasons leaves them out', () {
      final o = Outcome.fromFailure(ApproovRejectionException('rejected', 'ABCD', ''));
      expect(o.hint, 'ARC: ABCD. Send the ARC to Approov support to find out why.');
    });

    test('Approov network error', () {
      final o = Outcome.fromFailure(ApproovNetworkException('Approov token fetch for shapes.approov.io: NO_NETWORK'));
      expect(o.pill, 'Not sent');
      expect(o.tone, Tone.network);
      expect(o.graphic, Graphic.offline);
      expect(o.title, "Approov couldn't reach its service");
      expect(o.body, 'Approov token fetch for shapes.approov.io: NO_NETWORK');
      expect(o.hint, 'Check that the device is online, then try again.');
    });

    test('other Approov error is a set-up problem', () {
      final o = Outcome.fromFailure(ApproovException('ApproovService has not been initialized'));
      expect(o.title, "Approov isn't set up correctly");
      expect(o.body, 'ApproovService has not been initialized');
      expect(o.hint, startsWith("Check the Approov setup steps in this quickstart's README"));
    });

    test('TLS failure through the Approov client is pinning', () {
      const e = HandshakeException('Handshake error in client', OSError('CERTIFICATE_VERIFY_FAILED', 0));
      final o = Outcome.fromFailure(e, approovClient: true);
      expect(o.pill, 'Not sent');
      expect(o.title, "The connection failed Approov's pinning check");
      expect(o.body, 'Handshake error in client: CERTIFICATE_VERIFY_FAILED');
      expect(o.hint, startsWith('A proxy such as Charles or mitmproxy'));
    });

    test('TLS failure without Approov is no response', () {
      const e = HandshakeException('Handshake error in client', OSError('CERTIFICATE_VERIFY_FAILED', 0));
      final o = Outcome.fromFailure(e);
      expect(o.pill, 'No response');
      expect(o.body, 'Handshake error in client: CERTIFICATE_VERIFY_FAILED');
    });
  });

  test('pathOf drops a trailing slash', () {
    expect(pathOf('https://shapes.approov.io/v3/shapes/'), '/v3/shapes');
    expect(pathOf('https://shapes.approov.io/v1/shapes'), '/v1/shapes');
    expect(pathOf('https://shapes.approov.io'), '/');
  });
}
