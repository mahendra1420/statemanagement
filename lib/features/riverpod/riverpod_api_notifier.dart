// =============================================================================
// riverpod_api_notifier.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 7 API DEMO — Riverpod + CRUD API Calls
//
// Riverpod's Notifier managing async state:
//   1. PostsApiNotifier extends Notifier<PostsApiState>.
//   2. build() initializes with an idle PostsApiState.
//   3. Async methods update `state` at each phase (loading -> success/error).
//   4. Assigning to `state` automatically notifies all listeners.
//   5. Global provider `postsApiRiverpodProvider` exposes this state.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/services/api_service.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/services/state_logger.dart';

// ---------------------------------------------------------------------------
// PostsApiNotifier
// ---------------------------------------------------------------------------

/// Riverpod notifier that manages the Posts API operations state.
class PostsApiNotifier extends Notifier<PostsApiState> {
  @override
  PostsApiState build() {
    return const PostsApiState();
  }

  // --------------------------------------------------------------------------
  // GET /posts — fetch list
  // --------------------------------------------------------------------------
  Future<void> fetchPosts({String? query, bool forceRefresh = false}) async {
    final targetQuery = query ?? state.searchQuery;
    StateLogger.instance.log('riverpod', LogType.action, 'GET /posts request initiated (query: "$targetQuery")');
    
    state = state.copyWith(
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

      state = PostsApiState.successList(
        result.posts,
        ApiOperation.get,
        200,
        isFromCache: result.isFromCache,
        page: 1,
        hasReachedMax: result.posts.length < 10,
        query: targetQuery,
      );
      StateLogger.instance.log(
        'riverpod', 
        LogType.stateChange, 
        'GET /posts succeeded: ${result.posts.length} posts fetched (Cache: ${result.isFromCache})'
      );
    } catch (e) {
      state = PostsApiState.error(e.toString(), ApiOperation.get).copyWith(searchQuery: targetQuery);
      StateLogger.instance.log('riverpod', LogType.error, 'GET /posts failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // GET /posts — load next page
  // --------------------------------------------------------------------------
  Future<void> fetchNextPage() async {
    if (state.isLoadingMore || state.hasReachedMax) return;

    state = state.copyWith(isLoadingMore: true);

    final nextPage = state.currentPage + 1;
    StateLogger.instance.log('riverpod', LogType.action, 'GET /posts loading page $nextPage');

    try {
      final result = await PostRepository.instance.getPosts(
        page: nextPage,
        limit: 10,
        query: state.searchQuery,
      );

      state = state.copyWith(
        posts: [...state.posts, ...result.posts],
        currentPage: nextPage,
        isLoadingMore: false,
        hasReachedMax: result.posts.length < 10,
        isFromCache: result.isFromCache,
      );
      StateLogger.instance.log(
        'riverpod', 
        LogType.stateChange, 
        'GET /posts page $nextPage succeeded: ${result.posts.length} posts (Total: ${state.posts.length})'
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false);
      StateLogger.instance.log('riverpod', LogType.error, 'GET /posts page $nextPage failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // GET /posts/1 — fetch single
  // --------------------------------------------------------------------------
  Future<void> fetchPost() async {
    StateLogger.instance.log('riverpod', LogType.action, 'GET /posts/1 request initiated');
    state = PostsApiState.loading(ApiOperation.get);
    try {
      final result = await ApiService.getPostById(1);
      state = PostsApiState.successSingle(
          result.post, ApiOperation.get, result.statusCode);
      StateLogger.instance.log('riverpod', LogType.stateChange, 'GET /posts/1 succeeded: Post ID 1 fetched (status: ${result.statusCode})');
    } on ApiException catch (e) {
      state = PostsApiState.error(e.message, ApiOperation.get);
      StateLogger.instance.log('riverpod', LogType.error, 'GET /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      state = PostsApiState.error(e.toString(), ApiOperation.get);
      StateLogger.instance.log('riverpod', LogType.error, 'GET /posts/1 failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // POST /posts — create
  // --------------------------------------------------------------------------
  Future<void> createPost() async {
    StateLogger.instance.log('riverpod', LogType.action, 'POST /posts request initiated');
    state = PostsApiState.loading(ApiOperation.post);
    try {
      const newPost = Post(
        userId: 1,
        title: 'New Post from Riverpod',
        body: 'Created using Riverpod + Notifier + async/await.',
      );
      final result = await ApiService.createPost(newPost);
      state = PostsApiState.successSingle(
          result.post, ApiOperation.post, result.statusCode);
      StateLogger.instance.log('riverpod', LogType.stateChange, 'POST /posts succeeded: Created post ID ${result.post.id} (status: ${result.statusCode})');
    } on ApiException catch (e) {
      state = PostsApiState.error(e.message, ApiOperation.post);
      StateLogger.instance.log('riverpod', LogType.error, 'POST /posts failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      state = PostsApiState.error(e.toString(), ApiOperation.post);
      StateLogger.instance.log('riverpod', LogType.error, 'POST /posts failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // PUT /posts/1 — update
  // --------------------------------------------------------------------------
  Future<void> updatePost() async {
    StateLogger.instance.log('riverpod', LogType.action, 'PUT /posts/1 request initiated');
    state = PostsApiState.loading(ApiOperation.put);
    try {
      const updated = Post(
        userId: 1,
        title: 'Updated by Riverpod',
        body: 'Full replacement via PUT — Riverpod Notifier handles state changes.',
      );
      final result = await ApiService.updatePost(1, updated);
      state = PostsApiState.successSingle(
          result.post, ApiOperation.put, result.statusCode);
      StateLogger.instance.log('riverpod', LogType.stateChange, 'PUT /posts/1 succeeded: Updated post ID 1 (status: ${result.statusCode})');
    } on ApiException catch (e) {
      state = PostsApiState.error(e.message, ApiOperation.put);
      StateLogger.instance.log('riverpod', LogType.error, 'PUT /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      state = PostsApiState.error(e.toString(), ApiOperation.put);
      StateLogger.instance.log('riverpod', LogType.error, 'PUT /posts/1 failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // DELETE /posts/1 — delete
  // --------------------------------------------------------------------------
  Future<void> deletePost() async {
    StateLogger.instance.log('riverpod', LogType.action, 'DELETE /posts/1 request initiated');
    state = PostsApiState.loading(ApiOperation.delete);
    try {
      final code = await ApiService.deletePost(1);
      state = PostsApiState.successDelete(code);
      StateLogger.instance.log('riverpod', LogType.stateChange, 'DELETE /posts/1 succeeded: Deleted post ID 1 (status: $code)');
    } on ApiException catch (e) {
      state = PostsApiState.error(e.message, ApiOperation.delete);
      StateLogger.instance.log('riverpod', LogType.error, 'DELETE /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      state = PostsApiState.error(e.toString(), ApiOperation.delete);
      StateLogger.instance.log('riverpod', LogType.error, 'DELETE /posts/1 failed: $e');
    }
  }
}

// ---------------------------------------------------------------------------
// postsApiRiverpodProvider
// ---------------------------------------------------------------------------

/// The global provider definition for the Posts API notifier.
final postsApiRiverpodProvider =
    NotifierProvider<PostsApiNotifier, PostsApiState>(
  PostsApiNotifier.new,
);
