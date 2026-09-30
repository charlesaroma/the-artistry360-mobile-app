// ─── Film Rules ───────────────────────────────────────────────────
// Small facts about a title, ported from the web's utils (episodes.js,
// access.js, ageRatings.js, format.js) so the app and the site agree.
// Pure Dart, tested in test/domain/film_rules_test.dart.
import 'package:artistry360_stream/domain/models/film.dart';

/// "94% liked it": love + like over all ratings; null under 20 ratings.
int? likedPercent(Ratings? r) {
  if (r == null) return null;
  final total = r.love + r.like + r.meh;
  return total < 20 ? null : ((r.love + r.like) / total * 100).round();
}

/// 1:42:00 or 26:00; empty for zero.
String formatDuration(int seconds) {
  if (seconds <= 0) return '';
  final h = seconds ~/ 3600, m = (seconds % 3600) ~/ 60, s = seconds % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}

// ── Episodes ──

/// Out now: the video is ready and any scheduled release has passed.
bool isReleased(Episode e, DateTime now) => e.ready && (e.releaseAt == null || !e.releaseAt!.isAfter(now));

/// Seasons with at least one ready episode, in order, episodes sorted.
List<Season> listedSeasons(Film f) => [
      for (final s in [...f.seasons]..sort((a, b) => a.number.compareTo(b.number)))
        if (s.episodes.any((e) => e.ready))
          Season(number: s.number, title: s.title, episodes: s.episodes.where((e) => e.ready).toList()..sort((a, b) => a.number.compareTo(b.number))),
    ];

/// Every playable episode in order.
List<Episode> playableEpisodes(Film f, DateTime now) => [
      for (final s in listedSeasons(f))
        for (final e in s.episodes)
          if (isReleased(e, now)) e,
    ];

Episode? episodeById(Film f, String? id) {
  for (final s in f.seasons) {
    for (final e in s.episodes) {
      if (e.id == id) return e;
    }
  }
  return null;
}

/// The episode after [id], if one is out.
Episode? nextEpisode(Film f, String id, DateTime now) {
  final all = playableEpisodes(f, now);
  final i = all.indexWhere((e) => e.id == id);
  return i >= 0 && i + 1 < all.length ? all[i + 1] : null;
}

// ── Age ratings ──

const _meanings = {
  'G': ('General', 'Suitable for all ages.'),
  'PG': ('Parental guidance', 'Some scenes may not suit young children. Parents may want to watch first.'),
  '13+': ('Teens', 'Suitable for ages 13 and over.'),
  '16+': ('Older teens', 'Suitable for ages 16 and over.'),
  '18+': ('Adults only', 'For adults only.'),
};

/// ("Parental guidance", "Some scenes may not suit…") for a rating.
(String name, String meaning)? ratingMeaning(String? rating) => _meanings[rating];

/// "Violence, language and alcohol".
String advisoryLine(List<String> items) {
  final words = [for (var i = 0; i < items.length; i++) i == 0 ? items[i] : items[i].toLowerCase()];
  if (words.isEmpty) return '';
  if (words.length == 1) return words.first;
  return '${words.sublist(0, words.length - 1).join(', ')} and ${words.last}';
}
