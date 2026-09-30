// Every demo file parses through the same API models as the real API's
// JSON. If the export script or a model drifts, this fails first.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/data/model/comment_api_model.dart';
import 'package:artistry360_stream/data/model/site_api_model.dart';
import 'package:artistry360_stream/data/model/title_api_model.dart';
import 'package:artistry360_stream/domain/models/film.dart';

dynamic demo(String name) => jsonDecode(File('assets/demo/$name.json').readAsStringSync());

void main() {
  final titles = [for (final j in demo('titles') as List) TitleApiModel.fromJson(j as Map<String, dynamic>).toEntity()];

  test('every title parses, with the fields screens rely on', () {
    expect(titles, hasLength(greaterThan(10)));
    for (final t in titles) {
      expect(t.poster, startsWith('https://'), reason: t.id);
      expect(t.ageRating, isNotNull, reason: t.id);
    }
  });

  test('series have episodes; films have a length', () {
    final series = titles.where((t) => t.isSeries).toList();
    expect(series, isNotEmpty);
    for (final s in series) {
      expect(s.seasons.expand((x) => x.episodes), isNotEmpty, reason: s.id);
    }
    for (final f in titles.where((t) => !t.isSeries)) {
      expect(f.durationSeconds, greaterThan(0), reason: f.id);
    }
  });

  test('every access tier appears, so each state can be seen in the demo', () {
    expect(titles.map((t) => t.access).toSet(), AccessTier.values.toSet());
  });

  test('the site config parses and names real titles and sources', () {
    final site = SiteApiModel.fromJson(demo('site') as Map<String, dynamic>).toEntity();
    final ids = titles.map((t) => t.id).toSet();
    expect(site.heroIds.every(ids.contains), isTrue);
    expect(site.rows, isNotEmpty);
    expect(site.community.isShown, isTrue);
  });

  test('comment threads parse and belong to real titles', () {
    final threads = demo('comments') as Map<String, dynamic>;
    final ids = titles.map((t) => t.id).toSet();
    for (final e in threads.entries) {
      expect(ids, contains(e.key));
      for (final c in e.value as List) {
        CommentApiModel.fromJson(c as Map<String, dynamic>).toEntity();
      }
    }
  });
}
