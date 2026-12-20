import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

const String _asset = 'packages/cupertino_liquid_glass/shaders/refraction.frag';

ui.FragmentProgram? _program;
Future<void>? _loading;

Future<void> _load() => _loading ??= ui.FragmentProgram.fromAsset(_asset).then(
  (program) => _program = program,
  onError: (Object error, StackTrace stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'cupertino_liquid_glass',
      ),
    );
    return null;
  },
);

/// Engines older than 3.46 hand OpenGL ES shaders a bottom-up backdrop.
final double _legacyFlip = () {
  const version = String.fromEnvironment('FLUTTER_VERSION');
  final parts = version.split('.');
  if (parts.length < 2) return 0.0;
  final major = int.tryParse(parts[0]) ?? 3;
  final minor = int.tryParse(parts[1]) ?? 46;
  return major == 3 && minor < 46 ? 1.0 : 0.0;
}();

/// The backdrop pass of a glass surface: [filter] on its own, or preceded by
/// the edge refraction shader when [refraction] is above zero.
class GlassBackdrop extends StatefulWidget {
  final ui.ImageFilter filter;
  final double refraction;
  final BorderRadius borderRadius;
  final Widget child;

  const GlassBackdrop({
    super.key,
    required this.filter,
    required this.refraction,
    required this.borderRadius,
    required this.child,
  });

  @override
  State<GlassBackdrop> createState() => _GlassBackdropState();
}

class _GlassBackdropState extends State<GlassBackdrop> {
  // Keeps the child's state when refraction is switched on or off.
  final GlobalKey _childKey = GlobalKey();

  bool get _refracts =>
      widget.refraction > 0 && ui.ImageFilter.isShaderFilterSupported;

  @override
  void initState() {
    super.initState();
    _ensureProgram();
  }

  @override
  void didUpdateWidget(GlassBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    _ensureProgram();
  }

  void _ensureProgram() {
    if (!_refracts || _program != null) return;
    _load().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final child = KeyedSubtree(key: _childKey, child: widget.child);
    if (!_refracts) {
      return BackdropFilter.grouped(filter: widget.filter, child: child);
    }
    return _RefractionBackdrop(
      program: _program,
      filter: widget.filter,
      strength: widget.refraction.clamp(0.0, 1.0),
      borderRadius: widget.borderRadius,
      child: child,
    );
  }
}

class _RefractionBackdrop extends SingleChildRenderObjectWidget {
  final ui.FragmentProgram? program;
  final ui.ImageFilter filter;
  final double strength;
  final BorderRadius borderRadius;

  const _RefractionBackdrop({
    required this.program,
    required this.filter,
    required this.strength,
    required this.borderRadius,
    required super.child,
  });

  @override
  _RenderRefraction createRenderObject(BuildContext context) =>
      _RenderRefraction(this);

  @override
  void updateRenderObject(BuildContext context, _RenderRefraction object) {
    object.config = this;
  }
}

class _RenderRefraction extends RenderProxyBox {
  _RenderRefraction(this._config);

  _RefractionBackdrop _config;
  ui.FragmentShader? _shader;
  Rect? _paintedRect;
  bool _watching = false;

  set config(_RefractionBackdrop value) {
    _config = value;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null;

  // Screen position of the surface in physical pixels.
  Rect _screenRect() {
    final logical = MatrixUtils.transformRect(
      getTransformTo(null),
      Offset.zero & size,
    );
    // Read from the root on every call: a value captured at build time goes
    // stale, and Android reports 1.0 until the first window metrics arrive.
    var root = parent;
    while (root != null && root is! RenderView) {
      root = root.parent;
    }
    final dpr = (root as RenderView?)?.flutterView.devicePixelRatio ?? 1.0;
    return Rect.fromLTRB(
      logical.left * dpr,
      logical.top * dpr,
      logical.right * dpr,
      logical.bottom * dpr,
    );
  }

  // The shader needs the screen position, and an ancestor can move this box
  // without repainting it (scrolling, route transitions). Compare after each
  // frame that happens anyway. This never schedules a frame by itself.
  void _watchPosition() {
    if (_watching) return;
    _watching = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _watching = false;
      if (!attached) return;
      if (_screenRect() != _paintedRect) {
        markNeedsPaint();
      } else {
        _watchPosition();
      }
    });
  }

  ui.ImageFilter _filter() {
    final program = _config.program;
    if (program == null || size.isEmpty) return _config.filter;

    final rect = _paintedRect = _screenRect();
    final scale = rect.width / size.width;
    final radius = _config.borderRadius;
    final band = math.min(24.0 * scale, rect.shortestSide / 2);
    final shader = _shader ??= program.fragmentShader();
    final values = <double>[
      rect.left,
      rect.top,
      rect.width,
      rect.height,
      radius.topLeft.x * scale,
      radius.topRight.x * scale,
      radius.bottomRight.x * scale,
      radius.bottomLeft.x * scale,
      band,
      // Past about half the band the edge starts mirroring its content.
      band * 0.45 * _config.strength,
      _config.strength,
      _legacyFlip,
    ];
    // Slots 0 and 1 belong to the engine (texture size).
    for (var i = 0; i < values.length; i++) {
      shader.setFloat(i + 2, values[i]);
    }
    _watchPosition();
    return ui.ImageFilter.compose(
      outer: _config.filter,
      inner: ui.ImageFilter.shader(shader),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) {
      layer = null;
      return;
    }
    final backdrop = (layer as BackdropFilterLayer?) ?? BackdropFilterLayer();
    backdrop.filter = _filter();
    layer = backdrop;
    context.pushLayer(backdrop, super.paint, offset);
  }

  @override
  void dispose() {
    _shader?.dispose();
    _shader = null;
    super.dispose();
  }
}
