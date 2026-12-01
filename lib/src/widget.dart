import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'inherited.dart';
import 'painter.dart';
import 'painter/cross.dart';
import 'palette.dart';

class BoringAvatarCanvas extends StatelessWidget {
  final BoringAvatarData avatarData;
  final Widget? child;

  const BoringAvatarCanvas({super.key, required this.avatarData, this.child});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      isComplex: true,
      painter: BoringAvatarCustomPainter(avatarData),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<BoringAvatarData>('avatarData', avatarData),
    );
  }
}

class BoringAvatar extends StatefulWidget {
  final String name;

  final BoringAvatarType? type;

  final BoringAvatarPalette? palette;

  final ShapeBorder? shape;

  const BoringAvatar({
    super.key,
    required this.name,
    this.type,
    this.palette,
    this.shape,
  });

  @override
  State<BoringAvatar> createState() => _BoringAvatarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<String>('name', name));
    properties.add(
      DiagnosticsProperty<BoringAvatarPalette?>('palette', palette),
    );
    properties.add(DiagnosticsProperty<BoringAvatarType?>('type', type));
    properties.add(DiagnosticsProperty<ShapeBorder>('shape', shape));
  }
}

class _BoringAvatarState extends State<BoringAvatar> {
  BoringAvatarData? _data;
  String? _name;
  BoringAvatarType? _type;
  BoringAvatarPalette? _palette;
  ShapeBorder? _shape;

  @override
  Widget build(BuildContext context) {
    final BoringAvatarPalette palette =
        widget.palette ??
        DefaultBoringAvatarPalette.maybeOf(context)?.palette ??
        BoringAvatarPalette.defaultPalette;
    final BoringAvatarType type =
        widget.type ??
        DefaultBoringAvatarType.maybeOf(context)?.type ??
        .marble;

    if (_data == null ||
        widget.name != _name ||
        type != _type ||
        palette != _palette ||
        widget.shape != _shape) {
      _name = widget.name;
      _type = type;
      _palette = palette;
      _shape = widget.shape;
      _data = BoringAvatarData.generate(
        name: widget.name,
        type: type,
        palette: palette,
        shape: widget.shape,
      );
    }

    return AspectRatio(
      aspectRatio: 1,
      child: BoringAvatarCanvas(avatarData: _data!),
    );
  }
}

class AnimatedBoringCanvas extends ImplicitlyAnimatedWidget {
  final BoringAvatarData avatarData;
  final Widget? child;

  const AnimatedBoringCanvas({
    super.key,
    required this.avatarData,
    required super.duration,
    this.child,
    super.curve,
    super.onEnd,
  });

  @override
  AnimatedWidgetBaseState<AnimatedBoringCanvas> createState() =>
      _AnimatedBoringCanvasState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<BoringAvatarData>('avatarData', avatarData),
    );
    properties.add(DiagnosticsProperty<Curve>('curve', curve));
    properties.add(DiagnosticsProperty<Duration>('duration', duration));
    properties.add(DiagnosticsProperty<VoidCallback?>('onEnd', onEnd));
  }
}

class _AnimatedBoringCanvasState
    extends AnimatedWidgetBaseState<AnimatedBoringCanvas> {
  BoringAvatarDataTween? _avatarData;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _avatarData = visitor(
      _avatarData,
      widget.avatarData,
      (dynamic value) =>
          BoringAvatarDataTween(begin: value as BoringAvatarData?),
    ) as BoringAvatarDataTween?;
  }

  @override
  Widget build(BuildContext context) {
    final avatarData = _avatarData!.evaluate(animation);
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        size: Size.infinite,
        isComplex: true,
        willChange: true,
        painter: BoringAvatarCustomPainter(avatarData),
        child: widget.child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder description) {
    super.debugFillProperties(description);
    description.add(
      DiagnosticsProperty<BoringAvatarDataTween>('avatarData', _avatarData),
    );
  }
}

class BoringAvatarCustomPainter extends CustomPainter {
  final BoringAvatarData avatarData;
  Size lastSize = Size.zero;

  BoringAvatarCustomPainter(this.avatarData);

  @override
  void paint(Canvas canvas, Size size) {
    lastSize = size;
    avatarData.paint(canvas, Offset.zero & size);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) =>
      oldDelegate is BoringAvatarCustomPainter &&
      avatarData != oldDelegate.avatarData;

  @override
  bool? hitTest(Offset position) {
    if (avatarData.shape == null) return true;
    final hit = avatarData.shape!
        .getOuterPath(Offset.zero & lastSize)
        .contains(position);
    return hit;
  }
}

class AnimatedBoringAvatar extends StatefulWidget {
  final String name;

  final BoringAvatarType? type;

  final BoringAvatarPalette? palette;

  final Duration duration;

  final VoidCallback? onEnd;

  final Curve curve;

  final ShapeBorder? shape;

  final Widget? child;

  const AnimatedBoringAvatar({
    super.key,
    required this.name,
    required this.duration,
    this.child,
    this.curve = Curves.linear,
    this.onEnd,
    this.type,
    this.palette,
    this.shape,
  });

  @override
  State<AnimatedBoringAvatar> createState() => _AnimatedBoringAvatarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<String>('name', name));
    properties.add(
      DiagnosticsProperty<BoringAvatarPalette?>('palette', palette),
    );
    properties.add(DiagnosticsProperty<BoringAvatarType?>('type', type));
    properties.add(DiagnosticsProperty<Curve>('curve', curve));
    properties.add(DiagnosticsProperty<Duration>('duration', duration));
    properties.add(DiagnosticsProperty<VoidCallback?>('onEnd', onEnd));
    properties.add(DiagnosticsProperty<ShapeBorder>('shape', shape));
  }
}

class _AnimatedBoringAvatarState extends State<AnimatedBoringAvatar> {
  BoringAvatarData? _data;
  String? _name;
  BoringAvatarType? _type;
  BoringAvatarPalette? _palette;
  ShapeBorder? _shape;

  @override
  Widget build(BuildContext context) {
    final BoringAvatarPalette palette =
        widget.palette ??
        DefaultBoringAvatarPalette.maybeOf(context)?.palette ??
        BoringAvatarPalette.defaultPalette;
    final BoringAvatarType type =
        widget.type ??
        DefaultBoringAvatarType.maybeOf(context)?.type ??
        .marble;

    if (_data == null ||
        widget.name != _name ||
        type != _type ||
        palette != _palette ||
        widget.shape != _shape) {
      _name = widget.name;
      _type = type;
      _palette = palette;
      _shape = widget.shape;
      _data = BoringAvatarData.generate(
        name: widget.name,
        type: type,
        palette: palette,
        shape: widget.shape,
      );
    }

    return AspectRatio(
      aspectRatio: 1,
      child: AnimatedBoringCanvas(
        avatarData: _data!,
        onEnd: widget.onEnd,
        curve: widget.curve,
        duration: widget.duration,
        child: widget.child,
      ),
    );
  }
}

class BoringAvatarDecoration extends Decoration {
  final BoringAvatarData avatarData;

  const BoringAvatarDecoration({required this.avatarData});

  @override
  bool operator ==(Object other) =>
      other is BoringAvatarDecoration && avatarData == other.avatarData;

  @override
  int get hashCode => avatarData.hashCode;

  @override
  bool get isComplex => true;

  @override
  BoringAvatarDecoration? lerpFrom(Decoration? a, double t) {
    assert(debugAssertIsValid());
    if (a is BoringAvatarDecoration) {
      if (avatarData.runtimeType != a.avatarData.runtimeType) {
        return BoringAvatarDecoration(
          avatarData: BoringAvatarCrossData.mixed(
            begin: a.avatarData,
            end: avatarData,
            t: t,
          ),
        );
      }
      return BoringAvatarDecoration(
        avatarData: a.avatarData.lerp(avatarData, t),
      );
    }
    return this;
  }

  @override
  BoringAvatarDecoration? lerpTo(Decoration? b, double t) {
    assert(debugAssertIsValid());
    if (b is BoringAvatarDecoration) {
      if (avatarData.runtimeType != b.avatarData.runtimeType) {
        return BoringAvatarDecoration(
          avatarData: BoringAvatarCrossData.mixed(
            begin: avatarData,
            end: b.avatarData,
            t: t,
          ),
        );
      }
      return BoringAvatarDecoration(
        avatarData: avatarData.lerp(b.avatarData, t),
      );
    }
    return this;
  }

  @override
  BoxPainter createBoxPainter([void Function()? onChanged]) {
    return _BoringAvatarDecorationPainter(avatarData, onChanged);
  }

  @override
  bool hitTest(Size size, Offset position, {TextDirection? textDirection}) {
    if (avatarData.shape == null) return true;
    return avatarData.shape!
        .getOuterPath(Offset.zero & size, textDirection: textDirection)
        .contains(position);
  }

  @override
  Path getClipPath(Rect rect, TextDirection textDirection) {
    final shape = avatarData.shape;
    if (shape == null) return Path()..addRect(rect);
    return shape.getInnerPath(rect, textDirection: textDirection);
  }
}

class _BoringAvatarDecorationPainter extends BoxPainter {
  final BoringAvatarData data;

  _BoringAvatarDecorationPainter(this.data, [super.onChanged]);

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    data.paint(canvas, offset & (configuration.size ?? Size.zero));
  }
}
