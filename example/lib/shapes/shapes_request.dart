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

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'outcome.dart';

/// Which button started the request in flight.
enum Pending { hello, shape }

/// The one Shapes API request in flight, and the result of the last one.
///
/// It lives outside the widgets, so a result that arrives while the screen is rebuilt or recreated is kept, and a
/// new screen still sees the request in flight. Taps while a request is in flight are ignored, and nothing is ever
/// retried.
class ShapesRequest extends ChangeNotifier {
  ShapesRequest({
    required this.client,
    required this.helloUrl,
    required this.shapesUrl,
    required this.apiKey,
    required this.quickstartId,
    this.timeout = requestTimeout,
    void Function(String line)? log,
  }) : _log = log ?? debugPrint;

  /// The HTTP client from main.dart: http.Client, or ApproovClient once the tutorial adds Approov.
  final http.Client client;
  final String helloUrl;
  final String shapesUrl;
  final String apiKey;
  final String quickstartId;
  final Duration timeout;
  final void Function(String line) _log;

  Pending? _pending;
  Outcome? _outcome;
  String? _installSignature;

  /// The request in flight, or null.
  Pending? get pending => _pending;

  /// The result of the last request, or null before the first one.
  Outcome? get outcome => _outcome;

  /// message_signature.install from the last 2xx shape response, for the v5 meter.
  String? get installSignature => _installSignature;

  /// The path of the configured shapes URL, for example "/v3/shapes".
  String get shapesPath => pathOf(shapesUrl);

  Future<void> hello() => _send(Pending.hello);

  Future<void> getShape() => _send(Pending.shape);

  Future<void> _send(Pending kind) async {
    if (_pending != null) return;
    _pending = kind;
    notifyListeners();

    final hello = kind == Pending.hello;
    final url = hello ? helloUrl : shapesUrl;
    Outcome result;
    try {
      final response = await client.get(Uri.parse(url), headers: {
        'api-key': apiKey,
        'X-Approov-Quickstart': quickstartId,
      }).timeout(timeout);
      result = Outcome.fromResponse(
        hello: hello,
        status: response.statusCode,
        body: utf8.decode(response.bodyBytes, allowMalformed: true),
        requestIdHeader: response.headers['x-request-id'],
      );
    } catch (e) {
      result = Outcome.fromFailure(e, approovClient: _isApproovClient);
    }

    _log(result.logLine(pathOf(url)));
    if (result.isShape) _installSignature = result.installSignature;
    _outcome = result;
    _pending = null;
    notifyListeners();
  }

  // The app builds before the Approov service layer is added, so it cannot name ApproovClient
  bool get _isApproovClient => client.runtimeType.toString().startsWith('Approov');
}
