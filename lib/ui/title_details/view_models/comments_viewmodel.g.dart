// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comments_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One title's comments, newest first. Refetched after every write, like
/// the web's invalidation, since other members post too.

@ProviderFor(Comments)
final commentsProvider = CommentsFamily._();

/// One title's comments, newest first. Refetched after every write, like
/// the web's invalidation, since other members post too.
final class CommentsProvider
    extends $AsyncNotifierProvider<Comments, List<Comment>> {
  /// One title's comments, newest first. Refetched after every write, like
  /// the web's invalidation, since other members post too.
  CommentsProvider._({
    required CommentsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'commentsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$commentsHash();

  @override
  String toString() {
    return r'commentsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  Comments create() => Comments();

  @override
  bool operator ==(Object other) {
    return other is CommentsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$commentsHash() => r'93c3d777758ad1b0cbe92cc1ab22b0c88ad1d97f';

/// One title's comments, newest first. Refetched after every write, like
/// the web's invalidation, since other members post too.

final class CommentsFamily extends $Family
    with
        $ClassFamilyOverride<
          Comments,
          AsyncValue<List<Comment>>,
          List<Comment>,
          FutureOr<List<Comment>>,
          String
        > {
  CommentsFamily._()
    : super(
        retry: null,
        name: r'commentsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One title's comments, newest first. Refetched after every write, like
  /// the web's invalidation, since other members post too.

  CommentsProvider call(String titleId) =>
      CommentsProvider._(argument: titleId, from: this);

  @override
  String toString() => r'commentsProvider';
}

/// One title's comments, newest first. Refetched after every write, like
/// the web's invalidation, since other members post too.

abstract class _$Comments extends $AsyncNotifier<List<Comment>> {
  late final _$args = ref.$arg as String;
  String get titleId => _$args;

  FutureOr<List<Comment>> build(String titleId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Comment>>, List<Comment>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Comment>>, List<Comment>>,
              AsyncValue<List<Comment>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// Ids of comments the member has liked.

@ProviderFor(likedComments)
final likedCommentsProvider = LikedCommentsProvider._();

/// Ids of comments the member has liked.

final class LikedCommentsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          FutureOr<Set<String>>
        >
    with $FutureModifier<Set<String>>, $FutureProvider<Set<String>> {
  /// Ids of comments the member has liked.
  LikedCommentsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'likedCommentsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$likedCommentsHash();

  @$internal
  @override
  $FutureProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Set<String>> create(Ref ref) {
    return likedComments(ref);
  }
}

String _$likedCommentsHash() => r'1140852c183ea32d0e356db830727955ce960488';
