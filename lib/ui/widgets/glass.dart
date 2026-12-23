import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// Draws the thin light edge that makes a surface look like glass.
class EdgePainter extends CustomPainter {
  const EdgePainter({
    required this.radius,
    required this.top,
    required this.bottom,
  });

  final BorderRadius radius;
  final Color top;
  final Color bottom;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRRect(
      radius.toRRect(rect).deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(EdgePainter old) =>
      old.top != top || old.bottom != bottom || old.radius != radius;
}

/// A translucent surface. Set [blur] only for things that float above other
/// content: blurring is expensive, and over the plain background it would not
/// be visible.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = const BorderRadius.all(Radius.circular(16)),
    this.color,
    this.gloss = 0,
    this.blur = 0,
    this.shadow = true,
    this.edgeTop,
    this.edgeBottom,
  });

  final Widget child;
  final BorderRadius radius;

  /// Defaults to the translucent surface color.
  final Color? color;

  /// Strength of the light shine on the upper half.
  final double gloss;
  final double blur;
  final bool shadow;
  final Color? edgeTop;
  final Color? edgeBottom;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fill = color ?? c.surface.withValues(alpha: c.surfaceOpacity);
    Widget surface = CustomPaint(
      foregroundPainter: EdgePainter(
        radius: radius,
        top: edgeTop ?? c.edgeTop,
        bottom: edgeBottom ?? c.edgeBottom,
      ),
      child: Ink(
        decoration: BoxDecoration(
          color: gloss == 0 ? fill : null,
          borderRadius: radius,
          gradient: gloss == 0
              ? null
              : LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, 0.5],
                  colors: [
                    Color.alphaBlend(
                      Colors.white.withValues(alpha: gloss),
                      fill,
                    ),
                    fill,
                  ],
                ),
        ),
        child: child,
      ),
    );
    surface = Material(type: MaterialType.transparency, child: surface);
    if (blur > 0) {
      // Outside the Material: ink is painted on the Material itself, so inside
      // it the fill would end up below the blur and get blurred too.
      surface = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: surface,
      );
    }
    surface = ClipRRect(borderRadius: radius, child: surface);
    if (!shadow) return surface;
    return CustomPaint(painter: _ShadowPainter(radius), child: surface);
  }
}

/// A shadow that is left out underneath the surface itself. A normal shadow
/// would shine through the glass and turn it grey.
class _ShadowPainter extends CustomPainter {
  const _ShadowPainter(this.radius);

  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = radius.toRRect(Offset.zero & size);
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect((Offset.zero & size).inflate(40))
          ..addRRect(shape),
      )
      ..drawRRect(
        shape.shift(const Offset(0, 3)),
        Paint()
          ..color = const Color(0x2E000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ShadowPainter old) => old.radius != radius;
}

/// The screen background with its two soft glows.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child, this.darkTop = false});

  final Widget child;

  /// Set this if something dark is behind the clock in both themes.
  final bool darkTop;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lightClock =
        darkTop || Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion(
      value: lightClock
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.background,
          gradient: RadialGradient(
            center: const Alignment(1, 0.24),
            radius: 1,
            colors: [Color.alphaBlend(c.glowTop, c.background), c.background],
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-1, 0.96),
              radius: 0.9,
              colors: [c.glowBottom, c.glowBottom.withValues(alpha: 0)],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
