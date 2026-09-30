import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'session_expiry.g.dart';

/// A hook the HTTP layer calls when a token refresh fails. The session sets
/// it, so neither has to import the other.
@Riverpod(keepAlive: true)
class SessionExpiry extends _$SessionExpiry {
  @override
  Future<void> Function() build() => () async {};
  void set(Future<void> Function() onExpired) => state = onExpired;
}
