// ─── Entry: production ──────────────────────────────────────────────
// Production: the real API. What the stores ship.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Portrait everywhere; the player turns landscape while it's open.
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const ProviderScope(child: Artistry360App()));
}
