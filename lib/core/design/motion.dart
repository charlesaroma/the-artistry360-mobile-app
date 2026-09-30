// ─── Motion ───────────────────────────────────────────────────────
// One question every animated widget asks first.
import 'package:flutter/widgets.dart';

/// True when the person asked the system to reduce motion. Ambient and
/// large animations (Ken Burns, grain, rotating rims, auto-advancing heroes)
/// stop; simple fades remain.
bool reduceMotion(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;
