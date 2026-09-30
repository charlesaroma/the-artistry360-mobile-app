// ─── Glass Panel ──────────────────────────────────────────────────
// The web's "molten glass" (docs/05-design-system.md): frosted blur, a soft
// white gradient, a top highlight and a thin orange-gold rim that turns.
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'package:artistry360_stream/ui/core/themes/motion.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';

/// Frosted glass for bars, sheets and hero controls. Blur is costly: use it
/// for a few surfaces per screen, never for every list item.
class GlassPanel extends StatefulWidget {
  const GlassPanel({super.key, required this.child, this.radius = AppRadii.card, this.padding, this.rim = true, this.blur = 22});

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;

  /// The turning orange-gold rim; off for plain glass (bars, sheets).
  final bool rim;
  final double blur;

  @override
  State<GlassPanel> createState() => _GlassPanelState();
}

class _GlassPanelState extends State<GlassPanel> with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 12));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate = widget.rim && !reduceMotion(context);
    if (animate && !_spin.isAnimating) _spin.repeat();
    if (!animate) _spin.stop();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.radius);
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: widget.blur, sigmaY: widget.blur),
          child: CustomPaint(
            foregroundPainter: widget.rim ? _RimPainter(_spin, widget.radius) : null,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white.withValues(alpha: 0.10), Colors.white.withValues(alpha: 0.025), Colors.white.withValues(alpha: 0.05)],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: widget.rim ? 0.06 : 0.10)),
              ),
              child: Padding(padding: widget.padding ?? EdgeInsets.zero, child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}

/// A 1 dp ring of orange and gold light travelling round the edge.
class _RimPainter extends CustomPainter {
  _RimPainter(this.turn, this.radius) : super(repaint: turn);
  final Animation<double> turn;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = SweepGradient(
        transform: GradientRotation(turn.value * 2 * math.pi),
        colors: [
          Colors.transparent,
          AppColors.brand.withValues(alpha: 0.55),
          AppColors.gold.withValues(alpha: 0.45),
          Colors.transparent,
          Colors.transparent,
        ],
        stops: const [0, 0.12, 0.22, 0.34, 1],
      ).createShader(rect);
    canvas.drawRRect(RRect.fromRectAndRadius(rect.deflate(0.5), Radius.circular(radius)), paint);
  }

  @override
  bool shouldRepaint(_RimPainter old) => false;
}
