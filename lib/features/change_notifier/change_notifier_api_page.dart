// =============================================================================
// change_notifier_api_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 3 API DEMO — ChangeNotifier + CRUD API Calls
//
// Shows how ChangeNotifier separates async logic from UI rendering:
//   1. PostsApiChangeNotifier extends ChangeNotifier to hold API state.
//   2. Async methods modify state and call notifyListeners() to notify the UI.
//   3. The page creates & disposes the notifier inside StatefulWidget lifecycle.
//   4. ListenableBuilder listens to notifier changes and rebuilds UI selectively.
// =============================================================================

import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/services/api_service.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/widgets/api_widgets.dart';
import '../../shared/widgets/nav_drawer.dart';
import '../../shared/services/state_logger.dart';

// ---------------------------------------------------------------------------
// PostsApiChangeNotifier
// ---------------------------------------------------------------------------

/// Manages async API state for the ChangeNotifier technique.
class PostsApiChangeNotifier extends ChangeNotifier {
  PostsApiState _state = const PostsApiState();
  Timer? _debounceTimer;

  /// Reads the current state slice.
  PostsApiState get state => _state;

  void _update(PostsApiState newState) {
    _state = newState;
    notifyListeners(); // ← Triggers registered ListenableBuilder rebuilds
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  // --------------------------------------------------------------------------
  // GET /posts — fetch list
  // --------------------------------------------------------------------------
  Future<void> fetchPosts({bool forceRefresh = false, String? query}) async {
    final targetQuery = query ?? _state.searchQuery;
    StateLogger.instance.log('ChangeNotifier', LogType.action, 'GET /posts request initiated (query: "$targetQuery")');
    _update(_state.copyWith(
      status: ApiStatus.loading,
      operation: ApiOperation.get,
      searchQuery: targetQuery,
      posts: [], // Reset posts on query change
      currentPage: 1,
      hasReachedMax: false,
    ));

    try {
      final result = await PostRepository.instance.getPosts(
        page: 1,
        limit: 10,
        query: targetQuery,
        forceRefresh: forceRefresh,
      );

      _update(PostsApiState.successList(
        result.posts,
        ApiOperation.get,
        200,
        isFromCache: result.isFromCache,
        page: 1,
        hasReachedMax: result.posts.length < 10,
        query: targetQuery,
      ));
      StateLogger.instance.log(
        'ChangeNotifier', 
        LogType.stateChange, 
        'GET /posts succeeded: ${result.posts.length} posts fetched (Cache: ${result.isFromCache})'
      );
    } catch (e) {
      _update(PostsApiState.error(e.toString(), ApiOperation.get).copyWith(searchQuery: targetQuery));
      StateLogger.instance.log('ChangeNotifier', LogType.error, 'GET /posts failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // GET /posts — load next page
  // --------------------------------------------------------------------------
  Future<void> fetchNextPage() async {
    if (_state.isLoadingMore || _state.hasReachedMax) return;

    _update(_state.copyWith(isLoadingMore: true));
    final nextPage = _state.currentPage + 1;
    StateLogger.instance.log('ChangeNotifier', LogType.action, 'GET /posts loading page $nextPage');

    try {
      final result = await PostRepository.instance.getPosts(
        page: nextPage,
        limit: 10,
        query: _state.searchQuery,
      );

      _update(_state.copyWith(
        posts: [..._state.posts, ...result.posts],
        currentPage: nextPage,
        isLoadingMore: false,
        hasReachedMax: result.posts.length < 10,
        isFromCache: result.isFromCache,
      ));
      StateLogger.instance.log(
        'ChangeNotifier', 
        LogType.stateChange, 
        'GET /posts page $nextPage succeeded: ${result.posts.length} posts'
      );
    } catch (e) {
      _update(_state.copyWith(isLoadingMore: false));
      StateLogger.instance.log('ChangeNotifier', LogType.error, 'GET /posts page $nextPage failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // Search Handlers
  // --------------------------------------------------------------------------
  void onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      fetchPosts(query: query);
    });
    notifyListeners(); // Notify UI to update the search clear suffix button state
  }

  void onSearchCleared() {
    fetchPosts(query: '');
  }

  // --------------------------------------------------------------------------
  // GET /posts/1 — fetch single
  // --------------------------------------------------------------------------
  Future<void> fetchPost() async {
    StateLogger.instance.log('ChangeNotifier', LogType.action, 'GET /posts/1 request initiated');
    _update(PostsApiState.loading(ApiOperation.get));
    try {
      final result = await ApiService.getPostById(1);
      _update(PostsApiState.successSingle(
          result.post, ApiOperation.get, result.statusCode));
      StateLogger.instance.log('ChangeNotifier', LogType.stateChange, 'GET /posts/1 succeeded: Post ID 1 fetched (status: ${result.statusCode})');
    } on ApiException catch (e) {
      _update(PostsApiState.error(e.message, ApiOperation.get));
      StateLogger.instance.log('ChangeNotifier', LogType.error, 'GET /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      _update(PostsApiState.error(e.toString(), ApiOperation.get));
      StateLogger.instance.log('ChangeNotifier', LogType.error, 'GET /posts/1 failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // POST /posts — create
  // --------------------------------------------------------------------------
  Future<void> createPost() async {
    StateLogger.instance.log('ChangeNotifier', LogType.action, 'POST /posts request initiated');
    _update(PostsApiState.loading(ApiOperation.post));
    try {
      const newPost = Post(
        userId: 1,
        title: 'New Post from ChangeNotifier',
        body: 'Created using ChangeNotifier + ListenableBuilder + async/await.',
      );
      final result = await ApiService.createPost(newPost);
      _update(PostsApiState.successSingle(
          result.post, ApiOperation.post, result.statusCode));
      StateLogger.instance.log('ChangeNotifier', LogType.stateChange, 'POST /posts succeeded: Created post ID ${result.post.id} (status: ${result.statusCode})');
    } on ApiException catch (e) {
      _update(PostsApiState.error(e.message, ApiOperation.post));
      StateLogger.instance.log('ChangeNotifier', LogType.error, 'POST /posts failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      _update(PostsApiState.error(e.toString(), ApiOperation.post));
      StateLogger.instance.log('ChangeNotifier', LogType.error, 'POST /posts failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // PUT /posts/1 — update
  // --------------------------------------------------------------------------
  Future<void> updatePost() async {
    StateLogger.instance.log('ChangeNotifier', LogType.action, 'PUT /posts/1 request initiated');
    _update(PostsApiState.loading(ApiOperation.put));
    try {
      const updated = Post(
        userId: 1,
        title: 'Updated by ChangeNotifier',
        body: 'Full replacement via PUT — ChangeNotifier coordinates the updates.',
      );
      final result = await ApiService.updatePost(1, updated);
      _update(PostsApiState.successSingle(
          result.post, ApiOperation.put, result.statusCode));
      StateLogger.instance.log('ChangeNotifier', LogType.stateChange, 'PUT /posts/1 succeeded: Updated post ID 1 (status: ${result.statusCode})');
    } on ApiException catch (e) {
      _update(PostsApiState.error(e.message, ApiOperation.put));
      StateLogger.instance.log('ChangeNotifier', LogType.error, 'PUT /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      _update(PostsApiState.error(e.toString(), ApiOperation.put));
      StateLogger.instance.log('ChangeNotifier', LogType.error, 'PUT /posts/1 failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // DELETE /posts/1 — delete
  // --------------------------------------------------------------------------
  Future<void> deletePost() async {
    StateLogger.instance.log('ChangeNotifier', LogType.action, 'DELETE /posts/1 request initiated');
    _update(PostsApiState.loading(ApiOperation.delete));
    try {
      final code = await ApiService.deletePost(1);
      _update(PostsApiState.successDelete(code));
      StateLogger.instance.log('ChangeNotifier', LogType.stateChange, 'DELETE /posts/1 succeeded: Deleted post ID 1 (status: $code)');
    } on ApiException catch (e) {
      _update(PostsApiState.error(e.message, ApiOperation.delete));
      StateLogger.instance.log('ChangeNotifier', LogType.error, 'DELETE /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      _update(PostsApiState.error(e.toString(), ApiOperation.delete));
      StateLogger.instance.log('ChangeNotifier', LogType.error, 'DELETE /posts/1 failed: $e');
    }
  }
}

// ---------------------------------------------------------------------------
// ChangeNotifierApiPage
// ---------------------------------------------------------------------------

/// UI page that subscribes to [PostsApiChangeNotifier] via [ListenableBuilder].
class ChangeNotifierApiPage extends StatefulWidget {
  const ChangeNotifierApiPage({super.key});

  @override
  State<ChangeNotifierApiPage> createState() => _ChangeNotifierApiPageState();
}

class _ChangeNotifierApiPageState extends State<ChangeNotifierApiPage> {
  late final PostsApiChangeNotifier _notifier;
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _notifier = PostsApiChangeNotifier();
    _searchController = TextEditingController();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    // Initial load
    scheduleMicrotask(() => _notifier.fetchPosts());
  }

  @override
  void dispose() {
    _notifier.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _notifier.fetchNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ChangeNotifier — API')),
      drawer: const NavDrawer(currentRoute: '/change-notifier-api'),
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (context, _) {
          final state = _notifier.state;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Static Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ApiInfoBanner(
                      title: 'ChangeNotifier — CRUD API',
                      description:
                          'PostsApiChangeNotifier extends ChangeNotifier to hold API state.\n'
                          'Separates async business logic (search debounce, pagination offset, caching) from widgets.\n'
                          'ListenableBuilder listens to notifier changes.',
                      gradientStart: AppColors.notifierStart,
                      gradientEnd: AppColors.notifierEnd,
                      icon: Icons.notifications_active_rounded,
                    ),
                    const SizedBox(height: 12),

                    // HTTP Method buttons
                    OperationButtons(
                      isLoading: state.isLoading,
                      onGetAll: () => _notifier.fetchPosts(forceRefresh: true),
                      onGetOne: _notifier.fetchPost,
                      onPost: _notifier.createPost,
                      onPut: _notifier.updatePost,
                      onDelete: _notifier.deletePost,
                    ),
                    const SizedBox(height: 4),

                    // Search Input
                    ApiSearchBar(
                      controller: _searchController,
                      onChanged: _notifier.onSearchChanged,
                      onClear: _notifier.onSearchCleared,
                    ),
                    const SizedBox(height: 4),

                    // Status badge
                    StatusBadge(status: state.status),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Scrollable Response Area
              Expanded(
                child: ApiResponsePanel(
                  state: state,
                  scrollController: _scrollController,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
