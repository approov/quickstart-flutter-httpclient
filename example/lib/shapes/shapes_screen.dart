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

import 'package:flutter/material.dart';

import 'outcome.dart';
import 'shapes_request.dart';

/// The Shapes app. The request lives outside the widgets, so it survives a rebuild of the screen.
class ShapesApp extends StatelessWidget {
  const ShapesApp({super.key, required this.request});

  final ShapesRequest request;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shapes',
      home: ShapesScreen(request: request),
    );
  }
}

class ShapesScreen extends StatelessWidget {
  const ShapesScreen({super.key, required this.request});

  final ShapesRequest request;

  static const Map<Graphic, String> _images = {
    Graphic.idle: 'images/approov.png',
    Graphic.hello: 'images/hello.png',
    Graphic.circle: 'images/circle.png',
    Graphic.square: 'images/square.png',
    Graphic.triangle: 'images/triangle.png',
    Graphic.rectangle: 'images/rectangle.png',
    Graphic.rejected: 'images/confused.png',
    Graphic.offline: 'images/confused.png',
  };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: request,
      builder: (context, _) {
        final outcome = request.outcome;
        final text = request.pending != null
            ? 'Calling ${request.pending == Pending.hello ? '/hello' : request.shapesPath}…'
            : outcome == null
                ? ''
                : [outcome.pill, outcome.code, outcome.title, outcome.body, outcome.hint, outcome.requestId]
                    .whereType<String>()
                    .join('\n');
        return Scaffold(
          body: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              const Text('Approov Shapes', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w400)),
              Column(
                children: [
                  Image.asset(_images[outcome?.graphic ?? Graphic.idle]!, width: 600, height: 240, fit: BoxFit.contain),
                  Text(text, textAlign: TextAlign.center),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  TextButton(onPressed: request.hello, child: const Text('Hello')),
                  TextButton(onPressed: request.getShape, child: const Text('Shape')),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
