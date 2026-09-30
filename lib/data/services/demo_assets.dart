// ─── Demo Assets ──────────────────────────────────────────────────
// Reads the demo JSON in assets/demo/. Those files are the API's exact JSON
// (exported from the stream site's seed by tool/export_demo_json.mjs), so the
// demo sources parse them through the same DTOs as the HTTP sources.
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// The parsed contents of `assets/demo/<name>.json`, cached after first read.
Future<dynamic> loadDemoJson(String name) => _cache[name] ??= rootBundle.loadString('assets/demo/$name.json').then(jsonDecode);

final _cache = <String, Future<dynamic>>{};

/// A short pause, so demo screens show their loading states like the real API.
Future<void> demoLatency([int ms = 350]) => Future<void>.delayed(Duration(milliseconds: ms));
