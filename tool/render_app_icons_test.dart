// ─── Render App Icons ─────────────────────────────────────────────
// Draws the Orbit A app icon (brand/README.md: "symbol on a black square")
// from the same SVG geometry as the websites' favicon.svg, and writes the
// 1024 px sources that flutter_launcher_icons turns into every size:
//
//   flutter test tool/render_app_icons_test.dart
//   dart run flutter_launcher_icons
//
// Two files: a full square for iOS (no transparency, no rounded corners;
// iOS rounds it), and a transparent mark inside Android's adaptive-icon
// safe zone (the background colour is set in pubspec.yaml).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_drawing/path_drawing.dart';

const orange = Color(0xFFF67D12);
const cream = Color(0xFFFAF7F2);
const black = Color(0xFF0B0A09);

/// The mark in its 512 box (favicon.svg / artistry360-icon-on-dark.svg).
void paintMark(Canvas c) {
  final fill = Paint()..color = orange;
  c.drawPath(
    parseSvgPathData('M413.81 123.59 A206 206 0 1 1 263.19 50.13'),
    Paint()
      ..color = orange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 30
      ..strokeCap = StrokeCap.round,
  );
  c.drawCircle(const Offset(352.7, 74.1), 21, fill);
  final a = parseSvgPathData('M256 118 L374 384 L322 384 L256 235.2 L190 384 L138 384 Z');
  c.drawPath(a, fill);
  c.drawPath(a, Paint()..color = orange..style = PaintingStyle.stroke..strokeWidth = 6..strokeJoin = StrokeJoin.round);
  final play = parseSvgPathData('M241 306 L241 366 L292 336 Z');
  c.drawPath(play, Paint()..color = cream);
  c.drawPath(play, Paint()..color = cream..style = PaintingStyle.stroke..strokeWidth = 8..strokeJoin = StrokeJoin.round);
}

/// A [size] px PNG with the mark at [scale] of the canvas, centred.
Future<void> render(String path, {required double scale, Color? background, int size = 1024}) async {
  final recorder = ui.PictureRecorder();
  final c = Canvas(recorder);
  if (background != null) c.drawRect(Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()), Paint()..color = background);
  final s = size * scale / 512;
  c.translate((size - 512 * s) / 2, (size - 512 * s) / 2);
  c.scale(s);
  paintMark(c);
  final image = await recorder.endRecording().toImage(size, size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  test('render the app icon sources', () async {
    // iOS: full bleed, no alpha. The mark at 80% leaves room inside the
    // rounded corners iOS applies.
    await render('assets/icon/app-icon.png', scale: 0.80, background: black);
    // Android adaptive foreground: the mark within the central 66% safe zone.
    await render('assets/icon/adaptive-foreground.png', scale: 0.56);
    expect(File('assets/icon/app-icon.png').existsSync(), isTrue);
  });
}
