// ─── Code Size Test ───────────────────────────────────────────────
// Keeps code easy to read and navigate (docs/03-flutter-dos-and-donts.md,
// Code layout). Hard limits; the targets are lower:
//
//   | Unit          | Target | Fails above | If exceeded                              |
//   |---------------|--------|-------------|------------------------------------------|
//   | A Dart file   | 250    | 300 lines   | Move helpers, models or widgets to files |
//   | A build()     | 80     | 100 lines   | Extract sub-trees into widget classes    |
//
// Generated files (*.g.dart) and brand_paths.dart (exported SVG data) are skipped.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const maxFileLines = 300;
const maxBuildLines = 100;

Iterable<File> sources() => Directory('lib')
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart') && !f.path.endsWith('brand_paths.dart'));

/// Line counts of each `build(` method, measured from its opening line to
/// the closing brace at the same indent.
Iterable<(String, int)> buildMethods(File f) sync* {
  final lines = f.readAsLinesSync();
  for (var i = 0; i < lines.length; i++) {
    final m = RegExp(r'^(\s*)Widget build\(').firstMatch(lines[i]);
    if (m == null) continue;
    final indent = m.group(1)!;
    var j = i;
    // One-line `=>` builds end at the first line ending with ';' at this depth.
    if (lines[i].contains('=>')) {
      while (j < lines.length && !lines[j].trimRight().endsWith(';')) {
        j++;
      }
    } else {
      j = i + 1;
      while (j < lines.length && lines[j] != '$indent}') {
        j++;
      }
    }
    yield ('${f.path}:${i + 1}', j - i + 1);
  }
}

void main() {
  test('no Dart file is over $maxFileLines lines', () {
    final long = [
      for (final f in sources())
        if (f.readAsLinesSync().length case final n when n > maxFileLines) '${f.path}: $n lines',
    ];
    expect(long, isEmpty);
  });

  test('no build() method is over $maxBuildLines lines', () {
    final long = [
      for (final f in sources())
        for (final (where, n) in buildMethods(f))
          if (n > maxBuildLines) '$where: $n lines',
    ];
    expect(long, isEmpty);
  });
}
