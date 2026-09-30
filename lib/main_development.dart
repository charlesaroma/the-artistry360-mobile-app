// ─── Entry: development ──────────────────────────────────────────────
// Development: demo data from assets/demo, no server needed.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/app.dart';
import 'package:artistry360_stream/config/environment.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ProviderScope(overrides: [flavorProvider.overrideWithValue(Flavor.development)], child: const Artistry360App()));
}
