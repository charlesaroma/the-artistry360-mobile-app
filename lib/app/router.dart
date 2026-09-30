import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/account/presentation/account_screen.dart';
import '../features/auth/application/session.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/catalogue/presentation/home_screen.dart';
import '../features/catalogue/presentation/search_screen.dart';
import '../features/catalogue/presentation/title_screen.dart';
import 'shell.dart';
import 'splash_screen.dart';

part 'router.g.dart';

/// Routes match the stream site's URLs (/title/:id), so shared links can open
/// the app later (docs/README.md, deep links). Signed-out members only see
/// sign-in; the splash shows while the saved session is checked.
@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  // Re-run the redirect whenever who is signed in changes.
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.listen(splashDoneProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      final at = state.matchedLocation;
      // The splash stays until the logo has played and the session is known.
      final waiting = !ref.read(splashDoneProvider) || (session.isLoading && !session.hasValue);
      if (waiting) return at == '/splash' ? null : '/splash';
      final signedIn = session.value != null;
      if (!signedIn) return at == '/sign-in' ? null : '/sign-in';
      if (at == '/sign-in' || at == '/splash') return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/sign-in', builder: (_, _) => const SignInScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const HomeScreen(),
              routes: [
                GoRoute(path: 'title/:id', builder: (_, s) => TitleScreen(id: s.pathParameters['id']!)),
                GoRoute(path: 'search', builder: (_, _) => const SearchScreen()),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [GoRoute(path: '/account', builder: (_, _) => const AccountScreen())]),
        ],
      ),
    ],
  );
}
