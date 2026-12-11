/*
 * MIT License
 *
 * Copyright (c) 2016-present, CriticalBlue Ltd.
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy of this software and
 * associated documentation files (the "Software"), to deal in the Software without restriction,
 * including without limitation the rights to use, copy, modify, merge, publish, distribute,
 * sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in all copies or
 * substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT
 * NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
 * NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,
 * DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT
 * OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
 */

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'outcome.dart';
import 'shapes_theme.dart';

/// The accessible name of each stage graphic.
String stageLabel(Graphic graphic, String? shapeName) => switch (graphic) {
      Graphic.idle => shapeName ?? 'No shape yet',
      Graphic.hello => 'Connected',
      Graphic.circle || Graphic.square || Graphic.triangle || Graphic.rectangle => shapeName ?? graphic.name,
      Graphic.rejected => 'Request rejected',
      Graphic.offline => 'No response',
    };

/// Whether to leave out motion. Android's "Remove animations" sets disableAnimations; iOS Reduce Motion sets the
/// reduceMotion accessibility feature, which MediaQuery does not carry.
bool reduceMotionOf(BuildContext context) =>
    MediaQuery.of(context).disableAnimations ||
    View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;

/// Draws a stage graphic from the shapes in the spec, on their 160 x 160 grid, with the theme's colours.
class StagePainter extends CustomPainter {
  StagePainter(this.graphic, this.colors);

  final Graphic graphic;
  final ShapesColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width, size.height) / 160;
    canvas.save();
    canvas.translate((size.width - 160 * scale) / 2, (size.height - 160 * scale) / 2);
    canvas.scale(scale);
    final fill = Paint()..style = PaintingStyle.fill;
    switch (graphic) {
      case Graphic.circle:
        canvas.drawCircle(const Offset(80, 80), 72, fill..color = colors.shapeCircle);
      case Graphic.square:
        canvas.drawRRect(_rrect(12, 12, 136, 136, 24), fill..color = colors.shapeSquare);
      case Graphic.rectangle:
        canvas.drawRRect(_rrect(4, 38, 152, 84, 18), fill..color = colors.shapeRectangle);
      case Graphic.triangle:
        final path = Path()
          ..moveTo(80, 18)
          ..lineTo(148, 136)
          ..lineTo(12, 136)
          ..close();
        canvas.drawPath(path, fill..color = colors.shapeTriangle);
        canvas.drawPath(path, _stroke(colors.shapeTriangle, 16));
      case Graphic.hello:
        canvas.drawCircle(const Offset(80, 80), 66, _stroke(colors.markOk, 8));
        canvas.drawPath(
            Path()
              ..moveTo(52, 82)
              ..lineTo(72, 102)
              ..lineTo(110, 62),
            _stroke(colors.markOk, 10));
      case Graphic.idle:
        _outline(canvas);
      case Graphic.rejected:
        _outline(canvas);
        canvas.drawPath(
            Path()
              ..moveTo(58, 58)
              ..lineTo(102, 102)
              ..moveTo(102, 58)
              ..lineTo(58, 102),
            _stroke(colors.markError, 10));
      case Graphic.offline:
        _outline(canvas);
        canvas.drawLine(const Offset(80, 50), const Offset(80, 92), _stroke(colors.markNetwork, 10));
        canvas.drawCircle(const Offset(80, 112), 6, fill..color = colors.markNetwork);
    }
    canvas.restore();
  }

  // The dashed outline: 4 wide, 12 on and 10 off
  void _outline(Canvas canvas) {
    final paint = _stroke(colors.stageOutline, 4)..strokeCap = StrokeCap.butt;
    final source = Path()..addRRect(_rrect(12, 12, 136, 136, 24));
    for (final metric in source.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 22) {
        canvas.drawPath(metric.extractPath(d, math.min(d + 12, metric.length)), paint);
      }
    }
  }

  static RRect _rrect(double x, double y, double w, double h, double r) =>
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

  static Paint _stroke(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..color = color
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  bool shouldRepaint(StagePainter old) => old.graphic != graphic || old.colors != colors;
}

/// The spinner in a button while its request is in flight: one turn every 0.8 s. With reduce motion on, it is a
/// still ring.
class Spinner extends StatefulWidget {
  const Spinner({super.key, required this.color});

  final Color color;

  @override
  State<Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<Spinner> with SingleTickerProviderStateMixin {
  late final AnimationController _turn =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 800));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = reduceMotionOf(context);
    return SizedBox.square(
      dimension: 16,
      child: still
          ? Opacity(opacity: 0.6, child: CustomPaint(painter: _RingPainter(widget.color, full: true)))
          : RotationTransition(turns: _turn, child: CustomPaint(painter: _RingPainter(widget.color, full: false))),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.color, {required this.full});

  final Color color;
  final bool full;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = color;
    final rect = (Offset.zero & size).deflate(1);
    if (full) {
      canvas.drawOval(rect, paint);
    } else {
      canvas.drawArc(rect, 0, 1.5 * math.pi, false, paint);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.color != color || old.full != full;
}

/// The tick in a filled protection segment, on a 12 x 12 grid.
class TickPainter extends CustomPainter {
  TickPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 12;
    canvas.drawPath(
      Path()
        ..moveTo(2 * k, 6 * k)
        ..lineTo(4.5 * k, 8.5 * k)
        ..lineTo(10 * k, 3 * k),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = color
        ..strokeWidth = 2.2 * k
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(TickPainter old) => old.color != color;
}
