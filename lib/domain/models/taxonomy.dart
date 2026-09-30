// ─── Taxonomy ─────────────────────────────────────────────────────
// Types (Film, Series, Class Replay…) and categories (Drama, Comedy…),
// edited in the Studio. Pure Dart.

/// A type or a category: an id and the name shown to members.
class Tag {
  const Tag({required this.id, required this.name});
  final String id;
  final String name;
}

/// Both lists, with quick name lookups.
class Taxonomy {
  const Taxonomy({required this.types, required this.categories});
  final List<Tag> types;
  final List<Tag> categories;

  String typeName(String id) => types.where((t) => t.id == id).firstOrNull?.name ?? '';
  String categoryName(String id) => categories.where((c) => c.id == id).firstOrNull?.name ?? '';
}
