// ─── Entry: development ──────────────────────────────────────────────
// Development: demo data from assets/demo, no server needed.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/app.dart';
import 'package:artistry360_stream/config/environment.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Portrait everywhere; the player turns landscape while it's open.
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(ProviderScope(overrides: [flavorProvider.overrideWithValue(Flavor.development)], child: const Artistry360App()));
}
