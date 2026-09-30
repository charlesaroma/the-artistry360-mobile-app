// ─── Money ────────────────────────────────────────────────────────

/// "UGX 20,000". Uganda shillings have no minor unit.
String formatUGX(num amount) {
  final digits = amount.round().toString();
  final grouped = digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return 'UGX $grouped';
}
