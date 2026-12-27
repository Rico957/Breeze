// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comments_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 评论区 Notifier（按 `from` + `comicId` 隔离）。

@ProviderFor(Comments)
final commentsProvider = CommentsFamily._();

/// 评论区 Notifier（按 `from` + `comicId` 隔离）。
final class CommentsProvider
    extends $NotifierProvider<Comments, CommentsViewState> {
  /// 评论区 Notifier（按 `from` + `comicId` 隔离）。
  CommentsProvider._({
    required CommentsFamily super.from,
    required ({String from, String comicId}) super.argument,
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
        '$argument';
  }

  @$internal
  @override
  Comments create() => Comments();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CommentsViewState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CommentsViewState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CommentsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$commentsHash() => r'415415f0c14da03dd08680ee1fc740f53fd7213f';

/// 评论区 Notifier（按 `from` + `comicId` 隔离）。

final class CommentsFamily extends $Family
    with
        $ClassFamilyOverride<
          Comments,
          CommentsViewState,
          CommentsViewState,
          CommentsViewState,
          ({String from, String comicId})
        > {
  CommentsFamily._()
    : super(
        retry: null,
        name: r'commentsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 评论区 Notifier（按 `from` + `comicId` 隔离）。

  CommentsProvider call({required String from, required String comicId}) =>
      CommentsProvider._(argument: (from: from, comicId: comicId), from: this);

  @override
  String toString() => r'commentsProvider';
}

/// 评论区 Notifier（按 `from` + `comicId` 隔离）。

abstract class _$Comments extends $Notifier<CommentsViewState> {
  late final _$args = ref.$arg as ({String from, String comicId});
  String get from => _$args.from;
  String get comicId => _$args.comicId;

  CommentsViewState build({required String from, required String comicId});
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CommentsViewState, CommentsViewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CommentsViewState, CommentsViewState>,
              CommentsViewState,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(from: _$args.from, comicId: _$args.comicId),
    );
  }
}

/// 单条评论的回复区派生切片（仅在该评论的展开/回复/加载态变化时重建）。

@ProviderFor(commentRepliesSlice)
final commentRepliesSliceProvider = CommentRepliesSliceFamily._();

/// 单条评论的回复区派生切片（仅在该评论的展开/回复/加载态变化时重建）。

final class CommentRepliesSliceProvider
    extends
        $FunctionalProvider<
          ({
            bool expanded,
            bool hasReachedMax,
            bool loading,
            List<CommentItem> replies,
          }),
          ({
            bool expanded,
            bool hasReachedMax,
            bool loading,
            List<CommentItem> replies,
          }),
          ({
            bool expanded,
            bool hasReachedMax,
            bool loading,
            List<CommentItem> replies,
          })
        >
    with
        $Provider<
          ({
            bool expanded,
            bool hasReachedMax,
            bool loading,
            List<CommentItem> replies,
          })
        > {
  /// 单条评论的回复区派生切片（仅在该评论的展开/回复/加载态变化时重建）。
  CommentRepliesSliceProvider._({
    required CommentRepliesSliceFamily super.from,
    required ({String from, String comicId, String commentId}) super.argument,
  }) : super(
         retry: null,
         name: r'commentRepliesSliceProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$commentRepliesSliceHash();

  @override
  String toString() {
    return r'commentRepliesSliceProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<
    ({
      bool expanded,
      bool hasReachedMax,
      bool loading,
      List<CommentItem> replies,
    })
  >
  $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  ({bool expanded, bool hasReachedMax, bool loading, List<CommentItem> replies})
  create(Ref ref) {
    final argument =
        this.argument as ({String from, String comicId, String commentId});
    return commentRepliesSlice(
      ref,
      from: argument.from,
      comicId: argument.comicId,
      commentId: argument.commentId,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    ({
      bool expanded,
      bool hasReachedMax,
      bool loading,
      List<CommentItem> replies,
    })
    value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<
            ({
              bool expanded,
              bool hasReachedMax,
              bool loading,
              List<CommentItem> replies,
            })
          >(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CommentRepliesSliceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$commentRepliesSliceHash() =>
    r'64390007e845dedf680780b9b90fada04e258e9b';

/// 单条评论的回复区派生切片（仅在该评论的展开/回复/加载态变化时重建）。

final class CommentRepliesSliceFamily extends $Family
    with
        $FunctionalFamilyOverride<
          ({
            bool expanded,
            bool hasReachedMax,
            bool loading,
            List<CommentItem> replies,
          }),
          ({String from, String comicId, String commentId})
        > {
  CommentRepliesSliceFamily._()
    : super(
        retry: null,
        name: r'commentRepliesSliceProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 单条评论的回复区派生切片（仅在该评论的展开/回复/加载态变化时重建）。

  CommentRepliesSliceProvider call({
    required String from,
    required String comicId,
    required String commentId,
  }) => CommentRepliesSliceProvider._(
    argument: (from: from, comicId: comicId, commentId: commentId),
    from: this,
  );

  @override
  String toString() => r'commentRepliesSliceProvider';
}
