// ─── Stagger ──────────────────────────────────────────────────────
import 'package:flutter/widgets.dart';

import 'package:artistry360_stream/ui/core/themes/motion.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';

/// Fades and lifts [child] in when it first builds, [index] × 80 ms after its
/// siblings: hero copy and list sections arrive in order, not all at once.
/// Only fades under reduced motion. Give it a new key to play it again.
class Stagger extends StatefulWidget {
  const Stagger({super.key, required this.index, required this.child, this.offset = 18});
  final int index;
  final Widget child;
  final double offset;

  @override
  State<Stagger> createState() => _StaggerState();
}

class _StaggerState extends State<Stagger> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: AppDurations.slow + Duration(milliseconds: 80 * widget.index));

  @override
  void initState() {
    super.initState();
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The delay is the first part of the controller's run.
    final start = (80 * widget.index) / _c.duration!.inMilliseconds;
    final t = CurvedAnimation(parent: _c, curve: Interval(start, 1, curve: AppCurves.outSoft));
    final still = reduceMotion(context);
    return FadeTransition(
      opacity: t,
      child: still
          ? widget.child
          : AnimatedBuilder(
              animation: t,
              child: widget.child,
              builder: (_, child) => Transform.translate(offset: Offset(0, widget.offset * (1 - t.value)), child: child),
            ),
    );
  }
}
