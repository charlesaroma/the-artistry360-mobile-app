import 'package:flutter_riverpod/misc.dart' show Override;

import '../core/api/api_client.dart';
import '../core/env/env.dart';
import '../features/auth/application/auth_providers.dart';
import '../features/auth/data/auth_demo_repository.dart';
import '../features/auth/data/auth_repository_impl.dart';
import '../features/catalogue/application/catalogue_providers.dart';
import '../features/catalogue/data/catalogue_repository_impl.dart';
import '../features/catalogue/data/catalogue_sources.dart';

/// The composition root: the one place that knows which implementation
/// serves each port (docs/02-architecture.md). Demo data until the API is
/// live; `--dart-define=USE_MOCKS=false` switches every port to HTTP at once.
List<Override> appOverrides() => [
      authRepositoryProvider.overrideWith(
        (ref) => Env.useMocks ? AuthDemoRepository() : AuthRepositoryImpl(ref.watch(apiClientProvider), ref.watch(tokenStoreProvider)),
      ),
      catalogueRepositoryProvider.overrideWith(
        (ref) => CatalogueRepositoryImpl(Env.useMocks ? CatalogueDemoSource() : CatalogueRemoteSource(ref.watch(apiClientProvider))),
      ),
    ];
