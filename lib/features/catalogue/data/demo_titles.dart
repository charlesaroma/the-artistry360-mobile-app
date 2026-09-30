import 'film.dart';

String _img(String id, int w, int h) => 'https://images.unsplash.com/$id?auto=format&fit=crop&q=80&w=$w&h=$h';

/// A few titles from the stream site's demo seed, for running without the API.
final demoTitles = <Film>[
  Film(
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
    access: const Access(tier: 'subscription'),
  ),
  Film(
    id: 'ttl_002',
    title: 'Monologue Masterclass: Finding the Want',
    type: 'class',
    synopsis: 'Alexon breaks down how an actor finds the objective under every line.',
    poster: _img('photo-1507676184212-d03ab07a01bf', 480, 720),
    backdrop: _img('photo-1507676184212-d03ab07a01bf', 1280, 720),
    releaseYear: 2026,
    ageRating: 'G',
    access: const Access(tier: 'free'),
  ),
  Film(
    id: 'ttl_004',
    title: 'Boda Nights',
    type: 'film',
    synopsis: "One rider, one fare across Kampala after midnight, and a passenger who isn't who she says.",
    poster: _img('photo-1519608487953-e999c86e7455', 480, 720),
    backdrop: _img('photo-1492691527719-9d1e07e534b4', 1280, 720),
    releaseYear: 2026,
    ageRating: '16+',
    advisories: const ['Violence', 'Language', 'Alcohol'],
    access: const Access(tier: 'ppv'),
  ),
  Film(
    id: 'ttl_020',
    title: 'Campus Lights',
    type: 'series',
    format: 'series',
    synopsis: 'One intake of Artistry360 students, two years, and the cameras that never switch off.',
    poster: _img('photo-1522869635100-9f4c5e86aa37', 480, 720),
    backdrop: _img('photo-1523580494863-6f3031224c94', 1280, 720),
    releaseYear: 2026,
    ageRating: '13+',
    access: const Access(tier: 'subscription'),
  ),
];
