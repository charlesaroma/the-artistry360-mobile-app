import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Enforces docs/02-architecture.md: dependencies point inward. Reads every
/// file in lib/ and checks what it imports against its layer.

class Source {
  Source(this.path, this.imports);
  final String path; // relative to lib/, e.g. features/catalogue/domain/film.dart
  final List<String> imports; // resolved to lib/-relative paths or package names
}

List<Source> readLib() {
  final lib = Directory('lib');
  return lib
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'))
      .map((f) {
    final rel = f.path.substring('lib/'.length);
    final dir = File(rel).parent.path;
    final imports = RegExp(r'''^import\s+'([^']+)';''', multiLine: true)
        .allMatches(f.readAsStringSync())
        .map((m) => m.group(1)!)
        .map((i) => i.startsWith('package:artistry360_stream/')
            ? i.substring('package:artistry360_stream/'.length)
            : i.startsWith('package:') || i.startsWith('dart:')
                ? i
                : Uri.parse('$dir/').resolve(i).path)
        .toList();
    return Source(rel, imports);
  }).toList();
}

String? layerOf(String path) => RegExp(r'^features/[^/]+/(domain|data|application|presentation)/').firstMatch(path)?.group(1);
String? featureOf(String path) => RegExp(r'^features/([^/]+)/').firstMatch(path)?.group(1);

void main() {
  final sources = readLib();

  test('lib/ was read', () => expect(sources.length, greaterThan(10)));

  test('domain is pure Dart: no Flutter, packages or outer layers', () {
    final bad = <String>[];
    for (final s in sources.where((s) => layerOf(s.path) == 'domain')) {
      for (final i in s.imports) {
        final allowed = i.startsWith('dart:') || (layerOf(i) == 'domain') || i.startsWith('core/errors/');
        if (!allowed) bad.add('${s.path} → $i');
      }
    }
    expect(bad, isEmpty);
  });

  test('application never reaches data, presentation or the HTTP client', () {
    final bad = <String>[
      for (final s in sources.where((s) => layerOf(s.path) == 'application'))
        for (final i in s.imports)
          if (layerOf(i) == 'data' || layerOf(i) == 'presentation' || i.startsWith('core/api/') || i.startsWith('package:dio/')) '${s.path} → $i',
    ];
    expect(bad, isEmpty);
  });

  test('presentation never reaches data or the HTTP client', () {
    final bad = <String>[
      for (final s in sources.where((s) => layerOf(s.path) == 'presentation'))
        for (final i in s.imports)
          if (layerOf(i) == 'data' || i.startsWith('core/api/') || i.startsWith('package:dio/')) '${s.path} → $i',
    ];
    expect(bad, isEmpty);
  });

  test('data never reaches application or presentation', () {
    final bad = <String>[
      for (final s in sources.where((s) => layerOf(s.path) == 'data'))
        for (final i in s.imports)
          if (layerOf(i) == 'application' || layerOf(i) == 'presentation') '${s.path} → $i',
    ];
    expect(bad, isEmpty);
  });

  test('features meet only through domain (and application state, for presentation)', () {
    final bad = <String>[];
    for (final s in sources.where((s) => featureOf(s.path) != null)) {
      for (final i in s.imports) {
        final other = featureOf(i);
        if (other == null || other == featureOf(s.path)) continue;
        final ok = layerOf(i) == 'domain' || (layerOf(s.path) == 'presentation' && layerOf(i) == 'application');
        if (!ok) bad.add('${s.path} → $i');
      }
    }
    expect(bad, isEmpty);
  });

  test('core never depends on a feature', () {
    final bad = <String>[
      for (final s in sources.where((s) => s.path.startsWith('core/')))
        for (final i in s.imports)
          if (featureOf(i) != null) '${s.path} → $i',
    ];
    expect(bad, isEmpty);
  });
}
