// =============================================================================
// mobx_api_store.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 9 API DEMO — MobX + CRUD API Calls
//
// Shows how MobX manages ASYNC state transparently:
//   1. PostsApiStore mixes in Store to enable MobX reactivity.
//   2. Holds an @observable `apiState` containing PostsApiState.
//   3. Async operations are marked as @action and mutate `apiState`.
//   4. Codegen (mobx_codegen) creates the mobx_api_store.g.dart subclass.
// =============================================================================

import 'package:mobx/mobx.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/services/api_service.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/services/state_logger.dart';

part 'mobx_api_store.g.dart';

// ignore_for_file: library_private_types_in_public_api
class PostsApiStore = _PostsApiStore with _$PostsApiStore;

abstract class _PostsApiStore with Store {
  _PostsApiStore() {
    _disposables = [
      reaction(
        (_) => searchQuery,
        (String query) => fetchPosts(query: query),
        delay: 500,
      )
    ];
  }

  late final List<ReactionDisposer> _disposables;

  void dispose() {
    for (final disposer in _disposables) {
      disposer();
    }
  }

  // --------------------------------------------------------------------------
  // @observable — reactive state fields
  // --------------------------------------------------------------------------
  @observable
  String searchQuery = '';

  @observable
  PostsApiState apiState = const PostsApiState();

  // --------------------------------------------------------------------------
  // @action — mutation methods (triggers Observer rebuilds)
  // --------------------------------------------------------------------------

  @action
  Future<void> fetchPosts({String? query, bool forceRefresh = false}) async {
    final targetQuery = query ?? searchQuery;
    StateLogger.instance.log('MobX', LogType.action, 'GET /posts request initiated (query: "$targetQuery")');
    
    apiState = apiState.copyWith(
      status: ApiStatus.loading,
      operation: ApiOperation.get,
      searchQuery: targetQuery,
      posts: [], // Reset posts on query changes
      currentPage: 1,
      hasReachedMax: false,
    );

    try {
      final result = await PostRepository.instance.getPosts(
        page: 1,
        limit: 10,
        query: targetQuery,
        forceRefresh: forceRefresh,
      );

      apiState = PostsApiState.successList(
        result.posts,
        ApiOperation.get,
        200,
        isFromCache: result.isFromCache,
        page: 1,
        hasReachedMax: result.posts.length < 10,
        query: targetQuery,
      );
      StateLogger.instance.log(
        'MobX', 
        LogType.stateChange, 
        'GET /posts succeeded: ${result.posts.length} posts fetched (Cache: ${result.isFromCache})'
      );
    } catch (e) {
      apiState = PostsApiState.error(e.toString(), ApiOperation.get).copyWith(searchQuery: targetQuery);
      StateLogger.instance.log('MobX', LogType.error, 'GET /posts failed: $e');
    }
  }

  @action
  Future<void> fetchNextPage() async {
    if (apiState.isLoadingMore || apiState.hasReachedMax) return;

    apiState = apiState.copyWith(isLoadingMore: true);

    final nextPage = apiState.currentPage + 1;
    StateLogger.instance.log('MobX', LogType.action, 'GET /posts loading page $nextPage');

    try {
      final result = await PostRepository.instance.getPosts(
        page: nextPage,
        limit: 10,
        query: searchQuery,
      );

      apiState = apiState.copyWith(
        posts: [...apiState.posts, ...result.posts],
        currentPage: nextPage,
        isLoadingMore: false,
        hasReachedMax: result.posts.length < 10,
        isFromCache: result.isFromCache,
      );
      StateLogger.instance.log(
        'MobX', 
        LogType.stateChange, 
        'GET /posts page $nextPage succeeded: ${result.posts.length} posts (Total: ${apiState.posts.length})'
      );
    } catch (e) {
      apiState = apiState.copyWith(isLoadingMore: false);
      StateLogger.instance.log('MobX', LogType.error, 'GET /posts page $nextPage failed: $e');
    }
  }

  @action
  Future<void> fetchPost() async {
    StateLogger.instance.log('MobX', LogType.action, 'GET /posts/1 request initiated');
    apiState = PostsApiState.loading(ApiOperation.get);
    try {
      final result = await ApiService.getPostById(1);
      apiState = PostsApiState.successSingle(
          result.post, ApiOperation.get, result.statusCode);
      StateLogger.instance.log('MobX', LogType.stateChange, 'GET /posts/1 succeeded: Post ID 1 fetched (status: ${result.statusCode})');
    } on ApiException catch (e) {
      apiState = PostsApiState.error(e.message, ApiOperation.get);
      StateLogger.instance.log('MobX', LogType.error, 'GET /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      apiState = PostsApiState.error(e.toString(), ApiOperation.get);
      StateLogger.instance.log('MobX', LogType.error, 'GET /posts/1 failed: $e');
    }
  }

  @action
  Future<void> createPost() async {
    StateLogger.instance.log('MobX', LogType.action, 'POST /posts request initiated');
    apiState = PostsApiState.loading(ApiOperation.post);
    try {
      const newPost = Post(
        userId: 1,
        title: 'New Post from MobX',
        body: 'Created using MobX + @action + async/await.',
      );
      final result = await ApiService.createPost(newPost);
      apiState = PostsApiState.successSingle(
          result.post, ApiOperation.post, result.statusCode);
      StateLogger.instance.log('MobX', LogType.stateChange, 'POST /posts succeeded: Created post ID ${result.post.id} (status: ${result.statusCode})');
    } on ApiException catch (e) {
      apiState = PostsApiState.error(e.message, ApiOperation.post);
      StateLogger.instance.log('MobX', LogType.error, 'POST /posts failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      apiState = PostsApiState.error(e.toString(), ApiOperation.post);
      StateLogger.instance.log('MobX', LogType.error, 'POST /posts failed: $e');
    }
  }

  @action
  Future<void> updatePost() async {
    StateLogger.instance.log('MobX', LogType.action, 'PUT /posts/1 request initiated');
    apiState = PostsApiState.loading(ApiOperation.put);
    try {
      const updated = Post(
        userId: 1,
        title: 'Updated by MobX',
        body: 'Full replacement via PUT — MobX transparently tracks this observable.',
      );
      final result = await ApiService.updatePost(1, updated);
      apiState = PostsApiState.successSingle(
          result.post, ApiOperation.put, result.statusCode);
      StateLogger.instance.log('MobX', LogType.stateChange, 'PUT /posts/1 succeeded: Updated post ID 1 (status: ${result.statusCode})');
    } on ApiException catch (e) {
      apiState = PostsApiState.error(e.message, ApiOperation.put);
      StateLogger.instance.log('MobX', LogType.error, 'PUT /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      apiState = PostsApiState.error(e.toString(), ApiOperation.put);
      StateLogger.instance.log('MobX', LogType.error, 'PUT /posts/1 failed: $e');
    }
  }

  @action
  Future<void> deletePost() async {
    StateLogger.instance.log('MobX', LogType.action, 'DELETE /posts/1 request initiated');
    apiState = PostsApiState.loading(ApiOperation.delete);
    try {
      final code = await ApiService.deletePost(1);
      apiState = PostsApiState.successDelete(code);
      StateLogger.instance.log('MobX', LogType.stateChange, 'DELETE /posts/1 succeeded: Deleted post ID 1 (status: $code)');
    } on ApiException catch (e) {
      apiState = PostsApiState.error(e.message, ApiOperation.delete);
      StateLogger.instance.log('MobX', LogType.error, 'DELETE /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      apiState = PostsApiState.error(e.toString(), ApiOperation.delete);
      StateLogger.instance.log('MobX', LogType.error, 'DELETE /posts/1 failed: $e');
    }
  }
}
