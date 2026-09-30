import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/auth_repository.dart';

part 'auth_providers.g.dart';

/// The auth port. Declared here, bound in `app/di.dart` (demo or HTTP), and
/// overridden with fakes in tests.
@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => throw UnimplementedError('Bound in app/di.dart');
