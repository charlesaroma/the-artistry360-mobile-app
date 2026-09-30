// ─── Site Config ──────────────────────────────────────────────────
// The Studio's settings for Home: which titles lead the hero, which rows
// show in what order, and the community card. Pure Dart.

class SiteConfig {
  const SiteConfig({required this.heroIds, required this.rows, required this.community});

  /// Titles for the hero carousel, in order.
  final List<String> heroIds;

  /// Enabled rows only, in the Studio's order.
  final List<RowSpec> rows;
  final Community community;
}

/// One Home row: a label and where its titles come from (see [resolveRow]).
class RowSpec {
  const RowSpec({required this.id, required this.label, required this.source});
  final String id;
  final String label;

  /// `trending`, `continue`, `new`, `tier:free`, `type:class`, `category:cat_drama`…
  final String source;
}

/// The WhatsApp card. Links are only kept when they pass [isCommunityLink].
class Community {
  const Community({required this.enabled, this.heading = '', this.body = '', this.channelUrl, this.groupUrl});
  final bool enabled;
  final String heading;
  final String body;
  final String? channelUrl;
  final String? groupUrl;

  bool get isShown => enabled && (channelUrl != null || groupUrl != null);
}

/// Only https links to WhatsApp are opened from the card, whatever the
/// server sends: a tampered config can't send members somewhere else.
bool isCommunityLink(String? url) {
  final u = Uri.tryParse(url ?? '');
  return u != null && u.scheme == 'https' && const {'whatsapp.com', 'chat.whatsapp.com', 'www.whatsapp.com'}.contains(u.host);
}
