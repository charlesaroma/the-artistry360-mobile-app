import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Keeps a provider's data after its last listener leaves, for [duration].
/// The Riverpod version of TanStack Query's `gcTime`: going back to a screen
/// shows its data at once instead of a spinner.
extension CacheFor on Ref {
  void cacheFor(Duration duration) {
    final link = keepAlive();
    final timer = Timer(duration, link.close);
    onDispose(timer.cancel);
  }
}
