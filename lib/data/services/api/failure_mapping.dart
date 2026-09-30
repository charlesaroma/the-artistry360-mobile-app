import 'package:artistry360_stream/data/services/api/api_error.dart';
import 'package:artistry360_stream/domain/models/failure.dart';

/// HTTP errors → domain failures. Repository implementations call this so
/// nothing above the data layer sees an [ApiError].
Failure toFailure(ApiError e) {
  if (e.isOffline) return const Offline();
  if (e.isUnauthorized) return const Unauthorized();
  if (e.status == 403 || e.code == 'locked') return Locked(e.message);
  if (e.status == 404) return NotFound(e.message);
  if (e.status == 422 || e.fieldErrors.isNotEmpty) return Invalid(e.message, fieldErrors: e.fieldErrors);
  if (e.status == 401 || e.code == 'invalid_credentials') return Invalid(e.message);
  return Unknown(e.message, e.requestId);
}

/// Runs [call], rethrowing any [ApiError] as a [Failure].
Future<T> guard<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on ApiError catch (e) {
    throw toFailure(e);
  }
}
