// =============================================================================
// getx_api_controller.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 8 API DEMO — GetX + CRUD API Calls
//
// Shows how GetX manages ASYNC state reactively:
//   1. PostsGetxApiController extends GetxController.
//   2. Holds a reactive `apiState` using `Rx<PostsApiState>`.
//   3. Methods update `apiState.value` at each phase (loading -> success/error).
//   4. The UI wraps reactive widgets in `Obx(() => ...)` to auto-rebuild.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/services/api_service.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/services/state_logger.dart';

// ---------------------------------------------------------------------------
// PostsGetxApiController
// ---------------------------------------------------------------------------

/// GetX controller for managing API operations.
class PostsGetxApiController extends GetxController {
  /// The reactive observable state.
  final apiState = Rx<PostsApiState>(const PostsApiState());

  /// Scroll controller for infinite pagination.
  late final ScrollController scrollController;

  /// Text controller for search input.
  late final TextEditingController searchController;

  /// Reactive search query string monitored by GetX debounce worker.
  final searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController()..addListener(_onScroll);
    searchController = TextEditingController();

    // Use native GetX debounce worker
    debounce(
      searchQuery,
      (String query) => fetchPosts(query: query),
      time: const Duration(milliseconds: 500),
    );

    // Initial load
    fetchPosts();
  }

  @override
  void onClose() {
    scrollController.dispose();
    searchController.dispose();
    super.onClose();
  }

  void _onScroll() {
    if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 200) {
      fetchNextPage();
    }
  }

  // --------------------------------------------------------------------------
  // GET /posts — fetch list
  // --------------------------------------------------------------------------
  Future<void> fetchPosts({String? query, bool forceRefresh = false}) async {
    final targetQuery = query ?? searchQuery.value;
    StateLogger.instance.log('GetX', LogType.action, 'GET /posts request initiated (query: "$targetQuery")');
    
    apiState.value = apiState.value.copyWith(
      status: ApiStatus.loading,
      operation: ApiOperation.get,
      searchQuery: targetQuery,
      posts: [], // Reset posts on query change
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

      apiState.value = PostsApiState.successList(
        result.posts,
        ApiOperation.get,
        200,
        isFromCache: result.isFromCache,
        page: 1,
        hasReachedMax: result.posts.length < 10,
        query: targetQuery,
      );
      StateLogger.instance.log(
        'GetX', 
        LogType.stateChange, 
        'GET /posts succeeded: ${result.posts.length} posts fetched (Cache: ${result.isFromCache})'
      );
    } catch (e) {
      apiState.value = PostsApiState.error(e.toString(), ApiOperation.get).copyWith(searchQuery: targetQuery);
      StateLogger.instance.log('GetX', LogType.error, 'GET /posts failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // GET /posts — load next page
  // --------------------------------------------------------------------------
  Future<void> fetchNextPage() async {
    final state = apiState.value;
    if (state.isLoadingMore || state.hasReachedMax) return;

    apiState.value = state.copyWith(isLoadingMore: true);

    final nextPage = state.currentPage + 1;
    StateLogger.instance.log('GetX', LogType.action, 'GET /posts loading page $nextPage');

    try {
      final result = await PostRepository.instance.getPosts(
        page: nextPage,
        limit: 10,
        query: searchQuery.value,
      );

      apiState.value = state.copyWith(
        posts: [...state.posts, ...result.posts],
        currentPage: nextPage,
        isLoadingMore: false,
        hasReachedMax: result.posts.length < 10,
        isFromCache: result.isFromCache,
      );
      StateLogger.instance.log(
        'GetX', 
        LogType.stateChange, 
        'GET /posts page $nextPage succeeded: ${result.posts.length} posts (Total: ${apiState.value.posts.length})'
      );
    } catch (e) {
      apiState.value = state.copyWith(isLoadingMore: false);
      StateLogger.instance.log('GetX', LogType.error, 'GET /posts page $nextPage failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // GET /posts/1 — fetch single
  // --------------------------------------------------------------------------
  Future<void> fetchPost() async {
    StateLogger.instance.log('GetX', LogType.action, 'GET /posts/1 request initiated');
    apiState.value = PostsApiState.loading(ApiOperation.get);
    try {
      final result = await ApiService.getPostById(1);
      apiState.value = PostsApiState.successSingle(
          result.post, ApiOperation.get, result.statusCode);
      StateLogger.instance.log('GetX', LogType.stateChange, 'GET /posts/1 succeeded: Post ID 1 fetched (status: ${result.statusCode})');
    } on ApiException catch (e) {
      apiState.value = PostsApiState.error(e.message, ApiOperation.get);
      StateLogger.instance.log('GetX', LogType.error, 'GET /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      apiState.value = PostsApiState.error(e.toString(), ApiOperation.get);
      StateLogger.instance.log('GetX', LogType.error, 'GET /posts/1 failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // POST /posts — create
  // --------------------------------------------------------------------------
  Future<void> createPost() async {
    StateLogger.instance.log('GetX', LogType.action, 'POST /posts request initiated');
    apiState.value = PostsApiState.loading(ApiOperation.post);
    try {
      const newPost = Post(
        userId: 1,
        title: 'New Post from GetX',
        body: 'Created using GetX + GetxController + async/await.',
      );
      final result = await ApiService.createPost(newPost);
      apiState.value = PostsApiState.successSingle(
          result.post, ApiOperation.post, result.statusCode);
      StateLogger.instance.log('GetX', LogType.stateChange, 'POST /posts succeeded: Created post ID ${result.post.id} (status: ${result.statusCode})');
    } on ApiException catch (e) {
      apiState.value = PostsApiState.error(e.message, ApiOperation.post);
      StateLogger.instance.log('GetX', LogType.error, 'POST /posts failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      apiState.value = PostsApiState.error(e.toString(), ApiOperation.post);
      StateLogger.instance.log('GetX', LogType.error, 'POST /posts failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // PUT /posts/1 — update
  // --------------------------------------------------------------------------
  Future<void> updatePost() async {
    StateLogger.instance.log('GetX', LogType.action, 'PUT /posts/1 request initiated');
    apiState.value = PostsApiState.loading(ApiOperation.put);
    try {
      const updated = Post(
        userId: 1,
        title: 'Updated by GetX',
        body: 'Full replacement via PUT — GetX Rx system updates the UI.',
      );
      final result = await ApiService.updatePost(1, updated);
      apiState.value = PostsApiState.successSingle(
          result.post, ApiOperation.put, result.statusCode);
      StateLogger.instance.log('GetX', LogType.stateChange, 'PUT /posts/1 succeeded: Updated post ID 1 (status: ${result.statusCode})');
    } on ApiException catch (e) {
      apiState.value = PostsApiState.error(e.message, ApiOperation.put);
      StateLogger.instance.log('GetX', LogType.error, 'PUT /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      apiState.value = PostsApiState.error(e.toString(), ApiOperation.put);
      StateLogger.instance.log('GetX', LogType.error, 'PUT /posts/1 failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // DELETE /posts/1 — delete
  // --------------------------------------------------------------------------
  Future<void> deletePost() async {
    StateLogger.instance.log('GetX', LogType.action, 'DELETE /posts/1 request initiated');
    apiState.value = PostsApiState.loading(ApiOperation.delete);
    try {
      final code = await ApiService.deletePost(1);
      apiState.value = PostsApiState.successDelete(code);
      StateLogger.instance.log('GetX', LogType.stateChange, 'DELETE /posts/1 succeeded: Deleted post ID 1 (status: $code)');
    } on ApiException catch (e) {
      apiState.value = PostsApiState.error(e.message, ApiOperation.delete);
      StateLogger.instance.log('GetX', LogType.error, 'DELETE /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      apiState.value = PostsApiState.error(e.toString(), ApiOperation.delete);
      StateLogger.instance.log('GetX', LogType.error, 'DELETE /posts/1 failed: $e');
    }
  }
}
