// =============================================================================
// value_notifier_api_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 4 API DEMO — ValueNotifier + CRUD API Calls
//
// ValueNotifier<T> is a simple, lightweight subclass of ChangeNotifier.
// It wraps a single value and triggers listeners when `value` is assigned a new reference.
// How it works:
//   1. late final ValueNotifier<PostsApiState> _stateNotifier wraps the API state.
//   2. Async operations replace `_stateNotifier.value` directly.
//   3. ValueListenableBuilder listens to state updates and rebuilds the UI.
//   4. Clean, lightweight, and requires no custom notifier class.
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
// ValueNotifierApiPage
// ---------------------------------------------------------------------------

/// StatefulWidget demonstrating ValueNotifier reactivity.
class ValueNotifierApiPage extends StatefulWidget {
  const ValueNotifierApiPage({super.key});

  @override
  State<ValueNotifierApiPage> createState() => _ValueNotifierApiPageState();
}

class _ValueNotifierApiPageState extends State<ValueNotifierApiPage> {
  // Simple state notifier wrapping the immutable PostsApiState
  late final ValueNotifier<PostsApiState> _stateNotifier;

  late final TextEditingController _searchController;
  late final ScrollController _scrollController;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _stateNotifier = ValueNotifier<PostsApiState>(const PostsApiState());
    _searchController = TextEditingController();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    // Initial load
    scheduleMicrotask(() => _fetchPosts());
  }

  @override
  void dispose() {
    _stateNotifier.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _fetchNextPage();
    }
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _fetchPosts(query: query);
    });
    setState(() {}); // Rebuild to update suffix clear button in search field
  }

  void _onSearchCleared() {
    _fetchPosts(query: '');
  }

  // --------------------------------------------------------------------------
  // GET /posts — fetch list
  // --------------------------------------------------------------------------
  Future<void> _fetchPosts({bool forceRefresh = false, String? query}) async {
    final targetQuery = query ?? _stateNotifier.value.searchQuery;
    StateLogger.instance.log('ValueNotifier', LogType.action, 'GET /posts request initiated (query: "$targetQuery")');
    _stateNotifier.value = _stateNotifier.value.copyWith(
      status: ApiStatus.loading,
      operation: ApiOperation.get,
      searchQuery: targetQuery,
      posts: [], // Clear lists on search query updates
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

      _stateNotifier.value = PostsApiState.successList(
        result.posts,
        ApiOperation.get,
        200,
        isFromCache: result.isFromCache,
        page: 1,
        hasReachedMax: result.posts.length < 10,
        query: targetQuery,
      );
      StateLogger.instance.log(
        'ValueNotifier', 
        LogType.stateChange, 
        'GET /posts succeeded: ${result.posts.length} posts fetched (Cache: ${result.isFromCache})'
      );
    } catch (e) {
      _stateNotifier.value = PostsApiState.error(e.toString(), ApiOperation.get).copyWith(searchQuery: targetQuery);
      StateLogger.instance.log('ValueNotifier', LogType.error, 'GET /posts failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // GET /posts — load next page
  // --------------------------------------------------------------------------
  Future<void> _fetchNextPage() async {
    final currentState = _stateNotifier.value;
    if (currentState.isLoadingMore || currentState.hasReachedMax) return;

    _stateNotifier.value = currentState.copyWith(isLoadingMore: true);
    final nextPage = currentState.currentPage + 1;
    StateLogger.instance.log('ValueNotifier', LogType.action, 'GET /posts loading page $nextPage');

    try {
      final result = await PostRepository.instance.getPosts(
        page: nextPage,
        limit: 10,
        query: currentState.searchQuery,
      );

      _stateNotifier.value = currentState.copyWith(
        posts: [...currentState.posts, ...result.posts],
        currentPage: nextPage,
        isLoadingMore: false,
        hasReachedMax: result.posts.length < 10,
        isFromCache: result.isFromCache,
      );
      StateLogger.instance.log(
        'ValueNotifier', 
        LogType.stateChange, 
        'GET /posts page $nextPage succeeded: ${result.posts.length} posts'
      );
    } catch (e) {
      _stateNotifier.value = _stateNotifier.value.copyWith(isLoadingMore: false);
      StateLogger.instance.log('ValueNotifier', LogType.error, 'GET /posts page $nextPage failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // GET /posts/1 — fetch single
  // --------------------------------------------------------------------------
  Future<void> _getOne() async {
    StateLogger.instance.log('ValueNotifier', LogType.action, 'GET /posts/1 request initiated');
    _stateNotifier.value = PostsApiState.loading(ApiOperation.get);
    try {
      final result = await ApiService.getPostById(1);
      _stateNotifier.value = PostsApiState.successSingle(
          result.post, ApiOperation.get, result.statusCode);
      StateLogger.instance.log('ValueNotifier', LogType.stateChange, 'GET /posts/1 succeeded: Post ID 1 fetched (status: ${result.statusCode})');
    } on ApiException catch (e) {
      _stateNotifier.value = PostsApiState.error(e.message, ApiOperation.get);
      StateLogger.instance.log('ValueNotifier', LogType.error, 'GET /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      _stateNotifier.value = PostsApiState.error(e.toString(), ApiOperation.get);
      StateLogger.instance.log('ValueNotifier', LogType.error, 'GET /posts/1 failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // POST /posts — create
  // --------------------------------------------------------------------------
  Future<void> _createPost() async {
    StateLogger.instance.log('ValueNotifier', LogType.action, 'POST /posts request initiated');
    _stateNotifier.value = PostsApiState.loading(ApiOperation.post);
    try {
      const newPost = Post(
        userId: 1,
        title: 'New Post from ValueNotifier',
        body: 'Created using ValueNotifier + ValueListenableBuilder + async/await.',
      );
      final result = await ApiService.createPost(newPost);
      _stateNotifier.value = PostsApiState.successSingle(
          result.post, ApiOperation.post, result.statusCode);
      StateLogger.instance.log('ValueNotifier', LogType.stateChange, 'POST /posts succeeded: Created post ID ${result.post.id} (status: ${result.statusCode})');
    } on ApiException catch (e) {
      _stateNotifier.value = PostsApiState.error(e.message, ApiOperation.post);
      StateLogger.instance.log('ValueNotifier', LogType.error, 'POST /posts failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      _stateNotifier.value = PostsApiState.error(e.toString(), ApiOperation.post);
      StateLogger.instance.log('ValueNotifier', LogType.error, 'POST /posts failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // PUT /posts/1 — update
  // --------------------------------------------------------------------------
  Future<void> _updatePost() async {
    StateLogger.instance.log('ValueNotifier', LogType.action, 'PUT /posts/1 request initiated');
    _stateNotifier.value = PostsApiState.loading(ApiOperation.put);
    try {
      const updated = Post(
        userId: 1,
        title: 'Updated by ValueNotifier',
        body: 'Full replacement via PUT — ValueNotifier detects changes on reassignment.',
      );
      final result = await ApiService.updatePost(1, updated);
      _stateNotifier.value = PostsApiState.successSingle(
          result.post, ApiOperation.put, result.statusCode);
      StateLogger.instance.log('ValueNotifier', LogType.stateChange, 'PUT /posts/1 succeeded: Updated post ID 1 (status: ${result.statusCode})');
    } on ApiException catch (e) {
      _stateNotifier.value = PostsApiState.error(e.message, ApiOperation.put);
      StateLogger.instance.log('ValueNotifier', LogType.error, 'PUT /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      _stateNotifier.value = PostsApiState.error(e.toString(), ApiOperation.put);
      StateLogger.instance.log('ValueNotifier', LogType.error, 'PUT /posts/1 failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // DELETE /posts/1 — delete
  // --------------------------------------------------------------------------
  Future<void> _deletePost() async {
    StateLogger.instance.log('ValueNotifier', LogType.action, 'DELETE /posts/1 request initiated');
    _stateNotifier.value = PostsApiState.loading(ApiOperation.delete);
    try {
      final code = await ApiService.deletePost(1);
      _stateNotifier.value = PostsApiState.successDelete(code);
      StateLogger.instance.log('ValueNotifier', LogType.stateChange, 'DELETE /posts/1 succeeded: Deleted post ID 1 (status: $code)');
    } on ApiException catch (e) {
      _stateNotifier.value = PostsApiState.error(e.message, ApiOperation.delete);
      StateLogger.instance.log('ValueNotifier', LogType.error, 'DELETE /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      _stateNotifier.value = PostsApiState.error(e.toString(), ApiOperation.delete);
      StateLogger.instance.log('ValueNotifier', LogType.error, 'DELETE /posts/1 failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ValueNotifier — API')),
      drawer: const NavDrawer(currentRoute: '/value-notifier-api'),
      body: ValueListenableBuilder<PostsApiState>(
        valueListenable: _stateNotifier,
        builder: (context, state, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Static Header Container
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ApiInfoBanner(
                      title: 'ValueNotifier — CRUD API',
                      description:
                          'State is stored inside a lightweight ValueNotifier<PostsApiState>.\n'
                          'Updating the state is simple: notifier.value = newState.\n'
                          'Supports local debounce timers and scroll controllers for dynamic lists.',
                      gradientStart: AppColors.valueNotifierStart,
                      gradientEnd: AppColors.valueNotifierEnd,
                      icon: Icons.unfold_more_rounded,
                    ),
                    const SizedBox(height: 12),

                    // HTTP Method buttons
                    OperationButtons(
                      isLoading: state.isLoading,
                      onGetAll: () => _fetchPosts(forceRefresh: true),
                      onGetOne: _getOne,
                      onPost: _createPost,
                      onPut: _updatePost,
                      onDelete: _deletePost,
                    ),
                    const SizedBox(height: 4),

                    // Search input
                    ApiSearchBar(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      onClear: _onSearchCleared,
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
