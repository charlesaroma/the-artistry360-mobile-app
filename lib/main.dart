// ─── Entry: production ──────────────────────────────────────────────
// Production: the real API. What the stores ship.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: Artistry360App()));
}
