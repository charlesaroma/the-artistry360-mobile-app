import '../../../core/api/api_client.dart';
import '../../../core/api/api_error.dart';
import 'film_dto.dart';

/// Where titles come from, as DTOs. Two sources behind one interface: the API,
/// and a demo seed for running without it.
abstract interface class CatalogueSource {
  Future<List<FilmDto>> titles();
  Future<FilmDto> title(String id);
}

/// `GET streaming/titles` (published only) and `GET streaming/titles/:id`.
class CatalogueRemoteSource implements CatalogueSource {
  CatalogueRemoteSource(this._api);
  final ApiClient _api;

  @override
  Future<List<FilmDto>> titles() async {
    final list = await _api.get<List<dynamic>>('/streaming/titles', query: {'published': true});
    return list.map((j) => FilmDto.fromJson(j as Map<String, dynamic>)).toList();
  }

  @override
  Future<FilmDto> title(String id) async => FilmDto.fromJson(await _api.get<Map<String, dynamic>>('/streaming/titles/$id'));
}

String _img(String id, int w, int h) => 'https://images.unsplash.com/$id?auto=format&fit=crop&q=80&w=$w&h=$h';

/// A few titles from the stream site's demo seed, in the API's JSON shape.
class CatalogueDemoSource implements CatalogueSource {
  static final _seed = <FilmDto>[
    FilmDto(
      id: 'ttl_001',
      title: 'Kings & Queens',
      type: 'film',
      synopsis: 'A high-school drama club shoots its first film and learns what it costs to tell the truth on camera.',
      description: 'Shot over six weekends in Kampala with Artistry360 students in every role.',
      poster: _img('photo-1485846234645-a62644f84728', 480, 720),
      backdrop: _img('photo-1478720568477-152d9b164e26', 1280, 720),
      releaseYear: 2025,
      ageRating: '13+',
      advisories: const ['Language'],
      categoryIds: const ['cat_drama'],
      access: const AccessDto(tier: 'subscription'),
    ),
    FilmDto(
      id: 'ttl_002',
      title: 'Monologue Masterclass: Finding the Want',
      type: 'class',
      synopsis: 'Alexon breaks down how an actor finds the objective under every line.',
      poster: _img('photo-1507676184212-d03ab07a01bf', 480, 720),
      backdrop: _img('photo-1507676184212-d03ab07a01bf', 1280, 720),
      releaseYear: 2026,
      ageRating: 'G',
      access: const AccessDto(tier: 'free'),
    ),
    FilmDto(
      id: 'ttl_004',
      title: 'Boda Nights',
      type: 'film',
      synopsis: "One rider, one fare across Kampala after midnight, and a passenger who isn't who she says.",
      poster: _img('photo-1519608487953-e999c86e7455', 480, 720),
      backdrop: _img('photo-1492691527719-9d1e07e534b4', 1280, 720),
      releaseYear: 2026,
      ageRating: '16+',
      advisories: const ['Violence', 'Language', 'Alcohol'],
      access: const AccessDto(tier: 'ppv'),
    ),
    FilmDto(
      id: 'ttl_020',
      title: 'Campus Lights',
      type: 'series',
      format: 'series',
      synopsis: 'One intake of Artistry360 students, two years, and the cameras that never switch off.',
      poster: _img('photo-1522869635100-9f4c5e86aa37', 480, 720),
      backdrop: _img('photo-1523580494863-6f3031224c94', 1280, 720),
      releaseYear: 2026,
      ageRating: '13+',
      access: const AccessDto(tier: 'subscription'),
    ),
  ];

  @override
  Future<List<FilmDto>> titles() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _seed;
  }

  @override
  Future<FilmDto> title(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return _seed.firstWhere(
      (t) => t.id == id,
      orElse: () => throw const ApiError(code: 'not_found', message: "This title isn't available.", status: 404),
    );
  }
}
