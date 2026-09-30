import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/di.dart';

/// Environment comes from `--dart-define` (lib/core/env/env.dart); ports are
/// bound in app/di.dart.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ProviderScope(overrides: appOverrides(), child: const Artistry360App()));
}
