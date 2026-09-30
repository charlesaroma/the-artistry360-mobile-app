import 'package:artistry360_stream/app/app.dart';
import 'package:artistry360_stream/core/errors/failure.dart';
import 'package:artistry360_stream/features/auth/application/auth_providers.dart';
import 'package:artistry360_stream/features/auth/domain/auth_repository.dart';
import 'package:artistry360_stream/features/auth/domain/member.dart';
import 'package:artistry360_stream/features/catalogue/application/catalogue_providers.dart';
import 'package:artistry360_stream/features/catalogue/data/catalogue_repository_impl.dart';
import 'package:artistry360_stream/features/catalogue/data/catalogue_sources.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Sign-in kept in memory, so tests never touch the device's secure storage.
class FakeAuth implements AuthRepository {
  Member? member;

  @override
  Future<Member?> restore() async => member;

  @override
  Future<Member> signIn({required String email, required String password}) async {
    if (password != 'correct-horse') throw const Invalid("That email and password don't match.");
    return member = Member(id: 'm1', name: 'Nakato', email: email);
  }

  @override
  Future<void> signOut() async => member = null;
}

Widget app(FakeAuth auth) => ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        catalogueRepositoryProvider.overrideWithValue(CatalogueRepositoryImpl(CatalogueDemoSource())),
      ],
      child: const Artistry360App(),
    );

void main() {
  testWidgets('signed out: sign in, browse, open titles, sign out', (tester) async {
    // A phone screen (390 × 844 points), not the default 800 × 600 test window.
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final auth = FakeAuth();
    await tester.pumpWidget(app(auth));
    await tester.pumpAndSettle();

    // Signed out lands on sign-in.
    expect(find.text('Welcome back'), findsOneWidget);

    // A wrong password shows the server's message.
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'nakato@example.com');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'wrong-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text("That email and password don't match."), findsOneWidget);

    // The right one goes to Home: the featured hero, then rows.
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'correct-horse');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('FEATURED'), findsOneWidget);
    expect(find.text('New releases'), findsOneWidget);

    // Search finds a title; a subscription title without a plan shows the
    // neutral reader-app message: no price, no Buy.
    Future<void> openFromSearch(String query, String title) async {
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), query);
      await tester.pump(const Duration(milliseconds: 300)); // the typing pause
      await tester.pumpAndSettle();
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
    }

    await openFromSearch('kings', 'Kings & Queens');
    expect(find.text("This title isn't included in your plan."), findsOneWidget);
    expect(find.textContaining('UGX'), findsNothing);
    expect(find.text('Buy'), findsNothing);

    // A free title can be played by any signed-in member.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await openFromSearch('monologue', 'Monologue Masterclass: Finding the Want');
    expect(find.widgetWithText(FilledButton, 'Play'), findsOneWidget);

    // A search with no match says so.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Nothing matches "zzz".'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Sign out from Account returns to sign-in.
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
