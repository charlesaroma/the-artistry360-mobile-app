// ─── Splash View Model ────────────────────────────────────────────
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'splash_viewmodel.g.dart';

/// True once the logo animation has played, so the router never cuts it short.
@Riverpod(keepAlive: true)
class SplashDone extends _$SplashDone {
  @override
  bool build() => false;
  void finish() => state = true;
}
