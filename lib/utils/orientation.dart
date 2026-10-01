// ─── Orientation ──────────────────────────────────────────────────
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Phones stay in portrait (the player turns them landscape); tablets turn
/// freely, as iPad and Android tablet users expect.
List<DeviceOrientation> appOrientations() {
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  final shortest = view.physicalSize.shortestSide / view.devicePixelRatio;
  return shortest >= 600 ? DeviceOrientation.values : const [DeviceOrientation.portraitUp];
}
