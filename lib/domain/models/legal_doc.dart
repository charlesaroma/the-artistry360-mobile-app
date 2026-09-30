// ─── Legal Doc ────────────────────────────────────────────────────
// A legal page (Terms, Privacy…), the same text as the website's. Pure Dart.

class LegalDoc {
  const LegalDoc({required this.slug, required this.title, required this.updated, this.summary = const [], this.sections = const []});
  final String slug;
  final String title;

  /// "30 September 2026".
  final String updated;

  /// The short version, shown first.
  final List<String> summary;
  final List<LegalSection> sections;
}

class LegalSection {
  const LegalSection({required this.id, required this.title, required this.blocks});
  final String id;
  final String title;
  final List<LegalBlock> blocks;
}

/// A paragraph, a bulleted list or a table.
sealed class LegalBlock {
  const LegalBlock();
}

final class LegalParagraph extends LegalBlock {
  const LegalParagraph(this.text);
  final String text;
}

final class LegalList extends LegalBlock {
  const LegalList(this.items);
  final List<String> items;
}

final class LegalTable extends LegalBlock {
  const LegalTable({required this.head, required this.rows});
  final List<String> head;
  final List<List<String>> rows;
}
