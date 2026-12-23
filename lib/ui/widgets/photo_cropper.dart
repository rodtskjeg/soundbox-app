import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// The largest centered part of [photo] with the shape [ratio]. Like all crops
/// here it is relative: the whole photo is a rectangle from (0, 0) to (1, 1).
Rect initialCrop(ui.Image photo, double ratio) {
  final photoRatio = photo.width / photo.height;
  final width = min(1.0, ratio / photoRatio);
  final height = min(1.0, photoRatio / ratio);
  return Rect.fromLTWH((1 - width) / 2, (1 - height) / 2, width, height);
}

/// Cuts [crop] out of [photo] and returns it as a PNG file.
Future<Uint8List> cropPhoto(ui.Image photo, Rect crop, double ratio) async {
  const width = 1200;
  final height = (width / ratio).round();
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawImageRect(
    photo,
    Rect.fromLTRB(
      crop.left * photo.width,
      crop.top * photo.height,
      crop.right * photo.width,
      crop.bottom * photo.height,
    ),
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..filterQuality = FilterQuality.medium,
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  picture.dispose();
  image.dispose();
  return bytes!.buffer.asUint8List();
}

/// Shows [crop] of a photo and lets the user drag and pinch it.
class PhotoCropper extends StatefulWidget {
  const PhotoCropper({
    super.key,
    required this.photo,
    required this.crop,
    required this.onChanged,
  });

  final ui.Image photo;
  final Rect crop;
  final ValueChanged<Rect> onChanged;

  @override
  State<PhotoCropper> createState() => _PhotoCropperState();
}

class _PhotoCropperState extends State<PhotoCropper> {
  static const _maxZoom = 5.0;

  double _lastScale = 1;

  void _update(ScaleUpdateDetails details, Size box) {
    final old = widget.crop;
    final factor = details.scale / _lastScale;
    _lastScale = details.scale;

    // The crop may not leave the photo and not be smaller than the zoom limit.
    final biggest = 1 / max(old.width, old.height);
    final width = (old.width / factor).clamp(
      old.width * biggest / _maxZoom,
      old.width * biggest,
    );
    final height = old.height * width / old.width;
    // Keep the point between the fingers where it is while zooming.
    final focus = Offset(
      (details.localFocalPoint.dx / box.width).clamp(0, 1),
      (details.localFocalPoint.dy / box.height).clamp(0, 1),
    );
    final left =
        old.left +
        focus.dx * (old.width - width) -
        details.focalPointDelta.dx / box.width * width;
    final top =
        old.top +
        focus.dy * (old.height - height) -
        details.focalPointDelta.dy / box.height * height;
    widget.onChanged(
      Rect.fromLTWH(
        left.clamp(0, max(0, 1 - width)),
        top.clamp(0, max(0, 1 - height)),
        width,
        height,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final box = constraints.biggest;
      return RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        gestures: {
          _EagerScaleRecognizer:
              GestureRecognizerFactoryWithHandlers<_EagerScaleRecognizer>(
                _EagerScaleRecognizer.new,
                (recognizer) => recognizer
                  ..onStart = ((_) => _lastScale = 1)
                  ..onUpdate = ((details) => _update(details, box)),
              ),
        },
        child: CustomPaint(
          size: box,
          painter: _CropPainter(widget.photo, widget.crop),
        ),
      );
    },
  );
}

/// Takes every touch at once. Otherwise the page would scroll away under the
/// finger when the user drags the photo up or down.
class _EagerScaleRecognizer extends ScaleGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _CropPainter extends CustomPainter {
  const _CropPainter(this.photo, this.crop);

  final ui.Image photo;
  final Rect crop;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawImageRect(
    photo,
    Rect.fromLTRB(
      crop.left * photo.width,
      crop.top * photo.height,
      crop.right * photo.width,
      crop.bottom * photo.height,
    ),
    Offset.zero & size,
    Paint()..filterQuality = FilterQuality.medium,
  );

  @override
  bool shouldRepaint(_CropPainter old) =>
      old.crop != crop || old.photo != photo;
}
