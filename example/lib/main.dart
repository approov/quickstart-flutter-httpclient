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

// *** UNCOMMENT THE LINE BELOW FOR APPROOV ***
//import 'package:approov_service_flutter_httpclient/approov_service_flutter_httpclient.dart';

// Shapes API v1 is protected by an API key only - this is used initially and for SECRETS PROTECTION
// v3 is protected by an API key and an Approov token - use this for API PROTECTION
// v5 also checks the request's message signature - use this for API PROTECTION with message signing
const String API_VERSION = 'v1';

// Endpoint URLs to be used
const String HELLO_URL = "https://shapes.approov.io/hello";
const String SHAPE_URL = "https://shapes.approov.io/$API_VERSION/shapes";

// Sent as X-Approov-Quickstart on every request, so the Shapes API can count each quickstart
const String QUICKSTART_ID = "quickstart-flutter-httpclient";

// API key 'yXClypapWNHIifHUWmBIyPFAm' used to protect the shapes endpoint. Change this to 'shapes_api_key_placeholder' when
// using SECRETS PROTECTION
const API_KEY = "yXClypapWNHIifHUWmBIyPFAm";

// *** COMMENT THE LINE BELOW FOR APPROOV ***
final http.Client _client = http.Client();

// *** UNCOMMENT THE LINE BELOW FOR APPROOV ***
//final http.Client _client = ApproovClient();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // *** UNCOMMENT THE LINE BELOW FOR APPROOV ***
  // Wait for initialization to complete before any other ApproovService call. A successful
  // initialization resets the service configuration, so a call made before it completes is lost.
  //await ApproovService.initialize('<enter-your-config-string-here>');

  // *** UNCOMMENT THE LINE BELOW FOR APPROOV USING SECRETS PROTECTION ***
  //ApproovService.addSubstitutionHeader("api-key", null);

  // *** UNCOMMENT THE LINE BELOW FOR APPROOV USING MESSAGE SIGNING ***
  //ApproovService.setServiceMutator(ApproovDefaultMessageSigning.combined());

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
