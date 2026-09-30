// ─── Validate Input ───────────────────────────────────────────────
// Checks on what a member types, before it is sent. The server checks
// again; these only give quick, friendly messages. Pure Dart.

final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

String? emailProblem(String email) => _email.hasMatch(email.trim()) ? null : 'Enter a valid email address.';

/// The web's rule: at least 8 characters.
String? passwordProblem(String password) => password.length >= 8 ? null : 'Use at least 8 characters.';

String? nameProblem(String name) {
  final t = name.trim();
  if (t.isEmpty) return 'Enter your name.';
  return t.length > 60 ? 'Keep it under 60 characters.' : null;
}

/// A Ugandan mobile number in international form (+2567XXXXXXXX), from
/// 07XX XXX XXX, 7XXXXXXXX, 2567… or +2567…; null when it isn't one.
String? normalizePhone(String input) {
  final digits = input.replaceAll(RegExp(r'[\s\-()]'), '');
  final m = RegExp(r'^(?:\+?256|0)?(7\d{8})$').firstMatch(digits);
  return m == null ? null : '+256${m.group(1)}';
}

/// The code texted to the phone: six digits.
bool isOtpCode(String code) => RegExp(r'^\d{6}$').hasMatch(code.trim());

/// The web's guard on deleting an account: type DELETE.
bool confirmsDelete(String typed) => typed.trim().toUpperCase() == 'DELETE';
