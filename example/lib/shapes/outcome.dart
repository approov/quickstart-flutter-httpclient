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
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Each request gives up after this long and shows "No response".
const Duration requestTimeout = Duration(seconds: 15);

/// The colour of the status pill: 2xx, 4xx and 5xx, or no response.
enum Tone { ok, error, network }

/// The graphic on the stage.
enum Graphic { idle, hello, circle, square, triangle, rectangle, rejected, offline }

const String _hintNoError =
    'Check that the URL is https://shapes.approov.io and nothing between the app and the API blocks the request.';
const String _hintServer = 'Try again. If it keeps failing, send the request ID to Approov support.';
const String _hintNoResponse =
    'Check that the device is online and the URL is https://shapes.approov.io. A proxy can also cause this.';
const String _hintApproovNetwork = 'Check that the device is online, then try again.';
const String _hintPinning =
    "A proxy such as Charles or mitmproxy is intercepting the traffic, or the API's certificate changed. "
    'Turn the proxy off and try again.';
const String _hintSetup =
    "Check the Approov setup steps in this quickstart's README: the config string, and that the SDK starts "
    'before the first request.';

/// What the app shows after one request: the stage graphic and the result card.
///
/// [logStatus] is the HTTP status, or "no-response" or "not-sent", for the log line.
/// [installSignature] is message_signature.install from a shape response, if it had one.
class Outcome {
  const Outcome({
    required this.graphic,
    required this.pill,
    required this.tone,
    required this.title,
    required this.logStatus,
    this.code,
    this.body,
    this.hint,
    this.requestId,
    this.isShape = false,
    this.installSignature,
  });

  final Graphic graphic;
  final String pill;
  final Tone tone;
  final String title;
  final String? code;
  final String? body;
  final String? hint;
  final String? requestId;
  final String logStatus;
  final bool isShape;
  final String? installSignature;

  /// The line developers paste into support tickets, for example
  /// "Shapes GET /v3/shapes 400 token_missing 6e91b433-a320-444d-99fb-31a61410ed39".
  String logLine(String path) => 'Shapes GET $path $logStatus ${code ?? '-'} ${requestId ?? '-'}';

  /// Turns a response from the Shapes API into an outcome. The body is read whatever the status:
  /// shape, status and message_signature on success, and the error object on a rejection.
  factory Outcome.fromResponse({
    required bool hello,
    required int status,
    required String body,
    String? requestIdHeader,
  }) {
    final json = _parseObject(body);
    final error = _object(json?['error']);
    final requestId = _string(error?['request_id']) ??
        ((requestIdHeader?.trim().isNotEmpty ?? false) ? requestIdHeader!.trim() : null);
    final pill = '$status';

    if (status >= 200 && status < 300) {
      if (hello) {
        return Outcome(
          graphic: Graphic.hello,
          pill: pill,
          tone: Tone.ok,
          title: 'Connected',
          body: 'The app reached shapes.approov.io.',
          requestId: requestId,
          logStatus: pill,
        );
      }
      final shape = _string(json?['shape']);
      final install = _string(_object(json?['message_signature'])?['install']);
      final graphic = switch (shape?.toLowerCase()) {
        'circle' => Graphic.circle,
        'square' => Graphic.square,
        'triangle' => Graphic.triangle,
        'rectangle' => Graphic.rectangle,
        _ => null,
      };
      if (graphic != null) {
        return Outcome(
          graphic: graphic,
          pill: pill,
          tone: Tone.ok,
          title: shape!,
          body: _string(json?['status']),
          requestId: requestId,
          logStatus: pill,
          isShape: true,
          installSignature: install,
        );
      }
      return Outcome(
        graphic: Graphic.idle,
        pill: pill,
        tone: Tone.ok,
        title: shape ?? 'Unknown shape',
        body: shape != null ? 'Unknown shape' : null,
        requestId: requestId,
        logStatus: pill,
        isShape: true,
        installSignature: install,
      );
    }

    if (status >= 500) {
      return Outcome(
        graphic: Graphic.rejected,
        pill: pill,
        tone: Tone.error,
        title: 'The server failed',
        code: _string(error?['code']),
        hint: _hintServer,
        requestId: requestId,
        logStatus: pill,
      );
    }

    if (error != null) {
      final reason = _string(error['reason']);
      return Outcome(
        graphic: Graphic.rejected,
        pill: pill,
        tone: Tone.error,
        title: reason != null ? reason[0].toUpperCase() + reason.substring(1) : 'Request rejected',
        code: _string(error['code']),
        hint: _string(error['hint']),
        requestId: requestId,
        logStatus: pill,
      );
    }
    return Outcome(
      graphic: Graphic.rejected,
      pill: pill,
      tone: Tone.error,
      title: _string(json?['status']) ?? 'Request rejected',
      hint: _hintNoError,
      requestId: requestId,
      logStatus: pill,
    );
  }

  /// Turns a request that got no response into an outcome.
  ///
  /// The Approov exceptions are recognised by the name their toString() starts with, so this file builds before
  /// the Approov service layer is added to the app. [approovClient] says whether the request went through an
  /// Approov client: only then is a TLS failure Approov's pinning check, and not a plain TLS error.
  factory Outcome.fromFailure(Object error, {bool approovClient = false}) {
    final text = error.toString();
    if (error is TimeoutException) {
      return _noResponse('The request timed out after ${requestTimeout.inSeconds} seconds.');
    }
    if (text.startsWith('ApproovRejectionException:')) {
      final arc = _field(error, 'arc');
      final reasons = _field(error, 'rejectionReasons');
      final hint = StringBuffer('ARC: ${arc ?? '-'}. ');
      if (reasons != null) hint.write('Rejection reasons: $reasons. ');
      hint.write('Send the ARC to Approov support to find out why.');
      return _notSent(Graphic.rejected, Tone.error, "The device failed Approov's checks", _message(error),
          hint.toString());
    }
    if (text.startsWith('ApproovNetworkException:')) {
      return _notSent(Graphic.offline, Tone.network, "Approov couldn't reach its service", _message(error),
          _hintApproovNetwork);
    }
    if (text.startsWith('ApproovException:')) {
      return _notSent(Graphic.rejected, Tone.error, "Approov isn't set up correctly", _message(error), _hintSetup);
    }
    if (approovClient && error is TlsException) {
      return _notSent(Graphic.rejected, Tone.error, "The connection failed Approov's pinning check", _message(error),
          _hintPinning);
    }
    return _noResponse(_message(error));
  }

  static Outcome _notSent(Graphic graphic, Tone tone, String title, String body, String hint) => Outcome(
        graphic: graphic,
        pill: 'Not sent',
        tone: tone,
        title: title,
        body: body,
        hint: hint,
        logStatus: 'not-sent',
      );

  static Outcome _noResponse(String body) => Outcome(
        graphic: Graphic.offline,
        pill: 'No response',
        tone: Tone.network,
        title: "Couldn't reach the server",
        body: body,
        hint: _hintNoResponse,
        logStatus: 'no-response',
      );
}

/// The path of a URL without a trailing slash, for example "/v3/shapes".
String pathOf(String url) {
  var path = Uri.tryParse(url)?.path ?? '';
  while (path.endsWith('/')) {
    path = path.substring(0, path.length - 1);
  }
  return path.isEmpty ? '/' : path;
}

/// The error message as the platform or the service layer gives it. The Approov exceptions keep it in `cause`.
String _message(Object error) {
  if (error.toString().startsWith('Approov')) {
    final cause = _field(error, 'cause');
    if (cause != null) return cause;
  }
  if (error is TlsException) return _join(error.message, error.osError?.message);
  if (error is SocketException) return _join(error.message, error.osError?.message);
  if (error is http.ClientException) return error.message;
  final text = error.toString();
  return text.isEmpty ? error.runtimeType.toString() : text;
}

String _join(String message, String? os) {
  final parts = [message.trim(), (os ?? '').trim()].where((s) => s.isNotEmpty);
  return parts.isEmpty ? 'The connection failed.' : parts.join(': ');
}

/// Reads a String field of an object that this app cannot name, such as an Approov exception, or null.
String? _field(Object error, String name) {
  try {
    final dynamic e = error;
    final Object? value = switch (name) {
      'cause' => e.cause,
      'arc' => e.arc,
      'rejectionReasons' => e.rejectionReasons,
      _ => null,
    };
    return value is String && value.trim().isNotEmpty ? value.trim() : null;
  } on NoSuchMethodError {
    return null;
  }
}

// A body that is not a JSON object counts as having no error object
Map<String, dynamic>? _parseObject(String body) {
  if (body.trim().isEmpty) return null;
  try {
    return _object(jsonDecode(body));
  } on FormatException {
    return null;
  }
}

Map<String, dynamic>? _object(Object? value) => value is Map<String, dynamic> ? value : null;

String? _string(Object? value) => value is String && value.isNotEmpty ? value : null;
