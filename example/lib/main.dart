/*
 * Copyright (c) 2025 Approov Ltd.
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

// The tutorial names below are kept as they are in the README
// ignore_for_file: constant_identifier_names

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'shapes/shapes_request.dart';
import 'shapes/shapes_screen.dart';

// *** STEP 4: UNCOMMENT THE LINE BELOW TO ADD APPROOV ***
//import 'package:approov_service_flutter_httpclient/approov_service_flutter_httpclient.dart';

// *** STEP 5: UNCOMMENT THE LINE BELOW TO USE kDebugMode ***
//import 'package:flutter/foundation.dart';

// STEP 7: change v1 to v3. STEP 8: change v3 to v5. STEP 9: change back to v1.
const String API_VERSION = 'v1';

// Endpoint URLs to be used
const String HELLO_URL = "https://shapes.approov.io/hello";
const String SHAPE_URL = "https://shapes.approov.io/$API_VERSION/shapes";

// Sent as X-Approov-Quickstart on every request, so the Shapes API can count each quickstart
const String QUICKSTART_ID = "quickstart-flutter-httpclient";

// STEP 9: replace the API key with shapes_api_key_placeholder
const API_KEY = "yXClypapWNHIifHUWmBIyPFAm";

// *** STEP 6: COMMENT OUT THE LINE BELOW ***
final http.Client _client = http.Client();

// *** STEP 6: UNCOMMENT THE LINE BELOW TO SEND REQUESTS THROUGH APPROOV ***
//final http.Client _client = ApproovClient();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Keep the await: initialize resets the settings, so the lines below must run after it.
  // *** STEP 4: UNCOMMENT THE LINE BELOW AND ADD YOUR CONFIG STRING ***
  //await ApproovService.initialize('<enter-your-config-string-here>');

  // *** STEP 5: UNCOMMENT THE LINES BELOW AND ADD YOUR DEV KEY ***
  //if (kDebugMode) {
  //  await ApproovService.setDevKey('<enter-your-dev-key-here>');
  //}

  // *** STEP 8: UNCOMMENT THE LINE BELOW TO SIGN EACH REQUEST ***
  //ApproovService.setServiceMutator(ApproovDefaultMessageSigning.combined());

  // *** STEP 9: UNCOMMENT THE LINE BELOW TO PROTECT THE API KEY ***
  //ApproovService.addSubstitutionHeader("api-key", null);

  // execute the main function of the app
  runApp(ShapesApp(
    request: ShapesRequest(
      client: _client,
      helloUrl: HELLO_URL,
      shapesUrl: SHAPE_URL,
      apiKey: API_KEY,
      quickstartId: QUICKSTART_ID,
    ),
  ));
}
