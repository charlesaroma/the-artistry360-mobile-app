// ─── Orbit A ──────────────────────────────────────────────────────
// The logo, painted from the approved artwork's paths (brand_paths.dart) so
// it can move, like the web's BrandLogo and BrandMark:
//   draw  — the 2.8 s arrival: ring draws, A rises, play and dot pop,
//           the wordmark rises, the orbit turns once (splash)
//   spin  — the orbit turns on a loop (loading, buffering)
//   press — the mark arrives, then the play button squeezes (player sting)
//   still — just the logo
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:path_drawing/path_drawing.dart';

import 'package:artistry360_stream/ui/core/themes/motion.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/ui/brand/brand_paths.dart';

enum OrbitMotion { still, draw, spin, press }

/// The Orbit A mark alone ([wordmark] false) or the full logo with
/// "THE ARTISTRY 360" beside it.
class OrbitMark extends StatefulWidget {
  const OrbitMark({super.key, this.height = 64, this.motion = OrbitMotion.still, this.wordmark = false, this.onDone, this.semanticLabel = 'The Artistry360'});

  final double height;
  final OrbitMotion motion;
  final bool wordmark;

  /// Called when a draw or press animation finishes (the splash moves on).
  final VoidCallback? onDone;
  final String? semanticLabel;

  @override
  State<OrbitMark> createState() => _OrbitMarkState();
}

class _OrbitMarkState extends State<OrbitMark> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: _duration);

  Duration get _duration => switch (widget.motion) {
        OrbitMotion.spin => const Duration(milliseconds: 1100),
        OrbitMotion.press => const Duration(milliseconds: 1500),
        _ => const Duration(milliseconds: 2800),
      };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.isCompleted) return;
    if (widget.motion == OrbitMotion.still || reduceMotion(context)) {
      _c.value = 1;
      if (widget.motion != OrbitMotion.still) WidgetsBinding.instance.addPostFrameCallback((_) => widget.onDone?.call());
    } else if (widget.motion == OrbitMotion.spin) {
      _c.repeat();
    } else {
      _c.forward().whenComplete(() => widget.onDone?.call());
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aspect = widget.wordmark ? BrandPaths.wordWidth / BrandPaths.wordHeight : 1.0;
    return Semantics(
      label: widget.semanticLabel,
      image: widget.semanticLabel != null,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: SizedBox(
          height: widget.height,
          width: widget.height * aspect,
          child: CustomPaint(painter: _OrbitPainter(_c, widget.motion, widget.wordmark)),
        ),
      ),
    );
  }
}

/// Parsed once for the whole app.
final _ring = parseSvgPathData(BrandPaths.ring);
final _a = parseSvgPathData(BrandPaths.a);
final _play = parseSvgPathData(BrandPaths.play);
final _the = parseSvgPathData(BrandPaths.the);
final _artistry = parseSvgPathData(BrandPaths.artistry);
final _num = parseSvgPathData(BrandPaths.num);

class _OrbitPainter extends CustomPainter {
  _OrbitPainter(this.t, this.motion, this.wordmark) : super(repaint: t);
  final Animation<double> t;
  final OrbitMotion motion;
  final bool wordmark;

  /// Progress (0–1) of a step that runs from [from] ms to [to] ms of the 2.8 s draw.
  double _step(double from, double to, [Curve curve = Curves.easeOutCubic]) {
    if (motion == OrbitMotion.still) return 1;
    final ms = t.value * (motion == OrbitMotion.press ? 1500 : 2800);
    return curve.transform(((ms - from) / (to - from)).clamp(0.0, 1.0));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.height / (wordmark ? BrandPaths.wordHeight : BrandPaths.markSize);
    canvas.save();
    canvas.scale(scale);
    // In the full logo the mark is drawn 300 units tall inside a 300-tall box.
    if (wordmark) canvas.scale(BrandPaths.wordHeight / BrandPaths.markSize);
    _paintMark(canvas);
    canvas.restore();

    if (wordmark) {
      canvas.save();
      canvas.scale(scale);
      canvas.translate(0, BrandPaths.wordShift);
      _paintWord(canvas, _the, AppColors.brand, _step(550, 1250));
      _paintWord(canvas, _artistry, AppColors.textPrimary, _step(650, 1350));
      _paintWord(canvas, _num, AppColors.brand, _step(800, 1500));
      canvas.restore();
    }
  }

  void _paintMark(Canvas canvas) {
    const c = Offset(256, 256);
    final brand = Paint()..color = AppColors.brand;

    // ── Orbit: ring + dot, turning ──
    final spin = switch (motion) {
      OrbitMotion.spin => t.value * 2 * math.pi,
      OrbitMotion.draw => _step(1500, 2700, Curves.easeInOutCubic) * 2 * math.pi,
      _ => 0.0,
    };
    final ringDrawn = motion == OrbitMotion.spin ? 1.0 : _step(100, 1100, Curves.easeInOutCubic);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(spin);
    canvas.translate(-c.dx, -c.dy);
    for (final metric in _ring.computeMetrics()) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * ringDrawn),
        Paint()
          ..color = AppColors.brand
          ..style = PaintingStyle.stroke
          ..strokeWidth = 30
          ..strokeCap = StrokeCap.round,
      );
    }
    final dot = motion == OrbitMotion.spin ? 1.0 : _step(950, 1350, Curves.elasticOut);
    if (dot > 0) canvas.drawCircle(const Offset(BrandPaths.dotX, BrandPaths.dotY), BrandPaths.dotR * dot, brand);
    canvas.restore();

    // ── The A rises ──
    final rise = motion == OrbitMotion.spin ? 1.0 : _step(250, 950);
    canvas.save();
    canvas.translate(0, 60 * (1 - rise));
    canvas.drawPath(_a, Paint()..color = AppColors.brand.withValues(alpha: rise));
    canvas.restore();

    // ── Play pops (and squeezes, for the player sting) ──
    var pop = motion == OrbitMotion.spin ? 1.0 : _step(800, 1300, Curves.elasticOut);
    if (motion == OrbitMotion.press) pop *= 1 - 0.28 * math.sin(math.pi * _step(1050, 1400, Curves.easeInOut));
    if (pop > 0) {
      const p = Offset(266, 336); // the triangle's centre
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.scale(pop);
      canvas.translate(-p.dx, -p.dy);
      canvas.drawPath(_play, Paint()..color = AppColors.textPrimary);
      canvas.restore();
    }
  }

  void _paintWord(Canvas canvas, Path path, Color color, double v) {
    if (v <= 0) return;
    canvas.save();
    canvas.translate(0, 24 * (1 - v));
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: v));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OrbitPainter old) => old.motion != motion || old.wordmark != wordmark;
}
