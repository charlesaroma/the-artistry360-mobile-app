// ─── Architecture Test ────────────────────────────────────────────
// Enforces docs/02-architecture.md (the official Flutter architecture:
// UI by screen, data by type). Reads every file in lib/ and checks its
// imports against the folder it lives in. Dependencies point one way:
//
//   ui → view models → repositories → services → outside world
//            ↘ domain (models, use cases) ↙
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const app = 'package:artistry360_stream/';

class Source {
  Source(this.path, this.imports);

  /// Relative to lib/, e.g. `ui/home/widgets/home_screen.dart`.
  final String path;

  /// This app's imports as lib/-relative paths; other packages as written.
  final List<String> imports;

  bool importsAny(bool Function(String) test) => imports.any(test);
}

List<Source> readLib() => [
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'))
          Source(f.path.substring('lib/'.length), [
            for (final m in RegExp(r"^import\s+'([^']+)'", multiLine: true).allMatches(f.readAsStringSync()))
              m.group(1)!.startsWith(app) ? m.group(1)!.substring(app.length) : m.group(1)!,
          ]),
    ];

/// The screen folder a ui/ path belongs to (`home`, `title_details`…), or null for ui/core.
String? screenOf(String path) {
  final m = RegExp(r'^ui/([^/]+)/').firstMatch(path);
  return m == null || m.group(1) == 'core' ? null : m.group(1);
}

bool isRepoImpl(String i) => RegExp(r'^data/repositories/.+_(remote|local)\.dart$').hasMatch(i);

void main() {
  final lib = readLib();
  Iterable<Source> under(String dir) => lib.where((s) => s.path.startsWith(dir));
  List<String> offenders(String dir, bool Function(String import) bad) => [
        for (final s in under(dir))
          for (final i in s.imports)
            if (bad(i)) '${s.path} → $i',
      ];

  test('lib/ was read', () => expect(lib.length, greaterThan(40)));

  test('every import in lib/ is a package import (easy to follow)', () {
    final relative = RegExp(r"^import\s+'(?!package:|dart:)", multiLine: true);
    final bad = [
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') && relative.hasMatch(f.readAsStringSync())) f.path,
    ];
    expect(bad, isEmpty);
  });

  test('domain is pure Dart: it imports only itself', () {
    expect(offenders('domain/', (i) => !i.startsWith('dart:') && !i.startsWith('domain/')), isEmpty);
  });

  test('API models know only the domain (and JSON)', () {
    expect(offenders('data/model/', (i) => !i.startsWith('dart:') && !i.startsWith('domain/') && !i.startsWith('data/model/') && !i.startsWith('package:json_annotation/')), isEmpty);
  });

  test('services hold no app logic: no repositories, domain rules or UI', () {
    expect(offenders('data/services/', (i) => i.startsWith('data/repositories/') || i.startsWith('ui/') || i.startsWith('domain/use_cases/') || i.startsWith('config/')), isEmpty);
  });

  test('repositories are never aware of each other, or of the UI', () {
    final bad = <String>[];
    for (final s in under('data/repositories/')) {
      final own = s.path.split('/')[2];
      for (final i in s.imports) {
        final other = i.startsWith('data/repositories/') ? i.split('/')[2] : null;
        if ((other != null && other != own) || i.startsWith('ui/') || i.startsWith('config/') || i.startsWith('routing/')) bad.add('${s.path} → $i');
      }
    }
    expect(bad, isEmpty);
  });

  test('the UI never reaches services, API models or a concrete repository', () {
    expect(offenders('ui/', (i) => i.startsWith('data/services/') || i.startsWith('data/model/') || isRepoImpl(i) || i.startsWith('package:dio/')), isEmpty);
  });

  test('screens never import each other; shared pieces live in ui/core', () {
    final bad = <String>[
      for (final s in lib.where((s) => s.path.startsWith('ui/')))
        for (final i in s.imports)
          if (i.startsWith('ui/') && screenOf(i) != null && screenOf(i) != screenOf(s.path)) '${s.path} → $i',
    ];
    expect(bad, isEmpty);
  });

  test('ui/core never depends on a screen or the router', () {
    expect(offenders('ui/core/', (i) => screenOf(i) != null || i == 'routing/router.dart'), isEmpty);
  });

  test('widgets hold no data calls: they read view models, not repositories', () {
    final bad = <String>[
      for (final s in lib.where((s) => s.path.contains('/widgets/') || s.path.startsWith('ui/core/ui/')))
        for (final i in s.imports)
          if (i.startsWith('data/') || i == 'config/dependencies.dart') '${s.path} → $i',
    ];
    expect(bad, isEmpty);
  });

  test('only config/ picks implementations (remote or local)', () {
    expect([for (final s in lib) for (final i in s.imports) if (isRepoImpl(i) && !s.path.startsWith('config/') && !s.path.startsWith('data/repositories/')) '${s.path} → $i'], isEmpty);
  });

  test('config never depends on the UI', () {
    expect(offenders('config/', (i) => i.startsWith('ui/') || i.startsWith('routing/')), isEmpty);
  });
}
