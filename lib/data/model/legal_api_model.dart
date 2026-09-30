// ─── Legal API Model ──────────────────────────────────────────────
// `GET content/legal/:doc` (assets/demo/legal/*.json): the website's legal
// pages. Blocks are a paragraph (a string), `{ list }` or `{ table }`, so
// this one is parsed by hand.
import 'package:artistry360_stream/domain/models/legal_doc.dart';

LegalDoc legalDocFromJson(Map<String, dynamic> json) => LegalDoc(
      slug: json['slug'] as String,
      title: json['title'] as String,
      updated: '${json['updated'] ?? ''}',
      summary: [for (final s in json['summary'] as List? ?? const []) '$s'],
      sections: [
        for (final s in (json['sections'] as List? ?? const []).cast<Map<String, dynamic>>())
          LegalSection(
            id: '${s['id']}',
            title: '${s['title']}',
            blocks: [for (final b in s['blocks'] as List? ?? const []) ?_block(b)],
          ),
      ],
    );

LegalBlock? _block(Object? b) {
  if (b is String) return LegalParagraph(b);
  if (b is! Map) return null;
  if (b['list'] is List) return LegalList([for (final i in b['list'] as List) '$i']);
  final table = b['table'];
  if (table is Map) {
    return LegalTable(
      head: [for (final h in table['head'] as List? ?? const []) '$h'],
      rows: [for (final r in table['rows'] as List? ?? const []) [for (final c in r as List) '$c']],
    );
  }
  return null; // A block type this app version doesn't know: skip it.
}
