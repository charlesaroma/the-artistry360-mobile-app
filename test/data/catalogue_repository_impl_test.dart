import 'package:artistry360_stream/core/api/api_error.dart';
import 'package:artistry360_stream/core/errors/failure.dart';
import 'package:artistry360_stream/features/catalogue/data/catalogue_repository_impl.dart';
import 'package:artistry360_stream/features/catalogue/data/catalogue_sources.dart';
import 'package:artistry360_stream/features/catalogue/data/film_dto.dart';
import 'package:artistry360_stream/features/catalogue/domain/film.dart';
import 'package:flutter_test/flutter_test.dart';

/// A source that returns what it's given, or throws the given error.
class StubSource implements CatalogueSource {
  StubSource({this.json = const [], this.error});
  final List<Map<String, dynamic>> json;
  final ApiError? error;

  @override
  Future<List<FilmDto>> titles() async {
    if (error != null) throw error!;
    return json.map(FilmDto.fromJson).toList();
  }

  @override
  Future<FilmDto> title(String id) async => (await titles()).firstWhere((t) => t.id == id);
}

Map<String, dynamic> wire({String tier = 'free', String? format}) => {
      'id': 'ttl_1',
      'title': 'Kings & Queens',
      'type': 'film',
      'synopsis': 'A drama club shoots its first film.',
      'poster': 'https://example.org/p.jpg',
      'ageRating': '13+',
      'advisories': ['Language'],
      'access': {'tier': tier},
      'format': ?format,
      'releaseYear': 2025,
      'extraFieldTheAppIgnores': true,
    };

void main() {
  test('maps the API JSON to the Film entity', () async {
    final films = await CatalogueRepositoryImpl(StubSource(json: [wire(tier: 'ppv', format: 'series')])).titles();
    final f = films.single;
    expect(f.title, 'Kings & Queens');
    expect(f.access, AccessTier.payPerView);
    expect(f.isSeries, isTrue);
    expect(f.advisories, ['Language']);
    expect(f.heroImage, 'https://example.org/p.jpg', reason: 'no backdrop: falls back to the poster');
  });

  test('an unknown access tier locks the title instead of opening it', () async {
    final f = (await CatalogueRepositoryImpl(StubSource(json: [wire(tier: 'mystery')])).titles()).single;
    expect(f.access, AccessTier.subscription);
  });

  test('no connection becomes the Offline failure', () async {
    final repo = CatalogueRepositoryImpl(StubSource(error: const ApiError(code: 'network', message: 'x')));
    expect(repo.titles(), throwsA(isA<Offline>()));
  });

  test('a 404 becomes NotFound, carrying the server message', () async {
    final repo = CatalogueRepositoryImpl(StubSource(error: const ApiError(code: 'not_found', message: 'Gone.', status: 404)));
    expect(repo.titles(), throwsA(isA<NotFound>().having((f) => f.message, 'message', 'Gone.')));
  });

  test('a server error keeps its requestId for support', () async {
    final repo = CatalogueRepositoryImpl(StubSource(error: const ApiError(code: 'http_500', message: 'Oops.', status: 500, requestId: 'req_9')));
    expect(repo.titles(), throwsA(isA<Unknown>().having((f) => f.reference, 'reference', 'req_9')));
  });
}
