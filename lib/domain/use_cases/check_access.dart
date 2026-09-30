import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/member.dart';

/// Whether [member] can watch [film], so the title page can offer Play or say
/// it isn't in their plan. Only a hint: the API checks again when playback
/// starts (`POST streaming/playback`). Kept here, not in a widget, so the
/// rule is written once and tested (test/domain/access_policy_test.dart).
bool canWatch(Film film, Member? member) {
  if (member == null) return false;
  return switch (film.access) {
    AccessTier.free => true,
    AccessTier.subscription => member.isSubscribed,
    AccessTier.payPerView => member.purchases.contains(film.id),
  };
}
