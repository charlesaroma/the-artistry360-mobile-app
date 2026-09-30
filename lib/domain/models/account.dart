// ─── Account ──────────────────────────────────────────────────────
// What the Account tab shows besides the member: devices, payments,
// notification choices and help. Pure Dart.

/// A phone, tablet or browser signed in to the account.
class DeviceSession {
  const DeviceSession({required this.id, required this.name, required this.kind, required this.lastActive, this.place = '', this.current = false});
  final String id;

  /// "iPhone 18 Pro", "Chrome on Windows".
  final String name;
  final DeviceKind kind;
  final DateTime lastActive;

  /// "Kampala, Uganda", from the sign-in address; may be empty.
  final String place;

  /// This phone: can't be signed out from the list (use Sign out).
  final bool current;
}

enum DeviceKind { phone, tablet, browser, tv }

/// One payment: a plan period or a film rental.
class PaymentRecord {
  const PaymentRecord({required this.id, required this.date, required this.description, required this.amountLabel, required this.method, this.refunded = false});
  final String id;
  final DateTime date;

  /// "Monthly plan", "Rental: Boda Nights".
  final String description;

  /// "UGX 20,000".
  final String amountLabel;

  /// "App Store", "Google Play", "MTN MoMo (PesaPal)".
  final String method;
  final bool refunded;
}

/// Push notifications the member chose. Account and billing messages
/// (receipts, a failed renewal) always come and can't be turned off.
class NotificationPrefs {
  const NotificationPrefs({this.newReleases = true, this.reminders = true});
  final bool newReleases;

  /// Live classes and titles you saved coming out.
  final bool reminders;

  NotificationPrefs copyWith({bool? newReleases, bool? reminders}) =>
      NotificationPrefs(newReleases: newReleases ?? this.newReleases, reminders: reminders ?? this.reminders);
}

class FaqItem {
  const FaqItem({required this.question, required this.answer});
  final String question;
  final String answer;
}
