import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/data/repositories/playback/playback_repository_local.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/member.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Member? who;
  final repo = PlaybackRepositoryLocal(() => who);
  final subscriber = Member(
    id: 'm1',
    name: 'Nakato',
    email: 'n@example.com',
    subscription: Subscription(planId: 'plan_monthly', status: 'active', renewsAt: DateTime(2099)),
  );

  test('signed out cannot play', () {
    who = null;
    expect(repo.start('ttl_002'), throwsA(isA<Unauthorized>()));
  });

  test('a free title plays for anyone signed in, with an ad', () async {
    who = const Member(id: 'm0', name: 'Guest', email: 'g@example.com');
    final grant = await repo.start('ttl_002');
    expect(grant.url, endsWith('.m3u8'));
    expect(grant.adBreaks, isNotEmpty);
  });

  test('a subscriber can play plan titles but not unbought pay-per-view ones', () async {
    who = subscriber;
    expect((await repo.start('ttl_001')).adBreaks, isEmpty);
    expect(repo.start('ttl_012'), throwsA(isA<Locked>()));
  });

  test('an episode carries its intro, for Skip intro', () async {
    who = subscriber;
    final grant = await repo.start('ttl_020', episodeId: 'cl_s1e1');
    expect(grant.intro?.end, greaterThan(grant.intro!.start));
    expect(repo.start('ttl_020', episodeId: 'nope'), throwsA(isA<NotFound>()));
  });

  test('demo subtitles come from the bundled WebVTT files', () async {
    final text = await repo.captionText(const Caption(lang: 'en', label: 'English', src: '/captions/demo-en.vtt'));
    expect(text, startsWith('WEBVTT'));
    expect(repo.captionText(const Caption(lang: 'x', label: 'x', src: '/captions/missing.vtt')), throwsA(isA<NotFound>()));
  });
}
