import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'painter/bauhaus.dart';
import 'painter/beam.dart';
import 'painter/cross.dart';
import 'painter/marble.dart';
import 'painter/pixel.dart';
import 'painter/ring.dart';
import 'painter/sunset.dart';
import 'palette.dart';

enum BoringAvatarType { marble, beam, pixel, sunset, bauhaus, ring }

abstract class BoringAvatarPainter({
  required final double boxSize,
  required final Rect rect,
}) {
  BoringAvatarData get properties;

  Size get size => rect.size;

  late final Size scale = size / boxSize;

  Paint fillPaint(Color color) => Paint()
    ..style = PaintingStyle.fill
    ..color = color;

  Paint roundStrokePaint(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = cX(width)
    ..strokeJoin = StrokeJoin.round
    ..color = color;

  Paint strokePaint(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = cX(width)
    ..color = color;

  Rect getRectFromLTWH(double l, double t, double w, double h) =>
      Rect.fromLTWH(cX(l), cY(t), cX(w), cY(h));

  Offset getOffset(double x, double y) => Offset(cX(x), cY(y));

  Matrix4 getTransform({
    double rotate = 0,
    double scale = 1,
    double translateX = 0,
    double translateY = 0,
  }) {
    final transform = Matrix4.identity()
      ..translateByDouble(cX(translateX), cY(translateY), 0.0, 1.0)
      ..translateByDouble(size.width / 2, size.height / 2, 0.0, 1.0)
      ..rotateZ(rotate * (pi / 180))
      ..translateByDouble(-size.width / 2, -size.height / 2, 0.0, 1.0)
      ..scaleByDouble(scale, scale, scale, 1.0);
    return transform;
  }

  double cX(double x) => x * scale.width;

  double cY(double y) => y * scale.height;

  void paint(Canvas canvas) {
    canvas.save();
    final shape = properties.shape;
    if (shape != null) {
      shape.paint(canvas, rect);
      canvas.clipPath(
        shape.getInnerPath(rect, textDirection: TextDirection.ltr),
      );
    }
    canvas.translate(rect.left, rect.top);
    avatarPaint(canvas);
    canvas.restore();
  }

  @protected
  void avatarPaint(Canvas canvas);
}

abstract class BoringAvatarData({final ShapeBorder? shape}) {
  @override
  bool operator ==(Object other) =>
      other is BoringAvatarData && shape == other.shape;

  @override
  int get hashCode => shape.hashCode;

  BoringAvatarData lerp(BoringAvatarData end, double t);

  factory BoringAvatarData.generate({
    required String name,
    ShapeBorder? shape,
    BoringAvatarType type = .marble,
    BoringAvatarPalette palette = BoringAvatarPalette.defaultPalette,
  }) => switch (type) {
    .bauhaus => BoringAvatarBauhausData.generate(
      name: name,
      palette: palette,
      shape: shape,
    ),
    .marble => BoringAvatarMarbleData.generate(
      name: name,
      palette: palette,
      shape: shape,
    ),
    .beam => BoringAvatarBeamData.generate(
      name: name,
      palette: palette,
      shape: shape,
    ),
    .pixel => BoringAvatarPixelData.generate(
      name: name,
      palette: palette,
      shape: shape,
    ),
    .ring => BoringAvatarRingData.generate(
      name: name,
      palette: palette,
      shape: shape,
    ),
    .sunset => BoringAvatarSunsetData.generate(
      name: name,
      palette: palette,
      shape: shape,
    ),
  };

  Future<ui.Image> toImage({Size size = const Size.square(128)}) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    paint(canvas, ui.Offset.zero & size);
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(size.width.toInt(), size.height.toInt());
    } finally {
      picture.dispose();
    }
  }

  void paint(Canvas canvas, Rect rect);
}

class BoringAvatarDataTween extends Tween<BoringAvatarData> {
  BoringAvatarDataTween({super.begin, super.end});

  @override
  BoringAvatarData lerp(double t) {
    assert(begin != null);
    assert(end != null);
    if (t == 1) return end!;
    if (t == 0) return begin!;
    if (begin.runtimeType == end.runtimeType) {
      return begin!.lerp(end!, t);
    } else {
      return BoringAvatarCrossData.mixed(begin: begin!, end: end!, t: t);
    }
  }
}
