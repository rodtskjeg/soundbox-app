import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../theme.dart';
import 'controls.dart';
import 'glass.dart';

enum PadLook { idle, playing, missing }

/// How a pad looks. It does not know what a tap does.
class PadFace extends StatelessWidget {
  const PadFace({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    this.loop = false,
    this.look = PadLook.idle,
    this.progress,
  });

  final String label;
  final String icon;
  final PadColor color;
  final bool loop;
  final PadLook look;
  final ValueNotifier<double>? progress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color? fill, Color ink) = switch (look) {
      PadLook.idle => (c.pad(color), AppColors.onColor),
      PadLook.playing => (AppColors.accent, AppColors.onAccent),
      PadLook.missing => (null, c.text),
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        // Everything grows with the pad, so tablets get big, readable pads.
        final unit = constraints.maxWidth / 84;
        return Glass(
          radius: BorderRadius.circular(12 * unit.clamp(1, 1.6)),
          color: fill,
          gloss: look == PadLook.missing ? 0 : 0.2,
          edgeTop: look == PadLook.missing ? c.error : const Color(0x8CFFFFFF),
          edgeBottom: look == PadLook.missing
              ? c.error
              : const Color(0x1AFFFFFF),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  2 * unit,
                  9 * unit,
                  2 * unit,
                  8 * unit,
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: 42 * unit),
                        child: LayoutBuilder(
                          // On tiny pads a long name leaves no room, and the
                          // icon would shrink to a dot.
                          builder: (context, space) => space.maxHeight < 12
                              ? const SizedBox.shrink()
                              : PadIcon(icon, color: ink),
                        ),
                      ),
                    ),
                    SizedBox(height: 2 * unit),
                    Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      // The pad cannot grow, so the text stops growing before
                      // it would push out the icon.
                      textScaler: MediaQuery.textScalerOf(
                        context,
                      ).clamp(maxScaleFactor: 1.3),
                      style: AppText.label.copyWith(
                        color: ink,
                        fontSize: 14 * unit.clamp(0.85, 2),
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              if (loop || look == PadLook.missing)
                Positioned(
                  top: 4 * unit,
                  right: 4 * unit,
                  child: Icon(
                    look == PadLook.missing
                        ? Icons.warning_amber_rounded
                        : Icons.repeat_rounded,
                    size: 15 * unit,
                    color: look == PadLook.missing ? c.error : ink,
                  ),
                ),
              if (look == PadLook.playing && progress != null)
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Container(
                    height: 5 * unit.clamp(1, 1.6),
                    width: double.infinity,
                    color: c.accentTrack,
                    alignment: Alignment.centerLeft,
                    child: ValueListenableBuilder(
                      valueListenable: progress!,
                      builder: (context, value, _) => FractionallySizedBox(
                        widthFactor: loop ? 1 : value,
                        child: const SizedBox.expand(
                          child: ColoredBox(color: AppColors.onAccent),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// An empty place in the grid.
class EmptyPadFace extends StatelessWidget {
  const EmptyPadFace({super.key, this.highlighted = false});

  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomPaint(
      painter: _DashedBorder(highlighted ? c.control : c.outline),
      child: Center(child: Icon(Icons.add_rounded, color: c.text, size: 28)),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.75),
          const Radius.circular(12),
        ),
      );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = color;
    for (final metric in outline.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += 9) {
        canvas.drawPath(metric.extractPath(at, at + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}

/// A pad that plays the moment a finger touches it, not when it lifts.
class PlayablePad extends StatefulWidget {
  const PlayablePad({
    super.key,
    required this.onHit,
    required this.semanticLabel,
    required this.playing,
    required this.child,
  });

  final VoidCallback onHit;
  final String semanticLabel;
  final bool playing;
  final Widget child;

  @override
  State<PlayablePad> createState() => _PlayablePadState();
}

class _PlayablePadState extends State<PlayablePad> {
  bool _down = false;
  bool _focused = false;

  void _setDown(bool value) => setState(() => _down = value);

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    toggled: widget.playing,
    label: widget.semanticLabel,
    excludeSemantics: true,
    onTap: widget.onHit,
    child: FocusableActionDetector(
      onShowFocusHighlight: (value) => setState(() => _focused = value),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onHit();
            return null;
          },
        ),
      },
      child: GestureDetector(
        onTapDown: (_) {
          _setDown(true);
          widget.onHit();
        },
        onTapUp: (_) => _setDown(false),
        onTapCancel: () => _setDown(false),
        child: AnimatedScale(
          scale: _down ? 0.95 : 1,
          duration: motion(context, 80),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: _focused
                  ? Border.all(color: context.colors.text, width: 3)
                  : null,
            ),
            child: widget.child,
          ),
        ),
      ),
    ),
  );
}
