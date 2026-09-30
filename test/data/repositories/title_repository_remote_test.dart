import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/data/repositories/titles/title_repository_remote.dart';
import 'package:artistry360_stream/data/services/api/api_error.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/film.dart';

import '../../../testing/fakes/fake_api_client.dart';

Map<String, dynamic> wire({String tier = 'free', String? format}) => {
      'id': 'ttl_1',
      'title': 'Kings & Queens',
      'type': 'film',
      'synopsis': 'A drama club shoots its first film.',
      'poster': 'https://example.org/p.jpg',
      'ageRating': '13+',
      'advisories': ['Language'],
      'access': {'tier': tier, 'priceUGX': 15000},
      'format': ?format,
      'releaseYear': 2025,
      'playbackUrl': 'https://example.org/secret.m3u8',
      'extraFieldTheAppIgnores': true,
    };

TitleRepositoryRemote repo(List<Map<String, dynamic>> titles) =>
    TitleRepositoryRemote(FakeApiClient(responses: {'GET /streaming/titles': titles, 'GET /streaming/titles/ttl_1': titles.firstOrNull}));

void main() {
  test('maps the API JSON to the Film entity', () async {
    final f = (await repo([wire(tier: 'ppv', format: 'series')]).titles()).single;
    expect(f.title, 'Kings & Queens');
    expect(f.access, AccessTier.payPerView);
    expect(f.isSeries, isTrue);
    expect(f.advisories, ['Language']);
    expect(f.heroImage, 'https://example.org/p.jpg', reason: 'no backdrop: falls back to the poster');
  });

  test('an unknown access tier locks the title instead of opening it', () async {
    expect((await repo([wire(tier: 'mystery')]).title('ttl_1')).access, AccessTier.subscription);
  });

  test('no connection becomes Offline', () {
    final r = TitleRepositoryRemote(FakeApiClient(error: const ApiError(code: 'network', message: 'x')));
    expect(r.titles(), throwsA(isA<Offline>()));
  });

  test('a 404 becomes NotFound, carrying the server message', () {
    final r = TitleRepositoryRemote(FakeApiClient(error: const ApiError(code: 'not_found', message: 'Gone.', status: 404)));
    expect(r.title('x'), throwsA(isA<NotFound>().having((f) => f.message, 'message', 'Gone.')));
  });

  test('a 403 becomes Locked', () {
    final r = TitleRepositoryRemote(FakeApiClient(error: const ApiError(code: 'forbidden', message: 'No.', status: 403)));
    expect(r.title('x'), throwsA(isA<Locked>()));
  });
}
