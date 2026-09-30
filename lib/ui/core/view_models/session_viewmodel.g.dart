// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Who is signed in: the app's `MemberContext`.
///
/// Every provider holding a member's own data (My List, progress, payments)
/// watches this one, so signing out or switching account resets all of it at
/// once and nothing of one account is left for the next (the websites'
/// `["member", id]` realm).

@ProviderFor(Session)
final sessionProvider = SessionProvider._();

/// Who is signed in: the app's `MemberContext`.
///
/// Every provider holding a member's own data (My List, progress, payments)
/// watches this one, so signing out or switching account resets all of it at
/// once and nothing of one account is left for the next (the websites'
/// `["member", id]` realm).
final class SessionProvider extends $AsyncNotifierProvider<Session, Member?> {
  /// Who is signed in: the app's `MemberContext`.
  ///
  /// Every provider holding a member's own data (My List, progress, payments)
  /// watches this one, so signing out or switching account resets all of it at
  /// once and nothing of one account is left for the next (the websites'
  /// `["member", id]` realm).
  SessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionHash();

  @$internal
  @override
  Session create() => Session();
}

String _$sessionHash() => r'60e7791f7150ca33d2861ae92377c724570e63f0';

/// Who is signed in: the app's `MemberContext`.
///
/// Every provider holding a member's own data (My List, progress, payments)
/// watches this one, so signing out or switching account resets all of it at
/// once and nothing of one account is left for the next (the websites'
/// `["member", id]` realm).

abstract class _$Session extends $AsyncNotifier<Member?> {
  FutureOr<Member?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Member?>, Member?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Member?>, Member?>,
              AsyncValue<Member?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
