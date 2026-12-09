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

// Stand-ins for the exceptions of the Approov service layer, with the same names, fields and toString(), so the
// tests run without the service layer that the tutorial adds.

class ApproovException implements Exception {
  ApproovException(this.cause);

  String? cause;

  @override
  String toString() => 'ApproovException: $cause';
}

class ApproovNetworkException extends ApproovException {
  ApproovNetworkException(super.cause);

  @override
  String toString() => 'ApproovNetworkException: $cause';
}

class ApproovRejectionException extends ApproovException {
  ApproovRejectionException(super.cause, this.arc, this.rejectionReasons);

  String? arc;
  String? rejectionReasons;

  @override
  String toString() => 'ApproovRejectionException: $cause ARC:$arc reasons:$rejectionReasons';
}
