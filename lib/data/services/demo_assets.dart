// ─── Demo Assets ──────────────────────────────────────────────────
// Reads the demo JSON in assets/demo/. Those files are the API's exact JSON
// (exported from the stream site's seed by tool/export_demo_json.mjs), so the
// demo sources parse them through the same DTOs as the HTTP sources.
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// The parsed contents of `assets/demo/<name>.json`, cached once read.
/// Only finished results are kept: a load that never finished (a closed
/// screen, a test that ended) is simply read again next time.
Future<dynamic> loadDemoJson(String name) async {
  if (_cache.containsKey(name)) return _cache[name];
  return _cache[name] = jsonDecode(await rootBundle.loadString('assets/demo/$name.json', cache: false));
}

final _cache = <String, dynamic>{};

/// A short pause, so demo screens show their loading states like the real API.
Future<void> demoLatency([int ms = 350]) => Future<void>.delayed(Duration(milliseconds: ms));
