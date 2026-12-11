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

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import 'outcome.dart';
import 'protection.dart';
import 'shapes_request.dart';
import 'shapes_theme.dart';
import 'stage.dart';

/// The language and HTTP client under the title.
const String subtitle = 'Flutter · HttpClient';

/// The Shapes app: one screen, light and dark from the system setting.
///
/// The request lives outside the widgets, so it survives when the screen is rebuilt or recreated.
class ShapesApp extends StatelessWidget {
  const ShapesApp({super.key, required this.request});

  final ShapesRequest request;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shapes',
      debugShowCheckedModeBanner: false,
      theme: shapesTheme(Brightness.light),
      darkTheme: shapesTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: ShapesScreen(request: request),
    );
  }
}

class ShapesScreen extends StatefulWidget {
  const ShapesScreen({super.key, required this.request});

  final ShapesRequest request;

  @override
  State<ShapesScreen> createState() => _ShapesScreenState();
}

class _ShapesScreenState extends State<ShapesScreen> {
  Outcome? _shown;

  @override
  void initState() {
    super.initState();
    _shown = widget.request.outcome;
    widget.request.addListener(_changed);
  }

  @override
  void didUpdateWidget(ShapesScreen old) {
    super.didUpdateWidget(old);
    if (old.request != widget.request) {
      old.request.removeListener(_changed);
      widget.request.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.request.removeListener(_changed);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Phones are portrait only; tablets show a centred column in any orientation
    final phone = MediaQuery.sizeOf(context).shortestSide < 600;
    SystemChrome.setPreferredOrientations(phone ? [DeviceOrientation.portraitUp] : const []);
  }

  void _changed() {
    final outcome = widget.request.outcome;
    if (outcome != null && !identical(outcome, _shown) && defaultTargetPlatform == TargetPlatform.iOS) {
      // Android reads the card as a live region; iOS needs an announcement
      SemanticsService.announce('${outcome.pill}. ${outcome.title}', TextDirection.ltr);
    }
    setState(() => _shown = outcome);
  }

  @override
  Widget build(BuildContext context) {
    final c = ShapesColors.of(context);
    final request = widget.request;
    final outcome = request.outcome;
    final pending = request.pending;
    final protection = Protection.of(request.shapesPath, request.installSignature);
    final dark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: c.canvas,
      ),
      child: Scaffold(
        backgroundColor: c.canvas,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Space.s5, Space.s5, Space.s5, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(header: true, child: Text('Shapes', style: TextStyles.title.copyWith(color: c.ink))),
                        const SizedBox(height: Space.s1),
                        Text(subtitle, style: TextStyles.subtitle.copyWith(color: c.inkMuted)),
                        const SizedBox(height: Space.s4),
                        _Meter(protection: protection, path: request.shapesPath),
                      ],
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(builder: (context, box) {
                      final caption = pending != null
                          ? 'Calling ${pending == Pending.hello ? pathOf(request.helloUrl) : request.shapesPath}…'
                          : outcome == null
                              ? 'Tap Get shape to call the API'
                              : null;
                      final captionRoom = caption == null ? 0.0 : Space.s3 + 18 * MediaQuery.textScalerOf(context).scale(1);
                      final stageMinRoom = Space.s6 + Space.stageMin + Space.s4 + captionRoom;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _Stage(
                              graphic: pending != null ? Graphic.idle : outcome?.graphic ?? Graphic.idle,
                              label: _stageName(pending, outcome),
                              caption: caption,
                              captionRoom: captionRoom,
                              animationKey: pending != null ? null : outcome,
                            ),
                          ),
                          if (outcome != null)
                            ConstrainedBox(
                              constraints: BoxConstraints(maxHeight: math.max(0, box.maxHeight - stageMinRoom)),
                              child: _ResultCard(outcome: outcome),
                            ),
                        ],
                      );
                    }),
                  ),
                  _ActionBar(request: request),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _stageName(Pending? pending, Outcome? outcome) {
    if (pending != null || outcome == null) return 'No shape yet';
    if (outcome.graphic == Graphic.idle) return 'Unknown shape';
    if (outcome.isShape) return outcome.title;
    return stageLabel(outcome.graphic, null);
  }
}

/// The protection meter: API key, Approov and Signature, the sentence under them and the endpoint path.
class _Meter extends StatelessWidget {
  const _Meter({required this.protection, required this.path});

  final Protection protection;
  final String path;

  @override
  Widget build(BuildContext context) {
    final c = ShapesColors.of(context);
    const full = Radius.circular(999);
    const inner = Radius.circular(4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          label: protection.isKnown ? protection.accessibilityLabel : 'Protection: GET $path',
          excludeSemantics: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text('Protection',
                        style: TextStyles.caption.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: Space.s2),
                  Text('GET $path', style: TextStyles.path.copyWith(color: c.inkFaint), softWrap: false),
                ],
              ),
              if (protection.isKnown) ...[
                const SizedBox(height: Space.s2),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Segment('API key', on: protection.apiKey, radius: const BorderRadius.horizontal(left: full, right: inner)),
                      const SizedBox(width: 4),
                      _Segment('Approov', on: protection.approov, radius: const BorderRadius.all(inner)),
                      const SizedBox(width: 4),
                      _Segment('Signature', on: protection.signature, radius: const BorderRadius.horizontal(left: inner, right: full)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (protection.isKnown) ...[
          const SizedBox(height: Space.s2),
          Text(protection.sentence!, style: TextStyles.caption.copyWith(color: c.inkMuted)),
        ],
      ],
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment(this.label, {required this.on, required this.radius});

  final String label;
  final bool on;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final c = ShapesColors.of(context);
    final color = on ? c.onActionPrimary : c.inkMuted;
    return Expanded(
      child: Container(
        constraints: const BoxConstraints(minHeight: 32),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: on ? c.actionPrimary : c.surfaceSunken,
          borderRadius: radius,
          border: on ? null : Border.all(color: c.line),
        ),
        alignment: Alignment.center,
        child: Text.rich(
          TextSpan(children: [
            if (on)
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: const EdgeInsets.only(right: 5),
                  child: CustomPaint(
                    size: Size.square(12 * MediaQuery.textScalerOf(context).scale(1)),
                    painter: TickPainter(color),
                  ),
                ),
              ),
            TextSpan(text: label),
          ]),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            height: 16 / 13,
            fontWeight: on ? FontWeight.w600 : FontWeight.w400,
            color: color,
          ),
        ),
      ),
    );
  }
}

/// The shape or state graphic, centred in the free space, from 168 down to 88.
class _Stage extends StatelessWidget {
  const _Stage({
    required this.graphic,
    required this.label,
    required this.caption,
    required this.captionRoom,
    required this.animationKey,
  });

  final Graphic graphic;
  final String label;
  final String? caption;
  final double captionRoom;
  final Object? animationKey;

  @override
  Widget build(BuildContext context) {
    final c = ShapesColors.of(context);
    final reduceMotion = reduceMotionOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.s5, Space.s6, Space.s5, Space.s4),
      child: LayoutBuilder(builder: (context, box) {
        final size = (box.maxHeight - captionRoom).clamp(Space.stageMin, Space.stage).toDouble();
        Widget art = Semantics(
          label: label,
          image: true,
          child: CustomPaint(size: Size.square(size), painter: StagePainter(graphic, c)),
        );
        if (animationKey != null) {
          art = TweenAnimationBuilder<double>(
            key: ObjectKey(animationKey),
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            builder: (context, t, child) => Opacity(
              opacity: t,
              child: reduceMotion ? child : Transform.scale(scale: 0.92 + 0.08 * t, child: child),
            ),
            child: art,
          );
        }
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            art,
            if (caption != null) ...[
              const SizedBox(height: Space.s3),
              Text(caption!, textAlign: TextAlign.center, style: TextStyles.caption.copyWith(color: c.inkMuted)),
            ],
          ],
        );
      }),
    );
  }
}

/// What happened on the last request, and on a rejection, what to check next. It scrolls when it is taller than
/// the space left.
class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.outcome});

  final Outcome outcome;

  @override
  Widget build(BuildContext context) {
    final c = ShapesColors.of(context);
    final pillColor = switch (outcome.tone) {
      Tone.ok => c.statusOk,
      Tone.error => c.statusError,
      Tone.network => c.statusNetwork,
    };
    final requestId = outcome.requestId;
    return TweenAnimationBuilder<double>(
      key: ObjectKey(outcome),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 120),
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: Space.s5),
        decoration: BoxDecoration(
          color: c.surface,
          border: Border.all(color: c.line),
          borderRadius: BorderRadius.circular(Space.radiusLg),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Space.radiusLg - 1),
          child: Semantics(
            liveRegion: true,
            container: true,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Space.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: Space.s2,
                    runSpacing: Space.s1,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        constraints: const BoxConstraints(minHeight: 22),
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(color: pillColor, borderRadius: BorderRadius.circular(Space.radiusSm)),
                        child: Text(outcome.pill, softWrap: false, style: TextStyles.pill.copyWith(color: c.onStatus)),
                      ),
                      if (outcome.code != null) Text(outcome.code!, style: TextStyles.code.copyWith(color: c.inkFaint)),
                    ],
                  ),
                  const SizedBox(height: Space.s2),
                  Text(outcome.title, style: TextStyles.cardTitle.copyWith(color: c.ink)),
                  if (outcome.body != null) ...[
                    const SizedBox(height: Space.s2),
                    Text(outcome.body!, style: TextStyles.body.copyWith(color: c.inkMuted)),
                  ],
                  if (outcome.hint != null) ...[
                    const SizedBox(height: Space.s3),
                    Divider(height: 1, thickness: 1, color: c.line),
                    const SizedBox(height: Space.s3),
                    Text('What to check', style: TextStyles.caption.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
                    const SizedBox(height: Space.s1),
                    Text(outcome.hint!, style: TextStyles.body.copyWith(color: c.inkMuted)),
                  ],
                  if (requestId != null) ...[
                    const SizedBox(height: Space.s3 - 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Request ${requestId.length > 8 ? requestId.substring(0, 8) : requestId}',
                            style: TextStyles.code.copyWith(color: c.inkFaint),
                          ),
                        ),
                        _CopyButton(requestId: requestId),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CopyButton extends StatelessWidget {
  const _CopyButton({required this.requestId});

  final String requestId;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: requestId));
    if (!context.mounted) return;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      SemanticsService.announce('Request ID copied', TextDirection.ltr);
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Request ID copied'), duration: Duration(seconds: 2)));
  }

  @override
  Widget build(BuildContext context) {
    final c = ShapesColors.of(context);
    return Semantics(
      button: true,
      label: 'Copy request ID',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: Space.tap,
        child: Center(
          child: Material(
            color: c.surfaceSunken,
            borderRadius: BorderRadius.circular(Space.radiusMd),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _copy(context),
              focusColor: c.focus.withAlpha(0x40),
              child: SizedBox.square(dimension: 36, child: Icon(Icons.copy_outlined, size: 16, color: c.ink)),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Say hello" and "Get shape", pinned to the bottom. Taps while a request is in flight are ignored.
class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.request});

  final ShapesRequest request;

  @override
  Widget build(BuildContext context) {
    // Each button keeps 4 around its face for the focus ring, so the padding and the gap are 4 less
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.s5 - 4, Space.s5 - 4, Space.s5 - 4, Space.s5 - 4),
      child: Row(
        children: [
          Expanded(
            child: _ActionButton(
              label: 'Say hello',
              primary: false,
              busy: request.pending == Pending.hello,
              onTap: request.hello,
            ),
          ),
          const SizedBox(width: Space.s3 - 8),
          Expanded(
            child: _ActionButton(
              label: 'Get shape',
              primary: true,
              busy: request.pending == Pending.shape,
              onTap: request.getShape,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  const _ActionButton({required this.label, required this.primary, required this.busy, required this.onTap});

  final String label;
  final bool primary;
  final bool busy;
  final VoidCallback onTap;

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final c = ShapesColors.of(context);
    final fill = widget.primary ? c.actionPrimary : Colors.transparent;
    final ink = widget.primary ? c.onActionPrimary : c.ink;
    final edge = widget.primary ? c.actionPrimary : c.lineStrong;
    final showRing = _focused && FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return Semantics(
      button: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: Space.button + 8),
        padding: const EdgeInsets.all(2),
        decoration: ShapeDecoration(
          shape: StadiumBorder(side: BorderSide(color: showRing ? c.focus : Colors.transparent, width: 2)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Material(
            color: fill,
            shape: StadiumBorder(side: BorderSide(color: edge, width: Space.stroke)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onTap,
              onFocusChange: (focused) => setState(() => _focused = focused),
              focusColor: Colors.transparent,
              child: Container(
                constraints: const BoxConstraints(minHeight: Space.button),
                padding: const EdgeInsets.symmetric(horizontal: Space.s4, vertical: 4),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.busy) ...[
                      Spinner(color: ink),
                      const SizedBox(width: Space.s2),
                    ],
                    Flexible(
                      child: Text(widget.label,
                          textAlign: TextAlign.center, style: TextStyles.button.copyWith(color: ink)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
