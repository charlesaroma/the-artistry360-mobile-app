// ─── Ken Burns ────────────────────────────────────────────────────
// The slow cinematic push on hero and stage artwork (26 s, back and forth).
import 'package:flutter/material.dart';

import 'package:artistry360_stream/ui/core/themes/motion.dart';

/// Slowly scales and drifts [child] (1.04 → 1.14). Still under reduced motion.
class KenBurns extends StatefulWidget {
  const KenBurns({super.key, required this.child});
  final Widget child;

  @override
  State<KenBurns> createState() => _KenBurnsState();
}

class _KenBurnsState extends State<KenBurns> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 26));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Clipped: the zoom must never paint over what sits below the picture.
    return ClipRect(
      child: RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, child) {
          final t = Curves.easeInOut.transform(_c.value);
          return Transform.translate(
            offset: Offset(-8 * t, -5 * t),
            child: Transform.scale(scale: 1.04 + 0.10 * t, child: child),
          );
        },
      ),
      ),
    );
  }
}
