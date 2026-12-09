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

/// The checks a request to the shapes URL faces or passed. The level comes from the URL path, so changing
/// API_VERSION in main.dart, as the tutorial does, updates the meter. [sentence] is null for a path that is not
/// v1, v3 or v5.
class Protection {
  const Protection(this.apiKey, this.approov, this.signature, this.sentence);

  final bool apiKey;
  final bool approov;
  final bool signature;
  final String? sentence;

  bool get isKnown => sentence != null;

  /// The one label screen readers hear, for example "Protection: API key on, Approov on, Signature off".
  String get accessibilityLabel =>
      'Protection: API key ${_onOff(apiKey)}, Approov ${_onOff(approov)}, Signature ${_onOff(signature)}';

  /// The level for [path] (without a trailing slash). [installSignature] is message_signature.install from the
  /// last shape response: v5 shows a signature only after the API said it checked a valid one.
  static Protection of(String path, String? installSignature) => switch (path) {
        '/v1/shapes' => const Protection(true, false, false, 'API key only. Anyone who copies the key can call the API.'),
        '/v3/shapes' => const Protection(true, true, false, 'Only the genuine app on a safe device gets a shape.'),
        '/v5/shapes' => switch (installSignature) {
            'valid' => const Protection(true, true, true, 'Each request is also signed by this app install.'),
            'not_required' => const Protection(
                true, true, false, 'Message signing is off for this app, so its requests are not signed.'),
            _ => const Protection(
                true, true, false, 'The API also checks request signatures when message signing is on.'),
          },
        _ => const Protection(false, false, false, null),
      };

  static String _onOff(bool on) => on ? 'on' : 'off';
}
