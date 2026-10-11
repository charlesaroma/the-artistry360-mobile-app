// ─── Router ───────────────────────────────────────────────────────
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/account/widgets/about_screen.dart';
import 'package:artistry360_stream/ui/account/widgets/account_screen.dart';
import 'package:artistry360_stream/ui/account/widgets/activity_screen.dart';
import 'package:artistry360_stream/ui/account/widgets/devices_screen.dart';
import 'package:artistry360_stream/ui/account/widgets/help_screen.dart';
import 'package:artistry360_stream/ui/account/widgets/legal_list_screen.dart';
import 'package:artistry360_stream/ui/account/widgets/membership_screen.dart';
import 'package:artistry360_stream/ui/account/widgets/notifications_screen.dart';
import 'package:artistry360_stream/ui/account/widgets/playback_screen.dart';
import 'package:artistry360_stream/ui/account/widgets/privacy_screen.dart';
import 'package:artistry360_stream/ui/account/widgets/profile_screen.dart';
import 'package:artistry360_stream/ui/auth/widgets/forgot_password_screen.dart';
import 'package:artistry360_stream/ui/auth/widgets/phone_sign_in_screen.dart';
import 'package:artistry360_stream/ui/auth/widgets/sign_in_screen.dart';
import 'package:artistry360_stream/ui/auth/widgets/sign_up_screen.dart';
import 'package:artistry360_stream/ui/core/ui/app_shell.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';
import 'package:artistry360_stream/ui/films/widgets/films_screen.dart';
import 'package:artistry360_stream/ui/home/widgets/home_screen.dart';
import 'package:artistry360_stream/ui/legal/widgets/legal_screen.dart';
import 'package:artistry360_stream/ui/my_list/widgets/my_list_screen.dart';
import 'package:artistry360_stream/ui/plans/widgets/plans_screen.dart';
import 'package:artistry360_stream/ui/player/widgets/player_screen.dart';
import 'package:artistry360_stream/ui/search/widgets/search_screen.dart';
import 'package:artistry360_stream/ui/splash/view_models/splash_viewmodel.dart';
import 'package:artistry360_stream/ui/splash/widgets/splash_screen.dart';
import 'package:artistry360_stream/ui/title_details/widgets/title_details_screen.dart';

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
    initialLocation: Routes.home,
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      final at = state.matchedLocation;
      // The splash stays until the logo has played and the session is known.
      final waiting = !ref.read(splashDoneProvider) || (session.isLoading && !session.hasValue);
      if (waiting) return at == Routes.splash ? null : Routes.splash;
      final signedIn = session.value != null;
      // Signed out: the sign-in pages and the legal pages (sign-up links to them).
      if (!signedIn) return Routes.isPublic(at) ? null : Routes.signIn;
      if (at == Routes.splash || (Routes.isPublic(at) && !at.startsWith('/legal/'))) return Routes.home;
      return null;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.signIn, builder: (_, _) => const SignInScreen()),
      GoRoute(path: Routes.signUp, builder: (_, _) => const SignUpScreen()),
      GoRoute(path: Routes.phone, builder: (_, _) => const PhoneSignInScreen()),
      GoRoute(path: Routes.forgotPassword, builder: (_, _) => const ForgotPasswordScreen()),
      // ── The four tabs, each with its own history ──
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen())]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.films, builder: (_, s) => FilmsScreen(filter: FilmsScreen.filterFrom(s.uri.queryParameters))),
          ]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.myList, builder: (_, _) => const MyListScreen())]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.account,
              builder: (_, _) => const AccountScreen(),
              routes: [
                GoRoute(path: 'membership', builder: (_, _) => const MembershipScreen()),
                GoRoute(path: 'profile', builder: (_, _) => const ProfileScreen()),
                GoRoute(path: 'devices', builder: (_, _) => const DevicesScreen()),
                GoRoute(path: 'playback', builder: (_, _) => const PlaybackScreen()),
                GoRoute(path: 'notifications', builder: (_, _) => const NotificationsScreen()),
                GoRoute(path: 'activity', builder: (_, _) => const ActivityScreen()),
                GoRoute(path: 'privacy', builder: (_, _) => const PrivacyScreen()),
                GoRoute(path: 'help', builder: (_, _) => const HelpScreen()),
                GoRoute(path: 'legal', builder: (_, _) => const LegalListScreen()),
                GoRoute(path: 'about', builder: (_, _) => const AboutScreen()),
              ],
            ),
          ]),
        ],
      ),
      // ── Full screen, over whichever tab opened them; back returns there ──
      GoRoute(path: '/title/:id', builder: (_, s) => TitleDetailsScreen(id: s.pathParameters['id']!)),
      GoRoute(path: Routes.search, builder: (_, _) => const SearchScreen()),
      GoRoute(path: Routes.plans, builder: (_, _) => const PlansScreen()),
      GoRoute(path: '/legal/:doc', builder: (_, s) => LegalScreen(slug: s.pathParameters['doc']!)),
      GoRoute(path: '/watch/:id', builder: (_, s) => PlayerScreen(titleId: s.pathParameters['id']!, episodeId: s.uri.queryParameters['ep'], fromStart: s.uri.queryParameters['t'] == '0')),
    ],
  );
}
