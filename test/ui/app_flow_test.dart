import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:artistry360_stream/app.dart';
import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/data/repositories/library/library_repository_local.dart';
import 'package:artistry360_stream/data/repositories/payments/payments_repository_local.dart';
import 'package:artistry360_stream/data/services/demo_member_store.dart';
import 'package:artistry360_stream/data/repositories/site/site_repository_local.dart';
import 'package:artistry360_stream/data/repositories/titles/title_repository_local.dart';
import 'package:artistry360_stream/ui/core/ui/app_image.dart';

import '../../testing/fakes/fake_auth_repository.dart';

/// The whole app on demo data, with sign-in faked in memory.
Widget app(FakeAuth auth) => ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        titleRepositoryProvider.overrideWithValue(TitleRepositoryLocal()),
        siteRepositoryProvider.overrideWithValue(SiteRepositoryLocal()),
        libraryRepositoryProvider.overrideWithValue(LibraryRepositoryLocal(() => auth.member)),
        networkImagesProvider.overrideWithValue(false),
        paymentsRepositoryProvider.overrideWithValue(PaymentsRepositoryLocal(DemoMemberStore())),
      ],
      child: const Artistry360App(),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('signed out: sign in, browse, open titles, sign out', (tester) async {
    // A phone screen (390 × 844 points), not the default 800 × 600 test window.
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // Reduced motion: ambient loops (Ken Burns, grain, the hero's timer) stop,
    // so the app can settle between steps.
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    // Demo data answers after a short delay, like a network, and big files
    // are decoded on a background isolate, which runs in real time. Under
    // reduced motion nothing animates meanwhile, so give both a chance.
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.pumpAndSettle();
    }

    final auth = FakeAuth();
    await tester.pumpWidget(app(auth));
    await settle();

    // Signed out lands on sign-in.
    expect(find.text('Welcome back'), findsOneWidget);

    // A wrong password shows the server's message.
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'nakato@example.com');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'wrong-password');
    await tester.tap(find.text('Sign in'));
    await settle();
    expect(find.text("That email and password don't match."), findsOneWidget);

    // The right one goes to Home: the featured hero, then rows.
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'correct-horse');
    await tester.tap(find.text('Sign in'));
    await settle();
    expect(find.text('FEATURED'), findsOneWidget);
    expect(find.text('Most Watched'), findsOneWidget, reason: 'rows come from the Studio settings (site.json)');

    // Search finds a title; a subscription title without a plan shows the
    // neutral reader-app message: no price, no Buy.
    Future<void> openFromSearch(String query, String title) async {
      await tester.tap(find.byTooltip('Search'));
      await settle();
      await tester.enterText(find.byType(TextField), query);
      await tester.pump(const Duration(milliseconds: 300)); // the typing pause
      await settle();
      await tester.tap(find.text(title));
      await settle();
    }

    // A plan title without a plan offers the way in: subscribe in the app.
    await openFromSearch('kings', 'Kings & Queens');
    expect(find.text('Subscribe to watch'), findsOneWidget);
    await tester.tap(find.text('Subscribe to watch'));
    await settle();
    expect(find.text('Choose a plan'), findsOneWidget, reason: 'the paywall lists the Studio plans');
    await tester.scrollUntilVisible(find.text('Terms of Use'), 200, scrollable: find.byType(Scrollable).last);
    expect(find.textContaining('Subscribe · UGX 20,000'), findsOneWidget, reason: 'the highlighted plan is chosen first');
    expect(find.text('Terms of Use'), findsOneWidget, reason: 'store rule 3.1.2: terms next to a subscription');
    await tester.tapAt(const Offset(20, 60)); // dismiss the sheet
    await settle();

    // Back goes title → search → Home: they're full-screen pages over the tab.
    Future<void> backToHome() async {
      for (var i = 0; i < 2; i++) {
        await tester.pageBack();
        await settle();
      }
      expect(find.text('FEATURED'), findsOneWidget);
    }

    // A free title can be played by any signed-in member.
    await backToHome();
    await openFromSearch('finding the want', 'Finding the Want: On Set with Alexon');
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Subscribe to watch'), findsNothing);

    // A search with no match says so.
    await backToHome();
    await tester.tap(find.byTooltip('Search'));
    await settle();
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(const Duration(milliseconds: 300));
    await settle();
    expect(find.text('Nothing matches "zzz".'), findsOneWidget);
    await tester.pageBack();
    await settle();

    // Account: the member, then every section in the app (no website links).
    await tester.tap(find.text('Account'));
    await settle();
    expect(find.text('Nakato'), findsOneWidget);
    expect(find.text('Free account'), findsOneWidget, reason: 'the fake member has no plan');
    await tester.tap(find.text('Membership and payments'));
    await settle();
    expect(find.text('See plans'), findsOneWidget);
    await tester.pageBack();
    await settle();
    await tester.tap(find.text('Playback'));
    await settle();
    expect(find.text('Wi-Fi only'), findsOneWidget);
    await tester.pageBack();
    await settle();

    // Sign out returns to sign-in.
    await tester.scrollUntilVisible(find.text('Sign out'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Sign out'));
    await settle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('signed out: sign up, forgot password and phone code screens', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(app(FakeAuth()));
    await settle();

    // Forgot password never says whether the email has an account.
    await tester.tap(find.text('Forgot password?'));
    await settle();
    await tester.enterText(find.byType(TextField), 'someone@example.com');
    await tester.tap(find.text('Send link'));
    await settle();
    expect(find.text('Check your email'), findsOneWidget);
    await tester.tap(find.text('Back to sign in'));
    await settle();

    // A phone number that isn't Ugandan is refused before anything is sent.
    await tester.tap(find.text('Use a phone number'));
    await settle();
    await tester.enterText(find.byType(TextField), '12345');
    await tester.tap(find.text('Send code'));
    await settle();
    expect(find.textContaining('Enter a Ugandan mobile number'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '0772 123 456');
    await tester.tap(find.text('Send code'));
    await settle();
    expect(find.text('We texted a 6-digit code to +256772123456.'), findsOneWidget);
    // Back goes from the code to the number first, then out.
    for (var i = 0; i < 2; i++) {
      await tester.pageBack();
      await settle();
    }

    // Sign up checks the fields first, and links to the terms.
    await tester.ensureVisible(find.text('Create an account'));
    await tester.tap(find.text('Create an account'));
    await settle();
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await settle();
    expect(find.text('Enter your name.'), findsOneWidget);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Your name'), 'Nakato');
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'nakato@example.com');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'long-enough');
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await settle();
    expect(find.text('Most Watched'), findsOneWidget, reason: 'a new account lands on Home');
  });
}
