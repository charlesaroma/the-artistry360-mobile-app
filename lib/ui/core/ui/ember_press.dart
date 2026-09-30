// ─── Ember Press ──────────────────────────────────────────────────
// The web's "ember" press feedback: the control sinks a touch and an orange
// glow blooms from where the finger landed.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:artistry360_stream/ui/core/themes/motion.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';

/// Wraps anything tappable in the brand's press feedback. Keep one per tap
/// target; nest buttons beside it, not inside.
class EmberPress extends StatefulWidget {
  const EmberPress({super.key, required this.child, required this.onTap, this.radius = AppRadii.card, this.haptic = false});

  final Widget child;
  final VoidCallback? onTap;
  final double radius;

  /// A light click for toggles (save, rate). Off for navigation.
  final bool haptic;

  @override
  State<EmberPress> createState() => _EmberPressState();
}

class _EmberPressState extends State<EmberPress> with SingleTickerProviderStateMixin {
  late final AnimationController _glow = AnimationController(vsync: this, duration: const Duration(milliseconds: 720));
  Offset _at = Offset.zero;
  bool _down = false;

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  void _press(TapDownDetails d) {
    setState(() {
      _down = true;
      _at = d.localPosition;
    });
    if (!reduceMotion(context)) _glow.forward(from: 0);
  }

  void _release() => setState(() => _down = false);

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? _press : null,
      onTapUp: enabled ? (_) => _release() : null,
      onTapCancel: enabled ? _release : null,
      onTap: enabled
          ? () {
              if (widget.haptic) HapticFeedback.selectionClick();
              widget.onTap!();
            }
          : null,
      child: AnimatedScale(
        scale: _down ? 0.985 : 1,
        duration: AppDurations.fast,
        curve: Curves.easeOut,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius),
          child: CustomPaint(foregroundPainter: _GlowPainter(_glow, _at), child: widget.child),
        ),
      ),
    );
  }
}

/// A molten orange bloom that grows from the touch point and fades.
class _GlowPainter extends CustomPainter {
  _GlowPainter(this.t, this.at) : super(repaint: t);
  final Animation<double> t;
  final Offset at;

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    if (v == 0 || v == 1) return;
    final ease = Curves.easeOut.transform(v);
    final r = size.longestSide * (0.25 + 0.9 * ease);
    final fade = 1 - ease;
    canvas.drawCircle(
      at,
      r,
      Paint()
        ..shader = RadialGradient(colors: [
          AppColors.brand200.withValues(alpha: 0.35 * fade),
          AppColors.brand.withValues(alpha: 0.18 * fade),
          Colors.transparent,
        ], stops: const [0, 0.45, 1])
            .createShader(Rect.fromCircle(center: at, radius: r)),
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.at != at;
}
