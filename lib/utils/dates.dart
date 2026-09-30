// ─── Dates ────────────────────────────────────────────────────────
// Short, friendly dates in British English, without a locale package.

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "5 Nov", or "5 Nov 2027" when it isn't this year.
String shortDate(DateTime d, {DateTime? now}) {
  final local = d.toLocal();
  final year = (now ?? DateTime.now()).year;
  return '${local.day} ${_months[local.month - 1]}${local.year == year ? '' : ' ${local.year}'}';
}

/// "just now", "5 min ago", "3 h ago", "2 days ago", then a date.
String timeAgo(DateTime d, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(d);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inHours < 1) return '${diff.inMinutes} min ago';
  if (diff.inDays < 1) return '${diff.inHours} h ago';
  if (diff.inDays < 7) return diff.inDays == 1 ? 'yesterday' : '${diff.inDays} days ago';
  return shortDate(d, now: now);
}
