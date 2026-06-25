// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mobx_api_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$PostsApiStore on _PostsApiStore, Store {
  late final _$searchQueryAtom =
      Atom(name: '_PostsApiStore.searchQuery', context: context);

  @override
  String get searchQuery {
    _$searchQueryAtom.reportRead();
    return super.searchQuery;
  }

  @override
  set searchQuery(String value) {
    _$searchQueryAtom.reportWrite(value, super.searchQuery, () {
      super.searchQuery = value;
    });
  }

  late final _$apiStateAtom =
      Atom(name: '_PostsApiStore.apiState', context: context);

  @override
  PostsApiState get apiState {
    _$apiStateAtom.reportRead();
    return super.apiState;
  }

  @override
  set apiState(PostsApiState value) {
    _$apiStateAtom.reportWrite(value, super.apiState, () {
      super.apiState = value;
    });
  }

  late final _$fetchPostsAsyncAction =
      AsyncAction('_PostsApiStore.fetchPosts', context: context);

  @override
  Future<void> fetchPosts({String? query, bool forceRefresh = false}) {
    return _$fetchPostsAsyncAction
        .run(() => super.fetchPosts(query: query, forceRefresh: forceRefresh));
  }

  late final _$fetchNextPageAsyncAction =
      AsyncAction('_PostsApiStore.fetchNextPage', context: context);

  @override
  Future<void> fetchNextPage() {
    return _$fetchNextPageAsyncAction.run(() => super.fetchNextPage());
  }

  late final _$fetchPostAsyncAction =
      AsyncAction('_PostsApiStore.fetchPost', context: context);

  @override
  Future<void> fetchPost() {
    return _$fetchPostAsyncAction.run(() => super.fetchPost());
  }

  late final _$createPostAsyncAction =
      AsyncAction('_PostsApiStore.createPost', context: context);

  @override
  Future<void> createPost() {
    return _$createPostAsyncAction.run(() => super.createPost());
  }

  late final _$updatePostAsyncAction =
      AsyncAction('_PostsApiStore.updatePost', context: context);

  @override
  Future<void> updatePost() {
    return _$updatePostAsyncAction.run(() => super.updatePost());
  }

  late final _$deletePostAsyncAction =
      AsyncAction('_PostsApiStore.deletePost', context: context);

  @override
  Future<void> deletePost() {
    return _$deletePostAsyncAction.run(() => super.deletePost());
  }

  @override
  String toString() {
    return '''
searchQuery: ${searchQuery},
apiState: ${apiState}
    ''';
  }
}
