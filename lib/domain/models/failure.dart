/// What went wrong, in the app's own terms. The data layer turns HTTP and
/// storage errors into one of these, so screens never see dio, status codes
/// or JSON (docs/02-architecture.md, Errors). Pure Dart.
sealed class Failure implements Exception {
  const Failure(this.message);

  /// Safe to show to the member.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// No connection, or the server didn't answer in time (SRS E-09: offer Retry).
final class Offline extends Failure {
  const Offline([super.message = "You're offline. Check your connection and try again."]);
}

/// Not signed in, or the session expired.
final class Unauthorized extends Failure {
  const Unauthorized([super.message = 'Please sign in again.']);
}

/// Signed in, but this title isn't in the member's plan or purchases. The app
/// shows a neutral message (reader app: no prices, no links to buy).
final class Locked extends Failure {
  const Locked([super.message = "This title isn't included in your membership."]);
}

/// The member backed out of a purchase: not an error, nothing to show.
final class Cancelled extends Failure {
  const Cancelled([super.message = 'Purchase cancelled.']);
}

final class NotFound extends Failure {
  const NotFound([super.message = "This isn't available."]);
}

/// The input was rejected; [fieldErrors] are keyed by field name.
final class Invalid extends Failure {
  const Invalid(super.message, {this.fieldErrors = const {}});
  final Map<String, String> fieldErrors;
}

final class Unknown extends Failure {
  const Unknown([super.message = 'Something went wrong. Try again.', this.reference]);

  /// The server's requestId, to quote when reporting a problem.
  final String? reference;
}
