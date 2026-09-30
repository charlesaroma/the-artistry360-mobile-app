// ─── Film Grain ───────────────────────────────────────────────────
// A faint moving grain over stages, like the web's `film-grain`: a small
// noise tile, shifted in 5 steps every 900 ms, at 7% in overlay blend.
import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:artistry360_stream/ui/core/themes/motion.dart';

/// Lays grain over whatever is beneath it. Ignores touches.
class FilmGrain extends StatefulWidget {
  const FilmGrain({super.key, this.opacity = 0.07});
  final double opacity;

  @override
  State<FilmGrain> createState() => _FilmGrainState();
}

class _FilmGrainState extends State<FilmGrain> with SingleTickerProviderStateMixin {
  static Future<ui.Image>? _tile; // one noise tile for the whole app
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    (_tile ??= _makeTile()).then((img) {
      if (mounted) setState(() => _image = img);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  static Future<ui.Image> _makeTile() {
    const size = 128;
    final rnd = math.Random(360);
    final px = Uint8List(size * size * 4);
    for (var i = 0; i < px.length; i += 4) {
      final v = rnd.nextInt(256);
      px[i] = v;
      px[i + 1] = v;
      px[i + 2] = v;
      px[i + 3] = 255;
    }
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(px, size, size, ui.PixelFormat.rgba8888, done.complete);
    return done.future;
  }

  @override
  Widget build(BuildContext context) {
    final img = _image;
    if (img == null) return const SizedBox.expand();
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) => CustomPaint(size: Size.infinite, painter: _GrainPainter(img, (_c.value * 5).floor(), widget.opacity)),
        ),
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  _GrainPainter(this.tile, this.step, this.opacity);
  final ui.Image tile;
  final int step;
  final double opacity;

  static const _offsets = [Offset(0, 0), Offset(-37, 21), Offset(18, -44), Offset(-52, -13), Offset(29, 38)];

  @override
  void paint(Canvas canvas, Size size) {
    final o = _offsets[step % _offsets.length];
    final matrix = Matrix4.translationValues(o.dx, o.dy, 0).storage;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..blendMode = BlendMode.overlay
        ..color = Colors.white.withValues(alpha: opacity)
        ..shader = ImageShader(tile, TileMode.repeated, TileMode.repeated, matrix),
    );
  }

  @override
  bool shouldRepaint(_GrainPainter old) => old.step != step;
}
