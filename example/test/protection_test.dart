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

import 'package:approov_http_client_example/shapes/protection.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('v1 is API key only', () {
    final p = Protection.of('/v1/shapes', null);
    expect([p.apiKey, p.approov, p.signature], [true, false, false]);
    expect(p.sentence, 'API key only. Anyone who copies the key can call the API.');
    expect(p.accessibilityLabel, 'Protection: API key on, Approov off, Signature off');
  });

  test('v3 adds Approov', () {
    final p = Protection.of('/v3/shapes', 'valid');
    expect([p.apiKey, p.approov, p.signature], [true, true, false]);
    expect(p.sentence, 'Only the genuine app on a safe device gets a shape.');
  });

  test('v5 before the first shape response', () {
    final p = Protection.of('/v5/shapes', null);
    expect([p.apiKey, p.approov, p.signature], [true, true, false]);
    expect(p.sentence, 'The API also checks request signatures when message signing is on.');
  });

  test('v5 with a valid install signature fills Signature', () {
    final p = Protection.of('/v5/shapes', 'valid');
    expect([p.apiKey, p.approov, p.signature], [true, true, true]);
    expect(p.sentence, 'Each request is also signed by this app install.');
    expect(p.accessibilityLabel, 'Protection: API key on, Approov on, Signature on');
  });

  test('v5 with signing not required', () {
    final p = Protection.of('/v5/shapes', 'not_required');
    expect([p.apiKey, p.approov, p.signature], [true, true, false]);
    expect(p.sentence, 'Message signing is off for this app, so its requests are not signed.');
  });

  test('any other path hides the meter', () {
    final p = Protection.of('/v2/shapes', null);
    expect(p.isKnown, isFalse);
  });
}
